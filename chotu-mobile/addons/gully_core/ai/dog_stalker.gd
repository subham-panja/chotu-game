class_name DogStalker
extends CharacterBody3D
## Feral Indian Street Dog — 6-State FSM (SLEEPING, CURIOUS, ALERTED, STALKING, HUNTING, RECOVERING).
## Mounts res://assets/enemies/dog_stalker_front.glb and drives all 5 embedded animations (idle, walk, sneak, run, attack).

enum DogState { SLEEPING, CURIOUS, ALERTED, STALKING, HUNTING, RECOVERING }

@export var hearing_radius: float = 14.0
@export var vision_range: float = 9.5
@export var walk_speed: float = 2.4
@export var chase_speed: float = 7.2
@export var patrol_min_x: float = 140.0
@export var patrol_max_x: float = 205.0
@export var start_sleeping: bool = true
@export var glb_model_path: String = "res://assets/enemies/dog_stalker_front.glb"

var state: DogState = DogState.SLEEPING
var _anchor_pos: Vector3
var _target_x: float = 0.0
var _state_timer: float = 0.0
var _lost_sight_timer: float = 0.0
var _step_acc: float = 0.0
var _motion_time: float = 0.0
var _facing: int = -1
var _target_yaw: float = PI
var _anim_player: AnimationPlayer
var _anim_lookup: Dictionary = {}
var _current_clip: String = ""
var _visual_root: Node3D
var _graybox_root: Node3D
var _mounted_model: Node3D
var _eye_light: OmniLight3D
var _kill_zone: Area3D

func _ready() -> void:
	add_to_group("enemy")
	_anchor_pos = global_position
	_target_x = global_position.x
	state = DogState.SLEEPING if start_sleeping else DogState.STALKING
	collision_layer = 1 << 2 # Layer 3: Enemy
	collision_mask = 1 << 0  # World

	_visual_root = get_node_or_null("VisualRoot")
	_graybox_root = get_node_or_null("VisualRoot/GrayboxVisuals")
	_mount_glb_if_present()
	_setup_eye_readability()
	_setup_animations()
	_kill_zone = get_node_or_null("KillZone")
	if _kill_zone:
		_kill_zone.body_entered.connect(_on_kill_entered)

	GullyEventBus.noise_emitted.connect(_on_noise_emitted)
	GullyEventBus.crow_alarm_triggered.connect(_on_crow_alarm)

func _mount_glb_if_present() -> void:
	if _visual_root == null or not ResourceLoader.exists(glb_model_path):
		return
	var mount := _visual_root.get_node_or_null("ModelMount") as Node3D
	if mount == null:
		mount = Node3D.new()
		mount.name = "ModelMount"
		_visual_root.add_child(mount)
	# dog_stalker_front.glb faces +Z; +90 deg Y makes it face +X matching VisualRoot convention
	_mounted_model = GlbAssetLoader.mount_uniform_grounded(mount, glb_model_path, 1.12, 90.0, Vector3.ZERO, {
		"name": "DogGlbModel",
		"roughness": 0.68,
		"enable_rim": true,
		"tint": Color(0.95, 0.92, 0.88),
	})
	if _mounted_model != null and _graybox_root:
		_graybox_root.visible = false

func _setup_animations() -> void:
	_anim_lookup.clear()
	_anim_player = _find_anim(self)
	if _anim_player == null:
		return
	var loop_clips := ["idle", "walk", "sneak", "run"]
	for raw_name in _anim_player.get_animation_list():
		var lower := String(raw_name).to_lower()
		var short_name := lower.get_slice("/", lower.get_slice_count("/") - 1)
		_anim_lookup[lower] = String(raw_name)
		_anim_lookup[short_name] = String(raw_name)
		var anim_res := _anim_player.get_animation(raw_name)
		if anim_res != null:
			if short_name in loop_clips:
				anim_res.loop_mode = Animation.LOOP_LINEAR
			else:
				anim_res.loop_mode = Animation.LOOP_NONE
	_play_anim("idle", 0.05, 0.55)

func _setup_eye_readability() -> void:
	if _visual_root == null:
		return
	_eye_light = OmniLight3D.new()
	_eye_light.name = "DogEyeGlow"
	_eye_light.position = Vector3(0.75, 0.78, 0.0)
	_eye_light.light_color = Color(1.0, 0.52, 0.14)
	_eye_light.light_energy = 0.0
	_eye_light.omni_range = 2.6
	_visual_root.add_child(_eye_light)

