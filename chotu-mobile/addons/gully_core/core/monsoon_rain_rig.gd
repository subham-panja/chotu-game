class_name MonsoonRainRig
extends Node3D
## AAA Photorealistic Old Delhi Monsoon Weather & Thunderstorm VFX Rig:
## - Dense razor-thin slanted 3D rain needles kept cleanly in alley depth (never huge near lens)
## - Soft circular micro-mist cobble raindrop splashes
## - 4 hair-fine parallax wind-driven monsoon downpour curtains
## - Visible forked sky lightning bolt + electric storm cloud flash
## - Live footstep water-ripple & lightning-reflection broadcaster for all wet_surface_vfx shaders

@export var target_path: NodePath

var _target: Node3D
var _rain_streaks: GPUParticles3D
var _ground_splashes: GPUParticles3D
var _rain_streak_mat: ShaderMaterial
var _sheet_mats: Array[ShaderMaterial] = []
var _mist_mats: Array[ShaderMaterial] = []
var _sky_flash_mat: StandardMaterial3D
var _sky_bolt_mat: ShaderMaterial
var _bolt_intensity: float = 0.0
var _bolt_seed: float = 1.0
var _ripple_pos: Vector3 = Vector3(0.0, -99.0, 0.0)
var _ripple_time: float = 10.0
var _ripple_strength: float = 0.0

var _rain_density_scale: float = 1.0
var _sheet_base_opacities: Array[float] = [0.11, 0.17, 0.23, 0.26]

func _ready() -> void:
	_build_rain_particles()
	_build_ground_rain_splashes()
	_build_rain_sheets()
	_build_drifting_alley_mist()
	_build_floating_atmosphere_motes()
	_build_sky_lightning_backdrop()
	GullyEventBus.foot_ripple_requested.connect(_on_foot_ripple_requested)
	GullyEventBus.lightning_flashed.connect(_on_lightning_flashed)
	GullyEventBus.settings_changed.connect(_on_settings_changed)
	_sync_rain_density_setting()

func _on_settings_changed(_settings: Dictionary) -> void:
	_sync_rain_density_setting()

func _on_lightning_flashed(_duration: float, intensity: float) -> void:
	_bolt_seed = fmod(_bolt_seed + 3.713, 97.0) + 1.0
	if _sky_bolt_mat:
		_sky_bolt_mat.set_shader_parameter("bolt_seed", _bolt_seed)
	var tw := create_tween()
	tw.tween_method(_set_bolt_intensity, 0.0, clampf(intensity, 0.65, 1.0), 0.035)
	tw.tween_method(_set_bolt_intensity, clampf(intensity, 0.65, 1.0), 0.18, 0.065)
	tw.tween_method(_set_bolt_intensity, 0.18, clampf(intensity * 0.95, 0.55, 1.0), 0.045)
	tw.tween_method(_set_bolt_intensity, clampf(intensity * 0.95, 0.55, 1.0), 0.0, 0.34).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)

func _set_bolt_intensity(v: float) -> void:
	_bolt_intensity = v
	if _sky_bolt_mat:
		_sky_bolt_mat.set_shader_parameter("bolt_intensity", v)

func _sync_rain_density_setting() -> void:
	var density_lvl := 2
	var gsm := get_node_or_null("/root/GameSettingsManager")
	if gsm:
		density_lvl = int(gsm.get("rain_density"))
	match density_lvl:
		0:
			_rain_density_scale = 0.45
		1:
			_rain_density_scale = 0.75
		_:
			_rain_density_scale = 1.0
	if _ground_splashes:
		_ground_splashes.amount_ratio = clampf(_rain_density_scale, 0.28, 1.0)
	for i in range(_sheet_mats.size()):
		var base_op := _sheet_base_opacities[i] if i < _sheet_base_opacities.size() else 0.16
		_sheet_mats[i].set_shader_parameter("opacity", base_op * _rain_density_scale)

