class_name MonsoonRainRig
extends Node3D
## Cinematic photorealistic monsoon rain rig for Chotu: Gully of Shadows.
## - Fine velocity-aligned rain needles with organic monsoon wind gusts (zero thick white bars)
## - Crisp ground micro-splashes on wet cobbles
## - Distant depth rain curtain + subtle midnight mist plane
## - Cached wet-surface shader broadcaster (zero per-frame scene-tree group lookups!)

@export var rain_amount: int = 320
@export var splash_amount: int = 72
@export var follow_height: float = 8.4
@export var target_path: NodePath = NodePath()

var _rain: GPUParticles3D
var _rain_pm: ParticleProcessMaterial
var _rain_shader_mat: ShaderMaterial
var _splashes: GPUParticles3D
var _splash_mat: StandardMaterial3D
var _mist_mesh: MeshInstance3D
var _mist_mat: ShaderMaterial
var _rain_sheet_far: MeshInstance3D
var _rain_sheet_mat: ShaderMaterial
var _player: Node3D = null
var _wind_time: float = 0.0

var _cached_wet_mats: Array[ShaderMaterial] = []
var _wet_cache_timer: float = 0.0
var _ripple_pos: Vector3 = Vector3(9999.0, 0.0, 9999.0)
var _ripple_time: float = 9.0
var _ripple_strength: float = 0.0

func _ready() -> void:
	_build_rain_particles()
	_build_ground_splashes()
	_build_distance_rain_sheet()
	_build_mist_plane()
	GullyEventBus.foot_ripple_requested.connect(_on_foot_ripple)
	call_deferred("_refresh_wet_surface_cache")

func _build_rain_particles() -> void:
	_rain = GPUParticles3D.new()
	_rain.name = "MonsoonRainParticles"
	_rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_rain.amount = rain_amount
	_rain.lifetime = 0.78
	_rain.preprocess = 0.78
	_rain.fixed_fps = 60
	_rain.visibility_aabb = AABB(Vector3(-18.0, -14.0, -10.0), Vector3(36.0, 22.0, 20.0))

	_rain_pm = ParticleProcessMaterial.new()
	_rain_pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	_rain_pm.emission_box_extents = Vector3(13.5, 1.4, 7.2)
	_rain_pm.direction = Vector3(-0.15, -1.0, 0.02).normalized()
	_rain_pm.spread = 2.8
	_rain_pm.initial_velocity_min = 13.5
	_rain_pm.initial_velocity_max = 18.0
	_rain_pm.gravity = Vector3(-1.35, -11.5, 0.0)
	_rain_pm.scale_min = 0.72
	_rain_pm.scale_max = 1.22
	_rain_pm.particle_flag_align_y = true
	_rain.process_material = _rain_pm

	var qm := QuadMesh.new()
	# Razor-fine photorealistic water needle (5.2mm wide x 42cm motion-blurred streak)
	qm.size = Vector2(0.0054, 0.42)
	if ResourceLoader.exists("res://game/assets/vfx/rain_drop_streak.gdshader"):
		_rain_shader_mat = ShaderMaterial.new()
		_rain_shader_mat.shader = load("res://game/assets/vfx/rain_drop_streak.gdshader")
		_rain_shader_mat.set_shader_parameter("rain_tint", Vector3(0.66, 0.76, 0.88))
		_rain_shader_mat.set_shader_parameter("opacity", 0.30)
		_rain_shader_mat.set_shader_parameter("lightning_boost", 0.0)
		qm.material = _rain_shader_mat
	else:
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat.albedo_color = Color(0.68, 0.78, 0.90, 0.28)
		qm.material = mat
	_rain.draw_pass_1 = qm
	add_child(_rain)

func _build_ground_splashes() -> void:
	_splashes = GPUParticles3D.new()
	_splashes.name = "RainGroundSplashes"
	_splashes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_splashes.amount = splash_amount
	_splashes.lifetime = 0.22
	_splashes.preprocess = 0.22
	_splashes.fixed_fps = 30
	_splashes.visibility_aabb = AABB(Vector3(-14.0, -2.0, -7.0), Vector3(28.0, 4.0, 14.0))

	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(11.0, 0.03, 3.6)
	pm.direction = Vector3(0.0, 1.0, 0.0)
	pm.spread = 48.0
	pm.initial_velocity_min = 0.45
	pm.initial_velocity_max = 1.15
	pm.gravity = Vector3(0.0, -8.5, 0.0)
	pm.scale_min = 0.55
	pm.scale_max = 1.15
	_splashes.process_material = pm

	var qm := QuadMesh.new()
	qm.size = Vector2(0.022, 0.022)
	if ResourceLoader.exists("res://game/assets/vfx/soft_droplet_particle.gdshader"):
		var sh := ShaderMaterial.new()
		sh.shader = load("res://game/assets/vfx/soft_droplet_particle.gdshader")
		sh.set_shader_parameter("tint_color", Vector3(0.74, 0.85, 0.96))
		sh.set_shader_parameter("opacity", 0.36)
		sh.set_shader_parameter("softness", 2.8)
		sh.set_shader_parameter("hot_core", 0.35)
		qm.material = sh
	else:
		_splash_mat = StandardMaterial3D.new()
		_splash_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_splash_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		_splash_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_splash_mat.albedo_color = Color(0.74, 0.85, 0.96, 0.34)
		qm.material = _splash_mat
	_splashes.draw_pass_1 = qm
	add_child(_splashes)

