class_name AlleyCat
extends Node3D
## Old Delhi Alley Cat Stalker (Stages 01, 02, 04, 05) — AAA Natural Feline Stealth Predator:
## - Zero artificial glowing lights on the cat.
## - Fair stealth loop: when Chotu hides in a crate or crawlspace, the cat sniffs briefly,
##   walks away naturally to a distant patrol perch, and rests so Chotu can safely cross!
## - Visceral mouth-grab & devour animation: on pounce contact, clamps Chotu in her jaws
##   (attached to her Jaw/Head bone), lifts, thrashes, carries back & devours before death screen.

const CAT_GLB := "res://assets/enemies/alley_cat_front.glb"

enum State {
	PROWL,
	PAUSE_LOOK,
	STALK_CROUCH,
	INVESTIGATE_HIDE,
	RELOCATE_WALK,
	REST_AWAY,
	POUNCE,
	GRAB_EAT,
	RECOVER,
}

@export var patrol_span_x: float = 2.8
@export var patrol_speed: float = 1.02
@export var detect_radius_x: float = 2.55
@export var model_height: float = 0.64
@export var ambient_prowl_only: bool = false
@export var territory_min_x: float = -INF
@export var territory_max_x: float = INF

var _state: State = State.PROWL
var _origin: Vector3 = Vector3.ZERO
var _patrol_dir: float = 1.0
var _vel_x: float = 0.0
var _state_timer: float = 0.0
var _time: float = 0.0
var _pounce_start: Vector3 = Vector3.ZERO
var _pounce_target: Vector3 = Vector3.ZERO
var _pounce_cooldown: float = 0.0
var _relocate_target_x: float = 0.0
var _relocate_cooldown: float = 0.0
var _grab_start_pos: Vector3 = Vector3.ZERO
var _grab_drag_dir: float = 1.0
var _caught_player: Node3D = null

var _visual_root: Node3D
var _anim_player: AnimationPlayer
var _anim_lookup: Dictionary = {}
var _current_anim: String = ""
var _mouth_bone_attach: BoneAttachment3D = null
var _mouth_anchor: Node3D = null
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

		# Attach a real mouth anchor onto the rigged Jaw / Head bone for jaw-clamp grab animation
		var skel := _find_skeleton(_visual_root)
		if skel != null:
			var bone_name := ""
			if skel.find_bone("Jaw") >= 0:
				bone_name = "Jaw"
			elif skel.find_bone("Head") >= 0:
				bone_name = "Head"
			if not bone_name.is_empty():
				_mouth_bone_attach = BoneAttachment3D.new()
				_mouth_bone_attach.name = "CatMouthBoneAttach"
				_mouth_bone_attach.bone_name = bone_name
				skel.add_child(_mouth_bone_attach)

	_mouth_anchor = Node3D.new()
	_mouth_anchor.name = "CatMouthAnchor"
	_mouth_anchor.position = Vector3(0.36, model_height * 0.56, 0.0)
	_visual_root.add_child(_mouth_anchor)

func get_mouth_world_position() -> Vector3:
	if _mouth_bone_attach != null and is_instance_valid(_mouth_bone_attach):
		var fwd := Vector3(cos(_visual_root.rotation.y), 0.0, -sin(_visual_root.rotation.y))
		return _mouth_bone_attach.global_position + fwd * 0.14 + Vector3(0.0, -0.06, 0.0)
	if _mouth_anchor != null and is_instance_valid(_mouth_anchor):
		return _mouth_anchor.global_position
	return global_position + Vector3(0.32 * _patrol_dir, model_height * 0.55, 0.0)

