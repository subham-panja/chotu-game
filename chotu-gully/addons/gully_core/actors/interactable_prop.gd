class_name InteractableProp
extends RigidBody3D
## Pushable/Pullable 2.5D puzzle prop (RaddiCrate, BrassThaliStack, AluminumKettle) locked cleanly to Z=0.0.
## Stays rock-steady when Chotu climbs or jumps onto it, and slides smoothly with scrape/splash wake VFX when grabbed.

@export var interact_label: String = "Hold to Grab / Push Crate"
@export var min_x_limit: float = -999.0
@export var max_x_limit: float = 999.0

var _initial_transform: Transform3D
var _is_grabbed: bool = false
var _scrape_particles: GPUParticles3D
var _scrape_timer: float = 0.0
var _half_width: float = 0.56
var _half_height: float = 0.56
var _fall_vy: float = 0.0
var _push_vel_x: float = 0.0
var _breakaway_timer: float = 0.0
var _push_dir_prev: float = 0.0

func _ready() -> void:
	add_to_group("resettable_prop")
	_initial_transform = global_transform
	collision_layer = 1 << 3 # Layer 4: Interactable
	collision_mask = (1 << 0) | (1 << 1) | (1 << 3)
	# Kinematic freeze keeps the crate 100% rock-steady when Chotu stands or jumps on it,
	# while swept test_move handles walls, other crates, and falling off ledges cleanly in Jolt.
	freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	freeze = true
	axis_lock_linear_z = true
	axis_lock_angular_x = true
	axis_lock_angular_y = true
	axis_lock_angular_z = true
	linear_damp = 10.0

	for child in get_children():
		if child is CollisionShape3D:
			var cs := child as CollisionShape3D
			if cs.shape is BoxShape3D:
				var bs := cs.shape as BoxShape3D
				_half_width = bs.size.x * 0.5
				_half_height = bs.size.y * 0.5
				break

	var detector := Area3D.new()
	detector.name = "GrabDetector"
	detector.collision_layer = 1 << 4
	detector.collision_mask = 1 << 1
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(_half_width * 2.0 + 0.72, _half_height * 1.75, 1.32)
	col.shape = box
	col.position = Vector3(0.0, -0.10, 0.0)
	detector.add_child(col)
	add_child(detector)
	detector.body_entered.connect(_on_body_entered)
	detector.body_exited.connect(_on_body_exited)

	_setup_scrape_vfx()

func _setup_scrape_vfx() -> void:
	_scrape_particles = GPUParticles3D.new()
	_scrape_particles.name = "VFX_PropDragWake"
	_scrape_particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_scrape_particles.position = Vector3(0.0, -_half_height + 0.08, 0.0)
	_scrape_particles.amount = 18
	_scrape_particles.lifetime = 0.45
	_scrape_particles.emitting = false

	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(0.50, 0.05, 0.40)
	pm.direction = Vector3(0.0, 0.72, 0.0)
	pm.spread = 54.0
	pm.initial_velocity_min = 0.55
	pm.initial_velocity_max = 1.65
	pm.gravity = Vector3(0.0, -5.0, 0.0)
	pm.scale_min = 0.06
	pm.scale_max = 0.14
	pm.color = Color(0.76, 0.84, 0.92, 0.58)
	_scrape_particles.process_material = pm

	var qm := QuadMesh.new()
	qm.size = Vector2(0.16, 0.16)
	if ResourceLoader.exists("res://game/assets/vfx/steam_plume_soft.gdshader"):
		var sh := ShaderMaterial.new()
		sh.shader = load("res://game/assets/vfx/steam_plume_soft.gdshader")
		sh.set_shader_parameter("steam_color", Color(0.78, 0.84, 0.90))
		qm.material = sh
	else:
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		mat.albedo_color = Color(0.75, 0.70, 0.62, 0.55)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		qm.material = mat
	_scrape_particles.draw_pass_1 = qm
	add_child(_scrape_particles)

