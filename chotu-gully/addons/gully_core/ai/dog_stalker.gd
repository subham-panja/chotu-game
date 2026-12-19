class_name DogStalker
extends CharacterBody3D
## Feral Indian Street Dog — 7-State FSM (SLEEPING, CURIOUS, ALERTED, STALKING, HUNTING, RECOVERING, DEVOURING).
## Mounts res://assets/enemies/dog_stalker_front.glb and drives all 5 embedded animations (idle, walk, sneak, run, attack).
## Supports Demo-3 street-side sleeping night hound stealth (crouch quietly past, or wake & get chased/devoured),
## full 3D X/Z stalking in courtyards, and monsoon breath/shake/splash VFX.

enum DogState { SLEEPING, CURIOUS, ALERTED, STALKING, HUNTING, RECOVERING, DEVOURING }

@export var hearing_radius: float = 14.0
@export var vision_range: float = 8.4
@export var walk_speed: float = 1.72
@export var chase_speed: float = 2.55
@export var patrol_min_x: float = 140.0
@export var patrol_max_x: float = 205.0
@export var patrol_min_z: float = -1.6
@export var patrol_max_z: float = 1.6
@export var start_sleeping: bool = true
@export var street_side_sleeper: bool = true
@export var crouch_wake_dist_lit: float = 1.05
@export var crouch_wake_dist_dark: float = 0.72
@export var walk_wake_dist_lit: float = 2.45
@export var walk_wake_dist_dark: float = 1.85
@export var sprint_wake_dist: float = 6.50
@export var ambient_only: bool = false
@export var glb_model_path: String = "res://assets/enemies/dog_stalker_front.glb"

var state: DogState = DogState.SLEEPING
var _anchor_pos: Vector3
var _target_pos: Vector3 = Vector3.ZERO
var _state_timer: float = 0.0
var _lost_sight_timer: float = 0.0
var _decoy_focus_timer: float = 0.0
var _stir_cooldown: float = 0.0
var _devour_timer: float = 0.0
var _caught_player: Node3D = null
var _step_acc: float = 0.0
var _motion_time: float = 0.0
var _facing_dir: Vector3 = Vector3(-0.82, 0.0, 0.57)
var _target_yaw: float = PI
var _ambient_dir: float = 1.0
var _yard_light: Light3D = null
var _anim_player: AnimationPlayer
var _anim_lookup: Dictionary = {}
var _current_clip: String = ""
var _visual_root: Node3D
var _graybox_root: Node3D
var _mounted_model: Node3D
var _eye_light: OmniLight3D
var _kill_zone: Area3D
var _body_col: CollisionShape3D
var _breath_vfx: GPUParticles3D
var _wet_shake_vfx: GPUParticles3D
var _paw_splash_vfx: GPUParticles3D

func set_yard_floodlight(light_node: Light3D) -> void:
	_yard_light = light_node

func get_jaw_world_position() -> Vector3:
	if _visual_root != null:
		return _visual_root.to_global(Vector3(0.47, 0.35, 0.0))
	return global_position + Vector3(_facing_dir.x * 0.47, 0.35, _facing_dir.z * 0.47)

