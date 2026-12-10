class_name RooftopBandar
extends Node3D
## Territorial Old Delhi Rhesus Macaque (Stage 07 Bandar Rooftops + ambient wall watchers across Old Delhi).
## Mounts rigged rooftop_bandar_front.glb with idle, sneak, run, and attack animations + thrown debris & dust VFX.

@export var guard_radius: float = 7.5
@export var cooldown_sec: float = 2.8
@export var ambient_watch_only: bool = false
@export var glb_model_path: String = "res://assets/enemies/rooftop_bandar_front.glb"

var _cooldown: float = 0.0
var _time: float = 0.0
var _visual: Node3D
var _eye_light: OmniLight3D
var _impact_vfx: GPUParticles3D
var _anim_player: AnimationPlayer
var _anim_lookup: Dictionary = {}
var _current_clip: String = ""

func _ready() -> void:
	if not ambient_watch_only:
		add_to_group("enemy")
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
			_visual, glb_model_path, 1.42, 90.0, Vector3.ZERO,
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
			_play_anim("idle", 0.1, 1.0)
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

func _setup_bandar_vfx() -> void:
	if _visual == null:
		return
	_eye_light = OmniLight3D.new()
	_eye_light.name = "BandarEyeGlow"
	_eye_light.position = Vector3(0.38, 1.08, 0.0)
	_eye_light.light_color = Color(0.95, 0.62, 0.26)
	_eye_light.light_energy = 0.15
	_eye_light.omni_range = 1.4
	_visual.add_child(_eye_light)

	_impact_vfx = GPUParticles3D.new()
	_impact_vfx.name = "VFX_BandarImpact"
	_impact_vfx.amount = 18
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
	_time += delta
	_cooldown = maxf(0.0, _cooldown - delta)
	var players := get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return
	var player := players[0] as ChotuController25D
	if player == null:
		return
	var d := global_position.distance_to(player.global_position)
	if _visual:
		var diff := Vector3(player.global_position.x - global_position.x, 0.0, player.global_position.z - global_position.z)
		var yaw := atan2(-diff.z, diff.x) if diff.length_squared() > 0.01 else 0.0
		_visual.rotation.y = lerp_angle(_visual.rotation.y, yaw, clampf(delta * 7.0, 0.0, 1.0))

	if ambient_watch_only:
		if d < guard_radius:
			_play_anim("sneak", 0.18, 1.05)
			if _visual:
				_visual.position.y = absf(sin(_time * 4.5)) * 0.10
		else:
			_play_anim("idle", 0.22, 0.95)
			if _visual:
				_visual.position.y = lerpf(_visual.position.y, 0.0, clampf(delta * 6.0, 0.0, 1.0))
		return

	if d < guard_radius and not player.is_in_crawlspace:
		GullyChaosDirector.register_predator_pressure(get_instance_id(), 0.75)
		if _eye_light:
			_eye_light.light_color = Color(1.0, 0.36, 0.16)
			_eye_light.light_energy = 0.48
		if player.is_sprinting and _cooldown <= 0.0:
			_cooldown = cooldown_sec
			_play_anim("attack", 0.08, 1.35)
			_spawn_thrown_debris(player.global_position)
			GullyAudioManager.play_sfx("sfx_s2_kulhad_clink_oneshot", player.global_position, true, 16.0)
			GullyEventBus.camera_trauma_requested.emit(0.35, global_position)
			if d < 2.2:
				GullyEventBus.player_died.emit(&"rooftop_bandar", global_position)
		elif _cooldown <= 0.0:
			_play_anim("sneak", 0.15, 1.1)
			if _visual:
				_visual.position.y = absf(sin(_time * 5.2)) * 0.08
	else:
		_play_anim("idle", 0.2, 1.0)
		if _eye_light:
			_eye_light.light_color = Color(0.95, 0.62, 0.26)
			_eye_light.light_energy = 0.15
		if _visual:
			_visual.position.y = lerpf(_visual.position.y, 0.0, clampf(delta * 6.0, 0.0, 1.0))
		GullyChaosDirector.register_predator_pressure(get_instance_id(), 0.0)

func _spawn_thrown_debris(target_world: Vector3) -> void:
	var debris := MeshInstance3D.new()
	debris.name = "ThrownClayShard"
	var sm := SphereMesh.new()
	sm.radius = 0.10
	sm.height = 0.16
	debris.mesh = sm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.68, 0.34, 0.18)
	mat.roughness = 0.85
	debris.material_override = mat
	debris.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	get_parent().add_child(debris)
	var start_pos := global_position + Vector3(0.0, 1.12, 0.0)
	var mid_pos := start_pos.lerp(target_world, 0.5) + Vector3(0.0, 1.45, 0.0)
	debris.global_position = start_pos

	var tw := create_tween()
	tw.tween_property(debris, "global_position", mid_pos, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(debris, "global_position", target_world + Vector3(0.0, 0.25, 0.0), 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void:
		if is_instance_valid(_impact_vfx):
			_impact_vfx.global_position = target_world + Vector3(0.0, 0.18, 0.0)
			_impact_vfx.restart()
			_impact_vfx.emitting = true
		if is_instance_valid(debris):
			debris.queue_free()
	)

func reset_to_anchor() -> void:
	_cooldown = 0.0
	if _visual:
		_visual.position.y = 0.0
	_play_anim("idle", 0.1, 1.0)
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