func _physics_process(delta: float) -> void:
	# Swept downward gravity settling so crates rest solid on floors yet still fall if pushed off a ledge
	var saved_mask := collision_mask
	collision_mask = (1 << 0) | (1 << 3)
	var step_down := maxf(_fall_vy * delta, 0.025)
	if not test_move(global_transform, Vector3(0.0, -step_down, 0.0)):
		_fall_vy = minf(_fall_vy + 24.0 * delta, 18.0)
		global_position.y -= _fall_vy * delta
	elif _fall_vy > 0.01:
		var lo := 0.0
		var hi := 1.0
		for _step in range(6):
			var mid := (lo + hi) * 0.5
			if test_move(global_transform, Vector3(0.0, -step_down * mid, 0.0)):
				hi = mid
			else:
				lo = mid
		global_position.y -= step_down * lo
		_fall_vy = 0.0
	else:
		_fall_vy = 0.0
	collision_mask = saved_mask

	if not _is_grabbed:
		if absf(_push_vel_x) > 0.01:
			_push_vel_x = move_toward(_push_vel_x, 0.0, 5.2 * delta)
			global_position.x = clampf(global_position.x + _push_vel_x * delta, min_x_limit, max_x_limit)
		else:
			_push_vel_x = 0.0
			global_position.x = clampf(global_position.x, min_x_limit, max_x_limit)

func get_interact_label() -> String:
	return interact_label

func get_half_width() -> float:
	return _half_width

func get_half_height() -> float:
	return _half_height

func begin_grab(_player: Node) -> void:
	_is_grabbed = true
	_breakaway_timer = 0.0
	_push_dir_prev = 0.0

func end_grab() -> void:
	_is_grabbed = false
	_breakaway_timer = 0.0
	if _scrape_particles:
		_scrape_particles.emitting = false

func apply_push_pull(speed_x: float, delta: float) -> float:
	if not _is_grabbed:
		return 0.0
	# Heavy crate static breakaway friction -> accelerating slide -> smooth deceleration settle
	var push_dir := signf(speed_x)
	if absf(speed_x) > 0.02:
		if push_dir != _push_dir_prev:
			_breakaway_timer = 0.0
			_push_dir_prev = push_dir
		_breakaway_timer = minf(_breakaway_timer + delta, 0.45)
		var breakaway := smoothstep(0.0, 0.24, _breakaway_timer)
		var eff_target := speed_x * lerpf(0.28, 1.0, breakaway)
		_push_vel_x = move_toward(_push_vel_x, eff_target, 3.8 * delta)
	else:
		_breakaway_timer = maxf(0.0, _breakaway_timer - delta * 2.5)
		_push_vel_x = move_toward(_push_vel_x, 0.0, 6.4 * delta)

	var prev_x := global_position.x
	var clamped_target := clampf(prev_x + _push_vel_x * delta, min_x_limit, max_x_limit)
	var desired_dx := clamped_target - prev_x
	if absf(desired_dx) < 0.0001:
		if _scrape_particles:
			_scrape_particles.emitting = false
		return 0.0

	# Sweep against true vertical walls/other props only (+0.10m lift + normal check so Jolt floor contacts NEVER jam a push crate!)
	var saved_mask := collision_mask
	collision_mask = (1 << 0) | (1 << 3)
	var sweep_xf := global_transform.translated(Vector3(0.0, 0.10, 0.0))
	var allowed_dx := desired_dx
	var kcol := KinematicCollision3D.new()
	if test_move(sweep_xf, Vector3(desired_dx, 0.0, 0.0), kcol) and absf(kcol.get_normal().y) < 0.55:
		var lo := 0.0
		var hi := 1.0
		for _step in range(6):
			var mid := (lo + hi) * 0.5
			var mid_col := KinematicCollision3D.new()
			if test_move(sweep_xf, Vector3(desired_dx * mid, 0.0, 0.0), mid_col) and absf(mid_col.get_normal().y) < 0.55:
				hi = mid
			else:
				lo = mid
		allowed_dx = desired_dx * lo
		_push_vel_x = 0.0
	collision_mask = saved_mask

	global_position.x = clampf(prev_x + allowed_dx, min_x_limit, max_x_limit)
	var dx := global_position.x - prev_x
	var moved := absf(dx) > 0.0012
	if _scrape_particles:
		_scrape_particles.emitting = moved
	if moved:
		_scrape_timer += delta
		if _scrape_timer >= 0.38:
			_scrape_timer = 0.0
			GullyEventBus.camera_trauma_requested.emit(0.032, global_position)
			GullyEventBus.foot_ripple_requested.emit(Vector3(global_position.x, global_position.y - _half_height, global_position.z), 0.45)
	return dx

func reset_prop() -> void:
	_is_grabbed = false
	_fall_vy = 0.0
	_push_vel_x = 0.0
	_breakaway_timer = 0.0
	_push_dir_prev = 0.0
	freeze = true
	global_transform = _initial_transform
	if _scrape_particles:
		_scrape_particles.emitting = false

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("register_interactable"):
		body.register_interactable(self)

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("unregister_interactable"):
		body.unregister_interactable(self)