func _ready() -> void:
	if not ambient_only:
		add_to_group("enemy")
	_anchor_pos = global_position
	_target_pos = global_position
	state = DogState.SLEEPING if start_sleeping else DogState.STALKING
	if start_sleeping and street_side_sleeper:
		_face_dir(Vector3(-0.82, 0.0, 0.57).normalized())
	else:
		_face_dir(Vector3(-1.0, 0.0, 0.0))
	collision_layer = 1 << 2 # Layer 3: Enemy
	collision_mask = (1 << 0) | (1 << 3) # World + Interactable crates
	floor_max_angle = deg_to_rad(50.0)
	floor_snap_length = 0.20
	safe_margin = 0.015

	_body_col = get_node_or_null("CollisionShape3D") as CollisionShape3D
	_visual_root = get_node_or_null("VisualRoot")
	_graybox_root = get_node_or_null("VisualRoot/GrayboxVisuals")
	_mount_glb_if_present()
	_setup_eye_readability()
	_setup_dog_vfx()
	_setup_animations()
	_kill_zone = get_node_or_null("KillZone")
	if _kill_zone:
		if ambient_only:
			_kill_zone.monitoring = false
		else:
			_kill_zone.body_entered.connect(_on_kill_entered)

	if not ambient_only:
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
	# Scaled to canonical 0.80m tall (realistic intimidating street hound beside 0.90m Chotu!)
	_mounted_model = GlbAssetLoader.mount_uniform_grounded(mount, glb_model_path, 0.80, 90.0, Vector3.ZERO, {
		"name": "DogGlbModel",
		"roughness": 0.68,
		"enable_rim": true,
		"tint": Color(0.95, 0.92, 0.88),
	})
	if _mounted_model != null and _graybox_root:
		_graybox_root.visible = false

	# Grounded contact shadow beneath paws
	var sh := MeshInstance3D.new()
	sh.name = "DogContactShadow"
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.32
	cyl.bottom_radius = 0.39
	cyl.height = 0.012
	cyl.radial_segments = 16
	sh.mesh = cyl
	sh.position = Vector3(0.0, 0.008, 0.0)
	sh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var smat := StandardMaterial3D.new()
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.albedo_color = Color(0.02, 0.02, 0.04, 0.62)
	smat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	sh.material_override = smat
	_visual_root.add_child(sh)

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
	_eye_light.position = Vector3(0.54, 0.56, 0.0)
	_eye_light.light_color = Color(1.0, 0.52, 0.14)
	_eye_light.light_energy = 0.0
	_eye_light.omni_range = 2.0
	_visual_root.add_child(_eye_light)

