class_name BreakableWall
extends StaticBody3D
## Destructible Old Delhi Lakhori brick wall that a hunting Giant smashes through in real time.
## Renders intact GLB/masonry wall with solid collision, then shatters into tumbling bricks & dust on smash.

@export var wall_size: Vector3 = Vector3(3.4, 3.6, 0.65)
@export var glb_model_path: String = "res://assets/stage01/s01_lakhori_brick_wall_34.glb"

var is_broken: bool = false
var _intact_root: Node3D
var _rubble_root: Node3D
var _debris_root: Node3D
var _collision_shape: CollisionShape3D
var _dust_vfx: GPUParticles3D
var _active_chunks: Array[Dictionary] = []

func _ready() -> void:
	add_to_group("breakable_wall")
	add_to_group("resettable_prop")
	collision_layer = 1 << 0
	collision_mask = 0
	_build_wall()

func _build_wall() -> void:
	_collision_shape = get_node_or_null("CollisionShape3D") as CollisionShape3D
	if _collision_shape == null:
		_collision_shape = CollisionShape3D.new()
		_collision_shape.name = "CollisionShape3D"
		var box := BoxShape3D.new()
		box.size = wall_size
		_collision_shape.shape = box
		_collision_shape.position = Vector3(0.0, wall_size.y * 0.5, 0.0)
		add_child(_collision_shape)

	_intact_root = Node3D.new()
	_intact_root.name = "IntactWall"
	add_child(_intact_root)

	var mounted: Node3D = null
	if GlbAssetLoader.exists_or_fallback(glb_model_path):
		mounted = GlbAssetLoader.mount_box_fitted(
			_intact_root, glb_model_path, wall_size, 0.0, Vector3.ZERO,
			{
				"name": "LakhoriWallGlb",
				"align_bottom": true,
				"roughness": 0.84,
				"enable_rim": true,
				"tint": Color(0.78, 0.70, 0.64),
			}
		)
	if mounted == null:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = wall_size
		mi.mesh = bm
		mi.position = Vector3(0.0, wall_size.y * 0.5, 0.0)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.32, 0.19, 0.14)
		mat.roughness = 0.88
		mi.material_override = mat
		_intact_root.add_child(mi)

	# Jagged left/right masonry stubs left standing after Giant crashes through
	_rubble_root = Node3D.new()
	_rubble_root.name = "BrokenStubs"
	_rubble_root.visible = false
	add_child(_rubble_root)

	var stub_mat := StandardMaterial3D.new()
	stub_mat.albedo_color = Color(0.28, 0.17, 0.13)
	stub_mat.roughness = 0.90
	for side in [-1.0, 1.0]:
		var stub := MeshInstance3D.new()
		var sbm := BoxMesh.new()
		sbm.size = Vector3(0.55, wall_size.y * 0.62, wall_size.z * 1.05)
		stub.mesh = sbm
		stub.position = Vector3(side * (wall_size.x * 0.44), wall_size.y * 0.31, 0.0)
		stub.rotation_degrees = Vector3(0.0, 0.0, side * -5.0)
		stub.material_override = stub_mat
		_rubble_root.add_child(stub)

		var pile := MeshInstance3D.new()
		var pbm := BoxMesh.new()
		pbm.size = Vector3(0.72, 0.28, 0.86)
		pile.mesh = pbm
		pile.position = Vector3(side * (wall_size.x * 0.28), 0.14, 0.42)
		pile.rotation_degrees = Vector3(8.0, side * 22.0, -6.0)
		pile.material_override = stub_mat
		_rubble_root.add_child(pile)

	_debris_root = Node3D.new()
	_debris_root.name = "FlyingBricks"
	add_child(_debris_root)

	_dust_vfx = GPUParticles3D.new()
	_dust_vfx.name = "VFX_WallSmashDust"
	_dust_vfx.position = Vector3(0.0, wall_size.y * 0.45, 0.3)
	_dust_vfx.amount = 42
	_dust_vfx.lifetime = 1.15
	_dust_vfx.one_shot = true
	_dust_vfx.explosiveness = 0.90
	_dust_vfx.emitting = false
	_dust_vfx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(wall_size.x * 0.45, wall_size.y * 0.35, 0.25)
	pm.direction = Vector3(0.0, 0.35, 1.0).normalized()
	pm.spread = 58.0
	pm.initial_velocity_min = 2.2
	pm.initial_velocity_max = 5.4
	pm.gravity = Vector3(0.0, -2.4, 0.0)
	pm.scale_min = 0.32
	pm.scale_max = 0.85
	pm.color = Color(0.62, 0.54, 0.46, 0.65)
	_dust_vfx.process_material = pm
	var qm := QuadMesh.new()
	qm.size = Vector2(0.75, 0.75)
	if ResourceLoader.exists("res://game/assets/vfx/steam_plume_soft.gdshader"):
		var sm := ShaderMaterial.new()
		sm.shader = load("res://game/assets/vfx/steam_plume_soft.gdshader")
		sm.set_shader_parameter("steam_color", Color(0.58, 0.48, 0.40, 0.62))
		qm.material = sm
	_dust_vfx.draw_pass_1 = qm
	add_child(_dust_vfx)