func _physics_process(delta: float) -> void:
	var player := _get_player()
	if player == null:
		return

	var dist := global_position.distance_to(player.global_position)
	var pressure := clampf(1.0 - (dist / 18.0), 0.0, 1.0)
	if state == DogState.SLEEPING:
		pressure *= 0.25
	elif state == DogState.HUNTING:
		pressure = 1.0
	GullyChaosDirector.register_predator_pressure(get_instance_id(), pressure)

	var can_see := _can_see_player(player, dist)
	if not is_on_floor():
		velocity.y -= 24.0 * delta

	match state:
		DogState.SLEEPING:
			velocity.x = 0.0
			_play_anim("idle", 0.25, 0.45)
			if dist < 1.45:
				_enter_alerted(player.global_position.x)
		DogState.CURIOUS:
			_move_toward_x(_target_x, walk_speed, delta)
			if absf(velocity.x) > 0.25:
				_play_anim("walk", 0.14, 1.05)
			else:
				_play_anim("idle", 0.18, 0.9)
			if can_see:
				_enter_alerted(player.global_position.x)
			elif absf(global_position.x - _target_x) < 0.8:
				_state_timer -= delta
				velocity.x = 0.0
				_play_anim("idle", 0.18, 1.15)
				if _state_timer <= 0.0:
					state = DogState.RECOVERING
		DogState.ALERTED:
			velocity.x = 0.0
			_face_target(player.global_position.x)
			_play_anim("attack", 0.10, 0.75)
			_state_timer -= delta
			if _state_timer <= 0.0:
				state = DogState.HUNTING if can_see else DogState.STALKING
		DogState.STALKING:
			_move_toward_x(_target_x, walk_speed * 1.45, delta)
			_play_anim("sneak", 0.14, 1.15)
			if can_see:
				state = DogState.HUNTING
				GullyAudioManager.play_sfx("sfx_dog_stalker_bark_aggro_oneshot", global_position, true, 20.0)
			elif absf(global_position.x - _target_x) < 1.0:
				_lost_sight_timer += delta
				if _lost_sight_timer >= 4.0:
					state = DogState.RECOVERING
		DogState.HUNTING:
			if can_see:
				_target_x = player.global_position.x
				_lost_sight_timer = 0.0
			else:
				_lost_sight_timer += delta
			_move_toward_x(_target_x, chase_speed, delta)
			var run_rate := clampf(absf(velocity.x) / 5.2, 0.95, 1.55)
			_play_anim("run", 0.08, run_rate)
			if _lost_sight_timer >= 5.0:
				state = DogState.RECOVERING
		DogState.RECOVERING:
			_move_toward_x(_anchor_pos.x, walk_speed, delta)
			_play_anim("walk", 0.16, 0.95)
			if absf(global_position.x - _anchor_pos.x) < 0.6:
				state = DogState.SLEEPING if start_sleeping else DogState.STALKING
				velocity.x = 0.0

	move_and_slide()
	_update_visual_posture(delta)
	if absf(velocity.x) > 0.35:
		_step_acc += absf(velocity.x) * delta
		if _step_acc >= 1.35:
			_step_acc = 0.0
			GullyAudioManager.play_sfx("sfx_dog_stalker_paw_steps", global_position, true, 16.0)

func _update_visual_posture(delta: float) -> void:
	_motion_time += delta
	if _visual_root:
		_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, _target_yaw, clampf(delta * 10.0, 0.0, 1.0))

	var eye_col := Color(0.95, 0.62, 0.16)
	var eye_energy := 0.0
	var crouch_scale_y := 1.0
	var pitch_deg := 0.0

	match state:
		DogState.SLEEPING:
			crouch_scale_y = 0.80 + sin(_motion_time * 1.9) * 0.025
			eye_energy = 0.0
		DogState.CURIOUS, DogState.RECOVERING:
			eye_col = Color(1.0, 0.72, 0.20)
			eye_energy = 0.65
		DogState.STALKING:
			crouch_scale_y = 0.90
			eye_col = Color(1.0, 0.45, 0.12)
			eye_energy = 1.0
		DogState.ALERTED, DogState.HUNTING:
			pitch_deg = -4.0 if state == DogState.HUNTING else 3.0
			eye_col = Color(1.0, 0.16, 0.10)
			eye_energy = 1.8

	if _mounted_model:
		_mounted_model.scale.y = lerpf(_mounted_model.scale.y, crouch_scale_y, clampf(delta * 7.0, 0.0, 1.0))
		_mounted_model.rotation_degrees.z = lerpf(_mounted_model.rotation_degrees.z, pitch_deg, clampf(delta * 8.0, 0.0, 1.0))
	if _eye_light:
		_eye_light.light_color = eye_col
		_eye_light.light_energy = lerpf(_eye_light.light_energy, eye_energy, clampf(delta * 10.0, 0.0, 1.0))