func _setup_dog_vfx() -> void:
	if _visual_root == null:
		return

	# 1. Cold monsoon breath vapor from dog snout
	_breath_vfx = GPUParticles3D.new()
	_breath_vfx.name = "VFX_DogBreathVapor"
	_breath_vfx.position = Vector3(0.60, 0.48, 0.0)
	_breath_vfx.amount = 10
	_breath_vfx.lifetime = 0.85
	_breath_vfx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var b_pm := ParticleProcessMaterial.new()
	b_pm.direction = Vector3(0.7, 0.45, 0.0)
	b_pm.spread = 22.0
	b_pm.initial_velocity_min = 0.25
	b_pm.initial_velocity_max = 0.55
	b_pm.gravity = Vector3(0.0, 0.35, 0.0)
	b_pm.scale_min = 0.12
	b_pm.scale_max = 0.24
	b_pm.color = Color(0.84, 0.90, 0.96, 0.32)
	_breath_vfx.process_material = b_pm
	var b_qm := QuadMesh.new()
	b_qm.size = Vector2(0.22, 0.22)
	if ResourceLoader.exists("res://game/assets/vfx/steam_plume_soft.gdshader"):
		var sm := ShaderMaterial.new()
		sm.shader = load("res://game/assets/vfx/steam_plume_soft.gdshader")
		sm.set_shader_parameter("steam_color", Color(0.82, 0.90, 0.96, 0.36))
		b_qm.material = sm
	_breath_vfx.draw_pass_1 = b_qm
	_visual_root.add_child(_breath_vfx)

	# 2. Wet fur shake burst when waking up / alerting
	_wet_shake_vfx = GPUParticles3D.new()
	_wet_shake_vfx.name = "VFX_DogWetShake"
	_wet_shake_vfx.position = Vector3(0.0, 0.30, 0.0)
	_wet_shake_vfx.amount = 24
	_wet_shake_vfx.lifetime = 0.45
	_wet_shake_vfx.one_shot = true
	_wet_shake_vfx.explosiveness = 0.9
	_wet_shake_vfx.emitting = false
	_wet_shake_vfx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var s_pm := ParticleProcessMaterial.new()
	s_pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	s_pm.emission_box_extents = Vector3(0.45, 0.22, 0.22)
	s_pm.direction = Vector3(0.0, 0.8, 0.0)
	s_pm.spread = 85.0
	s_pm.initial_velocity_min = 1.6
	s_pm.initial_velocity_max = 3.2
	s_pm.gravity = Vector3(0.0, -10.0, 0.0)
	s_pm.scale_min = 0.55
	s_pm.scale_max = 1.10
	s_pm.color = Color(0.78, 0.90, 1.0, 0.72)
	_wet_shake_vfx.process_material = s_pm
	var s_qm := QuadMesh.new()
	s_qm.size = Vector2(0.042, 0.042)
	if ResourceLoader.exists("res://game/assets/vfx/soft_droplet_particle.gdshader"):
		var s_sh := ShaderMaterial.new()
		s_sh.shader = load("res://game/assets/vfx/soft_droplet_particle.gdshader")
		s_sh.set_shader_parameter("tint_color", Vector3(0.74, 0.86, 0.96))
		s_sh.set_shader_parameter("opacity", 0.68)
		s_sh.set_shader_parameter("softness", 2.6)
		s_sh.set_shader_parameter("hot_core", 0.20)
		s_qm.material = s_sh
	else:
		var s_mat := StandardMaterial3D.new()
		s_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		s_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		s_mat.albedo_color = Color(0.76, 0.88, 1.0, 0.72)
		s_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		s_qm.material = s_mat
	_wet_shake_vfx.draw_pass_1 = s_qm
	_visual_root.add_child(_wet_shake_vfx)

	# 3. Paw rain splash while trotting/chasing
	_paw_splash_vfx = GPUParticles3D.new()
	_paw_splash_vfx.name = "VFX_DogPawSplash"
	_paw_splash_vfx.position = Vector3(0.0, 0.06, 0.0)
	_paw_splash_vfx.amount = 10
	_paw_splash_vfx.lifetime = 0.28
	_paw_splash_vfx.one_shot = true
	_paw_splash_vfx.explosiveness = 0.88
	_paw_splash_vfx.emitting = false
	_paw_splash_vfx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var p_pm := ParticleProcessMaterial.new()
	p_pm.direction = Vector3(0.0, 1.0, 0.0)
	p_pm.spread = 54.0
	p_pm.initial_velocity_min = 1.0
	p_pm.initial_velocity_max = 2.2
	p_pm.gravity = Vector3(0.0, -9.8, 0.0)
	p_pm.scale_min = 0.50
	p_pm.scale_max = 0.95
	_paw_splash_vfx.process_material = p_pm
	_paw_splash_vfx.draw_pass_1 = s_qm
	add_child(_paw_splash_vfx)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= 24.0 * delta

	var player := _get_player()
	if ambient_only:
		_process_ambient_dog(player, delta)
		move_and_slide()
		_update_visual_posture(delta)
		return

	if player == null:
		return

	_decoy_focus_timer = maxf(0.0, _decoy_focus_timer - delta)
	_stir_cooldown = maxf(0.0, _stir_cooldown - delta)
	var dist := global_position.distance_to(player.global_position)
	var pressure := clampf(1.0 - (dist / 18.0), 0.0, 1.0)
	if state == DogState.SLEEPING:
		pressure *= 0.32
	elif state == DogState.HUNTING or state == DogState.DEVOURING:
		pressure = 1.0
	GullyChaosDirector.register_predator_pressure(get_instance_id(), pressure)

	var can_see := _can_see_player(player, dist)

	match state:
		DogState.SLEEPING:
			velocity.x = move_toward(velocity.x, 0.0, 8.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, 8.0 * delta)
			_play_anim("idle", 0.28, 0.36)
			var is_dark := _is_yard_dark()
			var wake_dist := walk_wake_dist_dark if is_dark else walk_wake_dist_lit
			var in_cover := false
			var is_crouching := false
			var is_moving := false
			if player is ChotuController25D:
				var ch := player as ChotuController25D
				in_cover = ch.is_in_crawlspace or ch.is_hidden_in_spot or ch.is_dead
				is_crouching = ch.is_crouching
				is_moving = Vector2(ch.velocity.x, ch.velocity.z).length() > 0.14
				if ch.is_crouching:
					wake_dist = crouch_wake_dist_dark if is_dark else crouch_wake_dist_lit
				elif ch.is_sprinting:
					wake_dist = sprint_wake_dist
			if not in_cover:
				# Drowsy stir warning when sneaking close while crouched (tense audio cue without unfair wake!)
				if is_crouching and is_moving and dist < 2.65 and dist >= wake_dist and _stir_cooldown <= 0.0:
					_stir_cooldown = 3.2
					GullyAudioManager.play_sfx("sfx_dog_stalker_growl_alert_oneshot", global_position, true, 12.0)
				if dist < wake_dist and (is_moving or not is_crouching):
					_enter_alerted(player.global_position)
		DogState.CURIOUS:
			_move_toward_pos(_target_pos, walk_speed, delta)
			var hspd := Vector2(velocity.x, velocity.z).length()
			if hspd > 0.16:
				_play_anim("walk", 0.18, clampf(hspd / 1.48, 0.58, 1.18))
			else:
				_play_anim("idle", 0.22, 0.85)
			if can_see:
				_enter_alerted(player.global_position)
			elif _horiz_dist(global_position, _target_pos) < 0.95:
				_state_timer -= delta
				velocity.x = move_toward(velocity.x, 0.0, 7.5 * delta)
				velocity.z = move_toward(velocity.z, 0.0, 7.5 * delta)
				_play_anim("idle", 0.22, 0.95)
				if _state_timer <= 0.0:
					state = DogState.RECOVERING
		DogState.ALERTED:
			velocity.x = move_toward(velocity.x, 0.0, 10.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, 10.0 * delta)
			_face_target(player.global_position)
			_play_anim("attack", 0.14, 0.72)
			_state_timer -= delta
			if _state_timer <= 0.0:
				state = DogState.HUNTING if can_see else DogState.STALKING
		DogState.STALKING:
			# Active prowling territory patrol when awake so Stage 02's street dog hunts & paces realistically!
			if not start_sleeping and patrol_max_x > patrol_min_x + 1.0:
				if _state_timer > 0.0:
					_state_timer -= delta
					velocity.x = move_toward(velocity.x, 0.0, 7.5 * delta)
					velocity.z = move_toward(velocity.z, 0.0, 7.5 * delta)
					_play_anim("idle", 0.22, 0.90)
				else:
					var goal_x := patrol_max_x if _ambient_dir > 0.0 else patrol_min_x
					_target_pos = Vector3(goal_x, global_position.y, _anchor_pos.z)
					_move_toward_pos(_target_pos, walk_speed * 1.05, delta)
					var hspd_patrol := Vector2(velocity.x, velocity.z).length()
					if hspd_patrol > 0.16:
						_play_anim("sneak", 0.18, clampf(hspd_patrol / 1.56, 0.62, 1.18))
					else:
						_play_anim("idle", 0.22, 0.85)
					if absf(global_position.x - goal_x) < 0.75:
						_ambient_dir = -_ambient_dir
						_state_timer = 1.45
			else:
				_move_toward_pos(_target_pos, walk_speed * 1.18, delta)
				var hspd_stalk := Vector2(velocity.x, velocity.z).length()
				if hspd_stalk > 0.16:
					_play_anim("sneak", 0.18, clampf(hspd_stalk / 1.56, 0.60, 1.20))
				else:
					_play_anim("idle", 0.22, 0.85)
				if _horiz_dist(global_position, _target_pos) < 1.0:
					_lost_sight_timer += delta
					if _lost_sight_timer >= 3.2:
						state = DogState.RECOVERING
			if can_see:
				state = DogState.HUNTING
				GullyAudioManager.play_sfx("sfx_dog_stalker_bark_aggro_oneshot", global_position, true, 20.0)
		DogState.HUNTING:
			if can_see:
				_target_pos = player.global_position
				_lost_sight_timer = 0.0
			else:
				_lost_sight_timer += delta
			_move_toward_pos(_target_pos, chase_speed, delta)
			var hspd_hunt := Vector2(velocity.x, velocity.z).length()
			if hspd_hunt > 0.22:
				var run_rate := clampf(hspd_hunt / 3.95, 0.72, 1.24)
				_play_anim("run", 0.12, run_rate)
			else:
				_play_anim("idle", 0.18, 0.92)
			if _lost_sight_timer >= 2.4:
				state = DogState.RECOVERING
		DogState.RECOVERING:
			_move_toward_pos(_anchor_pos, walk_speed, delta)
			var hspd_rec := Vector2(velocity.x, velocity.z).length()
			if hspd_rec > 0.16:
				_play_anim("walk", 0.20, clampf(hspd_rec / 1.48, 0.58, 1.15))
			else:
				_play_anim("idle", 0.24, 0.85)
			if can_see:
				_enter_alerted(player.global_position)
			elif _horiz_dist(global_position, _anchor_pos) < 0.75:
				state = DogState.SLEEPING if start_sleeping else DogState.STALKING
				_state_timer = 0.9
				velocity.x = move_toward(velocity.x, 0.0, 8.0 * delta)
				velocity.z = move_toward(velocity.z, 0.0, 8.0 * delta)
				if start_sleeping:
					if street_side_sleeper:
						_face_dir(Vector3(-0.82, 0.0, 0.57).normalized())
					else:
						_face_dir(Vector3(-1.0, 0.0, 0.0))
		DogState.DEVOURING:
			# Animated jaw-grab & maul sequence when the night hound catches Chotu!
			velocity.x = move_toward(velocity.x, 0.0, 12.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, 12.0 * delta)
			_devour_timer += delta
			var p := clampf(_devour_timer / 0.85, 0.0, 1.0)
			_play_anim("attack", 0.06, 1.45)
			if _caught_player != null and is_instance_valid(_caught_player):
				var shake := sin(_devour_timer * 28.0)
				if p < 0.52:
					# Beat 1: Jaws clamp & violently shake Chotu off the cobbles
					var jaw := get_jaw_world_position()
					_caught_player.global_position = jaw + Vector3(0.0, -0.18 + absf(shake) * 0.06, shake * 0.12)
					_caught_player.rotation_degrees.z = shake * 36.0
				else:
					# Beat 2: Hound pins Chotu down onto wet cobbles and hunches forward devouring
					var pin := global_position + Vector3(_facing_dir.x * 0.62, 0.06, _facing_dir.z * 0.62)
					_caught_player.global_position = _caught_player.global_position.lerp(pin, clampf(delta * 14.0, 0.0, 1.0))
					_caught_player.rotation_degrees.z = lerpf(_caught_player.rotation_degrees.z, 82.0, clampf(delta * 10.0, 0.0, 1.0))
			if p >= 1.0:
				GullyEventBus.camera_trauma_requested.emit(0.28, global_position)
				GullyEventBus.player_died.emit(&"dog_bite", global_position)
				_caught_player = null
				state = DogState.RECOVERING
				_state_timer = 1.2

	move_and_slide()
	_update_visual_posture(delta)
	var move_spd := Vector2(velocity.x, velocity.z).length()
	if move_spd > 0.35:
		_step_acc += move_spd * delta
		if _step_acc >= 1.35:
			_step_acc = 0.0
			GullyAudioManager.play_sfx("sfx_dog_stalker_paw_steps", global_position, true, 16.0)
			if _paw_splash_vfx:
				_paw_splash_vfx.restart()
				_paw_splash_vfx.emitting = true
			GullyEventBus.foot_ripple_requested.emit(global_position, 0.72)

