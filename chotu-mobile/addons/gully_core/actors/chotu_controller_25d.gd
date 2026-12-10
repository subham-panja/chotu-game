class_name ChotuController25D
extends CharacterBody3D
## Hands-Free 2.5D Stealth-Horror Character Controller (GDD v2.0 & Level Design v4.1).
## Scale: 1.0u standing height, 0.55u crouched height, Z-track bounded near Z=0.0.
## Auto-mounts res://assets/characters/chotu_front.glb and binds all 5 skeletal clips:
## idle, walk, sprint, crouch_walk, jump (with proper loop modes, grounding & smooth facing).

const WALK_SPEED := 3.2
const CROUCH_SPEED := 1.65
const SPRINT_SPEED := 5.5
const GRAB_MOVE_SPEED := 1.65
const CLIMB_SPEED := 2.4

const GRAVITY := 24.0
const JUMP_VELOCITY := 8.25 # ~1.40u apex height at gravity 24.0
const JUMP_RELEASE_MULT := 0.55
const COYOTE_TIME := 0.13
const JUMP_BUFFER_TIME := 0.15
const LEDGE_HOIST_DURATION := 0.42

const STAND_HEIGHT := 1.0
const CROUCH_HEIGHT := 0.55
const CAPSULE_RADIUS := 0.22

const DEFAULT_CHARACTER_GLB := "res://assets/characters/chotu_front.glb"

@export var character_glb_path: String = DEFAULT_CHARACTER_GLB
@export var model_target_height: float = 1.06
@export var model_yaw_offset_deg: float = 90.0 # chotu_front.glb faces +Z; +90 deg aligns front to +X
@export var turn_lerp_speed: float = 13.0
@export var z_bound_min: float = -0.65
@export var z_bound_max: float = 0.65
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
var _target_visual_yaw: float = 0.0
var _anim_lookup: Dictionary = {}
var _current_logical_anim: String = ""
var _anim_time: float = 0.0
var _squash_y: float = 1.0
var _squash_vel: float = 0.0
var _lean_pitch: float = 0.0
var _bank_roll: float = 0.0
var _last_air_vy: float = 0.0
var _death_tween: Tween = null

var _collision_shape: CollisionShape3D
var _capsule: CapsuleShape3D
var _visual_root: Node3D
var _graybox_visuals: Node3D
var _model_mount: Node3D
var _mounted_model: Node3D
var _anim_player: AnimationPlayer
var _stand_ceiling_ray: RayCast3D
var _ledge_chest_ray: RayCast3D
var _ledge_head_ray: RayCast3D
var _splash_particles: GPUParticles3D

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
	_setup_foot_splash_particles()
	_setup_readability_rim_light()
	_auto_mount_character_glb()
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
	_ledge_chest_ray.target_position = Vector3(0.48, 0.0, 0.0)
	_ledge_chest_ray.collision_mask = (1 << 0) | (1 << 3)
	add_child(_ledge_chest_ray)

	_ledge_head_ray = RayCast3D.new()
	_ledge_head_ray.position = Vector3(0.0, 1.32, 0.0)
	_ledge_head_ray.target_position = Vector3(0.58, 0.0, 0.0)
	_ledge_head_ray.collision_mask = (1 << 0) | (1 << 3)
	add_child(_ledge_head_ray)

func _setup_foot_splash_particles() -> void:
	_splash_particles = GPUParticles3D.new()
	_splash_particles.name = "FootSplashParticles"
	_splash_particles.position = Vector3(0.0, 0.06, 0.0)
	_splash_particles.emitting = false
	_splash_particles.one_shot = true
	_splash_particles.explosiveness = 0.88
	_splash_particles.amount = 14
	_splash_particles.lifetime = 0.38

	var pmat := ParticleProcessMaterial.new()
	pmat.direction = Vector3(0.0, 1.0, 0.0)
	pmat.spread = 52.0
	pmat.initial_velocity_min = 1.2
	pmat.initial_velocity_max = 2.6
	pmat.gravity = Vector3(0.0, -9.8, 0.0)
	pmat.scale_min = 0.03
	pmat.scale_max = 0.07
	pmat.color = Color(0.68, 0.80, 0.94, 0.75)
	_splash_particles.process_material = pmat

	var drop := SphereMesh.new()
	drop.radius = 0.35
	drop.height = 0.7
	var dmat := StandardMaterial3D.new()
	dmat.albedo_color = Color(0.72, 0.85, 0.98, 0.75)
	dmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dmat.roughness = 0.1
	drop.material = dmat
	_splash_particles.draw_pass_1 = drop
	add_child(_splash_particles)