func _build_floating_atmosphere_motes() -> void:
	var motes := GPUParticles3D.new()
	motes.name = "AtmosphereDustMotes"
	motes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	motes.position = Vector3(0.0, 2.2, -0.8)
	motes.amount = 36
	motes.lifetime = 3.8
	motes.preprocess = 1.6
	motes.visibility_aabb = AABB(Vector3(-18, -3, -6), Vector3(36, 9, 12))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(11.0, 2.1, 2.4)
	pm.direction = Vector3(-0.22, 0.08, 0.0)
	pm.spread = 42.0
	pm.initial_velocity_min = 0.10
	pm.initial_velocity_max = 0.28
	pm.gravity = Vector3(0.0, 0.02, 0.0)
	pm.scale_min = 0.45
	pm.scale_max = 0.95
	pm.color = Color(0.84, 0.78, 0.66, 0.34)
	motes.process_material = pm
	var qm := QuadMesh.new()
	qm.size = Vector2(0.028, 0.028)
	if ResourceLoader.exists("res://game/assets/vfx/soft_droplet_particle.gdshader"):
		var sm := ShaderMaterial.new()
		sm.shader = load("res://game/assets/vfx/soft_droplet_particle.gdshader")
		sm.set_shader_parameter("tint_color", Vector3(0.90, 0.82, 0.66))
		sm.set_shader_parameter("opacity", 0.38)
		sm.set_shader_parameter("softness", 2.8)
		sm.set_shader_parameter("hot_core", 0.30)
		qm.material = sm
	motes.draw_pass_1 = qm
	add_child(motes)

func _build_rain_particles() -> void:
	# Dense wind-slanted monsoon needles strictly within alley Z = [-4.6 .. +1.2]
	_rain_streaks = GPUParticles3D.new()
	_rain_streaks.name = "RainStreakParticles"
	_rain_streaks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_rain_streaks.position = Vector3(0.0, 9.6, -1.7)
	_rain_streaks.amount = 740
	_rain_streaks.lifetime = 0.56
	_rain_streaks.preprocess = 1.0
	_rain_streaks.visibility_aabb = AABB(Vector3(-24, -14, -9), Vector3(48, 24, 18))

	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(16.0, 1.5, 2.8)
	pm.direction = Vector3(-0.18, -1.0, 0.0)
	pm.spread = 1.8
	pm.initial_velocity_min = 21.0
	pm.initial_velocity_max = 27.5
	pm.gravity = Vector3(-0.6, -5.0, 0.0)
	pm.scale_min = 0.52
	pm.scale_max = 0.95
	_rain_streaks.process_material = pm

	var qm := QuadMesh.new()
	qm.size = Vector2(0.0075, 0.42)
	if ResourceLoader.exists("res://game/assets/vfx/rain_drop_streak.gdshader"):
		_rain_streak_mat = ShaderMaterial.new()
		_rain_streak_mat.shader = load("res://game/assets/vfx/rain_drop_streak.gdshader")
		_rain_streak_mat.set_shader_parameter("rain_tint", Color(0.64, 0.76, 0.90))
		_rain_streak_mat.set_shader_parameter("alpha_scale", 0.40)
		qm.material = _rain_streak_mat
	else:
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
		mat.albedo_color = Color(0.64, 0.76, 0.90, 0.30)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		qm.material = mat
	_rain_streaks.draw_pass_1 = qm
	add_child(_rain_streaks)

func _build_ground_rain_splashes() -> void:
	# Fine circular micro-mist spray popping off wet cobblestones (zero square artifacts)
	_ground_splashes = GPUParticles3D.new()
	_ground_splashes.name = "RainGroundSplashParticles"
	_ground_splashes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ground_splashes.position = Vector3(0.0, 0.035, -0.3)
	_ground_splashes.amount = 165
	_ground_splashes.lifetime = 0.24
	_ground_splashes.preprocess = 0.6
	_ground_splashes.visibility_aabb = AABB(Vector3(-18, -2, -6), Vector3(36, 6, 12))

	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(13.0, 0.025, 2.2)
	pm.direction = Vector3(0.0, 1.0, 0.0)
	pm.spread = 48.0
	pm.initial_velocity_min = 0.45
	pm.initial_velocity_max = 1.25
	pm.gravity = Vector3(0.0, -9.8, 0.0)
	pm.scale_min = 0.42
	pm.scale_max = 0.85
	pm.color = Color(0.74, 0.84, 0.95, 0.58)
	_ground_splashes.process_material = pm

	var qm := QuadMesh.new()
	qm.size = Vector2(0.032, 0.032)
	if ResourceLoader.exists("res://game/assets/vfx/soft_droplet_particle.gdshader"):
		var sm := ShaderMaterial.new()
		sm.shader = load("res://game/assets/vfx/soft_droplet_particle.gdshader")
		sm.set_shader_parameter("tint_color", Color(0.72, 0.84, 0.96))
		sm.set_shader_parameter("opacity", 0.46)
		sm.set_shader_parameter("softness", 2.8)
		qm.material = sm
	_ground_splashes.draw_pass_1 = qm
	add_child(_ground_splashes)

