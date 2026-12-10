class_name ChotuController25D
extends CharacterBody3D
## Hands-Free 2.5D Stealth-Horror Character Controller (GDD v2.0 & Level Design v4.1).
## Scale: 1.0u standing height, 0.55u crouched height, Z-track bounded near Z=0.0.
## Drop-in .glb ready: attach chotu.glb inside $ModelMount and animations bind automatically.

const WALK_SPEED := 3.2
const CROUCH_SPEED := 1.6
const SPRINT_SPEED := 5.4
const GRAB_MOVE_SPEED := 1.65
const CLIMB_SPEED := 2.4

const GRAVITY := 24.0
const JUMP_VELOCITY := 8.15 # ~1.35u apex height at gravity 24.0
const JUMP_RELEASE_MULT := 0.55
const COYOTE_TIME := 0.12
const JUMP_BUFFER_TIME := 0.14
const LEDGE_HOIST_DURATION := 0.45

const STAND_HEIGHT := 1.0
const CROUCH_HEIGHT := 0.55
const CAPSULE_RADIUS := 0.22

@export var z_bound_min: float = -0.6
@export var z_bound_max: float = 0.6
@export var floor_surface_tag: StringName = &"wet_cobble"

var facing_sign: int = 1
var is_crouching: bool = false
var is_sprinting: bool = false
var is_in_puddle: bool = false
var is_in_crawlspace: bool = false
var is_climbing: bool = false
var is_hoisting_ledge: bool = false
var is_dead: bool = false

var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _step_distance_acc: float = 0.0
var _was_on_floor: bool = true
var _crawlspace_count: int = 0
var _puddle_count: int = 0
var _grabbed_prop: InteractableProp = null
var _nearby_interactables: Array[Node] = []
var _active_cable: ClimbableCable = null
var _external_wind_x: float = 0.0

var _collision_shape: CollisionShape3D
var _capsule: CapsuleShape3D
var _visual_root: Node3D
var _graybox_visuals: Node3D
var _model_mount: Node3D
var _anim_player: AnimationPlayer
var _stand_ceiling_ray: RayCast3D
var _ledge_chest_ray: RayCast3D
var _ledge_head_ray: RayCast3D

func _ready() -> void:
	add_to_group("player")
	collision_layer = 1 << 1 # Layer 2: Player
	collision_mask = (1 << 0) | (1 << 3) # World + Interactable

	_collision_shape = get_node_or_null("CollisionShape3D")
	if _collision_shape and _collision_shape.shape is CapsuleShape3D:
		_capsule = _collision_shape.shape as CapsuleShape3D

	_visual_root = get_node_or_null("VisualRoot")
	_graybox_visuals = get_node_or_null("VisualRoot/GrayboxVisuals")
	_model_mount = get_node_or_null("VisualRoot/ModelMount")

	_setup_raycasts()
	_refresh_animation_player()

	GullyEventBus.player_died.connect(_on_player_died)

func _setup_raycasts() -> void:
	_stand_ceiling_ray = RayCast3D.new()
	_stand_ceiling_ray.target_position = Vector3(0.0, 0.65, 0.0)
	_stand_ceiling_ray.position = Vector3(0.0, 0.45, 0.0)
	_stand_ceiling_ray.collision_mask = 1 << 0
	add_child(_stand_ceiling_ray)

	_ledge_chest_ray = RayCast3D.new()
	_ledge_chest_ray.position = Vector3(0.0, 0.68, 0.0)
	_ledge_chest_ray.target_position = Vector3(0.45, 0.0, 0.0)
	_ledge_chest_ray.collision_mask = (1 << 0) | (1 << 3)
	add_child(_ledge_chest_ray)

	_ledge_head_ray = RayCast3D.new()
	_ledge_head_ray.position = Vector3(0.0, 1.32, 0.0)
	_ledge_head_ray.target_position = Vector3(0.55, 0.0, 0.0)
	_ledge_head_ray.collision_mask = (1 << 0) | (1 << 3)
	add_child(_ledge_head_ray)

