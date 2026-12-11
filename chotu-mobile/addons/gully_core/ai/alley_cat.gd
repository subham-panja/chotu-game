class_name AlleyCat
extends Node3D
## Active Predator Alley Cat (Stage 04 Halwai & Spice Lane + prowling cats across Old Delhi).
## Grounded paws with contact shadow and velocity-matched animation speed_scale (ZERO gliding!).
## Actively stalks, hisses, pounces down onto Chotu's floor lane, and chases until Chotu hides or escapes.

enum CatState { PROWL_LEDGE, SPOT_HISS, POUNCE_TO_LANE, CHASE_STRIKE, LEAP_BACK }

@export var patrol_span_x: float = 6.5
@export var patrol_speed: float = 1.65
@export var chase_speed: float = 3.15
@export var detect_radius_x: float = 4.4
@export var floor_lane_y: float = 0.0
@export var ambient_prowl_only: bool = false
@export var glb_model_path: String = "res://assets/enemies/alley_cat_front.glb"

var state: CatState = CatState.PROWL_LEDGE
var _origin_pos: Vector3 = Vector3.ZERO
var _patrol_dir: float = 1.0
var _pause_timer: float = 0.0
var _state_timer: float = 0.0
var _leap_t: float = 0.0
var _leap_start: Vector3 = Vector3.ZERO
var _leap_end: Vector3 = Vector3.ZERO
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
			_visual, glb_model_path, 1.04, 90.0, Vector3.ZERO,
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
			_play_anim("sneak", 0.1, 0.85)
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

	# Grounded contact shadow beneath paws
	var sh := MeshInstance3D.new()
	sh.name = "CatContactShadow"
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.34
	cyl.bottom_radius = 0.40
	cyl.height = 0.01
	cyl.radial_segments = 14
	sh.mesh = cyl
	sh.position = Vector3(0.0, 0.008, 0.0)
	sh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var smat := StandardMaterial3D.new()
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.albedo_color = Color(0.02, 0.02, 0.04, 0.56)
	smat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	sh.material_override = smat
	_visual.add_child(sh)

func _setup_cat_vfx() -> void:
	if _visual == null:
		return
	_eye_light = OmniLight3D.new()
	_eye_light.name = "CatEyeGlint"
	_eye_light.position = Vector3(0.54, 0.58, 0.0)
	_eye_light.light_color = Color(0.84, 0.92, 0.44)
	_eye_light.light_energy = 0.20
	_eye_light.omni_range = 1.65
	_visual.add_child(_eye_light)

	_pounce_dust = GPUParticles3D.new()
	_pounce_dust.name = "VFX_CatPounceDust"
	_pounce_dust.position = Vector3(0.0, 0.05, 0.0)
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
	var players := get_tree().get_nodes_in_group("player")
	var player: ChotuController25D = players[0] as ChotuController25D if not players.is_empty() and players[0] is ChotuController25D else null
	var player_hidden := (player != null and (player.is_hidden_in_spot or player.is_in_crawlspace))

	if ambient_prowl_only:
		_process_ambient_prowl(player, player_hidden, delta)
		return

	var prev_pos := global_position

	match state:
		CatState.PROWL_LEDGE:
			global_position.y = _origin_pos.y
			global_position.z = lerpf(global_position.z, _origin_pos.z, clampf(delta * 5.0, 0.0, 1.0))
			if _pause_timer > 0.0:
				_pause_timer -= delta
				_play_anim("idle", 0.18, 0.85)
			else:
				var min_x := _origin_pos.x - patrol_span_x
				var max_x := _origin_pos.x + patrol_span_x
				var goal_x := max_x if _patrol_dir > 0.0 else min_x
				global_position.x = move_toward(global_position.x, goal_x, patrol_speed * delta)
				if absf(global_position.x - goal_x) < 0.08:
					_patrol_dir = -_patrol_dir
					_pause_timer = 1.15
				var spd := absf(global_position.x - prev_pos.x) / maxf(delta, 0.001)
				_face_x(_patrol_dir, delta)
				_play_anim("sneak" if _anim_lookup.has("sneak") else "walk", 0.14, clampf(spd / 1.75, 0.45, 1.35))

			if _eye_light:
				_eye_light.light_color = Color(0.84, 0.92, 0.44)
				_eye_light.light_energy = 0.22

			if player != null and not player_hidden:
				var dx := absf(player.global_position.x - global_position.x)
				var exposed := (not player.is_crouching) or dx < 2.1
				if dx <= detect_radius_x and exposed:
					state = CatState.SPOT_HISS
					_state_timer = 0.58
					GullyAudioManager.play_sfx("sfx_alley_cat_hiss_telegraph", global_position, true, 16.0)

		CatState.SPOT_HISS:
			_state_timer -= delta
			if player != null:
				_face_x(player.global_position.x - global_position.x, delta)
			_play_anim("attack" if _anim_lookup.has("attack") else "sneak", 0.08, 0.65)
			if _eye_light:
				_eye_light.light_color = Color(1.0, 0.40, 0.16)
				_eye_light.light_energy = 0.68
			if player == null or player_hidden:
				state = CatState.PROWL_LEDGE
			elif _state_timer <= 0.0:
				state = CatState.POUNCE_TO_LANE
				_leap_t = 0.0
				_leap_start = global_position
				var target_x := clampf(player.global_position.x, _origin_pos.x - patrol_span_x - 3.0, _origin_pos.x + patrol_span_x + 3.0)
				_leap_end = Vector3(target_x, floor_lane_y, clampf(player.global_position.z, -1.2, 1.2))
				if _pounce_dust:
					_pounce_dust.restart()
					_pounce_dust.emitting = true
				GullyAudioManager.play_sfx("sfx_alley_cat_pounce_attack", global_position, true, 18.0)

		CatState.POUNCE_TO_LANE:
			_leap_t = minf(_leap_t + delta / 0.42, 1.0)
			var pos := _leap_start.lerp(_leap_end, _leap_t)
			pos.y += sin(_leap_t * PI) * 0.72
			global_position = pos
			_face_x(_leap_end.x - _leap_start.x, delta)
			_play_anim("run" if _anim_lookup.has("run") else "attack", 0.06, 1.35)
			if _leap_t >= 1.0:
				global_position.y = floor_lane_y
				if _pounce_dust:
					_pounce_dust.restart()
					_pounce_dust.emitting = true
				state = CatState.CHASE_STRIKE
				_state_timer = 4.2

		CatState.CHASE_STRIKE:
			_state_timer -= delta
			global_position.y = floor_lane_y
			if player == null or player_hidden or _state_timer <= 0.0 or absf(player.global_position.x - _origin_pos.x) > patrol_span_x + 5.5:
				state = CatState.LEAP_BACK
				_leap_t = 0.0
				_leap_start = global_position
				_leap_end = _origin_pos
				if _pounce_dust:
					_pounce_dust.restart()
					_pounce_dust.emitting = true
			else:
				var target := Vector3(
					clampf(player.global_position.x, _origin_pos.x - patrol_span_x - 4.5, _origin_pos.x + patrol_span_x + 4.5),
					floor_lane_y,
					clampf(player.global_position.z, -1.4, 1.4)
				)
				global_position = global_position.move_toward(target, chase_speed * delta)
				var move_v := Vector2(global_position.x - prev_pos.x, global_position.z - prev_pos.z)
				var spd := move_v.length() / maxf(delta, 0.001)
				if move_v.length_squared() > 0.0001:
					var yaw := atan2(-move_v.y, move_v.x)
					if _visual:
						_visual.rotation.y = lerp_angle(_visual.rotation.y, yaw, clampf(delta * 10.0, 0.0, 1.0))
				_play_anim("run" if _anim_lookup.has("run") else "walk", 0.08, clampf(spd / 3.1, 0.65, 1.65))
				if global_position.distance_to(player.global_position) < 0.92:
					_play_anim("attack", 0.05, 1.4)
					GullyEventBus.player_died.emit(&"alley_cat", global_position)

		CatState.LEAP_BACK:
			_leap_t = minf(_leap_t + delta / 0.52, 1.0)
			var pos := _leap_start.lerp(_leap_end, _leap_t)
			pos.y += sin(_leap_t * PI) * 0.95
			global_position = pos
			_face_x(_leap_end.x - _leap_start.x, delta)
			_play_anim("run" if _anim_lookup.has("run") else "walk", 0.08, 1.15)
			if _leap_t >= 1.0:
				global_position = _origin_pos
				state = CatState.PROWL_LEDGE
				_pause_timer = 0.9

	var pressure := 0.0
	if player != null and not player_hidden:
		var d := global_position.distance_to(player.global_position)
		if state == CatState.CHASE_STRIKE or state == CatState.POUNCE_TO_LANE:
			pressure = 0.92
		elif d < 7.5:
			pressure = clampf(1.0 - (d / 7.5), 0.0, 0.72)
	GullyChaosDirector.register_predator_pressure(get_instance_id(), pressure)