func _process_ambient_dog(player: Node3D, delta: float) -> void:
	if start_sleeping:
		velocity.x = move_toward(velocity.x, 0.0, 7.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 7.0 * delta)
		_play_anim("idle", 0.28, 0.48)
		if player and global_position.distance_to(player.global_position) < 6.0:
			_face_target(player.global_position)
		return
	var goal_x := patrol_max_x if _ambient_dir > 0.0 else patrol_min_x
	if absf(global_position.x - goal_x) < 0.6:
		_ambient_dir = -_ambient_dir
		_state_timer = 1.9
	if _state_timer > 0.0:
		_state_timer -= delta
		velocity.x = move_toward(velocity.x, 0.0, 6.5 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 6.5 * delta)
		_play_anim("idle", 0.24, 0.85)
	else:
		_move_toward_pos(Vector3(goal_x, global_position.y, _anchor_pos.z), walk_speed * 0.74, delta)
		var amb_spd := Vector2(velocity.x, velocity.z).length()
		if amb_spd > 0.16:
			_play_anim("walk", 0.20, clampf(amb_spd / 1.48, 0.56, 1.08))
		else:
			_play_anim("idle", 0.22, 0.85)
		_step_acc += absf(velocity.x) * delta
		if _step_acc >= 1.55:
			_step_acc = 0.0
			if _paw_splash_vfx:
				_paw_splash_vfx.restart()
				_paw_splash_vfx.emitting = true

