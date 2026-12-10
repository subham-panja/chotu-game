class_name MonsoonRainRig
extends Node3D
## Photorealistic Old Delhi Monsoon Weather & Atmospheric VFX Rig:
## - Razor-thin tapered 3D rain needles kept strictly in alley depth (NEVER large blobs near camera lens!)
## - Soft circular micro-mist cobble raindrop splashes
## - 3 hair-fine parallax monsoon drizzle curtains
## - Subtle low-lying humid night mist & sky lightning flash
## - Live footstep water-ripple & lightning-reflection broadcaster for all wet_surface_vfx shaders

@export var target_path: NodePath

var _target: Node3D
var _rain_streaks: GPUParticles3D
var _ground_splashes: GPUParticles3D
var _rain_streak_mat: ShaderMaterial
var _sheet_mats: Array[ShaderMaterial] = []
var _mist_mats: Array[ShaderMaterial] = []
var _sky_flash_mat: StandardMaterial3D
var _ripple_pos: Vector3 = Vector3(0.0, -99.0, 0.0)
var _ripple_time: float = 10.0
var _ripple_strength: float = 0.0

var _rain_density_scale: float = 1.0
var _sheet_base_opacities: Array[float] = [0.09, 0.14, 0.19]

func _ready() -> void:
	_build_rain_particles()
	_build_ground_rain_splashes()
	_build_rain_sheets()
	_build_drifting_alley_mist()
	_build_floating_atmosphere_motes()
	_build_sky_lightning_backdrop()
	GullyEventBus.foot_ripple_requested.connect(_on_foot_ripple_requested)
	GullyEventBus.settings_changed.connect(_on_settings_changed)
	_sync_rain_density_setting()

func _on_settings_changed(_settings: Dictionary) -> void:
	_sync_rain_density_setting()

func _sync_rain_density_setting() -> void:
	var density_lvl := 2
	var gsm := get_node_or_null("/root/GameSettingsManager")
	if gsm:
		density_lvl = int(gsm.get("rain_density"))
	match density_lvl:
		0:
			_rain_density_scale = 0.42
		1:
			_rain_density_scale = 0.72
		_:
			_rain_density_scale = 1.0
	if _ground_splashes:
		_ground_splashes.amount_ratio = clampf(_rain_density_scale, 0.25, 1.0)
	for i in range(_sheet_mats.size()):
		var base_op := _sheet_base_opacities[i] if i < _sheet_base_opacities.size() else 0.14
		_sheet_mats[i].set_shader_parameter("opacity", base_op * _rain_density_scale)

func _build_floating_atmosphere_motes() -> void:
	var motes := GPUParticles3D.new()
	motes.name = "AtmosphereDustMotes"
	motes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	motes.position = Vector3(0.0, 2.2, -0.8)
	motes.amount = 42
	motes.lifetime = 3.8
	motes.preprocess = 1.6
	motes.visibility_aabb = AABB(Vector3(-18, -3, -6), Vector3(36, 9, 12))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(11.0, 2.1, 2.4)
	pm.direction = Vector3(-0.22, 0.08, 0.0)
	pm.spread = 42.0
	pm.initial_velocity_min = 0.12
	pm.initial_velocity_max = 0.34
	pm.gravity = Vector3(0.0, 0.02, 0.0)
	pm.scale_min = 0.55
	pm.scale_max = 1.15
	pm.color = Color(0.86, 0.80, 0.68, 0.42)
	motes.process_material = pm
	var qm := QuadMesh.new()
	qm.size = Vector2(0.032, 0.032)
	if ResourceLoader.exists("res://game/assets/vfx/soft_droplet_particle.gdshader"):
		var sm := ShaderMaterial.new()
		sm.shader = load("res://game/assets/vfx/soft_droplet_particle.gdshader")
		sm.set_shader_parameter("tint_color", Vector3(0.92, 0.84, 0.68))
		sm.set_shader_parameter("opacity", 0.44)
		sm.set_shader_parameter("softness", 2.6)
		sm.set_shader_parameter("hot_core", 0.35)
		qm.material = sm
	motes.draw_pass_1 = qm
	add_child(motes)

