class_name AlleyCat
extends Node3D
## Elevated Shelf & Wall Stalker (Stages 01, 04, and Old Delhi rooftops).
## Patrols ledges with grounded paws, hisses & crouches to telegraph, then physically leaps
## in a readable parabolic lunge arc toward exposed Chotu. Respects crouch, crawlspaces, and HidingSpots
## — NEVER kills from afar without physical pounce contact!

enum CatState { PATROL, HISS_TELEGRAPH, POUNCE_LUNGE, RECOVER_RETURN }

@export var patrol_span_x: float = 4.2
@export var patrol_speed: float = 1.85
@export var detect_radius_x: float = 2.65
@export var ambient_prowl_only: bool = false
@export var glb_model_path: String = "res://assets/enemies/alley_cat_front.glb"

var _state: CatState = CatState.PATROL
var _origin_pos: Vector3 = Vector3.ZERO
var _time: float = 0.0
var _state_timer: float = 0.0
var _pause_timer: float = 0.0
var _pounce_cooldown: float = 0.0
var _lunge_start: Vector3 = Vector3.ZERO
var _lunge_target: Vector3 = Vector3.ZERO
var _return_start: Vector3 = Vector3.ZERO
var _visual: Node3D
var _eye_light: OmniLight3D
var _pounce_dust: GPUParticles3D
var _anim_player: AnimationPlayer
var _anim_lookup: Dictionary = {}
var _current_clip: String = ""

func _ready() -> void:
	if not ambient_prowl_only:
		add_to_group("enemy")
	_origin_pos = global_position
	_mount_glb()
	_setup_cat_vfx()

func _mount_glb() -> void:
	var old_vis := get_node_or_null("CatVisual") as Node3D
	_visual = Node3D.new()
	_visual.name = "CatGlbRoot"
	add_child(_visual)

	var model: Node3D = null
	if ResourceLoader.exists(glb_model_path):
		model = GlbAssetLoader.mount_uniform_grounded(
			_visual, glb_model_path, 0.96, 90.0, Vector3.ZERO,
			{"name": "AlleyCatGlb", "roughness": 0.58, "enable_rim": true}
		)
	if model:
		if old_vis:
			old_vis.visible = false
		_anim_player = _find_anim(model)
		if _anim_player:
			for raw_name in _anim_player.get_animation_list():
				var lower := String(raw_name).to_lower()
				var short_name := lower.get_slice("/", lower.get_slice_count("/") - 1)
				_anim_lookup[short_name] = String(raw_name)
				var a_res := _anim_player.get_animation(raw_name)
				if a_res and short_name != "attack":
					a_res.loop_mode = Animation.LOOP_LINEAR
			_play_anim("idle" if ambient_prowl_only else "walk", 0.1, 0.85)
	elif old_vis == null:
		var body := MeshInstance3D.new()
		var cap := CapsuleMesh.new()
		cap.radius = 0.16
		cap.height = 0.68
		body.mesh = cap
		body.rotation_degrees = Vector3(0.0, 0.0, 90.0)
		body.position = Vector3(0.0, 0.24, 0.0)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.15, 0.14, 0.16)
		body.material_override = mat
		_visual.add_child(body)

func _setup_cat_vfx() -> void:
	if _visual == null:
		return
	_eye_light = OmniLight3D.new()
	_eye_light.name = "CatEyeGlint"
	_eye_light.position = Vector3(0.48, 0.52, 0.0)
	_eye_light.light_color = Color(0.84, 0.92, 0.44)
	_eye_light.light_energy = 0.16
	_eye_light.omni_range = 1.65
	_visual.add_child(_eye_light)

	_pounce_dust = GPUParticles3D.new()
	_pounce_dust.name = "VFX_CatPounceDust"
	_pounce_dust.position = Vector3(0.0, 0.06, 0.0)
	_pounce_dust.amount = 16
	_pounce_dust.lifetime = 0.42
	_pounce_dust.one_shot = true
	_pounce_dust.explosiveness = 0.88
	_pounce_dust.emitting = false
	_pounce_dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0.0, 0.7, 0.0)
	pm.spread = 65.0
	pm.initial_velocity_min = 1.0
	pm.initial_velocity_max = 2.4
	pm.gravity = Vector3(0.0, -5.0, 0.0)
	pm.scale_min = 0.06
	pm.scale_max = 0.14
	pm.color = Color(0.78, 0.72, 0.62, 0.55)
	_pounce_dust.process_material = pm
	var qm := QuadMesh.new()
	qm.size = Vector2(0.16, 0.16)
	if ResourceLoader.exists("res://game/assets/vfx/steam_plume_soft.gdshader"):
		var sm := ShaderMaterial.new()
		sm.shader = load("res://game/assets/vfx/steam_plume_soft.gdshader")
		sm.set_shader_parameter("steam_color", Color(0.78, 0.74, 0.66, 0.50))
		qm.material = sm
	_pounce_dust.draw_pass_1 = qm
	add_child(_pounce_dust)

