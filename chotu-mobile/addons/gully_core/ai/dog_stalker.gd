class_name DogStalker
extends CharacterBody3D
## Feral Indian Street Dog — 6-State FSM (SLEEPING, CURIOUS, ALERTED, STALKING, HUNTING, RECOVERING).
## Drop-in .glb ready: mount dog_stalker.glb in $VisualRoot/ModelMount.

enum DogState { SLEEPING, CURIOUS, ALERTED, STALKING, HUNTING, RECOVERING }

@export var hearing_radius: float = 14.0
@export var vision_range: float = 9.5
@export var walk_speed: float = 2.4
@export var chase_speed: float = 7.2
@export var patrol_min_x: float = 140.0
@export var patrol_max_x: float = 205.0
@export var start_sleeping: bool = true

var state: DogState = DogState.SLEEPING
var _anchor_pos: Vector3
var _target_x: float = 0.0
var _state_timer: float = 0.0
var _lost_sight_timer: float = 0.0
var _step_acc: float = 0.0
var _facing: int = -1
var _anim_player: AnimationPlayer
var _visual_root: Node3D
var _kill_zone: Area3D

func _ready() -> void:
	add_to_group("enemy")
	_anchor_pos = global_position
	_target_x = global_position.x
	state = DogState.SLEEPING if start_sleeping else DogState.STALKING
	collision_layer = 1 << 2 # Layer 3: Enemy
	collision_mask = 1 << 0  # World

	_visual_root = get_node_or_null("VisualRoot")
	_anim_player = _find_anim(self)
	_kill_zone = get_node_or_null("KillZone")
	if _kill_zone:
		_kill_zone.body_entered.connect(_on_kill_entered)

	GullyEventBus.noise_emitted.connect(_on_noise_emitted)
	GullyEventBus.crow_alarm_triggered.connect(_on_crow_alarm)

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
			_play_anim("idle_sleep")
			if dist < 1.35:
				_enter_alerted(player.global_position.x)
		DogState.CURIOUS:
			_move_toward_x(_target_x, walk_speed, delta)
			_play_anim("walk")
			if can_see:
				_enter_alerted(player.global_position.x)
			elif absf(global_position.x - _target_x) < 0.8:
				_state_timer -= delta
				velocity.x = 0.0
				_play_anim("curious_sniff")
				if _state_timer <= 0.0:
					state = DogState.RECOVERING
		DogState.ALERTED:
			velocity.x = 0.0
			_face_target(player.global_position.x)
			_play_anim("alert_growl")
			_state_timer -= delta
			if _state_timer <= 0.0:
				state = DogState.HUNTING if can_see else DogState.STALKING
		DogState.STALKING:
			_move_toward_x(_target_x, walk_speed * 1.45, delta)
			_play_anim("stalk_prowl")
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
			_play_anim("chase_run")
			if _lost_sight_timer >= 5.0:
				state = DogState.RECOVERING
		DogState.RECOVERING:
			_move_toward_x(_anchor_pos.x, walk_speed, delta)
			_play_anim("walk")
			if absf(global_position.x - _anchor_pos.x) < 0.6:
				state = DogState.SLEEPING if start_sleeping else DogState.STALKING
				velocity.x = 0.0

	move_and_slide()
	if absf(velocity.x) > 0.35:
		_step_acc += absf(velocity.x) * delta
		if _step_acc >= 1.35:
			_step_acc = 0.0
			GullyAudioManager.play_sfx("sfx_dog_stalker_paw_steps", global_position, true, 16.0)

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
	if _visual_root:
		_visual_root.rotation.y = 0.0 if _facing > 0 else PI

func _enter_alerted(tx: float) -> void:
	state = DogState.ALERTED
	_target_x = tx
	_state_timer = 0.6 # 0.6s growl telegraph reaction window
	_lost_sight_timer = 0.0
	GullyAudioManager.play_sfx("sfx_dog_stalker_growl_alert_oneshot", global_position, true, 20.0)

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
		_play_anim("bite_lunge")
		GullyEventBus.player_died.emit(&"dog_stalker", global_position)

func reset_to_anchor() -> void:
	global_position = _anchor_pos
	velocity = Vector3.ZERO
	state = DogState.SLEEPING if start_sleeping else DogState.STALKING
	_lost_sight_timer = 0.0
	GullyChaosDirector.register_predator_pressure(get_instance_id(), 0.0)

func _get_player() -> Node3D:
	var list := get_tree().get_nodes_in_group("player")
	return list[0] as Node3D if list.size() > 0 else null

func _play_anim(anim_name: String) -> void:
	if _anim_player and _anim_player.has_animation(anim_name) and _anim_player.current_animation != anim_name:
		_anim_player.play(anim_name, 0.12)

func _find_anim(root: Node) -> AnimationPlayer:
	if root is AnimationPlayer:
		return root as AnimationPlayer
	for c in root.get_children():
		var a := _find_anim(c)
		if a:
			return a
	return null