func _build_rain_particles() -> void:
	# Kept strictly within alley Z = [-4.0 .. +0.8] so no drop ever gets huge near the camera at Z = +7.8!
	_rain_streaks = GPUParticles3D.new()
	_rain_streaks.name = "RainStreakParticles"
	_rain_streaks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_rain_streaks.position = Vector3(0.0, 9.2, -1.6)
	_rain_streaks.amount = 420
	_rain_streaks.lifetime = 0.62
	_rain_streaks.preprocess = 0.8
	_rain_streaks.visibility_aabb = AABB(Vector3(-22, -13, -8), Vector3(44, 22, 16))

	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(15.0, 1.4, 2.3)
	pm.direction = Vector3(-0.14, -1.0, 0.0)
	pm.spread = 2.0
	pm.initial_velocity_min = 18.5
	pm.initial_velocity_max = 24.0
	pm.gravity = Vector3(0.0, -4.0, 0.0)
	pm.scale_min = 0.55
	pm.scale_max = 0.92
	_rain_streaks.process_material = pm

	var qm := QuadMesh.new()
	qm.size = Vector2(0.0085, 0.34)
	if ResourceLoader.exists("res://game/assets/vfx/rain_drop_streak.gdshader"):
		_rain_streak_mat = ShaderMaterial.new()
		_rain_streak_mat.shader = load("res://game/assets/vfx/rain_drop_streak.gdshader")
		_rain_streak_mat.set_shader_parameter("rain_tint", Color(0.68, 0.78, 0.90))
		_rain_streak_mat.set_shader_parameter("alpha_scale", 0.32)
		qm.material = _rain_streak_mat
	else:
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
		mat.albedo_color = Color(0.66, 0.78, 0.90, 0.26)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		qm.material = mat
	_rain_streaks.draw_pass_1 = qm
	add_child(_rain_streaks)

func _build_ground_rain_splashes() -> void:
	# Fine, soft circular micro-mist droplets popping off wet cobbles (no white squares!)
	_ground_splashes = GPUParticles3D.new()
	_ground_splashes.name = "RainGroundSplashParticles"
	_ground_splashes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ground_splashes.position = Vector3(0.0, 0.04, -0.2)
	_ground_splashes.amount = 110
	_ground_splashes.lifetime = 0.22
	_ground_splashes.preprocess = 0.5
	_ground_splashes.visibility_aabb = AABB(Vector3(-16, -2, -5), Vector3(32, 6, 10))

	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(12.0, 0.03, 1.8)
	pm.direction = Vector3(0.0, 1.0, 0.0)
	pm.spread = 46.0
	pm.initial_velocity_min = 0.45
	pm.initial_velocity_max = 1.15
	pm.gravity = Vector3(0.0, -9.8, 0.0)
	pm.scale_min = 0.45
	pm.scale_max = 0.85
	pm.color = Color(0.76, 0.86, 0.96, 0.55)
	_ground_splashes.process_material = pm

	var qm := QuadMesh.new()
	qm.size = Vector2(0.036, 0.036)
	if ResourceLoader.exists("res://game/assets/vfx/soft_droplet_particle.gdshader"):
		var sm := ShaderMaterial.new()
		sm.shader = load("res://game/assets/vfx/soft_droplet_particle.gdshader")
		sm.set_shader_parameter("tint_color", Color(0.74, 0.85, 0.96))
		sm.set_shader_parameter("opacity", 0.42)
		sm.set_shader_parameter("softness", 2.6)
		qm.material = sm
	else:
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		mat.albedo_color = Color(0.74, 0.86, 0.96, 0.36)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		qm.material = mat
	_ground_splashes.draw_pass_1 = qm
	add_child(_ground_splashes)

func _build_rain_sheets() -> void:
	if not ResourceLoader.exists("res://game/assets/vfx/monsoon_rain_sheet.gdshader"):
		return
	var shader := load("res://game/assets/vfx/monsoon_rain_sheet.gdshader")
	# Subtle hair-fine drizzle curtains at safe alley depths (no close camera clipping)
	var depths := [
		{"z": 1.65, "opacity": 0.09, "density": 88.0, "speed": 6.2, "slant": -0.15},
		{"z": -2.15, "opacity": 0.14, "density": 112.0, "speed": 5.2, "slant": -0.13},
		{"z": -5.80, "opacity": 0.19, "density": 138.0, "speed": 4.2, "slant": -0.11},
	]
	for i in range(depths.size()):
		var cfg: Dictionary = depths[i]
		var mi := MeshInstance3D.new()
		mi.name = "RainSheet_%d" % i
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.position = Vector3(0.0, 4.6, float(cfg["z"]))
		var qm := QuadMesh.new()
		qm.size = Vector2(38.0, 18.0)
		mi.mesh = qm
		var sm := ShaderMaterial.new()
		sm.shader = shader
		sm.set_shader_parameter("opacity", float(cfg["opacity"]))
		sm.set_shader_parameter("density", float(cfg["density"]))
		sm.set_shader_parameter("speed", float(cfg["speed"]))
		sm.set_shader_parameter("slant", float(cfg["slant"]))
		mi.material_override = sm
		add_child(mi)
		_sheet_mats.append(sm)