func _physics_process(delta: float) -> void:
	var freq := maxf(0.18, patrol_speed / maxf(patrol_span_x, 1.8))
	var players := get_tree().get_nodes_in_group("player")
	var player: ChotuController25D = players[0] as ChotuController25D if not players.is_empty() and players[0] is ChotuController25D else null

	if ambient_prowl_only:
		_process_ambient_prowl(player, freq, delta)
		return

	_pounce_cooldown = maxf(0.0, _pounce_cooldown - delta)
	var player_safe := (player == null) or player.is_dead or player.is_hidden_in_spot or player.is_in_crawlspace or player.is_crouching

	match _state:
		CatState.PATROL:
			if _pause_timer > 0.0:
				_pause_timer -= delta
				_play_anim("idle", 0.22, 0.78)
				if _eye_light:
					_eye_light.light_color = Color(0.84, 0.92, 0.44)
					_eye_light.light_energy = 0.16
				GullyChaosDirector.register_predator_pressure(get_instance_id(), 0.0)
				return

			var prev_sin := sin(_time * freq)
			_time += delta
			var cur_sin := sin(_time * freq)
			global_position.x = _origin_pos.x + cur_sin * patrol_span_x
			global_position.y = _origin_pos.y
			global_position.z = _origin_pos.z
			if absf(cur_sin) > 0.985 and absf(prev_sin) <= 0.985:
				_pause_timer = 2.4
			var vel_x := cos(_time * freq)
			if _visual:
				var yaw := 0.0 if vel_x >= 0.0 else PI
				_visual.rotation.y = lerp_angle(_visual.rotation.y, yaw, clampf(delta * 7.5, 0.0, 1.0))
				_visual.position.y = lerpf(_visual.position.y, 0.0, clampf(delta * 8.0, 0.0, 1.0))
			_play_anim("walk", 0.18, clampf(patrol_speed / 2.2, 0.55, 1.05))
			if _eye_light:
				_eye_light.light_color = Color(0.84, 0.92, 0.44)
				_eye_light.light_energy = 0.18

			if not player_safe and _pounce_cooldown <= 0.0:
				var dx := absf(player.global_position.x - global_position.x)
				var dy := player.global_position.y - global_position.y
				var eff_radius := minf(detect_radius_x, 3.1)
				if dx < eff_radius and dy > -3.6 and dy < 0.95:
					_state = CatState.HISS_TELEGRAPH
					_state_timer = 0.95
					GullyAudioManager.play_sfx("sfx_alley_cat_hiss_telegraph", global_position, true, 16.0)
					GullyChaosDirector.register_predator_pressure(get_instance_id(), 0.72)
					return
			GullyChaosDirector.register_predator_pressure(get_instance_id(), 0.0)

		CatState.HISS_TELEGRAPH:
			_state_timer -= delta
			if player_safe:
				_state = CatState.PATROL
				GullyChaosDirector.register_predator_pressure(get_instance_id(), 0.0)
				return
			var dx := absf(player.global_position.x - global_position.x)
			if dx > minf(detect_radius_x, 3.1) + 1.1:
				_state = CatState.PATROL
				GullyChaosDirector.register_predator_pressure(get_instance_id(), 0.0)
				return
			if _visual:
				var face_yaw := 0.0 if player.global_position.x >= global_position.x else PI
				_visual.rotation.y = lerp_angle(_visual.rotation.y, face_yaw, clampf(delta * 10.0, 0.0, 1.0))
				_visual.position.y = lerpf(_visual.position.y, -0.10, clampf(delta * 9.0, 0.0, 1.0))
			_play_anim("sneak", 0.10, 1.15)
			if _eye_light:
				_eye_light.light_color = Color(1.0, 0.44, 0.14)
				_eye_light.light_energy = 0.72 + 0.24 * sin(_state_timer * 20.0)
			GullyChaosDirector.register_predator_pressure(get_instance_id(), 0.84)
			if _state_timer <= 0.0:
				_state = CatState.POUNCE_LUNGE
				_state_timer = 0.0
				_lunge_start = global_position
				_lunge_target = Vector3(player.global_position.x, player.global_position.y, player.global_position.z)
				_play_anim("attack", 0.05, 1.25)
				GullyAudioManager.play_sfx("sfx_alley_cat_pounce_attack", global_position, true, 16.0)
				if _pounce_dust:
					_pounce_dust.restart()
					_pounce_dust.emitting = true

		CatState.POUNCE_LUNGE:
			_state_timer += delta
			var lunge_dur := 0.46
			var t := clampf(_state_timer / lunge_dur, 0.0, 1.0)
			var pos := _lunge_start.lerp(_lunge_target, t)
			pos.y += sin(t * PI) * 0.72
			global_position = pos
			if _visual:
				_visual.position.y = 0.0
			# ONLY lethal on genuine close physical pounce contact when Chotu is NOT hidden/crouched!
			if not player_safe and t >= 0.38:
				var hit_dist := global_position.distance_to(player.global_position + Vector3(0.0, 0.32, 0.0))
				if hit_dist <= 0.76:
					_pounce_cooldown = 2.8
					_state = CatState.RECOVER_RETURN
					_state_timer = 0.0
					_return_start = global_position
					GullyEventBus.player_died.emit(&"alley_cat", global_position)
					return
			if t >= 1.0:
				if _pounce_dust:
					_pounce_dust.restart()
					_pounce_dust.emitting = true
				_pounce_cooldown = 2.8
				_state = CatState.RECOVER_RETURN
				_state_timer = 0.0
				_return_start = global_position

		CatState.RECOVER_RETURN:
			_state_timer += delta
			var ret_dur := 0.58
			var t := clampf(_state_timer / ret_dur, 0.0, 1.0)
			var back_target := Vector3(_origin_pos.x + sin(_time * freq) * patrol_span_x, _origin_pos.y, _origin_pos.z)
			var pos := _return_start.lerp(back_target, t)
			pos.y += sin(t * PI) * 0.65
			global_position = pos
			_play_anim("walk", 0.14, 1.1)
			if _eye_light:
				_eye_light.light_color = Color(0.84, 0.92, 0.44)
				_eye_light.light_energy = 0.18
			GullyChaosDirector.register_predator_pressure(get_instance_id(), 0.0)
			if t >= 1.0:
				global_position = back_target
				_state = CatState.PATROL