func _physics_process(delta: float) -> void:
	_time += delta
	_pounce_cooldown = maxf(0.0, _pounce_cooldown - delta)
	_relocate_cooldown = maxf(0.0, _relocate_cooldown - delta)
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D

	match _state:
		State.PROWL:
			var edge_x := _origin.x + _patrol_dir * patrol_span_x
			var dist_to_edge := (edge_x - global_position.x) * _patrol_dir
			var decel_factor := clampf(dist_to_edge / 0.80, 0.0, 1.0)
			var target_vx := _patrol_dir * patrol_speed * decel_factor
			_vel_x = move_toward(_vel_x, target_vx, 3.0 * delta)
			global_position.x += _vel_x * delta
			global_position.y = lerpf(global_position.y, _origin.y, clampf(delta * 8.0, 0.0, 1.0))
			global_position.z = lerpf(global_position.z, _origin.z, clampf(delta * 6.0, 0.0, 1.0))

			var target_yaw := 0.0 if _patrol_dir >= 0.0 else PI
			_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, target_yaw, clampf(delta * 6.2, 0.0, 1.0))
			_apply_feline_walk_motion(delta, absf(_vel_x))

			if dist_to_edge <= 0.10:
				_state = State.PAUSE_LOOK
				_state_timer = randf_range(0.95, 1.65)
				_vel_x = 0.0

			if not ambient_prowl_only:
				if _relocate_cooldown <= 0.0 and _is_player_hiding_nearby():
					_begin_investigate_hide()
				elif _pounce_cooldown <= 0.0 and _can_spot_player():
					_enter_stalk()

		State.PAUSE_LOOK:
			_vel_x = move_toward(_vel_x, 0.0, 6.0 * delta)
			_state_timer -= delta
			_play_anim("idle", 0.22, 0.80)
			_visual_root.position.y = lerpf(_visual_root.position.y, 0.0, clampf(delta * 8.0, 0.0, 1.0))
			_visual_root.rotation.z = lerpf(_visual_root.rotation.z, 0.0, clampf(delta * 8.0, 0.0, 1.0))
			_visual_root.scale = _visual_root.scale.lerp(Vector3.ONE, clampf(delta * 6.0, 0.0, 1.0))
			var look_yaw := (0.0 if _patrol_dir >= 0.0 else PI) + sin(_time * 2.0) * 0.18
			_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, look_yaw, clampf(delta * 4.5, 0.0, 1.0))

			if not ambient_prowl_only and _relocate_cooldown <= 0.0 and _is_player_hiding_nearby():
				_begin_investigate_hide()
			elif not ambient_prowl_only and _pounce_cooldown <= 0.0 and _can_spot_player():
				_enter_stalk()
			elif _state_timer <= 0.0:
				_patrol_dir = -_patrol_dir
				_state = State.PROWL

		State.STALK_CROUCH:
			_state_timer -= delta
			_vel_x = move_toward(_vel_x, 0.0, 8.0 * delta)
			if _player and is_instance_valid(_player):
				var dx := _player.global_position.x - global_position.x
				var yaw := 0.0 if dx >= 0.0 else PI
				_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, yaw, clampf(delta * 9.0, 0.0, 1.0))
			# Coiled feline crouch telegraph before springing
			_visual_root.scale = _visual_root.scale.lerp(Vector3(1.06, 0.84, 1.06), clampf(delta * 9.0, 0.0, 1.0))
			_visual_root.rotation.z = lerpf(_visual_root.rotation.z, 0.07, clampf(delta * 8.0, 0.0, 1.0))
			_play_anim("idle", 0.14, 1.18)

			if _is_player_hiding_nearby():
				# Player ducked into cover in time! Sniff & wander away so Chotu gets a clean crossing window!
				_begin_investigate_hide()
				return
			if not _can_spot_player():
				_state = State.PROWL
				return
			if _state_timer <= 0.0:
				_state = State.POUNCE
				_state_timer = 0.0
				_pounce_start = global_position
				var p_min := maxf(_origin.x - patrol_span_x - 2.2, territory_min_x) if not is_inf(territory_min_x) else (_origin.x - patrol_span_x - 2.2)
				var p_max := minf(_origin.x + patrol_span_x + 2.2, territory_max_x) if not is_inf(territory_max_x) else (_origin.x + patrol_span_x + 2.2)
				_pounce_target = Vector3(
					clampf(_player.global_position.x, p_min, p_max),
					_player.global_position.y,
					_player.global_position.z
				)
				GullyAudioManager.play_sfx("sfx_dog_growl_alert", global_position, true, 12.0)

		State.INVESTIGATE_HIDE:
			# Cat briefly sniffs near cover, loses Chotu's scent, then decides to walk away elsewhere!
			_vel_x = move_toward(_vel_x, 0.0, 7.0 * delta)
			_state_timer -= delta
			_play_anim("idle", 0.20, 0.90)
			_visual_root.scale = _visual_root.scale.lerp(Vector3(1.02, 0.92, 1.02), clampf(delta * 6.0, 0.0, 1.0))
			_visual_root.rotation.z = lerpf(_visual_root.rotation.z, 0.06 + sin(_time * 7.5) * 0.025, clampf(delta * 8.0, 0.0, 1.0))
			if _player and is_instance_valid(_player):
				var dx := _player.global_position.x - global_position.x
				var base_yaw := 0.0 if dx >= 0.0 else PI
				_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, base_yaw + sin(_time * 3.4) * 0.28, clampf(delta * 5.0, 0.0, 1.0))
			if _state_timer <= 0.0:
				_begin_relocate_walk()

		State.RELOCATE_WALK:
			# Cat calmly walks away to a distant spot so Chotu can safely come out and pass!
			var to_target := _relocate_target_x - global_position.x
			var dir := 1.0 if to_target >= 0.0 else -1.0
			var dist := absf(to_target)
			var decel := clampf(dist / 0.85, 0.0, 1.0)
			_vel_x = move_toward(_vel_x, dir * patrol_speed * 1.10 * decel, 3.5 * delta)
			global_position.x += _vel_x * delta
			global_position.y = lerpf(global_position.y, _origin.y, clampf(delta * 6.0, 0.0, 1.0))
			global_position.z = lerpf(global_position.z, _origin.z, clampf(delta * 6.0, 0.0, 1.0))
			_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, 0.0 if dir >= 0.0 else PI, clampf(delta * 6.5, 0.0, 1.0))
			_apply_feline_walk_motion(delta, absf(_vel_x))
			if dist <= 0.16:
				_vel_x = 0.0
				_state = State.REST_AWAY
				_state_timer = 8.8
				_patrol_dir = -dir
				GullyEventBus.tension_changed.emit(0.12, 0)

		State.REST_AWAY:
			# Resting calmly at the far end of her territory, giving Chotu a generous safe crossing window!
			_vel_x = move_toward(_vel_x, 0.0, 8.0 * delta)
			_state_timer -= delta
			_play_anim("idle", 0.24, 0.72)
			_visual_root.position.y = lerpf(_visual_root.position.y, -0.02, clampf(delta * 6.0, 0.0, 1.0))
			_visual_root.scale = _visual_root.scale.lerp(Vector3(1.03, 0.90, 1.03), clampf(delta * 5.0, 0.0, 1.0))
			_visual_root.rotation.z = lerpf(_visual_root.rotation.z, 0.0, clampf(delta * 6.0, 0.0, 1.0))
			# Face away from the crossing lane while resting/grooming
			var away_yaw := 0.0 if (_relocate_target_x >= _origin.x) else PI
			_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, away_yaw + sin(_time * 1.2) * 0.14, clampf(delta * 3.5, 0.0, 1.0))

			# Only re-alert early if player sprints loudly right on top of the cat
			if not ambient_prowl_only and _player and is_instance_valid(_player):
				var hidden := bool(_player.get("is_hidden_in_spot")) or bool(_player.get("is_in_crawlspace")) or bool(_player.get("is_dead"))
				if not hidden and bool(_player.get("is_sprinting")) and global_position.distance_to(_player.global_position) < 1.85:
					_enter_stalk()
					return
			if _state_timer <= 0.0:
				_relocate_cooldown = 6.0
				_state = State.PROWL

		State.POUNCE:
			_state_timer += delta
			var dur := 0.44
			var t := clampf(_state_timer / dur, 0.0, 1.0)
			var pos := _pounce_start.lerp(_pounce_target, t)
			pos.y += sin(t * PI) * 0.86
			global_position = pos
			_visual_root.scale = Vector3(1.10, 0.92, 0.94)
			_visual_root.rotation.z = lerpf(-0.22, 0.18, t)
			_play_anim("walk", 0.08, 1.42)

			if _player and is_instance_valid(_player) and not bool(_player.get("is_dead")) and not bool(_player.get("is_hidden_in_spot")) and not bool(_player.get("is_in_crawlspace")):
				if global_position.distance_to(_player.global_position) < 0.68:
					_begin_grab_and_eat(_player)
					return
			if t >= 1.0:
				_state = State.RECOVER
				_state_timer = 1.65
				_pounce_cooldown = 4.2

		State.GRAB_EAT:
			# Visceral 3-beat feline mouth-grab, thrash-carry & devour sequence before death screen!
			_state_timer += delta
			var dur := 1.45
			var p := clampf(_state_timer / dur, 0.0, 1.0)
			var face_yaw := 0.0 if _grab_drag_dir >= 0.0 else PI

			if p < 0.30:
				# Beat 1: Jaws clamp firmly onto Chotu and lift him off the wet cobbles!
				var u := p / 0.30
				var lift := sin(u * PI * 0.5)
				_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, face_yaw, clampf(delta * 12.0, 0.0, 1.0))
				_visual_root.rotation.z = lerpf(0.14, -0.22, lift)
				_visual_root.scale = Vector3(1.04, lerpf(0.90, 1.06, lift), 1.0)
				_play_anim("idle", 0.10, 1.35)
				if _caught_player and is_instance_valid(_caught_player):
					var mpos := get_mouth_world_position()
					_caught_player.global_position = _caught_player.global_position.lerp(mpos + Vector3(0.0, -0.14, 0.0), clampf(delta * 18.0, 0.0, 1.0))
			elif p < 0.72:
				# Beat 2: Fierce side-to-side head thrash while dragging Chotu back into the alley shadow!
				var u := (p - 0.30) / 0.42
				var thrash := sin(u * PI * 5.0)
				global_position.x = lerpf(_grab_start_pos.x, _grab_start_pos.x + _grab_drag_dir * 0.75, u)
				global_position.z = lerpf(_grab_start_pos.z, minf(_grab_start_pos.z, _origin.z - 0.25), u)
				_visual_root.rotation.y = face_yaw + thrash * 0.34
				_visual_root.rotation.z = -0.16 + thrash * 0.12
				_visual_root.scale = Vector3(1.05, 1.02, 1.0)
				_play_anim("walk", 0.10, 1.15)
				if _caught_player and is_instance_valid(_caught_player):
					var mpos := get_mouth_world_position()
					_caught_player.global_position = mpos + Vector3(0.0, -0.16 + absf(thrash) * 0.05, thrash * 0.08)
					_caught_player.rotation_degrees.z = thrash * 28.0
			else:
				# Beat 3: Cat pins Chotu beneath her paws and hunches down devouring!
				var u := (p - 0.72) / 0.28
				var chew := sin(u * PI * 4.0)
				_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, face_yaw, clampf(delta * 10.0, 0.0, 1.0))
				_visual_root.rotation.z = 0.22 + chew * 0.09
				_visual_root.scale = Vector3(1.08, 0.84 + chew * 0.03, 1.06)
				_play_anim("idle", 0.12, 1.50)
				if _caught_player and is_instance_valid(_caught_player):
					var pin_pos := global_position + Vector3(_grab_drag_dir * 0.34, 0.04, 0.0)
					_caught_player.global_position = _caught_player.global_position.lerp(pin_pos, clampf(delta * 14.0, 0.0, 1.0))
					_caught_player.rotation_degrees.z = lerpf(_caught_player.rotation_degrees.z, 76.0 * _grab_drag_dir, clampf(delta * 10.0, 0.0, 1.0))

			if p >= 1.0:
				GullyEventBus.camera_trauma_requested.emit(0.26, global_position)
				GullyEventBus.player_died.emit(&"alley_cat", global_position)
				_caught_player = null
				_state = State.RECOVER
				_state_timer = 1.6

		State.RECOVER:
			_state_timer -= delta
			var back_dir := signf(_origin.x - global_position.x)
			if absf(_origin.x - global_position.x) > 0.14:
				_vel_x = move_toward(_vel_x, back_dir * patrol_speed * 1.10, 4.5 * delta)
				global_position.x += _vel_x * delta
				global_position.y = lerpf(global_position.y, _origin.y, clampf(delta * 5.0, 0.0, 1.0))
				global_position.z = lerpf(global_position.z, _origin.z, clampf(delta * 5.0, 0.0, 1.0))
				_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, 0.0 if back_dir >= 0.0 else PI, clampf(delta * 8.0, 0.0, 1.0))
				_apply_feline_walk_motion(delta, absf(_vel_x))
			else:
				_vel_x = 0.0
				_play_anim("idle", 0.18, 0.85)
			_visual_root.scale = _visual_root.scale.lerp(Vector3.ONE, clampf(delta * 7.0, 0.0, 1.0))
			_visual_root.rotation.z = lerpf(_visual_root.rotation.z, 0.0, clampf(delta * 7.0, 0.0, 1.0))
			if _state_timer <= 0.0:
				_state = State.PROWL

