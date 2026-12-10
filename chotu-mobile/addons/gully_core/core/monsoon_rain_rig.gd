class_name MonsoonRainRig
extends Node3D
## Camera-following Old Delhi Monsoon Weather & Atmospheric VFX Rig:
## - 700 dense 3D slanted rain streaks (zero shadow casting for Forward Mobile)
## - 3 parallax lightning-reactive rain sheets
## - Cobble rain-splash spray mist particles along the ground plane
## - Drifting low-lying monsoon fog bank & sky lightning backdrop flash
## - Live footstep ripple & lightning-sheen broadcaster for all wet_walkway_water shaders

@export var target_path: NodePath

var _target: Node3D
var _rain_streaks: GPUParticles3D
var _ground_splashes: GPUParticles3D
var _sheet_mats: Array[ShaderMaterial] = []
var _mist_mats: Array[ShaderMaterial] = []
var _sky_flash_mat: StandardMaterial3D
var _ripple_pos: Vector3 = Vector3(0.0, -99.0, 0.0)
var _ripple_time: float = 10.0
var _ripple_strength: float = 0.0

func _ready() -> void:
	_build_rain_particles()
	_build_ground_rain_splashes()
	_build_rain_sheets()
	_build_drifting_alley_mist()
	_build_sky_lightning_backdrop()
	GullyEventBus.foot_ripple_requested.connect(_on_foot_ripple_requested)

func _build_rain_particles() -> void:
	_rain_streaks = GPUParticles3D.new()
	_rain_streaks.name = "RainStreakParticles"
	_rain_streaks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_rain_streaks.position = Vector3(0.0, 10.0, 0.4)
	_rain_streaks.amount = 680
	_rain_streaks.lifetime = 0.82
	_rain_streaks.preprocess = 0.9
	_rain_streaks.visibility_aabb = AABB(Vector3(-24, -15, -12), Vector3(48, 26, 24))

	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(17.5, 1.8, 7.2)
	pm.direction = Vector3(-0.20, -1.0, 0.0)
	pm.spread = 3.2
	pm.initial_velocity_min = 15.5
	pm.initial_velocity_max = 20.5
	pm.gravity = Vector3(0.0, -4.5, 0.0)
	pm.scale_min = 0.75
	pm.scale_max = 1.35
	_rain_streaks.process_material = pm

	var qm := QuadMesh.new()
	qm.size = Vector2(0.022, 0.68)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	mat.albedo_color = Color(0.66, 0.82, 0.98, 0.38)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	qm.material = mat
	_rain_streaks.draw_pass_1 = qm
	add_child(_rain_streaks)

func _build_ground_rain_splashes() -> void:
	_ground_splashes = GPUParticles3D.new()
	_ground_splashes.name = "RainGroundSplashParticles"
	_ground_splashes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ground_splashes.position = Vector3(0.0, 0.08, 0.0)
	_ground_splashes.amount = 140
	_ground_splashes.lifetime = 0.24
	_ground_splashes.preprocess = 0.5
	_ground_splashes.visibility_aabb = AABB(Vector3(-18, -3, -6), Vector3(36, 8, 12))

	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(13.0, 0.04, 2.2)
	pm.direction = Vector3(0.0, 1.0, 0.0)
	pm.spread = 48.0
	pm.initial_velocity_min = 0.65
	pm.initial_velocity_max = 1.65
	pm.gravity = Vector3(0.0, -10.5, 0.0)
	pm.scale_min = 0.02
	pm.scale_max = 0.05
	pm.color = Color(0.72, 0.86, 1.0, 0.62)
	_ground_splashes.process_material = pm

	var qm := QuadMesh.new()
	qm.size = Vector2(0.08, 0.08)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.albedo_color = Color(0.74, 0.88, 1.0, 0.52)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	qm.material = mat
	_ground_splashes.draw_pass_1 = qm
	add_child(_ground_splashes)

func _build_rain_sheets() -> void:
	if not ResourceLoader.exists("res://game/assets/vfx/monsoon_rain_sheet.gdshader"):
		return
	var shader := load("res://game/assets/vfx/monsoon_rain_sheet.gdshader")
	var depths := [
		{"z": 3.3, "opacity": 0.16, "density": 32.0, "speed": 5.2, "slant": -0.18},
		{"z": -2.0, "opacity": 0.22, "density": 46.0, "speed": 4.4, "slant": -0.15},
		{"z": -5.6, "opacity": 0.28, "density": 60.0, "speed": 3.6, "slant": -0.13},
	]
	for i in range(depths.size()):
		var cfg: Dictionary = depths[i]
		var mi := MeshInstance3D.new()
		mi.name = "RainSheet_%d" % i
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.position = Vector3(0.0, 4.6, float(cfg["z"]))
		var qm := QuadMesh.new()
		qm.size = Vector2(40.0, 19.0)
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
		{"y": 0.72, "z": -1.9, "w": 36.0, "h": 2.2, "opacity": 0.20, "speed": 0.10},
		{"y": 1.45, "z": -4.6, "w": 42.0, "h": 3.4, "opacity": 0.24, "speed": -0.07},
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
		sm.set_shader_parameter("mist_color", Color(0.24, 0.36, 0.52))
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

	var flash := clampf(GullyChaosDirector.lightning_timer * 2.4, 0.0, 1.0)
	for sm in _sheet_mats:
		sm.set_shader_parameter("lightning_flash", flash)
	for mm in _mist_mats:
		mm.set_shader_parameter("lightning_flash", flash)
	if _sky_flash_mat:
		_sky_flash_mat.albedo_color = Color(0.62, 0.80, 1.0, flash * 0.42)
	if _rain_streaks:
		_rain_streaks.amount_ratio = clampf(0.75 + flash * 0.25, 0.5, 1.0)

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