func _update_visual_posture(delta: float) -> void:
	_motion_time += delta
	var yaw_err := 0.0
	if _visual_root:
		yaw_err = angle_difference(_visual_root.rotation.y, _target_yaw)
		_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, _target_yaw, clampf(delta * 6.8, 0.0, 1.0))
		if _body_col:
			_body_col.rotation.y = _visual_root.rotation.y
		if _kill_zone:
			_kill_zone.rotation.y = _visual_root.rotation.y

	var eye_col := Color(0.95, 0.62, 0.16)
	var eye_energy := 0.0
	var crouch_scale_y := 1.0
	var pitch_deg := 0.0
	var sleep_roll_deg := 0.0
	var hspd := Vector2(velocity.x, velocity.z).length()
	var gait_bob := sin(_motion_time * (9.5 if state == DogState.HUNTING else 5.8)) * clampf(hspd * 0.65, 0.0, 1.8)
	var bank_deg := clampf(-yaw_err * 9.0 * clampf(hspd / 2.2, 0.0, 1.0), -6.5, 6.5)

	if ambient_only:
		crouch_scale_y = (0.60 + sin(_motion_time * 1.6) * 0.024) if start_sleeping else 1.0
		eye_energy = 0.06
	else:
		match state:
			DogState.SLEEPING:
				# Curled low on the roadside curb at night with slow rhythmic breathing heave
				if street_side_sleeper:
					crouch_scale_y = 0.56 + sin(_motion_time * 1.55) * 0.024
					pitch_deg = 8.5 + sin(_motion_time * 1.55) * 1.4
					sleep_roll_deg = 12.0
				else:
					crouch_scale_y = 0.76 + sin(_motion_time * 1.8) * 0.022
				eye_energy = 0.0
			DogState.CURIOUS, DogState.RECOVERING:
				eye_col = Color(1.0, 0.72, 0.24)
				eye_energy = 0.28
			DogState.STALKING:
				crouch_scale_y = 0.91
				eye_col = Color(1.0, 0.48, 0.16)
				eye_energy = 0.44
			DogState.ALERTED, DogState.HUNTING:
				pitch_deg = -3.4 if state == DogState.HUNTING else 2.6
				eye_col = Color(1.0, 0.24, 0.14)
				eye_energy = 0.75
			DogState.DEVOURING:
				var maul_shake := sin(_motion_time * 28.0)
				crouch_scale_y = 0.86 + absf(maul_shake) * 0.06
				pitch_deg = 14.0 + maul_shake * 6.5
				sleep_roll_deg = maul_shake * 14.0
				eye_col = Color(1.0, 0.16, 0.08)
				eye_energy = 0.95

	if _mounted_model:
		_mounted_model.scale.y = lerpf(_mounted_model.scale.y, crouch_scale_y, clampf(delta * 6.5, 0.0, 1.0))
		_mounted_model.rotation_degrees.z = lerpf(_mounted_model.rotation_degrees.z, pitch_deg + gait_bob, clampf(delta * 7.5, 0.0, 1.0))
		_mounted_model.rotation_degrees.x = lerpf(_mounted_model.rotation_degrees.x, bank_deg + sleep_roll_deg, clampf(delta * 6.5, 0.0, 1.0))
	if _eye_light:
		_eye_light.light_color = eye_col
		_eye_light.light_energy = lerpf(_eye_light.light_energy, eye_energy, clampf(delta * 10.0, 0.0, 1.0))
	if _breath_vfx:
		_breath_vfx.emitting = (state != DogState.SLEEPING) or (sin(_motion_time * 1.4) > 0.35)