func _can_see_player(player: Node3D, dist: float) -> bool:
	if dist > vision_range:
		return false
	if player is ChotuController25D:
		var chotu := player as ChotuController25D
		if chotu.is_in_crawlspace:
			return false
		if chotu.is_crouching and dist > 4.2 and GullyChaosDirector.lightning_timer <= 0.0:
			return false
	return true

func _move_toward_x(tx: float, spd: float, _delta: float) -> void:
	var clamped_x := clampf(tx, patrol_min_x, patrol_max_x)
	var diff := clamped_x - global_position.x
	if absf(diff) < 0.25:
		velocity.x = 0.0
		return
	_face_target(clamped_x)
	velocity.x = signf(diff) * spd

func _face_target(tx: float) -> void:
	_facing = 1 if tx >= global_position.x else -1
	_target_yaw = 0.0 if _facing > 0 else PI

func _enter_alerted(tx: float) -> void:
	state = DogState.ALERTED
	_target_x = tx
	_state_timer = 0.6
	_lost_sight_timer = 0.0
	GullyAudioManager.play_sfx("sfx_dog_stalker_growl_alert_oneshot", global_position, true, 20.0)
	GullyEventBus.camera_trauma_requested.emit(0.14, global_position)

func _on_noise_emitted(world_pos: Vector3, intensity: float, radius: float, _tag: StringName) -> void:
	var eff := GullyChaosDirector.get_effective_noise(intensity)
	var dist := global_position.distance_to(world_pos)
	if dist > maxf(hearing_radius, radius):
		return
	if state == DogState.SLEEPING and eff > 0.55 and dist <= 14.0:
		_enter_alerted(world_pos.x)
	elif state != DogState.HUNTING and eff > 0.35:
		state = DogState.CURIOUS
		_target_x = world_pos.x
		_state_timer = 3.5

func _on_crow_alarm(world_pos: Vector3) -> void:
	if global_position.distance_to(world_pos) < 35.0:
		_enter_alerted(world_pos.x)

func _on_kill_entered(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return
	if body is ChotuController25D and (body as ChotuController25D).is_in_crawlspace:
		return
	if state != DogState.SLEEPING:
		_play_anim("attack", 0.05, 1.5, true)
		GullyEventBus.player_died.emit(&"dog_stalker", global_position)

func reset_to_anchor() -> void:
	global_position = _anchor_pos
	velocity = Vector3.ZERO
	state = DogState.SLEEPING if start_sleeping else DogState.STALKING
	_lost_sight_timer = 0.0
	_current_clip = ""
	_play_anim("idle", 0.08, 0.5, true)
	GullyChaosDirector.register_predator_pressure(get_instance_id(), 0.0)

func _get_player() -> Node3D:
	var list := get_tree().get_nodes_in_group("player")
	return list[0] as Node3D if list.size() > 0 else null

func _play_anim(anim_name: String, blend: float = 0.12, speed: float = 1.0, force_restart: bool = false) -> void:
	if _anim_player == null:
		return
	var k := anim_name.to_lower()
	if not _anim_lookup.has(k):
		return
	var resolved := String(_anim_lookup[k])
	if force_restart or _current_clip != k or _anim_player.current_animation != resolved:
		_anim_player.play(resolved, blend)
		if force_restart:
			_anim_player.seek(0.0, true)
		_current_clip = k
	_anim_player.speed_scale = speed

func _find_anim(root: Node) -> AnimationPlayer:
	if root is AnimationPlayer:
		return root as AnimationPlayer
	for c in root.get_children():
		var a := _find_anim(c)
		if a:
			return a
	return null