func _setup_readability_rim_light() -> void:
	# Subtle cool-moonlight fill so Chotu's saffron raincoat remains legible in deep alley shadow
	var fill := OmniLight3D.new()
	fill.name = "ChotuReadabilityLight"
	fill.position = Vector3(0.0, 0.95, 0.95)
	fill.light_color = Color(0.62, 0.75, 0.95)
	fill.light_energy = 0.38
	fill.omni_range = 2.6
	fill.omni_attenuation = 1.6
	fill.shadow_enabled = false
	add_child(fill)

func _auto_mount_character_glb() -> void:
	if _model_mount == null:
		return
	if _model_mount.get_child_count() > 0:
		# Model already mounted in scene editor; still ensure PBR fix
		GlbAssetLoader.fix_pbr_materials(_model_mount, 0.56, 0.0, false, 1.0, true, Color.WHITE)
		if _graybox_visuals:
			_graybox_visuals.visible = false
		return
	if ResourceLoader.exists(character_glb_path):
		var mounted := GlbAssetLoader.mount_uniform_grounded(
			_model_mount,
			character_glb_path,
			model_target_height,
			model_yaw_offset_deg,
			Vector3.ZERO,
			{
				"name": "ChotuRig",
				"roughness": 0.56,
				"metallic": 0.0,
				"keep_emissive": false,
				"enable_rim": true,
				"tint": Color(1.0, 0.98, 0.95)
			}
		)
		if mounted != null:
			_mounted_model = mounted
			if _graybox_visuals:
				_graybox_visuals.visible = false

func attach_glb_model(glb_scene: PackedScene) -> void:
	if _model_mount == null or glb_scene == null:
		return
	for child in _model_mount.get_children():
		child.queue_free()
	var inst := glb_scene.instantiate() as Node3D
	if inst == null:
		return
	var aabb := GlbAssetLoader.compute_local_aabb(inst)
	var scale_factor := model_target_height / maxf(aabb.size.y, 0.001)
	var center := aabb.get_center()
	var wrapper := Node3D.new()
	wrapper.name = "ChotuRig"
	wrapper.rotation_degrees = Vector3(0.0, model_yaw_offset_deg, 0.0)
	inst.scale = Vector3.ONE * scale_factor
	inst.position = Vector3(-center.x * scale_factor, -aabb.position.y * scale_factor, -center.z * scale_factor)
	wrapper.add_child(inst)
	GlbAssetLoader.fix_pbr_materials(inst, 0.56, 0.0, false, 1.0, true, Color.WHITE)
	_model_mount.add_child(wrapper)
	_mounted_model = wrapper
	if _graybox_visuals:
		_graybox_visuals.visible = false
	_refresh_animation_player()

func _refresh_animation_player() -> void:
	_anim_lookup.clear()
	if _model_mount:
		_anim_player = _find_animation_player(_model_mount)
	if _anim_player == null:
		_anim_player = get_node_or_null("AnimationPlayer")
	if _anim_player == null:
		return

	# Configure looping & index all clips from chotu_front.glb (idle, walk, sprint, crouch_walk, jump)
	var loop_clips := ["idle", "walk", "sprint", "run", "crouch_walk", "crawl", "crouch_idle", "push", "pull", "climb"]
	var raw_list := _anim_player.get_animation_list()
	for raw_name in raw_list:
		var lower := String(raw_name).to_lower()
		_anim_lookup[lower] = String(raw_name)
		var short_name := lower.get_slice("/", lower.get_slice_count("/") - 1)
		_anim_lookup[short_name] = String(raw_name)
		var anim_res := _anim_player.get_animation(raw_name)
		if anim_res != null:
			if short_name in loop_clips:
				anim_res.loop_mode = Animation.LOOP_LINEAR
			elif short_name == "jump" or short_name == "death" or short_name == "land":
				anim_res.loop_mode = Animation.LOOP_NONE

	_play_anim("idle", 0.05, 1.0)

