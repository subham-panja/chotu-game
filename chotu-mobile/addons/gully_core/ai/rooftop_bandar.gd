class_name RooftopBandar
extends Node3D
## Territorial Old Delhi Rhesus Macaque (Stage 07 Bandar Rooftops).
## Mounts rigged rooftop_bandar_front.glb with idle, sneak, run, and attack animations.

@export var guard_radius: float = 7.5
@export var cooldown_sec: float = 2.8
@export var glb_model_path: String = "res://assets/enemies/rooftop_bandar_front.glb"

var _cooldown: float = 0.0
var _visual: Node3D
var _anim_player: AnimationPlayer
var _anim_lookup: Dictionary = {}
var _current_clip: String = ""

func _ready() -> void:
	add_to_group("enemy")
	_mount_glb()

func _mount_glb() -> void:
	if not ResourceLoader.exists(glb_model_path):
		return
	var old_vis := get_node_or_null("BandarVisual") as Node3D
	if old_vis:
		old_vis.visible = false
	_visual = Node3D.new()
	_visual.name = "BandarGlbRoot"
	add_child(_visual)
	var model := GlbAssetLoader.mount_uniform_grounded(
		_visual, glb_model_path, 1.08, 90.0, Vector3.ZERO,
		{"name": "BandarGlb", "roughness": 0.65, "enable_rim": true}
	)
	if model:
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

func _physics_process(delta: float) -> void:
	_cooldown = maxf(0.0, _cooldown - delta)
	var players := get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return
	var player := players[0] as ChotuController25D
	if player == null:
		return
	var d := global_position.distance_to(player.global_position)
	if _visual:
		var yaw := 0.0 if player.global_position.x >= global_position.x else PI
		_visual.rotation.y = lerp_angle(_visual.rotation.y, yaw, clampf(delta * 7.0, 0.0, 1.0))

	if d < guard_radius and not player.is_in_crawlspace:
		GullyChaosDirector.register_predator_pressure(get_instance_id(), 0.75)
		if player.is_sprinting and _cooldown <= 0.0:
			_cooldown = cooldown_sec
			_play_anim("attack", 0.08, 1.35)
			GullyAudioManager.play_sfx("sfx_s2_kulhad_clink_oneshot", player.global_position, true, 16.0)
			GullyEventBus.camera_trauma_requested.emit(0.35, global_position)
			if d < 2.2:
				GullyEventBus.player_died.emit(&"rooftop_bandar", global_position)
		elif _cooldown <= 0.0:
			_play_anim("sneak", 0.15, 1.1)
	else:
		_play_anim("idle", 0.2, 1.0)
		GullyChaosDirector.register_predator_pressure(get_instance_id(), 0.0)

func reset_to_anchor() -> void:
	_cooldown = 0.0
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