func _build_rain_sheets() -> void:
	if not ResourceLoader.exists("res://game/assets/vfx/monsoon_rain_sheet.gdshader"):
		return
	var shader := load("res://game/assets/vfx/monsoon_rain_sheet.gdshader")
	var depths := [
		{"z": 1.85, "opacity": 0.11, "density": 96.0, "speed": 7.0, "slant": -0.18},
		{"z": -1.80, "opacity": 0.17, "density": 124.0, "speed": 6.0, "slant": -0.16},
		{"z": -4.90, "opacity": 0.23, "density": 152.0, "speed": 5.0, "slant": -0.14},
		{"z": -9.50, "opacity": 0.26, "density": 176.0, "speed": 4.2, "slant": -0.12},
	]
	for i in range(depths.size()):
		var cfg: Dictionary = depths[i]
		var mi := MeshInstance3D.new()
		mi.name = "RainSheet_%d" % i
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.position = Vector3(0.0, 5.2, float(cfg["z"]))
		var qm := QuadMesh.new()
		qm.size = Vector2(42.0, 20.0)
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
		{"y": 0.70, "z": -2.2, "w": 38.0, "h": 2.2, "opacity": 0.12, "speed": 0.06},
		{"y": 1.55, "z": -5.6, "w": 44.0, "h": 3.5, "opacity": 0.16, "speed": -0.045},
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
		sm.set_shader_parameter("mist_color", Color(0.14, 0.21, 0.32))
		mi.material_override = sm
		add_child(mi)
		_mist_mats.append(sm)

func _build_sky_lightning_backdrop() -> void:
	var sky := MeshInstance3D.new()
	sky.name = "SkyLightningFlashPlane"
	sky.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sky.position = Vector3(0.0, 14.5, -29.0)
	var qm := QuadMesh.new()
	qm.size = Vector2(78.0, 28.0)
	sky.mesh = qm
	_sky_flash_mat = StandardMaterial3D.new()
	_sky_flash_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_sky_flash_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_sky_flash_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_sky_flash_mat.albedo_color = Color(0.55, 0.72, 0.98, 0.0)
	sky.material_override = _sky_flash_mat
	add_child(sky)

	# Visible jagged forked lightning bolt tearing down the storm sky behind Old Delhi rooflines
	if ResourceLoader.exists("res://game/assets/vfx/sky_lightning_bolt.gdshader"):
		var bolt := MeshInstance3D.new()
		bolt.name = "SkyLightningBoltPlane"
		bolt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bolt.position = Vector3(0.0, 12.2, -26.5)
		var bqm := QuadMesh.new()
		bqm.size = Vector2(54.0, 22.0)
		bolt.mesh = bqm
		_sky_bolt_mat = ShaderMaterial.new()
		_sky_bolt_mat.shader = load("res://game/assets/vfx/sky_lightning_bolt.gdshader")
		_sky_bolt_mat.set_shader_parameter("bolt_intensity", 0.0)
		_sky_bolt_mat.set_shader_parameter("bolt_seed", 1.0)
		bolt.material_override = _sky_bolt_mat
		add_child(bolt)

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

	var flash := maxf(clampf(GullyChaosDirector.lightning_timer * 2.4, 0.0, 1.0), _bolt_intensity * 0.92)
	if _rain_streak_mat:
		_rain_streak_mat.set_shader_parameter("lightning_flash", flash)
	for sm in _sheet_mats:
		sm.set_shader_parameter("lightning_flash", flash)
	for mm in _mist_mats:
		mm.set_shader_parameter("lightning_flash", flash)
	if _sky_flash_mat:
		_sky_flash_mat.albedo_color = Color(0.58, 0.76, 1.0, flash * 0.44)
	if _rain_streaks:
		_rain_streaks.amount_ratio = clampf((0.84 + flash * 0.16) * _rain_density_scale, 0.30, 1.0)

	# Drive dynamic footstep water ripples & lightning reflections on all wet cobble/puddle/gutter water shaders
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