func attach_glb_model(glb_scene: PackedScene) -> void:
	if _model_mount == null or glb_scene == null:
		return
	for child in _model_mount.get_children():
		child.queue_free()
	var inst := glb_scene.instantiate()
	_model_mount.add_child(inst)
	if _graybox_visuals:
		_graybox_visuals.visible = false
	_refresh_animation_player()

func _refresh_animation_player() -> void:
	if _model_mount:
		_anim_player = _find_animation_player(_model_mount)
	if _anim_player == null:
		_anim_player = get_node_or_null("AnimationPlayer")

func _find_animation_player(root: Node) -> AnimationPlayer:
	if root is AnimationPlayer:
		return root as AnimationPlayer
	for c in root.get_children():
		var found := _find_animation_player(c)
		if found:
			return found
	return null

func get_facing_sign() -> int:
	return facing_sign

func set_external_wind(force_x: float) -> void:
	_external_wind_x = force_x

func enter_crawlspace() -> void:
	_crawlspace_count += 1
	is_in_crawlspace = true
	_emit_exposure()

func exit_crawlspace() -> void:
	_crawlspace_count = maxi(0, _crawlspace_count - 1)
	is_in_crawlspace = _crawlspace_count > 0
	_emit_exposure()

func enter_puddle() -> void:
	_puddle_count += 1
	is_in_puddle = true

func exit_puddle() -> void:
	_puddle_count = maxi(0, _puddle_count - 1)
	is_in_puddle = _puddle_count > 0

func register_interactable(node: Node) -> void:
	if not _nearby_interactables.has(node):
		_nearby_interactables.append(node)

func unregister_interactable(node: Node) -> void:
	_nearby_interactables.erase(node)
	if _grabbed_prop == node:
		_release_grab()

func _physics_process(delta: float) -> void:
	if is_dead or is_hoisting_ledge:
		return

	var input_x := Input.get_axis("move_left", "move_right")
	var input_z := Input.get_axis("move_in", "move_out")

	# Update facing when not locked to a grabbed prop
	if absf(input_x) > 0.1 and _grabbed_prop == null:
		facing_sign = 1 if input_x > 0.0 else -1
		_ledge_chest_ray.target_position.x = 0.45 * facing_sign
		_ledge_head_ray.target_position.x = 0.55 * facing_sign
		if _visual_root:
			_visual_root.rotation.y = 0.0 if facing_sign > 0 else PI

	# Climbing state
	if is_climbing and _active_cable:
		_process_climbing(delta, input_x, input_z)
		return

	# Crouch & ceiling check
	var want_crouch := Input.is_action_pressed("crouch") or is_in_crawlspace
	if not want_crouch and is_crouching and _stand_ceiling_ray.is_colliding():
		want_crouch = true
	if want_crouch != is_crouching:
		is_crouching = want_crouch
		_apply_crouch_capsule(is_crouching)
		GullyAudioManager.play_sfx("sfx_chotu_raincoat_rustle", global_position, true, 8.0)

	# Interact / Grab / Valve / Cable
	_handle_interactions()

	# Jump buffering & coyote time
	if is_on_floor():
		_coyote_timer = COYOTE_TIME
		if not _was_on_floor:
			_on_landed()
	else:
		_coyote_timer = maxf(0.0, _coyote_timer - delta)

	if Input.is_action_just_pressed("jump"):
		_jump_buffer_timer = JUMP_BUFFER_TIME
	else:
		_jump_buffer_timer = maxf(0.0, _jump_buffer_timer - delta)

	# Sprint only when standing and not grabbing
	is_sprinting = Input.is_action_pressed("sprint") and not is_crouching and _grabbed_prop == null and absf(input_x) > 0.1

	# Horizontal speed
	var move_speed := WALK_SPEED
	if _grabbed_prop != null:
		move_speed = GRAB_MOVE_SPEED
	elif is_crouching:
		move_speed = CROUCH_SPEED
	elif is_sprinting:
		move_speed = SPRINT_SPEED

	velocity.x = input_x * move_speed + _external_wind_x
	velocity.z = input_z * (move_speed * 0.55) if _grabbed_prop == null else 0.0

	# Gravity & Jump execution
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
		if Input.is_action_just_released("jump") and velocity.y > 0.0:
			velocity.y *= JUMP_RELEASE_MULT
		_check_ledge_grab(input_x)
	elif _jump_buffer_timer > 0.0 and _coyote_timer > 0.0 and not is_crouching and _grabbed_prop == null:
		velocity.y = JUMP_VELOCITY
		_coyote_timer = 0.0
		_jump_buffer_timer = 0.0
		GullyAudioManager.play_sfx("sfx_chotu_jump_takeoff", global_position, true, 10.0)
		GullyEventBus.noise_emitted.emit(global_position, 0.30, 8.0, &"jump")
		_play_anim("jump")

	_was_on_floor = is_on_floor()
	move_and_slide()

	# Enforce 2.5D bounded Z depth
	global_position.z = clampf(global_position.z, z_bound_min, z_bound_max)

	# Drive grabbed pushable prop along X
	if _grabbed_prop != null and absf(input_x) > 0.05:
		_grabbed_prop.apply_push_pull(input_x * GRAB_MOVE_SPEED, delta)
		GullyEventBus.noise_emitted.emit(global_position, 0.55, 14.0, &"crate_drag")

	# Footstep cadence & audio/noise emission
	if is_on_floor() and absf(velocity.x) > 0.25:
		_step_distance_acc += absf(velocity.x) * delta
		var stride := 0.65 if is_crouching else (1.15 if is_sprinting else 0.85)
		if _step_distance_acc >= stride:
			_step_distance_acc = 0.0
			_emit_footstep()

	_emit_exposure()
	_update_locomotion_anim()

