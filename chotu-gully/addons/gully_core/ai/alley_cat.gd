class_name AlleyCat
extends Node3D
## Old Delhi Alley Cat Stalker (Stage 01, 02, 05) with natural feline prowling locomotion:
## - Velocity-based waypoint pacing with smooth acceleration, deceleration & brief watchful pauses
## - True displacement-synced "walk" animation speed_scale (auto-blends to "idle" when pausing — ZERO sliding paws!)
## - Smooth yaw turns with subtle quadruped gait sway and crouching stalk-before-pounce telegraph.

const CAT_GLB := "res://assets/enemies/alley_cat_front.glb"

enum State { PROWL, PAUSE_LOOK, STALK_CROUCH, POUNCE, RECOVER }

@export var patrol_span_x: float = 2.6
@export var patrol_speed: float = 1.05
@export var detect_radius_x: float = 2.85
@export var model_height: float = 0.64
@export var ambient_prowl_only: bool = false

var _state: State = State.PROWL
var _origin: Vector3 = Vector3.ZERO
var _patrol_dir: float = 1.0
var _vel_x: float = 0.0
var _state_timer: float = 0.0
var _time: float = 0.0
var _pounce_start: Vector3 = Vector3.ZERO
var _pounce_target: Vector3 = Vector3.ZERO
var _pounce_cooldown: float = 0.0

var _visual_root: Node3D
var _anim_player: AnimationPlayer
var _anim_lookup: Dictionary = {}
var _current_anim: String = ""
var _eye_glow: OmniLight3D
var _player: Node3D

func _ready() -> void:
	add_to_group("enemy")
	_origin = position
	_build_visual()
	GullyEventBus.player_respawned.connect(_on_player_respawned)

func _build_visual() -> void:
	_visual_root = Node3D.new()
	_visual_root.name = "VisualRoot"
	add_child(_visual_root)

	if ResourceLoader.exists(CAT_GLB):
		GlbAssetLoader.mount_uniform_grounded(
			_visual_root, CAT_GLB, model_height, 90.0, Vector3.ZERO,
			{"name": "CatGlb", "roughness": 0.62, "metallic": 0.02, "enable_rim": true}
		)
		_anim_player = _find_anim_player(_visual_root)
		if _anim_player:
			for raw in _anim_player.get_animation_list():
				var low := String(raw).to_lower()
				_anim_lookup[low] = String(raw)
				var short := low.get_slice("/", low.get_slice_count("/") - 1)
				_anim_lookup[short] = String(raw)
				var res := _anim_player.get_animation(raw)
				if res:
					res.loop_mode = Animation.LOOP_LINEAR
			_play_anim("walk", 0.14, 0.88)

	_eye_glow = OmniLight3D.new()
	_eye_glow.name = "CatEyeGlint"
	_eye_glow.position = Vector3(0.32, model_height * 0.72, 0.14)
	_eye_glow.light_color = Color(0.92, 1.0, 0.42)
	_eye_glow.light_energy = 0.65
	_eye_glow.omni_range = 1.9
	_eye_glow.shadow_enabled = false
	_visual_root.add_child(_eye_glow)

