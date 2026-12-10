class_name AlleyCat
extends Node3D
## Elevated Shelf Stalker (Stage 04 Halwai & Spice Lane). Patrols overhead shelves using rigged alley_cat_front.glb.

@export var patrol_span_x: float = 8.0
@export var patrol_speed: float = 2.6
@export var detect_radius_x: float = 2.5
@export var glb_model_path: String = "res://assets/enemies/alley_cat_front.glb"

var _origin_x: float = 0.0
var _time: float = 0.0
var _pounce_timer: float = 0.0
var _visual: Node3D
var _anim_player: AnimationPlayer
var _anim_lookup: Dictionary = {}
var _current_clip: String = ""

func _ready() -> void:
	add_to_group("enemy")
	_origin_x = global_position.x
	_mount_glb()

func _mount_glb() -> void:
	if not ResourceLoader.exists(glb_model_path):
		return
	var old_vis := get_node_or_null("CatVisual") as Node3D
	if old_vis:
		old_vis.visible = false
	_visual = Node3D.new()
	_visual.name = "CatGlbRoot"
	add_child(_visual)
	var model := GlbAssetLoader.mount_uniform_grounded(
		_visual, glb_model_path, 0.78, 90.0, Vector3.ZERO,
		{"name": "AlleyCatGlb", "roughness": 0.58, "enable_rim": true}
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
			_play_anim("sneak", 0.1, 1.0)

func _physics_process(delta: float) -> void:
	_time += delta
	global_position.x = _origin_x + sin(_time * 0.65) * patrol_span_x
	var vel_x := cos(_time * 0.65)
	if _visual:
		var yaw := 0.0 if vel_x >= 0.0 else PI
		_visual.rotation.y = lerp_angle(_visual.rotation.y, yaw, clampf(delta * 8.0, 0.0, 1.0))

	var players := get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return
	var player := players[0] as ChotuController25D
	if player == null:
		return
	var beneath := absf(player.global_position.x - global_position.x) < detect_radius_x
	var exposed := not player.is_in_crawlspace and not player.is_crouching
	GullyChaosDirector.register_predator_pressure(get_instance_id(), 0.85 if beneath else 0.15)
	if beneath and exposed:
		_pounce_timer += delta
		_play_anim("attack", 0.08, 1.25)
		if _pounce_timer >= 0.55:
			_pounce_timer = 0.0
			GullyEventBus.player_died.emit(&"alley_cat", global_position)
	else:
		_pounce_timer = maxf(0.0, _pounce_timer - delta * 2.0)
		_play_anim("sneak", 0.16, 1.05)

func reset_to_anchor() -> void:
	_pounce_timer = 0.0
	_play_anim("sneak", 0.1, 1.0)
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