func _process_climbing(delta: float, input_x: float, input_z: float) -> void:
	var climb_y := -input_z # W/Up climbs upward
	velocity = Vector3(input_x * CLIMB_SPEED * 0.65, climb_y * CLIMB_SPEED, 0.0)
	move_and_slide()
	_play_anim("climb" if velocity.length() > 0.15 else "climb_idle")
	if Input.is_action_just_pressed("jump") or not Input.is_action_pressed("interact"):
		is_climbing = false
		_active_cable = null
		velocity.y = JUMP_VELOCITY * 0.72

func _handle_interactions() -> void:
	var nearest := _get_nearest_interactable()
	if nearest:
		var label := "Grab"
		if nearest.has_method("get_interact_label"):
			label = String(nearest.get_interact_label())
		GullyEventBus.interaction_hint_changed.emit(true, label, (nearest as Node3D).global_position + Vector3(0, 1.1, 0))
	else:
		GullyEventBus.interaction_hint_changed.emit(false, "", Vector3.ZERO)

	if Input.is_action_pressed("interact"):
		if _grabbed_prop == null and nearest != null:
			if nearest is InteractableProp:
				_grabbed_prop = nearest as InteractableProp
				_grabbed_prop.begin_grab(self)
			elif nearest is ClimbableCable:
				is_climbing = true
				_active_cable = nearest as ClimbableCable
			elif nearest.has_method("interact_hold"):
				nearest.interact_hold(self, get_physics_process_delta_time())
	else:
		if _grabbed_prop != null:
			_release_grab()

func _release_grab() -> void:
	if _grabbed_prop:
		_grabbed_prop.end_grab()
		_grabbed_prop = null

func _get_nearest_interactable() -> Node:
	var best: Node = null
	var best_d := 999.0
	for item in _nearby_interactables:
		if is_instance_valid(item) and item is Node3D:
			var d := global_position.distance_to((item as Node3D).global_position)
			if d < best_d:
				best_d = d
				best = item
	return best

