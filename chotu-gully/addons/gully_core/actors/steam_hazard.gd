class_name SteamHazard
extends Area3D
## Lethal scalding steam jet (continuous or rhythmic cycle) shut off by a linked SteamValve.
## Includes billowing curling steam plumes, condensate spray, and warm hazard lighting.

@export var is_continuous: bool = true
@export var cycle_on_sec: float = 2.2
@export var cycle_off_sec: float = 3.2
@export var disabled: bool = false
@export var jet_direction: Vector3 = Vector3.UP
@export var crouch_safe: bool = false

var _initial_disabled: bool = false
var _timer: float = 0.0
var _scald_grace: float = 0.0
var _jet_active: bool = true
var _visual_mesh: MeshInstance3D
var _particles: GPUParticles3D
var _pre_hiss_particles: GPUParticles3D
var _drip_particles: GPUParticles3D
var _steam_light: OmniLight3D
var _heat_shimmer: MeshInstance3D

func _ready() -> void:
	add_to_group("resettable_prop")
	_initial_disabled = disabled
	collision_layer = 1 << 2
	collision_mask = 1 << 1
	_visual_mesh = get_node_or_null("SteamVisual")
	if _visual_mesh:
		_visual_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if _visual_mesh.material_override is StandardMaterial3D:
			var sm := (_visual_mesh.material_override as StandardMaterial3D).duplicate() as StandardMaterial3D
			sm.albedo_color = Color(0.88, 0.93, 0.98, 0.14)
			sm.emission_enabled = true
			sm.emission = Color(0.75, 0.86, 0.95)
			sm.emission_energy_multiplier = 0.25
			_visual_mesh.material_override = sm
	_setup_steam_particles()
	body_entered.connect(_on_body_entered)

func _setup_steam_particles() -> void:
	var dir_n := jet_direction.normalized() if jet_direction.length_squared() > 0.001 else Vector3.UP
	var is_horiz := absf(dir_n.y) < 0.45
	_particles = GPUParticles3D.new()
	_particles.name = "VFX_SteamJetHazard"
	_particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_particles.position = Vector3(-dir_n.x * 1.15, 0.0, -dir_n.z * 1.15) if is_horiz else Vector3(0.0, -1.15, 0.0)
	_particles.amount = 72
	_particles.lifetime = 0.95
	_particles.emitting = true

	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(0.10, 0.18, 0.18) if is_horiz else Vector3(0.32, 0.08, 0.22)
	pm.direction = dir_n
	pm.spread = 14.0 if is_horiz else 18.0
	pm.initial_velocity_min = 3.2 if is_horiz else 2.9
	pm.initial_velocity_max = 5.4 if is_horiz else 4.8
	pm.gravity = Vector3(0.0, 0.48, 0.0)
	pm.scale_min = 0.48 if is_horiz else 0.55
	pm.scale_max = 1.25 if is_horiz else 1.42
	pm.color = Color(0.92, 0.95, 0.99, 0.58)
	_particles.process_material = pm

	var qm := QuadMesh.new()
	qm.size = Vector2(0.98, 0.98)
	if ResourceLoader.exists("res://game/assets/vfx/steam_plume_soft.gdshader"):
		var sh := ShaderMaterial.new()
		sh.shader = load("res://game/assets/vfx/steam_plume_soft.gdshader")
		sh.set_shader_parameter("steam_color", Color(0.90, 0.95, 1.0))
		sh.set_shader_parameter("softness", 1.9)
		qm.material = sh
	else:
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		mat.albedo_color = Color(0.88, 0.93, 0.98, 0.44)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		qm.material = mat
	_particles.draw_pass_1 = qm
	add_child(_particles)

	# Fair Little Nightmares warning hiss-puff 0.55s before rhythmic steam blast erupts
	_pre_hiss_particles = GPUParticles3D.new()
	_pre_hiss_particles.name = "VFX_SteamPreWarning"
	_pre_hiss_particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_pre_hiss_particles.position = Vector3(-dir_n.x * 1.18, 0.0, -dir_n.z * 1.18) if is_horiz else Vector3(0.0, -1.18, 0.0)
	_pre_hiss_particles.amount = 16
	_pre_hiss_particles.lifetime = 0.42
	_pre_hiss_particles.emitting = false
	var wpm := ParticleProcessMaterial.new()
	wpm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	wpm.emission_sphere_radius = 0.14
	wpm.direction = dir_n if is_horiz else Vector3(0.0, 1.0, 0.0)
	wpm.spread = 24.0 if is_horiz else 32.0
	wpm.initial_velocity_min = 0.85 if is_horiz else 0.75
	wpm.initial_velocity_max = 1.65 if is_horiz else 1.45
	wpm.gravity = Vector3(0.0, 0.3, 0.0)
	wpm.scale_min = 0.25
	wpm.scale_max = 0.55
	wpm.color = Color(1.0, 0.86, 0.68, 0.62)
	_pre_hiss_particles.process_material = wpm
	var wqm := QuadMesh.new()
	wqm.size = Vector2(0.45, 0.45)
	wqm.material = qm.material
	_pre_hiss_particles.draw_pass_1 = wqm
	add_child(_pre_hiss_particles)

	# Boiling condensate droplets spitting from the vent
	_drip_particles = GPUParticles3D.new()
	_drip_particles.name = "VFX_SteamCondensate"
	_drip_particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_drip_particles.position = Vector3(-dir_n.x * 1.05, 0.0, -dir_n.z * 1.05) if is_horiz else Vector3(0.0, -1.05, 0.0)
	_drip_particles.amount = 18
	_drip_particles.lifetime = 0.55
	_drip_particles.emitting = true
	var dpm := ParticleProcessMaterial.new()
	dpm.direction = dir_n if is_horiz else Vector3(0.0, 1.0, 0.0)
	dpm.spread = 32.0 if is_horiz else 45.0
	dpm.initial_velocity_min = 1.6 if is_horiz else 1.4
	dpm.initial_velocity_max = 3.0 if is_horiz else 2.8
	dpm.gravity = Vector3(0.0, -9.8, 0.0)
	dpm.scale_min = 0.025
	dpm.scale_max = 0.05
	dpm.color = Color(0.92, 0.96, 1.0, 0.72)
	_drip_particles.process_material = dpm
	var sph := SphereMesh.new()
	sph.radius = 0.35
	sph.height = 0.7
	var dmat := StandardMaterial3D.new()
	dmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dmat.albedo_color = Color(0.92, 0.96, 1.0, 0.72)
	dmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sph.material = dmat
	_drip_particles.draw_pass_1 = sph
	add_child(_drip_particles)

	# Subtle rising heat-haze distortion plane over active scalding jet
	if ResourceLoader.exists("res://game/assets/vfx/brazier_heat_haze.gdshader"):
		_heat_shimmer = MeshInstance3D.new()
		_heat_shimmer.name = "VFX_SteamHeatShimmer"
		_heat_shimmer.position = Vector3(0.0, 0.0, 0.25)
		_heat_shimmer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var hq := QuadMesh.new()
		hq.size = Vector2(1.45, 2.55)
		_heat_shimmer.mesh = hq
		var hsh := ShaderMaterial.new()
		hsh.shader = load("res://game/assets/vfx/brazier_heat_haze.gdshader")
		hsh.set_shader_parameter("distortion_strength", 0.012)
		hsh.set_shader_parameter("rise_speed", 2.4)
		hsh.set_shader_parameter("ember_tint", Color(0.86, 0.92, 0.98))
		hsh.set_shader_parameter("tint_opacity", 0.05)
		_heat_shimmer.material_override = hsh
		add_child(_heat_shimmer)

	_steam_light = OmniLight3D.new()
	_steam_light.name = "SteamHazardLight"
	_steam_light.position = Vector3(0.0, -0.3, 0.35)
	_steam_light.light_color = Color(0.96, 0.74, 0.52)
	_steam_light.light_energy = 0.95
	_steam_light.omni_range = 4.6
	add_child(_steam_light)

