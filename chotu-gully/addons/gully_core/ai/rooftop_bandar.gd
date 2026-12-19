class_name RooftopBandar
extends Node3D
## Territorial Old Delhi Rhesus Macaque (Stage 07 Bandar Rooftops + active rooftop/wall sentries across Old Delhi).
## Strictly grounded paws with contact shadow and velocity-matched animation speed_scale (ZERO floating bounce or gliding!).
## Actively patrols ledges, screeches, and hurls lethal clay bricks/tiles at exposed Chotu unless he hides or dodges.

enum BandarState { PATROL_ROOF, SCREECH_WINDUP, THROW_DEBRIS, RECOVER }

@export var guard_radius: float = 8.5
@export var patrol_span_x: float = 2.6
@export var patrol_speed: float = 1.38
@export var cooldown_sec: float = 4.6
@export var ambient_watch_only: bool = false
@export var glb_model_path: String = "res://assets/enemies/rooftop_bandar_front.glb"

var state: BandarState = BandarState.PATROL_ROOF
var _origin_pos: Vector3 = Vector3.ZERO
var _patrol_dir: float = 1.0
var _pause_timer: float = 0.0
var _state_timer: float = 0.0
var _cooldown: float = 0.0
var _visual: Node3D
var _eye_light: OmniLight3D
var _impact_vfx: GPUParticles3D
var _anim_player: AnimationPlayer
var _anim_lookup: Dictionary = {}
var _current_clip: String = ""

func _ready() -> void:
	if not ambient_watch_only:
		add_to_group("enemy")
	_origin_pos = global_position
	_mount_glb()
	_setup_bandar_vfx()

func _mount_glb() -> void:
	var old_vis := get_node_or_null("BandarVisual") as Node3D
	_visual = Node3D.new()
	_visual.name = "BandarGlbRoot"
	add_child(_visual)

	var model: Node3D = null
	if ResourceLoader.exists(glb_model_path):
		model = GlbAssetLoader.mount_uniform_grounded(
			_visual, glb_model_path, 0.92, 90.0, Vector3.ZERO,
			{"name": "BandarGlb", "roughness": 0.65, "enable_rim": true}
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
			_play_anim("idle", 0.1, 0.9)
	elif old_vis == null:
		var body := MeshInstance3D.new()
		var cap := CapsuleMesh.new()
		cap.radius = 0.22
		cap.height = 0.72
		body.mesh = cap
		body.position = Vector3(0.0, 0.45, 0.0)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.42, 0.28, 0.18)
		body.material_override = mat
		_visual.add_child(body)

	# Grounded contact shadow beneath feet
	var sh := MeshInstance3D.new()
	sh.name = "BandarContactShadow"
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.36
	cyl.bottom_radius = 0.42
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

func _setup_bandar_vfx() -> void:
	if _visual == null:
		return
	_eye_light = OmniLight3D.new()
	_eye_light.name = "BandarEyeGlow"
	_eye_light.position = Vector3(0.24, 0.72, 0.0)
	_eye_light.light_color = Color(0.95, 0.62, 0.26)
	_eye_light.light_energy = 0.16
	_eye_light.omni_range = 1.3
	_visual.add_child(_eye_light)

	_impact_vfx = GPUParticles3D.new()
	_impact_vfx.name = "VFX_BandarImpact"
	_impact_vfx.amount = 20
	_impact_vfx.lifetime = 0.48
	_impact_vfx.one_shot = true
	_impact_vfx.explosiveness = 0.9
	_impact_vfx.emitting = false
	_impact_vfx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0.0, 0.8, 0.0)
	pm.spread = 70.0
	pm.initial_velocity_min = 1.4
	pm.initial_velocity_max = 3.2
	pm.gravity = Vector3(0.0, -7.5, 0.0)
	pm.scale_min = 0.05
	pm.scale_max = 0.12
	pm.color = Color(0.84, 0.56, 0.34, 0.85)
	_impact_vfx.process_material = pm
	var qm := QuadMesh.new()
	qm.size = Vector2(0.14, 0.14)
	if ResourceLoader.exists("res://game/assets/vfx/steam_plume_soft.gdshader"):
		var sm := ShaderMaterial.new()
		sm.shader = load("res://game/assets/vfx/steam_plume_soft.gdshader")
		sm.set_shader_parameter("steam_color", Color(0.85, 0.58, 0.36, 0.72))
		qm.material = sm
	_impact_vfx.draw_pass_1 = qm
	add_child(_impact_vfx)