func _apply_feline_walk_motion(delta: float, spd: float) -> void:
	if spd > 0.12:
		var walk_rate := clampf(spd / 1.08, 0.55, 1.14)
		_play_anim("walk", 0.18, walk_rate)
		_visual_root.position.y = -absf(sin(_time * 6.0 * walk_rate)) * 0.011
		_visual_root.rotation.z = lerpf(_visual_root.rotation.z, sin(_time * 3.0 * walk_rate) * 0.028, clampf(delta * 8.0, 0.0, 1.0))
	else:
		_play_anim("idle", 0.20, 0.84)
		_visual_root.position.y = lerpf(_visual_root.position.y, 0.0, clampf(delta * 8.0, 0.0, 1.0))
		_visual_root.rotation.z = lerpf(_visual_root.rotation.z, 0.0, clampf(delta * 8.0, 0.0, 1.0))
	_visual_root.scale = _visual_root.scale.lerp(Vector3.ONE, clampf(delta * 6.0, 0.0, 1.0))

func _is_player_hiding_nearby() -> bool:
	if _player == null or not is_instance_valid(_player):
		return false
	if bool(_player.get("is_dead")):
		return false
	var hidden := bool(_player.get("is_hidden_in_spot")) or bool(_player.get("is_in_crawlspace"))
	if not hidden:
		return false
	var dx := absf(_player.global_position.x - global_position.x)
	var dy := absf(_player.global_position.y - global_position.y)
	return dx <= (detect_radius_x + 4.0) and dy <= 3.6