func _is_yard_dark() -> bool:
	return _yard_light != null and is_instance_valid(_yard_light) and not _yard_light.visible

func _can_see_player(player: Node3D, dist: float) -> bool:
	var is_dark := _is_yard_dark()
	var eff_range := vision_range * (0.50 if is_dark else 1.0)
	if dist > eff_range:
		return false

	var crouching := false
	var sprinting := false
	if player is ChotuController25D:
		var chotu := player as ChotuController25D
		if chotu.is_in_crawlspace or chotu.is_hidden_in_spot:
			return false
		crouching = chotu.is_crouching
		sprinting = chotu.is_sprinting

	# Real directional vision cone: hound cannot spot Chotu behind its back unless he walks right into its flanks!
	var to_p := Vector3(player.global_position.x - global_position.x, 0.0, player.global_position.z - global_position.z)
	var cos_ang := 1.0
	if to_p.length_squared() > 0.001:
		cos_ang = _facing_dir.normalized().dot(to_p.normalized())

	# While lured by a thrown decoy, stay focused on the decoy unless Chotu steps right in front of its nose or sprints nearby
	if _decoy_focus_timer > 0.0:
		if sprinting and dist < 3.0:
			_decoy_focus_timer = 0.0
		elif cos_ang > 0.35 and dist < 2.1:
			_decoy_focus_timer = 0.0
		else:
			return false

	if cos_ang < 0.10:
		# Behind the dog's line of sight — crouching stealth passes safely behind its back!
		if crouching or dist > 1.25:
			return false
	else:
		# Forward vision cone: darkness from cutting the meter box power halves crouch detection range!
		if crouching and GullyChaosDirector.lightning_timer <= 0.0:
			var crouch_sight := 1.95 if is_dark else 3.25
			if dist > crouch_sight:
				return false

	# Solid world line-of-sight check so the hound never sees through crates or walls
	var world := get_world_3d()
	if dist > 1.6 and world != null and world.direct_space_state != null:
		var eye_pos := global_position + Vector3(0.0, 0.82, 0.0)
		var target_eye := player.global_position + Vector3(0.0, 0.36, 0.0)
		var q := PhysicsRayQueryParameters3D.create(eye_pos, target_eye, 1 << 0)
		q.exclude = [get_rid()]
		var hit := world.direct_space_state.intersect_ray(q)
		if not hit.is_empty():
			return false

	return true