func _physics_process(delta: float) -> void:
	_cooldown = maxf(0.0, _cooldown - delta)
	# Strictly grounded — ZERO artificial vertical sine floating!
	global_position.y = _origin_pos.y
	if _visual:
		_visual.position.y = 0.0

	var players := get_tree().get_nodes_in_group("player")
	var player: ChotuController25D = players[0] as ChotuController25D if not players.is_empty() and players[0] is ChotuController25D else null
	var player_hidden := (player != null and (player.is_hidden_in_spot or player.is_in_crawlspace))
	var d := global_position.distance_to(player.global_position) if player != null else 999.0

	if ambient_watch_only:
		if player != null and not player_hidden and d < guard_radius:
			_face_target(player.global_position, delta)
			_play_anim("sneak", 0.18, 0.95)
			if _eye_light:
				_eye_light.light_color = Color(1.0, 0.44, 0.18)
				_eye_light.light_energy = 0.38
		else:
			_play_anim("idle", 0.22, 0.85)
			if _eye_light:
				_eye_light.light_color = Color(0.95, 0.62, 0.26)
				_eye_light.light_energy = 0.16
		return

	var prev_x := global_position.x
	var can_attack_target := (player != null and not player_hidden and d < guard_radius)

	match state:
		BandarState.PATROL_ROOF:
			if patrol_span_x > 0.2:
				if _pause_timer > 0.0:
					_pause_timer -= delta
					_play_anim("idle", 0.20, 0.85)
				else:
					var goal_x := _origin_pos.x + (_patrol_dir * patrol_span_x)
					global_position.x = move_toward(global_position.x, goal_x, patrol_speed * delta)
					if absf(global_position.x - goal_x) < 0.08:
						_patrol_dir = -_patrol_dir
						_pause_timer = 1.25
					var spd := absf(global_position.x - prev_x) / maxf(delta, 0.001)
					_face_target(Vector3(goal_x, global_position.y, global_position.z), delta)
					_play_anim("walk" if _anim_lookup.has("walk") else "sneak", 0.14, clampf(spd / 1.55, 0.42, 1.3))
			else:
				_play_anim("idle", 0.20, 0.88)

			if _eye_light:
				_eye_light.light_color = Color(0.95, 0.62, 0.26)
				_eye_light.light_energy = 0.18

			if can_attack_target and _cooldown <= 0.0:
				# Attacks exposed walking/standing Chotu (crouching far away slows detection)
				var aggro_range := guard_radius if not player.is_crouching else (guard_radius * 0.52)
				if d <= aggro_range:
					state = BandarState.SCREECH_WINDUP
					_state_timer = 1.05
					GullyAudioManager.play_sfx("sfx_bandar_screech_alert", global_position, true, 18.0)

		BandarState.SCREECH_WINDUP:
			_state_timer -= delta
			if player != null:
				_face_target(player.global_position, delta)
			_play_anim("sneak", 0.10, 1.25)
			if _eye_light:
				_eye_light.light_color = Color(1.0, 0.30, 0.14)
				_eye_light.light_energy = 0.62
			if not can_attack_target:
				state = BandarState.PATROL_ROOF
			elif _state_timer <= 0.0:
				state = BandarState.THROW_DEBRIS
				_state_timer = 0.52
				_cooldown = cooldown_sec
				_play_anim("attack", 0.06, 1.25)
				_spawn_thrown_debris(player.global_position, player)
				GullyAudioManager.play_sfx("sfx_bandar_debris_throw", global_position, true, 18.0)

		BandarState.THROW_DEBRIS:
			_state_timer -= delta
			if _state_timer <= 0.0:
				state = BandarState.RECOVER
				_state_timer = 0.85

		BandarState.RECOVER:
			_state_timer -= delta
			_play_anim("idle", 0.18, 0.9)
			if _state_timer <= 0.0:
				state = BandarState.PATROL_ROOF

	if can_attack_target:
		GullyChaosDirector.register_predator_pressure(get_instance_id(), clampf(1.0 - (d / (guard_radius + 2.0)), 0.25, 0.85))
	else:
		GullyChaosDirector.register_predator_pressure(get_instance_id(), 0.0)