func _build_distance_rain_sheet() -> void:
	# Single subtle far depth rain curtain behind the alley (minimal overdraw, crisp parallax rain depth)
	if not ResourceLoader.exists("res://game/assets/vfx/monsoon_rain_sheet.gdshader"):
		return
	var qm := QuadMesh.new()
	qm.size = Vector2(36.0, 16.0)
	_rain_sheet_mat = ShaderMaterial.new()
	_rain_sheet_mat.shader = load("res://game/assets/vfx/monsoon_rain_sheet.gdshader")
	_rain_sheet_mat.set_shader_parameter("speed", 7.4)
	_rain_sheet_mat.set_shader_parameter("slant", -0.15)
	_rain_sheet_mat.set_shader_parameter("density", 148.0)
	_rain_sheet_mat.set_shader_parameter("opacity", 0.14)

	_rain_sheet_far = MeshInstance3D.new()
	_rain_sheet_far.name = "MonsoonRainCurtainFar"
	_rain_sheet_far.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_rain_sheet_far.mesh = qm
	_rain_sheet_far.material_override = _rain_sheet_mat
	_rain_sheet_far.position = Vector3(0.0, 5.2, -5.8)
	add_child(_rain_sheet_far)

func _build_mist_plane() -> void:
	_mist_mesh = MeshInstance3D.new()
	_mist_mesh.name = "MonsoonMistLayer"
	_mist_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var qm := QuadMesh.new()
	qm.size = Vector2(34.0, 12.0)
	_mist_mesh.mesh = qm
	if ResourceLoader.exists("res://game/assets/vfx/monsoon_mist_layer.gdshader"):
		_mist_mat = ShaderMaterial.new()
		_mist_mat.shader = load("res://game/assets/vfx/monsoon_mist_layer.gdshader")
		_mist_mat.set_shader_parameter("mist_color", Color(0.14, 0.22, 0.34, 0.14))
		_mist_mat.set_shader_parameter("cloud_mode", 0.0)
		_mist_mat.set_shader_parameter("drift_speed", 0.022)
		_mist_mat.set_shader_parameter("noise_scale", 3.4)
		_mist_mesh.material_override = _mist_mat
	else:
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color = Color(0.14, 0.20, 0.30, 0.10)
		_mist_mesh.material_override = mat
	_mist_mesh.position = Vector3(0.0, 4.0, -4.4)
	add_child(_mist_mesh)

func _refresh_wet_surface_cache() -> void:
	_cached_wet_mats.clear()
	if not is_inside_tree():
		return
	for node in get_tree().get_nodes_in_group("wet_surface_vfx"):
		if node is MeshInstance3D and is_instance_valid(node):
			var mi := node as MeshInstance3D
			if mi.material_override is ShaderMaterial:
				_cached_wet_mats.append(mi.material_override as ShaderMaterial)

func _on_foot_ripple(world_pos: Vector3, strength: float) -> void:
	_ripple_pos = world_pos
	_ripple_time = 0.0
	_ripple_strength = clampf(strength, 0.15, 1.0)
	_push_wet_uniforms(0.0)

func _process(delta: float) -> void:
	_wind_time += delta
	_ripple_time += delta

	# Periodically refresh wet surface cache only once every 4s (eliminates per-frame group traversal!)
	_wet_cache_timer -= delta
	if _wet_cache_timer <= 0.0:
		_wet_cache_timer = 4.0
		_refresh_wet_surface_cache()

	if _player == null or not is_instance_valid(_player):
		if not target_path.is_empty():
			_player = get_node_or_null(target_path) as Node3D
		if _player == null or not is_instance_valid(_player):
			_player = get_tree().get_first_node_in_group("player") as Node3D

	var anchor := _player.global_position if _player != null else Vector3.ZERO
	if _rain:
		_rain.global_position = Vector3(anchor.x, anchor.y + follow_height, anchor.z - 0.3)
		# Organic subtle monsoon wind gust modulation so rain sways realistically
		if _rain_pm:
			var gust := sin(_wind_time * 0.68) * 0.05 + sin(_wind_time * 1.75) * 0.02
			_rain_pm.direction = Vector3(-0.15 + gust, -1.0, 0.02).normalized()
	if _splashes:
		_splashes.global_position = Vector3(anchor.x, anchor.y + 0.02, anchor.z - 0.15)
	if _mist_mesh:
		_mist_mesh.global_position = Vector3(anchor.x, anchor.y + 3.8, -4.4)
	if _rain_sheet_far:
		_rain_sheet_far.global_position = Vector3(anchor.x, anchor.y + 5.0, -5.8)

	var lightning := clampf(GullyChaosDirector.lightning_timer * 2.2, 0.0, 1.0)
	if _rain_shader_mat:
		_rain_shader_mat.set_shader_parameter("lightning_boost", lightning)
	if _rain_sheet_mat:
		_rain_sheet_mat.set_shader_parameter("lightning_flash", lightning)
	if _mist_mat:
		_mist_mat.set_shader_parameter("mist_color", Color(0.14 + lightning * 0.12, 0.22 + lightning * 0.12, 0.34 + lightning * 0.14, 0.12 + lightning * 0.08))

	# Only update wet-cobble uniforms while a ripple is active or lightning flashes
	if _ripple_time < 2.2 or lightning > 0.01:
		_push_wet_uniforms(lightning)

func _push_wet_uniforms(lightning: float) -> void:
	for sm in _cached_wet_mats:
		if is_instance_valid(sm):
			sm.set_shader_parameter("foot_ripple_pos", _ripple_pos)
			sm.set_shader_parameter("foot_ripple_time", _ripple_time)
			sm.set_shader_parameter("foot_ripple_strength", _ripple_strength)
			sm.set_shader_parameter("lightning_flash", lightning)