func _move_toward_pos(tpos: Vector3, spd: float, delta: float) -> void:
	var clamped_x := clampf(tpos.x, patrol_min_x, patrol_max_x)
	var clamped_z := clampf(tpos.z, patrol_min_z, patrol_max_z)
	var diff := Vector3(clamped_x - global_position.x, 0.0, clamped_z - global_position.z)
	var dist := diff.length()
	if dist < 0.25:
		velocity.x = move_toward(velocity.x, 0.0, 8.5 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 8.5 * delta)
		return
	var dir := diff / dist
	_face_dir(dir)
	# Ease naturally into target & smoothly accelerate so paws never slide or snap
	var approach := clampf(dist / 0.85, 0.35, 1.0)
	var accel := 9.2 if state == DogState.HUNTING else 5.8
	velocity.x = move_toward(velocity.x, dir.x * spd * approach, accel * delta)
	velocity.z = move_toward(velocity.z, dir.z * spd * approach, accel * delta)

func _face_target(tpos: Vector3) -> void:
	var diff := Vector3(tpos.x - global_position.x, 0.0, tpos.z - global_position.z)
	if diff.length_squared() > 0.001:
		_face_dir(diff.normalized())

func _face_dir(dir: Vector3) -> void:
	_facing_dir = dir
	_target_yaw = atan2(-dir.z, dir.x)