func _physics_process(delta: float) -> void:
	_time += delta
	_pounce_cooldown = maxf(0.0, _pounce_cooldown - delta)
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D

	match _state:
		State.PROWL:
			var edge_x := _origin.x + _patrol_dir * patrol_span_x
			var dist_to_edge := (edge_x - global_position.x) * _patrol_dir
			# Smooth natural feline deceleration approaching patrol edge, then pause & look before turning!
			var decel_factor := clampf(dist_to_edge / 0.75, 0.0, 1.0)
			var target_vx := _patrol_dir * patrol_speed * decel_factor
			_vel_x = move_toward(_vel_x, target_vx, 3.2 * delta)
			global_position.x += _vel_x * delta
			global_position.y = lerpf(global_position.y, _origin.y, clampf(delta * 8.0, 0.0, 1.0))

			var target_yaw := 0.0 if _patrol_dir >= 0.0 else PI
			_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, target_yaw, clampf(delta * 6.5, 0.0, 1.0))
			var spd := absf(_vel_x)
			if spd > 0.12:
				# Natural feline stride cadence locked 1:1 to true ground speed (zero skating!)
				var walk_rate := clampf(spd / 1.08, 0.55, 1.15)
				_play_anim("walk", 0.18, walk_rate)
				_visual_root.position.y = -absf(sin(_time * 6.2 * walk_rate)) * 0.012
				_visual_root.rotation.z = lerpf(_visual_root.rotation.z, sin(_time * 3.1 * walk_rate) * 0.032, clampf(delta * 8.0, 0.0, 1.0))
			else:
				_play_anim("idle", 0.20, 0.85)
				_visual_root.position.y = lerpf(_visual_root.position.y, 0.0, clampf(delta * 8.0, 0.0, 1.0))
				_visual_root.rotation.z = lerpf(_visual_root.rotation.z, 0.0, clampf(delta * 8.0, 0.0, 1.0))
			_visual_root.scale = _visual_root.scale.lerp(Vector3.ONE, clampf(delta * 6.0, 0.0, 1.0))

			if dist_to_edge <= 0.08:
				_state = State.PAUSE_LOOK
				_state_timer = randf_range(0.85, 1.55)
				_vel_x = 0.0

			if not ambient_prowl_only and _pounce_cooldown <= 0.0 and _can_spot_player():
				_enter_stalk()

		State.PAUSE_LOOK:
			_vel_x = move_toward(_vel_x, 0.0, 6.0 * delta)
			_state_timer -= delta
			_play_anim("idle", 0.22, 0.82)
			_visual_root.position.y = lerpf(_visual_root.position.y, 0.0, clampf(delta * 8.0, 0.0, 1.0))
			_visual_root.rotation.z = lerpf(_visual_root.rotation.z, 0.0, clampf(delta * 8.0, 0.0, 1.0))
			# Subtle watchful head/body scan before reversing patrol direction
			var look_yaw := (0.0 if _patrol_dir >= 0.0 else PI) + sin(_time * 2.1) * 0.18
			_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, look_yaw, clampf(delta * 4.5, 0.0, 1.0))
			if not ambient_prowl_only and _pounce_cooldown <= 0.0 and _can_spot_player():
				_enter_stalk()
			elif _state_timer <= 0.0:
				_patrol_dir = -_patrol_dir
				_state = State.PROWL

		State.STALK_CROUCH:
			_state_timer -= delta
			_vel_x = move_toward(_vel_x, 0.0, 8.0 * delta)
			if _player:
				var dx := _player.global_position.x - global_position.x
				var yaw := 0.0 if dx >= 0.0 else PI
				_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, yaw, clampf(delta * 9.0, 0.0, 1.0))
			# Coiled feline crouch telegraph before springing
			_visual_root.scale = _visual_root.scale.lerp(Vector3(1.06, 0.84, 1.06), clampf(delta * 9.0, 0.0, 1.0))
			_visual_root.rotation.z = lerpf(_visual_root.rotation.z, 0.08, clampf(delta * 8.0, 0.0, 1.0))
			_play_anim("idle", 0.12, 1.25)
			if not _can_spot_player():
				_state = State.PROWL
				return
			if _state_timer <= 0.0:
				_state = State.POUNCE
				_state_timer = 0.0
				_pounce_start = global_position
				_pounce_target = Vector3(
					clampf(_player.global_position.x, _origin.x - patrol_span_x - 2.4, _origin.x + patrol_span_x + 2.4),
					_player.global_position.y,
					_player.global_position.z
				)
				GullyAudioManager.play_sfx("sfx_dog_growl_alert", global_position, true, 12.0)

		State.POUNCE:
			_state_timer += delta
			var dur := 0.44
			var t := clampf(_state_timer / dur, 0.0, 1.0)
			var pos := _pounce_start.lerp(_pounce_target, t)
			pos.y += sin(t * PI) * 0.92
			global_position = pos
			_visual_root.scale = Vector3(1.10, 0.92, 0.94)
			_visual_root.rotation.z = lerpf(-0.24, 0.20, t)
			_play_anim("walk", 0.08, 1.45)

			if _player and not bool(_player.get("is_dead")) and not bool(_player.get("is_hidden_in_spot")) and not bool(_player.get("is_in_crawlspace")):
				if global_position.distance_to(_player.global_position) < 0.78:
					GullyEventBus.player_died.emit(&"alley_cat", global_position)
					_state = State.RECOVER
					_state_timer = 1.6
					return
			if t >= 1.0:
				_state = State.RECOVER
				_state_timer = 1.45
				_pounce_cooldown = 3.2

		State.RECOVER:
			_state_timer -= delta
			var back_dir := signf(_origin.x - global_position.x)
			if absf(_origin.x - global_position.x) > 0.14:
				_vel_x = move_toward(_vel_x, back_dir * patrol_speed * 1.15, 4.5 * delta)
				global_position.x += _vel_x * delta
				global_position.y = lerpf(global_position.y, _origin.y, clampf(delta * 5.0, 0.0, 1.0))
				global_position.z = lerpf(global_position.z, _origin.z, clampf(delta * 5.0, 0.0, 1.0))
				_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, 0.0 if back_dir >= 0.0 else PI, clampf(delta * 8.0, 0.0, 1.0))
				_play_anim("walk", 0.16, clampf(absf(_vel_x) / 1.05, 0.65, 1.18))
			else:
				_vel_x = 0.0
				_play_anim("idle", 0.18, 0.9)
			_visual_root.scale = _visual_root.scale.lerp(Vector3.ONE, clampf(delta * 7.0, 0.0, 1.0))
			_visual_root.rotation.z = lerpf(_visual_root.rotation.z, 0.0, clampf(delta * 7.0, 0.0, 1.0))
			if _state_timer <= 0.0:
				_state = State.PROWL