func smash_wall(impact_dir: Vector3 = Vector3(0.0, 0.0, 1.0)) -> void:
	if is_broken:
		return
	is_broken = true
	if _collision_shape:
		_collision_shape.set_deferred("disabled", true)
	if _intact_root:
		_intact_root.visible = false
	if _rubble_root:
		_rubble_root.visible = true

	var push := impact_dir.normalized()
	if push.length_squared() < 0.01:
		push = Vector3(0.0, 0.0, 1.0)

	_clear_debris()
	var brick_colors: Array[Color] = [
		Color(0.36, 0.20, 0.14),
		Color(0.28, 0.17, 0.13),
		Color(0.42, 0.26, 0.18),
	]
	for i in range(14):
		var chunk := MeshInstance3D.new()
		var bm := BoxMesh.new()
		var sx := 0.26 + fmod(float(i) * 0.11, 0.26)
		var sy := 0.16 + fmod(float(i) * 0.07, 0.16)
		var sz := 0.20 + fmod(float(i) * 0.09, 0.18)
		bm.size = Vector3(sx, sy, sz)
		chunk.mesh = bm
		var mat := StandardMaterial3D.new()
		mat.albedo_color = brick_colors[i % brick_colors.size()]
		mat.roughness = 0.88
		chunk.material_override = mat
		var frac := (float(i) / 13.0) - 0.5
		chunk.position = Vector3(
			frac * wall_size.x * 0.85,
			0.45 + fmod(float(i) * 0.67, wall_size.y * 0.72),
			0.12
		)
		_debris_root.add_child(chunk)
		var vel := Vector3(
			push.x * (3.2 + fmod(float(i) * 0.9, 2.6)) + frac * 3.8,
			2.4 + fmod(float(i) * 0.85, 3.2),
			push.z * (4.0 + fmod(float(i) * 1.1, 3.4)) + 1.2
		)
		var ang := Vector3(
			4.5 + fmod(float(i) * 1.7, 5.0),
			3.2 + fmod(float(i) * 2.1, 4.5),
			-4.0 + fmod(float(i) * 1.3, 8.0)
		)
		_active_chunks.append({
			"node": chunk,
			"vel": vel,
			"ang": ang,
			"half_y": sy * 0.5,
			"settled": false,
		})

	if _dust_vfx:
		_dust_vfx.restart()
		_dust_vfx.emitting = true

	GullyAudioManager.play_sfx("sfx_wall_smash_collapse", global_position, true, 36.0)
	GullyEventBus.camera_trauma_requested.emit(0.78, global_position)
	GullyEventBus.noise_emitted.emit(global_position, 1.0, 26.0, &"wall_smash")
	var settings_mgr := get_node_or_null("/root/GameSettingsManager")
	if settings_mgr and settings_mgr.has_method("rumble"):
		settings_mgr.rumble(0.75, 0.95, 0.42)

func _physics_process(delta: float) -> void:
	if _active_chunks.is_empty():
		return
	var any_moving := false
	for info in _active_chunks:
		if bool(info["settled"]):
			continue
		var node := info["node"] as Node3D
		if not is_instance_valid(node):
			info["settled"] = true
			continue
		var vel: Vector3 = info["vel"]
		var ang: Vector3 = info["ang"]
		var half_y: float = float(info["half_y"])
		vel.y -= 18.0 * delta
		node.position += vel * delta
		node.rotation += ang * delta
		if node.position.y <= half_y:
			node.position.y = half_y
			vel.y = absf(vel.y) * 0.24
			vel.x *= 0.62
			vel.z *= 0.62
			ang *= 0.55
			if absf(vel.y) < 0.35 and Vector2(vel.x, vel.z).length() < 0.25:
				vel = Vector3.ZERO
				ang = Vector3.ZERO
				info["settled"] = true
		info["vel"] = vel
		info["ang"] = ang
		if not bool(info["settled"]):
			any_moving = true
	if not any_moving:
		_active_chunks.clear()

func _clear_debris() -> void:
	_active_chunks.clear()
	if _debris_root:
		for child in _debris_root.get_children():
			child.queue_free()

func reset_prop() -> void:
	is_broken = false
	_clear_debris()
	if _collision_shape:
		_collision_shape.disabled = false
	if _intact_root:
		_intact_root.visible = true
	if _rubble_root:
		_rubble_root.visible = false
	if _dust_vfx:
		_dust_vfx.emitting = false