func _begin_investigate_hide() -> void:
	_state = State.INVESTIGATE_HIDE
	_state_timer = 1.15
	_vel_x = 0.0

func _begin_relocate_walk() -> void:
	# Pick the far side AWAY from Chotu's hiding spot so walking away opens a clear path!
	var away_sign := 1.0
	if _player and is_instance_valid(_player):
		away_sign = 1.0 if (global_position.x >= _player.global_position.x) else -1.0
		# Prefer whichever edge puts maximum distance between the cat and Chotu's cover
		var opt_pos := _origin.x + (patrol_span_x + 3.2)
		var opt_neg := _origin.x - (patrol_span_x + 3.2)
		if not is_inf(territory_max_x):
			opt_pos = minf(opt_pos, territory_max_x)
		if not is_inf(territory_min_x):
			opt_neg = maxf(opt_neg, territory_min_x)
		if absf(opt_pos - _player.global_position.x) >= absf(opt_neg - _player.global_position.x):
			_relocate_target_x = opt_pos
		else:
			_relocate_target_x = opt_neg
	else:
		_relocate_target_x = _origin.x + away_sign * (patrol_span_x + 3.2)
		if not is_inf(territory_min_x):
			_relocate_target_x = maxf(_relocate_target_x, territory_min_x)
		if not is_inf(territory_max_x):
			_relocate_target_x = minf(_relocate_target_x, territory_max_x)
	_patrol_dir = 1.0 if (_relocate_target_x >= global_position.x) else -1.0
	_state = State.RELOCATE_WALK