func _process_ambient_prowl(player: ChotuController25D, freq: float, delta: float) -> void:
	if _pause_timer > 0.0:
		_pause_timer -= delta
		_play_anim("idle", 0.25, 0.72)
		if player and _visual and global_position.distance_to(player.global_position) < 9.0:
			var look_yaw := 0.0 if player.global_position.x >= global_position.x else PI
			_visual.rotation.y = lerp_angle(_visual.rotation.y, look_yaw, clampf(delta * 4.5, 0.0, 1.0))
		if _eye_light:
			_eye_light.light_energy = 0.12
		return

	var prev_sin := sin(_time * freq)
	_time += delta * 0.58
	var cur_sin := sin(_time * freq)
	global_position.x = _origin_pos.x + cur_sin * patrol_span_x
	if absf(cur_sin) > 0.985 and absf(prev_sin) <= 0.985:
		_pause_timer = 4.6
	var vel_x := cos(_time * freq)
	if _visual:
		var yaw := 0.0 if vel_x >= 0.0 else PI
		_visual.rotation.y = lerp_angle(_visual.rotation.y, yaw, clampf(delta * 6.0, 0.0, 1.0))
	_play_anim("walk", 0.20, 0.78)
	if _eye_light:
		_eye_light.light_energy = 0.14 + sin(_time * 2.2) * 0.03

func reset_to_anchor() -> void:
	_state = CatState.PATROL
	_state_timer = 0.0
	_pause_timer = 0.0
	_pounce_cooldown = 0.0
	global_position = _origin_pos
	if _visual:
		_visual.position.y = 0.0
	_play_anim("idle" if ambient_prowl_only else "walk", 0.1, 0.85)
	GullyChaosDirector.register_predator_pressure(get_instance_id(), 0.0)

func _play_anim(clip: String, blend: float = 0.12, speed: float = 1.0) -> void:
	if _anim_player == null or not _anim_lookup.has(clip):
		return
	var resolved := String(_anim_lookup[clip])
	if _current_clip != clip or _anim_player.current_animation != resolved:
		_anim_player.play(resolved, blend)
		_current_clip = clip
	_anim_player.speed_scale = speed

func _find_anim(root: Node) -> AnimationPlayer:
	if root is AnimationPlayer:
		return root as AnimationPlayer
	for c in root.get_children():
		var found := _find_anim(c)
		if found:
			return found
	return null