func _face_target(tpos: Vector3, delta: float) -> void:
	if _visual == null:
		return
	var diff := Vector3(tpos.x - global_position.x, 0.0, tpos.z - global_position.z)
	if diff.length_squared() > 0.005:
		var yaw := atan2(-diff.z, diff.x)
		_visual.rotation.y = lerp_angle(_visual.rotation.y, yaw, clampf(delta * 8.0, 0.0, 1.0))

func _spawn_thrown_debris(target_world: Vector3, player_ref: ChotuController25D) -> void:
	var debris := MeshInstance3D.new()
	debris.name = "ThrownClayBrick"
	var bm := BoxMesh.new()
	bm.size = Vector3(0.20, 0.09, 0.12)
	debris.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.62, 0.28, 0.16)
	mat.roughness = 0.86
	debris.material_override = mat
	debris.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	get_parent().add_child(debris)

	var start_pos := global_position + Vector3(0.0, 0.74, 0.0)
	var impact_pos := target_world + Vector3(0.0, 0.18, 0.0)
	var mid_pos := start_pos.lerp(impact_pos, 0.5) + Vector3(0.0, 1.55, 0.0)
	debris.global_position = start_pos

	# Grounded drop-shadow telegraph ring beneath impact point so player can read & dodge fairly
	var target_shadow := MeshInstance3D.new()
	target_shadow.name = "BandarTargetShadow"
	var sh_cyl := CylinderMesh.new()
	sh_cyl.top_radius = 0.56
	sh_cyl.bottom_radius = 0.56
	sh_cyl.height = 0.012
	sh_cyl.radial_segments = 20
	target_shadow.mesh = sh_cyl
	target_shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sh_mat := StandardMaterial3D.new()
	sh_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sh_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sh_mat.albedo_color = Color(0.04, 0.03, 0.05, 0.22)
	sh_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	target_shadow.material_override = sh_mat
	get_parent().add_child(target_shadow)
	target_shadow.global_position = Vector3(impact_pos.x, target_world.y + 0.015, impact_pos.z)
	target_shadow.scale = Vector3(0.32, 1.0, 0.32)

	var stw := create_tween()
	stw.tween_property(target_shadow, "scale", Vector3(1.0, 1.0, 1.0), 0.76).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	stw.parallel().tween_property(sh_mat, "albedo_color", Color(0.18, 0.04, 0.03, 0.62), 0.76)

	var tw := create_tween()
	tw.tween_property(debris, "global_position", mid_pos, 0.38).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(debris, "rotation_degrees", Vector3(220.0, 130.0, 160.0), 0.38)
	tw.tween_property(debris, "global_position", impact_pos, 0.38).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(debris, "rotation_degrees", Vector3(480.0, 280.0, 340.0), 0.38)
	tw.tween_callback(func() -> void:
		if is_instance_valid(_impact_vfx):
			_impact_vfx.global_position = impact_pos
			_impact_vfx.restart()
			_impact_vfx.emitting = true
		GullyAudioManager.play_sfx("sfx_brick_impact_stone", impact_pos, true, 16.0)
		GullyEventBus.camera_trauma_requested.emit(0.08, impact_pos)
		if is_instance_valid(player_ref) and not player_ref.is_dead:
			var safe := player_ref.is_hidden_in_spot or player_ref.is_in_crawlspace or CheckpointManager.is_in_spawn_grace()
			if not safe and player_ref.global_position.distance_to(impact_pos) <= 0.48:
				GullyEventBus.player_died.emit(&"rooftop_bandar", impact_pos)
		if is_instance_valid(debris):
			debris.queue_free()
		if is_instance_valid(target_shadow):
			target_shadow.queue_free()
	)

func reset_to_anchor() -> void:
	state = BandarState.PATROL_ROOF
	_cooldown = 0.0
	_pause_timer = 0.0
	_state_timer = 0.0
	global_position = _origin_pos
	if _visual:
		_visual.position.y = 0.0
	_play_anim("idle", 0.1, 0.9)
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