func _check_ledge_grab(input_x: float) -> void:
	if velocity.y > 1.5 or absf(input_x) < 0.2 or is_crouching:
		return
	if _ledge_chest_ray.is_colliding() and not _ledge_head_ray.is_colliding():
		is_hoisting_ledge = true
		velocity = Vector3.ZERO
		GullyAudioManager.play_sfx("sfx_chotu_ledge_grab_hoist", global_position, true, 10.0)
		GullyEventBus.noise_emitted.emit(global_position, 0.25, 8.0, &"ledge_hoist")
		_play_anim("ledge_hoist")
		var target_pos := global_position + Vector3(0.58 * facing_sign, 0.88, 0.0)
		var tw := create_tween()
		tw.tween_property(self, "global_position", target_pos, LEDGE_HOIST_DURATION).set_trans(Tween.TRANS_SINE)
		tw.finished.connect(func() -> void:
			is_hoisting_ledge = false
		)

func _apply_crouch_capsule(crouched: bool) -> void:
	var target_h := CROUCH_HEIGHT if crouched else STAND_HEIGHT
	if _capsule:
		_capsule.height = target_h
		_collision_shape.position.y = target_h * 0.5
	if _graybox_visuals:
		_graybox_visuals.scale.y = 0.58 if crouched else 1.0

func _emit_footstep() -> void:
	var noise := 0.20
	var sfx_id := "sfx_chotu_step_wet_cobble_walk"
	if is_in_puddle:
		if is_sprinting:
			sfx_id = "sfx_puddle_splash_step_sprint"
			noise = 0.95
		elif is_crouching:
			sfx_id = "sfx_chotu_step_wet_cobble_crouch"
			noise = 0.08
		else:
			sfx_id = "sfx_puddle_splash_step_walk"
			noise = 0.35
	elif floor_surface_tag == &"mossy_stone":
		sfx_id = "sfx_chotu_step_mossy_stone"
		noise = 0.18
	elif is_crouching:
		sfx_id = "sfx_chotu_step_wet_cobble_crouch"
		noise = 0.05
	elif is_sprinting:
		sfx_id = "sfx_chotu_step_wet_cobble_sprint"
		noise = 0.85

	GullyAudioManager.play_sfx(sfx_id, global_position, true, 12.0)
	GullyEventBus.noise_emitted.emit(global_position, noise, 6.0 + noise * 12.0, &"footstep")

func _on_landed() -> void:
	GullyAudioManager.play_sfx("sfx_chotu_land_wet_stone", global_position, true, 12.0)
	GullyEventBus.noise_emitted.emit(global_position, 0.45, 10.0, &"land")
	_play_anim("land")

func _emit_exposure() -> void:
	var exp_val := 0.75
	if is_in_crawlspace:
		exp_val = 0.0
	elif is_crouching:
		exp_val = 0.35
	elif is_sprinting:
		exp_val = 0.90
	GullyEventBus.exposure_changed.emit(exp_val, is_in_crawlspace)

func _update_locomotion_anim() -> void:
	if not is_on_floor():
		_play_anim("fall" if velocity.y < 0.0 else "jump")
		return
	if _grabbed_prop != null:
		_play_anim("push_pull")
		return
	var moving := absf(velocity.x) > 0.2
	if is_crouching:
		_play_anim("crawl" if is_in_crawlspace and moving else ("crouch_walk" if moving else "crouch"))
	elif is_sprinting:
		_play_anim("run")
	elif moving:
		_play_anim("walk")
	else:
		_play_anim("idle")

func _play_anim(anim_name: String) -> void:
	if _anim_player and _anim_player.has_animation(anim_name):
		if _anim_player.current_animation != anim_name:
			_anim_player.play(anim_name, 0.12)

func _on_player_died(_cause: StringName, _pos: Vector3) -> void:
	is_dead = true
	_release_grab()
	velocity = Vector3.ZERO
	_play_anim("death")

func reset_after_respawn(spawn_pos: Vector3) -> void:
	global_position = spawn_pos
	velocity = Vector3.ZERO
	is_dead = false
	is_hoisting_ledge = false
	is_climbing = false
	_active_cable = null
	_release_grab()
	_play_anim("idle")