func _find_animation_player(root: Node) -> AnimationPlayer:
	if root is AnimationPlayer:
		return root as AnimationPlayer
	for c in root.get_children():
		var found := _find_animation_player(c)
		if found:
			return found
	return null

func _resolve_anim(clip_key: String) -> String:
	var k := clip_key.to_lower()
	if _anim_lookup.has(k):
		return String(_anim_lookup[k])
	# Graceful fallbacks for states that map onto our 5 embedded clips
	match k:
		"run":
			if _anim_lookup.has("sprint"):
				return String(_anim_lookup["sprint"])
		"crawl", "crouch", "crouch_idle":
			if _anim_lookup.has("crouch_walk"):
				return String(_anim_lookup["crouch_walk"])
		"push_pull", "push", "pull":
			if _anim_lookup.has("walk"):
				return String(_anim_lookup["walk"])
		"fall":
			if _anim_lookup.has("jump"):
				return String(_anim_lookup["jump"])
		"climb", "climb_idle", "ledge_hoist":
			if _anim_lookup.has("jump"):
				return String(_anim_lookup["jump"])
	return ""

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
	_anim_time += delta
	if is_dead:
		return

	# Smoothly rotate visual root toward facing direction & track turn angular delta for banking
	var prev_yaw := _visual_root.rotation.y if _visual_root else 0.0
	if _visual_root:
		_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, _target_visual_yaw, clampf(turn_lerp_speed * delta, 0.0, 1.0))

	if is_hoisting_ledge:
		_update_secondary_motion(delta, 0.0, 0.0)
		return

	var input_x := Input.get_axis("move_left", "move_right")
	var input_z := Input.get_axis("move_in", "move_out")

	# Update facing when not locked to a grabbed prop
	if absf(input_x) > 0.1 and _grabbed_prop == null:
		facing_sign = 1 if input_x > 0.0 else -1
		_ledge_chest_ray.target_position.x = 0.48 * facing_sign
		_ledge_head_ray.target_position.x = 0.58 * facing_sign
		_target_visual_yaw = 0.0 if facing_sign > 0 else PI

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

	# Interact / Grab / Valve / Cable / Clue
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
		_squash_y = 1.15
		_squash_vel = 0.0
		GullyAudioManager.play_sfx("sfx_chotu_jump_takeoff", global_position, true, 10.0)
		GullyEventBus.noise_emitted.emit(global_position, 0.30, 8.0, &"jump")
		_trigger_splash_burst()
		_play_anim("jump", 0.08, 1.65, true)

	if not is_on_floor():
		_last_air_vy = minf(_last_air_vy, velocity.y)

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
	var yaw_rate := (angle_difference(prev_yaw, _visual_root.rotation.y) / maxf(delta, 0.001)) if _visual_root else 0.0
	_update_secondary_motion(delta, input_x, yaw_rate)

func _process_climbing(delta: float, input_x: float, input_z: float) -> void:
	var climb_y := -input_z # W/Up climbs upward
	velocity = Vector3(input_x * CLIMB_SPEED * 0.65, climb_y * CLIMB_SPEED, 0.0)
	move_and_slide()
	_play_anim("climb", 0.12, 1.0 if velocity.length() > 0.15 else 0.0)
	_update_secondary_motion(delta, input_x, 0.0)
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
				# Face the crate cleanly
				var crate_dir := 1 if (_grabbed_prop.global_position.x >= global_position.x) else -1
				facing_sign = crate_dir
				_target_visual_yaw = 0.0 if facing_sign > 0 else PI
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
		_play_anim("jump", 0.08, 1.3, true)
		var target_pos := global_position + Vector3(0.62 * facing_sign, 0.92, 0.0)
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

func _trigger_splash_burst() -> void:
	if _splash_particles:
		_splash_particles.restart()
		_splash_particles.emitting = true