func _begin_grab_and_eat(target: Node3D) -> void:
	_caught_player = target
	_state = State.GRAB_EAT
	_state_timer = 0.0
	_grab_start_pos = global_position
	_grab_drag_dir = 1.0 if (_origin.x >= global_position.x) else -1.0
	if target.has_method("enter_cat_grab"):
		target.enter_cat_grab(self)
	elif target.has_method("enter_giant_grab"):
		target.enter_giant_grab()
	GullyAudioManager.play_sfx("sfx_dog_growl_alert", global_position, true, 14.0)
	GullyEventBus.camera_trauma_requested.emit(0.18, global_position)

func _can_spot_player() -> bool:
	if _player == null or not is_instance_valid(_player):
		return false
	if bool(_player.get("is_dead")) or bool(_player.get("is_hidden_in_spot")) or bool(_player.get("is_in_crawlspace")):
		return false
	var dx_signed := _player.global_position.x - global_position.x
	var dx := absf(dx_signed)
	var dy := absf(_player.global_position.y - global_position.y)
	if dx > detect_radius_x or dy > 3.2:
		return false
	var crouching := bool(_player.get("is_crouching"))
	var sprinting := bool(_player.get("is_sprinting"))
	# Respect feline facing cone unless player sprints loudly or brushes right past her tail
	var cat_facing := 1.0 if cos(_visual_root.rotation.y) >= 0.0 else -1.0
	var in_front := (dx_signed * cat_facing) >= -0.35
	if not in_front and not sprinting and dx > 1.25:
		return false
	if crouching and dx > 0.95:
		return false
	return sprinting or dx < detect_radius_x * 0.78

func _enter_stalk() -> void:
	_state = State.STALK_CROUCH
	_state_timer = 1.20
	GullyEventBus.tension_changed.emit(0.55, 2)

func _on_player_respawned(_pos: Vector3) -> void:
	position = _origin
	_state = State.PROWL
	_vel_x = 0.0
	_caught_player = null
	_pounce_cooldown = 1.6
	_relocate_cooldown = 0.0
	_visual_root.scale = Vector3.ONE
	_visual_root.rotation.z = 0.0

func _find_anim_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for c in node.get_children():
		var f := _find_anim_player(c)
		if f:
			return f
	return null

func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node as Skeleton3D
	for c in node.get_children():
		var f := _find_skeleton(c)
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