func _physics_process(delta: float) -> void:
	if disabled:
		_set_active(false, false)
		return
	if is_continuous:
		_set_active(true, false)
	else:
		_timer += delta
		var total := cycle_on_sec + cycle_off_sec
		var phase := fmod(_timer, total)
		var is_active := phase < cycle_on_sec
		var is_warning := (not is_active) and (phase >= total - 0.92)
		_set_active(is_active, is_warning)
	var player_in_core := false
	if _jet_active and monitoring:
		for b in get_overlapping_bodies():
			if b.is_in_group("player"):
				player_in_core = true
				_try_scald_body(b, delta)
	if not player_in_core:
		_scald_grace = maxf(0.0, _scald_grace - delta * 2.5)

func shut_off() -> void:
	disabled = true
	_scald_grace = 0.0
	_set_active(false, false)

func reset_prop() -> void:
	disabled = _initial_disabled
	_timer = 0.0
	_scald_grace = 0.0
	_set_active(not disabled, false)

func _set_active(active: bool, warning: bool = false) -> void:
	_jet_active = active
	monitoring = active
	if _visual_mesh:
		_visual_mesh.visible = active
	if _particles:
		_particles.emitting = active
	if _pre_hiss_particles:
		_pre_hiss_particles.emitting = warning
	if _drip_particles:
		_drip_particles.emitting = active
	if _heat_shimmer:
		_heat_shimmer.visible = active or warning
	if _steam_light:
		_steam_light.light_energy = 1.05 if active else (0.42 if warning else 0.0)

func _on_body_entered(body: Node3D) -> void:
	_try_scald_body(body, 0.0)

func _try_scald_body(body: Node3D, delta: float = 0.0) -> void:
	if not _jet_active or not body.is_in_group("player"):
		return
	if crouch_safe and body is ChotuController25D:
		var chotu := body as ChotuController25D
		if chotu.is_crouching or chotu.is_in_crawlspace or chotu.is_hidden_in_spot:
			_scald_grace = 0.0
			return
	_scald_grace += delta
	if _scald_grace < 0.18:
		return
	_scald_grace = 0.0
	GullyEventBus.player_died.emit(&"steam_scald", global_position)