func _emit_footstep() -> void:
	var noise := 0.20
	var sfx_id := "sfx_chotu_step_wet_cobble_walk"
	if is_in_puddle:
		if is_sprinting:
			sfx_id = "sfx_puddle_splash_step_sprint"
			noise = 0.95
			_trigger_splash_burst()
		elif is_crouching:
			sfx_id = "sfx_chotu_step_wet_cobble_crouch"
			noise = 0.08
		else:
			sfx_id = "sfx_puddle_splash_step_walk"
			noise = 0.35
			_trigger_splash_burst()
	elif floor_surface_tag == &"mossy_stone":
		sfx_id = "sfx_chotu_step_mossy_stone"
		noise = 0.18
	elif is_crouching:
		sfx_id = "sfx_chotu_step_wet_cobble_crouch"
		noise = 0.05
	elif is_sprinting:
		sfx_id = "sfx_chotu_step_wet_cobble_sprint"
		noise = 0.85
		_trigger_splash_burst()

	GullyAudioManager.play_sfx(sfx_id, global_position, true, 12.0)
	GullyEventBus.noise_emitted.emit(global_position, noise, 6.0 + noise * 12.0, &"footstep")

func _on_landed() -> void:
	var impact := clampf(absf(_last_air_vy) / 14.0, 0.15, 1.0)
	_last_air_vy = 0.0
	_squash_y = lerpf(0.88, 0.74, impact)
	_squash_vel = 0.0
	GullyAudioManager.play_sfx("sfx_chotu_land_wet_stone", global_position, true, 12.0)
	GullyEventBus.noise_emitted.emit(global_position, 0.35 + impact * 0.28, 8.0 + impact * 4.0, &"land")
	GullyEventBus.camera_trauma_requested.emit(0.04 + impact * 0.08, global_position)
	_trigger_splash_burst()
	_current_logical_anim = ""

func _update_secondary_motion(delta: float, input_x: float, yaw_rate: float) -> void:
	if _model_mount == null:
		return

	# Critically damped spring back to 1.0 for squash & stretch
	var spring_k := 135.0
	var damp := 17.5
	var force := (1.0 - _squash_y) * spring_k - _squash_vel * damp
	_squash_vel += force * delta
	_squash_y = clampf(_squash_y + _squash_vel * delta, 0.70, 1.24)

	# Target forward pitch (in _visual_root local frame, -Z rotation leans head toward +X forward)
	var target_lean := 0.0
	var target_bank := clampf(-yaw_rate * 0.025, -0.18, 0.18)
	var bob_y := 0.0
	var breath_scale := 1.0

	if is_climbing:
		var climb_moving := velocity.length() > 0.15
		target_lean = -0.12
		target_bank = sin(_anim_time * 7.5) * (0.09 if climb_moving else 0.015)
		bob_y = sin(_anim_time * 15.0) * (0.025 if climb_moving else 0.0)
	elif is_hoisting_ledge:
		target_lean = -0.22
	elif not is_on_floor():
		target_lean = clampf(-velocity.y * 0.022, -0.16, 0.14)
	elif _grabbed_prop != null:
		var push_dir := input_x * float(facing_sign)
		if push_dir > 0.08:
			target_lean = -0.22 # Leaning hard into crate while pushing
		elif push_dir < -0.08:
			target_lean = 0.16 # Bracing back while pulling crate
		else:
			target_lean = -0.06
	elif is_crouching:
		if absf(velocity.x) > 0.2:
			target_lean = -0.10
			bob_y = absf(sin(_anim_time * 8.0)) * 0.018
		else:
			# Subtle tense breathing while tucked in shadow or crawlspace
			target_lean = -0.04
			breath_scale = 1.0 + sin(_anim_time * 3.1) * 0.018
	elif is_sprinting:
		target_lean = -0.17
		bob_y = absf(sin(_anim_time * 13.5)) * 0.024
	elif absf(velocity.x) > 0.22:
		target_lean = -0.06
		bob_y = absf(sin(_anim_time * 9.0)) * 0.014
	else:
		breath_scale = 1.0 + sin(_anim_time * 2.1) * 0.010

	_lean_pitch = lerpf(_lean_pitch, target_lean, clampf(delta * 10.5, 0.0, 1.0))
	_bank_roll = lerpf(_bank_roll, target_bank, clampf(delta * 11.0, 0.0, 1.0))

	var final_sy := _squash_y * breath_scale
	var final_sxz := 1.0 / sqrt(maxf(_squash_y, 0.5))
	_model_mount.scale = Vector3(final_sxz, final_sy, final_sxz)
	_model_mount.position.y = bob_y
	_model_mount.rotation = Vector3(_bank_roll, 0.0, _lean_pitch)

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
	if _anim_player == null:
		return

	if not is_on_floor():
		if _current_logical_anim != "jump":
			_play_anim("jump", 0.08, 1.55, true)
		elif velocity.y < -1.5:
			# Hold graceful falling apex silhouette
			_anim_player.speed_scale = 0.75
		return

	var horiz_speed := Vector2(velocity.x, velocity.z).length()
	var moving := horiz_speed > 0.22

	if _grabbed_prop != null:
		if moving:
			_play_anim("walk", 0.14, 0.72)
		else:
			_play_anim("idle", 0.16, 0.85)
		return

	if is_crouching:
		if moving:
			var crouch_rate := clampf(horiz_speed / CROUCH_SPEED, 0.72, 1.32)
			_play_anim("crouch_walk", 0.14, crouch_rate)
		else:
			# Keep Chotu physically tucked in crouch pose instead of snapping upright to idle
			if _current_logical_anim != "crouch_hold":
				var resolved := _resolve_anim("crouch_walk")
				if not resolved.is_empty():
					if _anim_player.current_animation != resolved:
						_anim_player.play(resolved, 0.14)
						_anim_player.seek(0.18, true)
					_anim_player.speed_scale = 0.0
					_current_logical_anim = "crouch_hold"
	elif is_sprinting:
		var sprint_rate := clampf(horiz_speed / SPRINT_SPEED, 0.92, 1.38)
		_play_anim("sprint", 0.10, sprint_rate)
	elif moving:
		var walk_rate := clampf(horiz_speed / WALK_SPEED, 0.75, 1.32)
		_play_anim("walk", 0.12, walk_rate)
	else:
		_play_anim("idle", 0.18, 1.0)

