class_name CrowSentry
extends Node3D
## Aerial Alarm Sentinel perched on overhead wires/eaves (Stage 06 + ambient watch in Stage 01).
## Mounts res://assets/enemies/crow_sentry_front.glb with embedded takeoff, fly, glide, idle, walk clips.

@export var sweep_range_x: float = 5.5
@export var sweep_speed: float = 1.15
@export var detect_half_width: float = 1.8
@export var flare_duration: float = 0.8
@export var ambient_perch_only: bool = false
@export var glb_model_path: String = "res://assets/enemies/crow_sentry_front.glb"

var _time: float = 0.0
var _spot_timer: float = 0.0
var _alarm_cooldown: float = 0.0
var _beam_node: Node3D
var _beam_light: SpotLight3D
var _visual_root: Node3D
var _anim_player: AnimationPlayer
var _anim_lookup: Dictionary = {}
var _current_clip: String = ""

func _ready() -> void:
	if not ambient_perch_only:
		add_to_group("enemy")
	_beam_node = get_node_or_null("GazeBeam")
	if _beam_node:
		_beam_light = _beam_node.get_node_or_null("SpotLight3D") as SpotLight3D
		if ambient_perch_only:
			_beam_node.visible = false
	_visual_root = get_node_or_null("VisualRoot")
	_mount_glb()

func _mount_glb() -> void:
	if _visual_root == null or not ResourceLoader.exists(glb_model_path):
		return
	var mount := _visual_root.get_node_or_null("ModelMount") as Node3D
	if mount == null:
		mount = Node3D.new()
		mount.name = "ModelMount"
		_visual_root.add_child(mount)
	var model := GlbAssetLoader.mount_uniform_grounded(
		mount, glb_model_path, 0.72, 0.0, Vector3.ZERO,
		{"name": "CrowGlb", "roughness": 0.42, "metallic": 0.15, "enable_rim": true}
	)
	if model:
		var gray := _visual_root.get_node_or_null("GrayboxVisuals") as Node3D
		if gray:
			gray.visible = false
		_anim_player = _find_anim(model)
		if _anim_player:
			for raw_name in _anim_player.get_animation_list():
				var lower := String(raw_name).to_lower()
				var short_name := lower.get_slice("/", lower.get_slice_count("/") - 1)
				_anim_lookup[short_name] = String(raw_name)
				var a_res := _anim_player.get_animation(raw_name)
				if a_res:
					a_res.loop_mode = Animation.LOOP_LINEAR
			_play_anim("idle" if ambient_perch_only else "glide", 0.1, 1.0)

func _physics_process(delta: float) -> void:
	_time += delta
	if ambient_perch_only:
		if _visual_root:
			_visual_root.rotation.y = sin(_time * 0.65) * 0.45
		return

	_alarm_cooldown = maxf(0.0, _alarm_cooldown - delta)
	var scan_x := global_position.x + sin(_time * sweep_speed) * sweep_range_x
	var sweep_vel := cos(_time * sweep_speed)
	if _beam_node:
		_beam_node.global_position.x = scan_x
	if _visual_root:
		var target_yaw := (PI * 0.5) if sweep_vel >= 0.0 else (-PI * 0.5)
		_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, target_yaw, clampf(delta * 6.0, 0.0, 1.0))
		_visual_root.position.y = sin(_time * 2.4) * 0.12

	var players := get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return
	var player := players[0] as ChotuController25D
	if player == null:
		return

	var in_beam := absf(player.global_position.x - scan_x) <= detect_half_width
	var exposed := not player.is_in_crawlspace and (not player.is_crouching or absf(player.velocity.x) > 0.25 or GullyChaosDirector.lightning_timer > 0.0)

	if in_beam and exposed:
		_spot_timer += delta
		_play_anim("fly", 0.08, 1.55)
		if _beam_light:
			_beam_light.light_color = Color(1.0, 0.34, 0.22)
		GullyChaosDirector.register_predator_pressure(get_instance_id(), clampf(_spot_timer / flare_duration, 0.35, 1.0))
		if _spot_timer >= flare_duration and _alarm_cooldown <= 0.0:
			_alarm_cooldown = 4.0
			_spot_timer = 0.0
			_play_anim("takeoff", 0.06, 1.35)
			GullyEventBus.crow_alarm_triggered.emit(player.global_position)
			GullyAudioManager.play_sfx("sfx_rat_swarm_hiss_surge_oneshot", global_position, true, 24.0)
	else:
		_spot_timer = maxf(0.0, _spot_timer - delta * 2.0)
		_play_anim("glide", 0.2, 1.0)
		if _beam_light:
			_beam_light.light_color = Color(0.82, 0.90, 1.0)
		GullyChaosDirector.register_predator_pressure(get_instance_id(), 0.0)

func reset_to_anchor() -> void:
	_spot_timer = 0.0
	_alarm_cooldown = 0.0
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