func _horiz_dist(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()

func _enter_alerted(tpos: Vector3) -> void:
	var was_sleeping := (state == DogState.SLEEPING)
	state = DogState.ALERTED
	_target_pos = tpos
	_state_timer = 0.72
	_lost_sight_timer = 0.0
	GullyAudioManager.play_sfx("sfx_dog_stalker_growl_alert_oneshot", global_position, true, 20.0)
	GullyEventBus.camera_trauma_requested.emit(0.14, global_position)
	if was_sleeping and _wet_shake_vfx:
		_wet_shake_vfx.restart()
		_wet_shake_vfx.emitting = true

func _on_noise_emitted(world_pos: Vector3, intensity: float, radius: float, tag: StringName) -> void:
	if ambient_only:
		return
	var eff := GullyChaosDirector.get_effective_noise(intensity)
	var dist := global_position.distance_to(world_pos)
	if dist > maxf(hearing_radius, radius):
		return
	# Thrown kulhads, brass lotas, or bricks strongly lure the hound away from Chotu to investigate!
	var is_decoy := (tag == &"decoy_clang" or tag == &"decoy_shatter" or tag == &"decoy_brick")
	if is_decoy:
		var was_sleeping := (state == DogState.SLEEPING)
		state = DogState.CURIOUS
		_target_pos = world_pos
		_state_timer = 6.2
		_decoy_focus_timer = 6.5
		_lost_sight_timer = 0.0
		_face_target(world_pos)
		GullyAudioManager.play_sfx("sfx_dog_stalker_growl_alert_oneshot", global_position, true, 18.0)
		if was_sleeping and _wet_shake_vfx:
			_wet_shake_vfx.restart()
			_wet_shake_vfx.emitting = true
		return
	if state == DogState.SLEEPING and eff > 0.62 and dist <= 12.5:
		_enter_alerted(world_pos)
	elif state != DogState.HUNTING and _decoy_focus_timer <= 0.0 and eff > 0.42:
		state = DogState.CURIOUS
		_target_pos = world_pos
		_state_timer = 3.5

func _on_crow_alarm(world_pos: Vector3) -> void:
	if ambient_only:
		return
	if global_position.distance_to(world_pos) < 35.0:
		_enter_alerted(world_pos)

func _on_kill_entered(body: Node3D) -> void:
	if ambient_only or state == DogState.DEVOURING or not body.is_in_group("player"):
		return
	if CheckpointManager.is_in_spawn_grace():
		return
	if body is ChotuController25D:
		var ch := body as ChotuController25D
		if ch.is_in_crawlspace or ch.is_hidden_in_spot or ch.is_dead:
			return
	if (state == DogState.HUNTING or state == DogState.ALERTED) and _decoy_focus_timer <= 0.0:
		state = DogState.DEVOURING
		_devour_timer = 0.0
		_caught_player = body
		_face_target(body.global_position)
		if body.has_method("enter_cat_grab"):
			body.enter_cat_grab(self)
		elif body.has_method("enter_giant_grab"):
			body.enter_giant_grab()
		_play_anim("attack", 0.05, 1.5, true)
		GullyAudioManager.play_sfx("sfx_dog_stalker_bark_aggro_oneshot", global_position, true, 22.0)
		GullyEventBus.camera_trauma_requested.emit(0.22, global_position)

func reset_to_anchor() -> void:
	global_position = _anchor_pos
	_target_pos = _anchor_pos
	velocity = Vector3.ZERO
	state = DogState.SLEEPING if start_sleeping else DogState.STALKING
	_lost_sight_timer = 0.0
	_decoy_focus_timer = 0.0
	_stir_cooldown = 0.0
	_devour_timer = 0.0
	_caught_player = null
	_current_clip = ""
	if start_sleeping and street_side_sleeper:
		_face_dir(Vector3(-0.82, 0.0, 0.57).normalized())
	else:
		_face_dir(Vector3(-1.0, 0.0, 0.0))
	_play_anim("idle", 0.08, 0.4, true)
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