func _process_ambient_prowl(player: ChotuController25D, player_hidden: bool, delta: float) -> void:
	global_position.y = _origin_pos.y
	if _visual:
		_visual.position.y = 0.0
	if player != null and not player_hidden and global_position.distance_to(player.global_position) < 4.5:
		_face_x(player.global_position.x - global_position.x, delta)
		_play_anim("attack" if _anim_lookup.has("attack") else "sneak", 0.12, 0.72)
		if _eye_light:
			_eye_light.light_color = Color(1.0, 0.48, 0.20)
			_eye_light.light_energy = 0.45
		return

	if _eye_light:
		_eye_light.light_color = Color(0.84, 0.92, 0.44)
		_eye_light.light_energy = 0.20

	if _pause_timer > 0.0:
		_pause_timer -= delta
		_play_anim("idle", 0.18, 0.85)
		return

	var prev_x := global_position.x
	var min_x := _origin_pos.x - patrol_span_x
	var max_x := _origin_pos.x + patrol_span_x
	var goal_x := max_x if _patrol_dir > 0.0 else min_x
	global_position.x = move_toward(global_position.x, goal_x, patrol_speed * 0.85 * delta)
	if absf(global_position.x - goal_x) < 0.08:
		_patrol_dir = -_patrol_dir
		_pause_timer = 1.65
	var spd := absf(global_position.x - prev_x) / maxf(delta, 0.001)
	_face_x(_patrol_dir, delta)
	_play_anim("walk" if _anim_lookup.has("walk") else "sneak", 0.15, clampf(spd / 1.75, 0.45, 1.25))

func _face_x(dir_x: float, delta: float) -> void:
	if _visual == null or absf(dir_x) < 0.01:
		return
	var yaw := 0.0 if dir_x >= 0.0 else PI
	_visual.rotation.y = lerp_angle(_visual.rotation.y, yaw, clampf(delta * 9.0, 0.0, 1.0))

func reset_to_anchor() -> void:
	state = CatState.PROWL_LEDGE
	_pause_timer = 0.0
	_state_timer = 0.0
	_leap_t = 0.0
	global_position = _origin_pos
	if _visual:
		_visual.position.y = 0.0
	_play_anim("sneak", 0.1, 0.85)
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
