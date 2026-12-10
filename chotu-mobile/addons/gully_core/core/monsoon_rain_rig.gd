class_name MonsoonRainRig
extends Node3D
## Camera-following Old Delhi monsoon rain system: 3D streak GPUParticles3D + lightning-reactive rain sheets.

@export var target_path: NodePath

var _target: Node3D
var _sheet_mats: Array[ShaderMaterial] = []

func _ready() -> void:
	_build_rain_particles()
	_build_rain_sheets()

func _build_rain_particles() -> void:
	var gp := GPUParticles3D.new()
	gp.name = "RainStreakParticles"
	gp.position = Vector3(0.0, 9.5, 0.5)
	gp.amount = 220
	gp.lifetime = 0.88
	gp.preprocess = 0.8
	gp.visibility_aabb = AABB(Vector3(-22, -14, -10), Vector3(44, 24, 20))

	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(16.0, 1.5, 6.0)
	pm.direction = Vector3(-0.18, -1.0, 0.0)
	pm.spread = 3.0
	pm.initial_velocity_min = 14.5
	pm.initial_velocity_max = 18.5
	pm.gravity = Vector3(0.0, -4.0, 0.0)
	pm.scale_min = 0.8
	pm.scale_max = 1.25
	gp.process_material = pm

	var qm := QuadMesh.new()
	qm.size = Vector2(0.024, 0.58)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	mat.albedo_color = Color(0.62, 0.78, 0.96, 0.36)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	qm.material = mat
	gp.draw_pass_1 = qm
	add_child(gp)

func _build_rain_sheets() -> void:
	if not ResourceLoader.exists("res://game/assets/vfx/monsoon_rain_sheet.gdshader"):
		return
	var shader := load("res://game/assets/vfx/monsoon_rain_sheet.gdshader")
	var depths := [
		{"z": 3.2, "opacity": 0.16, "density": 34.0, "speed": 4.8},
		{"z": -4.4, "opacity": 0.24, "density": 52.0, "speed": 3.7},
	]
	for i in range(depths.size()):
		var cfg: Dictionary = depths[i]
		var mi := MeshInstance3D.new()
		mi.name = "RainSheet_%d" % i
		mi.position = Vector3(0.0, 4.5, float(cfg["z"]))
		var qm := QuadMesh.new()
		qm.size = Vector2(36.0, 18.0)
		mi.mesh = qm
		var sm := ShaderMaterial.new()
		sm.shader = shader
		sm.set_shader_parameter("opacity", float(cfg["opacity"]))
		sm.set_shader_parameter("density", float(cfg["density"]))
		sm.set_shader_parameter("speed", float(cfg["speed"]))
		sm.set_shader_parameter("slant", -0.15)
		mi.material_override = sm
		add_child(mi)
		_sheet_mats.append(sm)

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
