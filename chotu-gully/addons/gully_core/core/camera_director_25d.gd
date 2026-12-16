class_name GullyCameraDirector
extends Node3D
## 2.5D Diorama Camera Director with look-ahead, CameraZone3D overrides,
## micro-trauma shake, tension FOV tighten, and cinematic slow-mo death push-in.

@export var target_path: NodePath
@export var base_offset: Vector3 = Vector3(0.65, 1.52, 6.45)
@export var base_fov: float = 44.0
@export var pitch_degrees: float = -3.8
@export var lead_ahead_x: float = 0.92
@export var follow_speed: float = 3.2
@export var min_floor_y: float = -0.35
@export var parallax_yaw_max_deg: float = 5.2

var _target: Node3D
var _camera: Camera3D
var _trauma: float = 0.0
var _noise := FastNoiseLite.new()
var _noise_t: float = 0.0
var _tension: float = 0.0
var _zone_stack: Array[Dictionary] = []
var _current_lead: float = 1.2
var _current_parallax_yaw: float = 0.0
var _is_death_cam: bool = false
var _death_blend: float = 0.0
var _death_tilt_sign: float = 1.0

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
	GullyEventBus.player_died.connect(_on_player_died)
	GullyEventBus.player_respawned.connect(_on_player_respawned)

func _setup_dof() -> void:
	var attrs := CameraAttributesPractical.new()
	attrs.dof_blur_far_enabled = bool(PlatformBridge.settings.get("dof_enabled", true))
	attrs.dof_blur_far_distance = 28.0
	attrs.dof_blur_far_transition = 18.0
	attrs.dof_blur_amount = 0.025
	attrs.dof_blur_near_enabled = true
	attrs.dof_blur_near_distance = 2.10
	attrs.dof_blur_near_transition = 0.90
	_camera.attributes = attrs