func _can_spot_player() -> bool:
	if _player == null or not is_instance_valid(_player):
		return false
	if bool(_player.get("is_dead")) or bool(_player.get("is_hidden_in_spot")) or bool(_player.get("is_in_crawlspace")):
		return false
	var dx := absf(_player.global_position.x - global_position.x)
	var dy := absf(_player.global_position.y - global_position.y)
	if dx > detect_radius_x or dy > 3.2:
		return false
	var crouching := bool(_player.get("is_crouching"))
	var sprinting := bool(_player.get("is_sprinting"))
	if crouching and dx > 1.25:
		return false
	return sprinting or dx < detect_radius_x * 0.78

func _enter_stalk() -> void:
	_state = State.STALK_CROUCH
	_state_timer = 0.85
	_eye_glow.light_energy = 1.7
	GullyEventBus.tension_changed.emit(0.55, 2)

func _on_player_respawned(_pos: Vector3) -> void:
	position = _origin
	_state = State.PROWL
	_vel_x = 0.0
	_pounce_cooldown = 1.5
	_visual_root.scale = Vector3.ONE
	_visual_root.rotation.z = 0.0
	if _eye_glow:
		_eye_glow.light_energy = 0.65

func _find_anim_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for c in node.get_children():
		var f := _find_anim_player(c)
		if f:
			return f
	return null

func _play_anim(key: String, blend: float, speed: float) -> void:
	if _anim_player == null:
		return
	var target := ""
	if _anim_lookup.has(key):
		target = String(_anim_lookup[key])
	elif _anim_lookup.has("walk"):
		target = String(_anim_lookup["walk"])
	if target.is_empty():
		return
	if _current_anim != target or _anim_player.current_animation != target:
		_anim_player.play(target, blend)
		_current_anim = target
	_anim_player.speed_scale = speed
