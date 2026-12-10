class_name GiantBrain
extends Node3D
## Colossal Environmental Boss (ChaiStallGiant Stage 03, GiantSweeper Stage 09, GiantColossus Stage 10).
## Mounts its specific rigged giant GLB facing +Z toward Chotu and drives looming walk/idle/crouch_walk/sprint clips.

@export var sweep_span_x: float = 12.0
@export var sweep_speed: float = 0.75
@export var beam_half_width: float = 2.4
@export var exposure_kill_sec: float = 0.70
@export var stomp_interval_sec: float = 3.6
@export var glb_model_path: String = "res://assets/enemies/giant_colossus_front.glb"
@export var giant_height: float = 8.2

var _time: float = 0.0
var _stomp_timer: float = 0.0
var _caught_timer: float = 0.0
var _distract_timer: float = 0.0
var _distract_x: float = 0.0
var _beam_node: Node3D
var _visual_root: Node3D
var _anim_player: AnimationPlayer
var _anim_lookup: Dictionary = {}
var _current_clip: String = ""

func _ready() -> void:
	add_to_group("enemy")
	_beam_node = get_node_or_null("SearchlightBeam")
	_visual_root = get_node_or_null("VisualRoot")
	_mount_glb()
	GullyEventBus.noise_emitted.connect(_on_noise_emitted)

func _mount_glb() -> void:
	if _visual_root == null or not ResourceLoader.exists(glb_model_path):
		return
	var mount := _visual_root.get_node_or_null("ModelMount") as Node3D
	if mount == null:
		mount = Node3D.new()
		mount.name = "ModelMount"
		_visual_root.add_child(mount)
	# Giant GLBs face +Z — standing at Z = -5.5 looking straight toward Chotu at Z = 0.0!
	var model := GlbAssetLoader.mount_uniform_grounded(
		mount, glb_model_path, giant_height, 0.0, Vector3.ZERO,
		{
			"name": "GiantGlb",
			"roughness": 0.72,
			"enable_rim": true,
			"tint": Color(0.76, 0.78, 0.86),
		}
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
			_play_anim("idle", 0.15, 0.55)

func _physics_process(delta: float) -> void:
	_time += delta
	_stomp_timer += delta
	if _stomp_timer >= stomp_interval_sec:
		_stomp_timer = 0.0
		GullyEventBus.camera_trauma_requested.emit(0.22, global_position)

	var beam_x := global_position.x + sin(_time * sweep_speed) * sweep_span_x
	if _distract_timer > 0.0:
		_distract_timer -= delta
		beam_x = lerpf(beam_x, _distract_x, 0.85)
	if _beam_node:
		_beam_node.global_position.x = beam_x
	if _visual_root:
		var look_yaw := clampf((beam_x - global_position.x) * 0.025, -0.45, 0.45)
		_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, look_yaw, clampf(delta * 3.0, 0.0, 1.0))

	var players := get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return
	var player := players[0] as ChotuController25D
	if player == null:
		return

	var dist_x := absf(player.global_position.x - beam_x)
	var in_beam := dist_x <= beam_half_width and not player.is_in_crawlspace
	var proximity_p := clampf(1.0 - (absf(player.global_position.x - global_position.x) / 28.0), 0.0, 0.9)
	GullyChaosDirector.register_predator_pressure(get_instance_id(), 1.0 if in_beam else proximity_p)

	if in_beam:
		_caught_timer += delta
		_play_anim("crouch_walk", 0.12, 0.95)
		if _caught_timer >= exposure_kill_sec:
			_caught_timer = 0.0
			GullyEventBus.player_died.emit(&"giant_searchlight", global_position)
	else:
		_caught_timer = maxf(0.0, _caught_timer - delta * 2.0)
		_play_anim("walk" if absf(cos(_time * sweep_speed)) > 0.35 else "idle", 0.25, 0.52)

func _on_noise_emitted(world_pos: Vector3, _intensity: float, _radius: float, tag: StringName) -> void:
	if tag == &"decoy_clang":
		_distract_x = world_pos.x
		_distract_timer = 4.5

func reset_to_anchor() -> void:
	_caught_timer = 0.0
	_distract_timer = 0.0
	_play_anim("idle", 0.15, 0.55)
	GullyChaosDirector.register_predator_pressure(get_instance_id(), 0.0)

func _play_anim(clip: String, blend: float = 0.15, speed: float = 0.6) -> void:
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
