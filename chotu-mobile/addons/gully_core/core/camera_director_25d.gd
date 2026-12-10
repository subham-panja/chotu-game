class_name GullyCameraDirector
extends Node3D
## 2.5D Diorama Camera Director with look-ahead, CameraZone3D overrides, micro-trauma shake, and tension FOV tighten.

@export var target_path: NodePath
@export var base_offset: Vector3 = Vector3(0.8, 1.85, 7.8)
@export var base_fov: float = 40.0
@export var pitch_degrees: float = -6.0
@export var lead_ahead_x: float = 1.6
@export var follow_speed: float = 4.2
@export var min_floor_y: float = -0.4

var _target: Node3D
var _camera: Camera3D
var _trauma: float = 0.0
var _noise := FastNoiseLite.new()
var _noise_t: float = 0.0
var _tension: float = 0.0
var _zone_stack: Array[Dictionary] = []
var _current_lead: float = 1.2

func _ready() -> void:
	_noise.seed = 4207
	_noise.frequency = 6.0
	_camera = get_node_or_null("Camera3D")
	if _camera == null:
		_camera = Camera3D.new()
		_camera.name = "Camera3D"
		add_child(_camera)
	_camera.fov = base_fov
	_camera.rotation_degrees = Vector3(pitch_degrees, 0.0, 0.0)
	_setup_dof()

	if not target_path.is_empty():
		_target = get_node_or_null(target_path)
	if _target == null:
		var players := get_tree().get_nodes_in_group("player")
		if players.size() > 0:
			_target = players[0]

	GullyEventBus.camera_trauma_requested.connect(_on_trauma_requested)
	GullyEventBus.camera_zone_entered.connect(_on_zone_entered)
	GullyEventBus.camera_zone_exited.connect(_on_zone_exited)
	GullyEventBus.tension_changed.connect(_on_tension_changed)

func _setup_dof() -> void:
	var attrs := CameraAttributesPractical.new()
	attrs.dof_blur_far_enabled = bool(PlatformBridge.settings.get("dof_enabled", true))
	attrs.dof_blur_far_distance = 11.5
	attrs.dof_blur_far_transition = 8.0
	attrs.dof_blur_amount = 0.12
	attrs.dof_blur_near_enabled = true
	attrs.dof_blur_near_distance = 3.2
	attrs.dof_blur_near_transition = 1.5
	_camera.attributes = attrs

func _physics_process(delta: float) -> void:
	if _target == null:
		var players := get_tree().get_nodes_in_group("player")
		if players.size() > 0:
			_target = players[0]
		else:
			return

	var desired_offset := base_offset
	var desired_fov := base_fov
	var desired_pitch := pitch_degrees
	if _zone_stack.size() > 0:
		var top: Dictionary = _zone_stack[_zone_stack.size() - 1]
		desired_offset = top.get("offset", base_offset)
		desired_fov = float(top.get("fov", base_fov))
		desired_pitch = float(top.get("pitch", pitch_degrees))

	# Facing look-ahead along X
	var facing := 1.0
	if _target.has_method("get_facing_sign"):
		facing = float(_target.get_facing_sign())
	_current_lead = lerpf(_current_lead, facing * lead_ahead_x, clampf(3.2 * delta, 0.0, 1.0))

	var goal_pos := Vector3(
		_target.global_position.x + desired_offset.x + _current_lead,
		maxf(min_floor_y + desired_offset.y, _target.global_position.y + desired_offset.y),
		desired_offset.z
	)
	global_position = global_position.lerp(goal_pos, clampf(follow_speed * delta, 0.0, 1.0))

	# Tension FOV tighten (-3 degrees at max tension)
	var final_fov := desired_fov - (_tension * 3.0)
	_camera.fov = lerpf(_camera.fov, final_fov, clampf(3.0 * delta, 0.0, 1.0))

	# Damped Perlin micro-trauma shake
	_trauma = maxf(0.0, _trauma - delta * 1.45)
	_noise_t += delta * 24.0
	var shake := _trauma * _trauma
	var shake_x := _noise.get_noise_2d(_noise_t, 1.0) * 0.28 * shake
	var shake_y := _noise.get_noise_2d(1.0, _noise_t) * 0.28 * shake
	var shake_roll := _noise.get_noise_2d(_noise_t, _noise_t) * 2.2 * shake
	_camera.position = Vector3(shake_x, shake_y, 0.0)
	_camera.rotation_degrees = Vector3(
		lerpf(_camera.rotation_degrees.x, desired_pitch, clampf(3.5 * delta, 0.0, 1.0)),
		0.0,
		shake_roll
	)

func _on_trauma_requested(amount: float, _pos: Vector3) -> void:
	_trauma = clampf(_trauma + amount, 0.0, 1.0)

func _on_zone_entered(config: Dictionary) -> void:
	_zone_stack.append(config)

func _on_zone_exited(zone_id: String) -> void:
	for i in range(_zone_stack.size() - 1, -1, -1):
		if String(_zone_stack[i].get("id", "")) == zone_id:
			_zone_stack.remove_at(i)
			break

func _on_tension_changed(tension: float, _tier: int) -> void:
	_tension = tension