func _play_anim(logical_name: String, blend: float = 0.12, speed_scale: float = 1.0, force_restart: bool = false) -> void:
	if _anim_player == null:
		return
	var resolved := _resolve_anim(logical_name)
	if resolved.is_empty():
		return
	if force_restart or _current_logical_anim != logical_name or _anim_player.current_animation != resolved:
		_anim_player.play(resolved, blend)
		if force_restart:
			_anim_player.seek(0.0, true)
		_current_logical_anim = logical_name
	_anim_player.speed_scale = speed_scale

func _on_player_died(_cause: StringName, killer_pos: Vector3) -> void:
	is_dead = true
	_release_grab()
	velocity = Vector3.ZERO
	if _anim_player:
		_anim_player.speed_scale = 0.22
	if _death_tween and _death_tween.is_running():
		_death_tween.kill()
	if _visual_root:
		var away_dir := -facing_sign
		if killer_pos != Vector3.ZERO and absf(killer_pos.x - global_position.x) > 0.05:
			away_dir = 1 if (global_position.x >= killer_pos.x) else -1
		_death_tween = create_tween().set_ignore_time_scale(true).set_parallel(true)
		_death_tween.tween_property(_visual_root, "rotation_degrees:z", -78.0 * float(away_dir), 0.95).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_death_tween.tween_property(_visual_root, "position:y", -0.14, 0.95).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		if _model_mount:
			_death_tween.tween_property(_model_mount, "rotation", Vector3(0.18, 0.0, 0.0), 0.85).set_trans(Tween.TRANS_SINE)

func reset_after_respawn(spawn_pos: Vector3) -> void:
	if _death_tween and _death_tween.is_running():
		_death_tween.kill()
	global_position = spawn_pos
	velocity = Vector3.ZERO
	is_dead = false
	is_hoisting_ledge = false
	is_climbing = false
	is_crouching = false
	_crawlspace_count = 0
	is_in_crawlspace = false
	_last_air_vy = 0.0
	_squash_y = 1.0
	_squash_vel = 0.0
	_lean_pitch = 0.0
	_bank_roll = 0.0
	_apply_crouch_capsule(false)
	_active_cable = null
	_release_grab()
	if _visual_root:
		_visual_root.rotation_degrees.z = 0.0
		_visual_root.position = Vector3.ZERO
	if _model_mount:
		_model_mount.position = Vector3.ZERO
		_model_mount.rotation = Vector3.ZERO
		_model_mount.scale = Vector3.ONE
	_current_logical_anim = ""
	_play_anim("idle", 0.08, 1.0, true)