func _physics_process(delta: float) -> void:
	if _target == null:
		var players := get_tree().get_nodes_in_group("player")
		if players.size() > 0:
			_target = players[0]
		else:
			return

	# Use unscaled real-time delta during slow-motion death so the camera push-in stays buttery smooth
	var real_dt := delta / maxf(Engine.time_scale, 0.08) if _is_death_cam else delta

	var desired_offset := base_offset
	var desired_fov := base_fov
	var desired_pitch := pitch_degrees
	if _zone_stack.size() > 0:
		var top: Dictionary = _zone_stack[_zone_stack.size() - 1]
		desired_offset = top.get("offset", base_offset)
		desired_fov = float(top.get("fov", base_fov))
		desired_pitch = float(top.get("pitch", pitch_degrees))

	_death_blend = lerpf(_death_blend, 1.0 if _is_death_cam else 0.0, clampf(real_dt * 1.85, 0.0, 1.0))

	# Facing look-ahead along X (centers cleanly onto Chotu during death push-in)
	var facing := 1.0
	if _target.has_method("get_facing_sign"):
		facing = float(_target.get_facing_sign())
	var target_lead := lerpf(facing * lead_ahead_x, 0.0, _death_blend)
	_current_lead = lerpf(_current_lead, target_lead, clampf(3.2 * real_dt, 0.0, 1.0))

	var target_z_follow := clampf(_target.global_position.z * 0.28, -0.55, 0.55) * (1.0 - _death_blend)
	var goal_pos := Vector3(
		_target.global_position.x + lerpf(desired_offset.x, 0.0, _death_blend) + _current_lead,
		maxf(min_floor_y + desired_offset.y, _target.global_position.y + lerpf(desired_offset.y, 0.96, _death_blend)),
		lerpf(desired_offset.z, maxf(desired_offset.z - 1.65, 3.85), _death_blend) + target_z_follow
	)
	global_position = global_position.lerp(goal_pos, clampf(follow_speed * real_dt, 0.0, 1.0))

	# Multi-Angle 3D Diorama Parallax Yaw: smoothly angles the lens into receding Mughal Z-alleys
	# and sweeps Foreground/Midground/Skyline layers at rich physical parallax angles as Chotu moves!
	var lag_dx := _target.global_position.x - global_position.x
	var vel_x := 0.0
	if _target is CharacterBody3D:
		vel_x = (_target as CharacterBody3D).velocity.x
	var desired_yaw := clampf((-facing * 1.95) + (lag_dx * -1.35) + (vel_x * -0.42), -5.8, 5.8) * (1.0 - _death_blend)
	_current_parallax_yaw = lerpf(_current_parallax_yaw, desired_yaw, clampf(2.9 * real_dt, 0.0, 1.0))

	# Subtle pitch shift when Chotu crouches low or climbs elevated steps to accentuate 3D vertical depth
	var crouch_pitch_bias := 0.0
	if _target.has_method("is_crouching") and bool(_target.call("is_crouching")):
		crouch_pitch_bias = 1.65
	var final_pitch := lerpf(desired_pitch + crouch_pitch_bias, -9.0, _death_blend)

	# Tension FOV tighten (-3 deg) + dramatic death zoom (-7.5 deg)
	var final_fov := desired_fov - (_tension * 3.0) - (_death_blend * 7.5)
	_camera.fov = lerpf(_camera.fov, final_fov, clampf(2.8 * real_dt, 0.0, 1.0))

	# Damped Perlin micro-trauma shake + subtle cinematic Dutch roll on death
	_trauma = maxf(0.0, _trauma - real_dt * 1.35)
	_noise_t += real_dt * 24.0
	var shake := _trauma * _trauma
	var shake_x := _noise.get_noise_2d(_noise_t, 1.0) * 0.28 * shake
	var shake_y := _noise.get_noise_2d(1.0, _noise_t) * 0.28 * shake
	var shake_roll := _noise.get_noise_2d(_noise_t, _noise_t) * 2.2 * shake
	var death_roll := _death_blend * 3.4 * _death_tilt_sign
	_camera.position = Vector3(shake_x, shake_y, 0.0)
	_camera.rotation_degrees = Vector3(
		lerpf(_camera.rotation_degrees.x, final_pitch, clampf(3.2 * real_dt, 0.0, 1.0)),
		_current_parallax_yaw,
		shake_roll + death_roll
	)

func _on_trauma_requested(amount: float, _pos: Vector3) -> void:
	var shake_scale := 1.0
	var gsm := get_node_or_null("/root/GameSettingsManager")
	if gsm:
		shake_scale = clampf(float(gsm.get("camera_shake_scale")), 0.0, 1.0)
	if shake_scale <= 0.001:
		return
	_trauma = clampf(_trauma + amount * shake_scale, 0.0, 1.0)

func _on_zone_entered(config: Dictionary) -> void:
	_zone_stack.append(config)

func _on_zone_exited(zone_id: String) -> void:
	for i in range(_zone_stack.size() - 1, -1, -1):
		if String(_zone_stack[i].get("id", "")) == zone_id:
			_zone_stack.remove_at(i)
			break

func _on_tension_changed(tension: float, _tier: int) -> void:
	_tension = tension

func _on_player_died(_cause: StringName, killer_pos: Vector3) -> void:
	_is_death_cam = true
	if _target != null:
		_death_tilt_sign = 1.0 if (killer_pos.x >= _target.global_position.x) else -1.0

func _on_player_respawned(spawn_pos: Vector3) -> void:
	_is_death_cam = false
	_death_blend = 0.0
	_trauma = 0.0
	_camera.fov = base_fov
	_camera.rotation_degrees = Vector3(pitch_degrees, 0.0, 0.0)
	global_position = Vector3(
		spawn_pos.x + base_offset.x + lead_ahead_x * 0.75,
		maxf(min_floor_y + base_offset.y, spawn_pos.y + base_offset.y),
		base_offset.z
	)