func _build_drifting_alley_mist() -> void:
	if not ResourceLoader.exists("res://game/assets/vfx/monsoon_ground_mist.gdshader"):
		return
	var shader := load("res://game/assets/vfx/monsoon_ground_mist.gdshader")
	var mist_layers := [
		{"y": 0.65, "z": -2.1, "w": 36.0, "h": 2.0, "opacity": 0.10, "speed": 0.07},
		{"y": 1.35, "z": -5.0, "w": 42.0, "h": 3.2, "opacity": 0.13, "speed": -0.05},
	]
	for i in range(mist_layers.size()):
		var cfg: Dictionary = mist_layers[i]
		var mi := MeshInstance3D.new()
		mi.name = "CameraMonsoonMist_%d" % i
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.position = Vector3(0.0, float(cfg["y"]), float(cfg["z"]))
		var qm := QuadMesh.new()
		qm.size = Vector2(float(cfg["w"]), float(cfg["h"]))
		mi.mesh = qm
		var sm := ShaderMaterial.new()
		sm.shader = shader
		sm.set_shader_parameter("opacity", float(cfg["opacity"]))
		sm.set_shader_parameter("drift_speed", float(cfg["speed"]))
		sm.set_shader_parameter("mist_color", Color(0.18, 0.26, 0.38))
		mi.material_override = sm
		add_child(mi)
		_mist_mats.append(sm)

func _build_sky_lightning_backdrop() -> void:
	var sky := MeshInstance3D.new()
	sky.name = "SkyLightningFlashPlane"
	sky.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sky.position = Vector3(0.0, 14.5, -28.0)
	var qm := QuadMesh.new()
	qm.size = Vector2(72.0, 26.0)
	sky.mesh = qm
	_sky_flash_mat = StandardMaterial3D.new()
	_sky_flash_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_sky_flash_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_sky_flash_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_sky_flash_mat.albedo_color = Color(0.55, 0.72, 0.98, 0.0)
	sky.material_override = _sky_flash_mat
	add_child(sky)

func _on_foot_ripple_requested(world_pos: Vector3, strength: float) -> void:
	_ripple_pos = world_pos
	_ripple_time = 0.0
	_ripple_strength = clampf(strength, 0.0, 1.0)

func _process(delta: float) -> void:
	if _target == null and not target_path.is_empty():
		_target = get_node_or_null(target_path) as Node3D
	if _target == null:
		var players := get_tree().get_nodes_in_group("player")
		if not players.is_empty():
			_target = players[0] as Node3D
	if _target:
		global_position.x = lerpf(global_position.x, _target.global_position.x, clampf(delta * 8.0, 0.0, 1.0))
		global_position.y = lerpf(global_position.y, _target.global_position.y, clampf(delta * 4.0, 0.0, 1.0))

	var flash := clampf(GullyChaosDirector.lightning_timer * 2.2, 0.0, 1.0)
	if _rain_streak_mat:
		_rain_streak_mat.set_shader_parameter("lightning_flash", flash)
	for sm in _sheet_mats:
		sm.set_shader_parameter("lightning_flash", flash)
	for mm in _mist_mats:
		mm.set_shader_parameter("lightning_flash", flash)
	if _sky_flash_mat:
		_sky_flash_mat.albedo_color = Color(0.58, 0.74, 0.96, flash * 0.34)
	if _rain_streaks:
		_rain_streaks.amount_ratio = clampf((0.80 + flash * 0.20) * _rain_density_scale, 0.25, 1.0)

	# Drive dynamic footstep water ripples & lightning reflections on all wet cobble/puddle surfaces
	_ripple_time = minf(_ripple_time + delta, 10.0)
	var wet_nodes := get_tree().get_nodes_in_group("wet_surface_vfx")
	for node in wet_nodes:
		if node is MeshInstance3D:
			var smat := (node as MeshInstance3D).material_override as ShaderMaterial
			if smat != null:
				smat.set_shader_parameter("foot_ripple_pos", _ripple_pos)
				smat.set_shader_parameter("foot_ripple_time", _ripple_time)
				smat.set_shader_parameter("foot_ripple_strength", _ripple_strength)
				smat.set_shader_parameter("lightning_flash", flash)
