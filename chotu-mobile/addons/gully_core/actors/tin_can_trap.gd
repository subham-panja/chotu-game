class_name TinCanTrap
extends Area3D
## Acoustic tripwire (Stage 02 X=138.0). Walking/sprinting upright clatters cans (N=0.85) waking DogStalker.

@export var warning_whisper: String = "Tin cans clattered across the cobbles! Crouch [C] to creep past silently."

var _triggered: bool = false
var _visual_node: Node3D
var _initial_visual_xform: Transform3D
var _has_initial_xform: bool = false
var _whisper_shown: bool = false

func _ready() -> void:
	add_to_group("resettable_prop")
	collision_layer = 1 << 4
	collision_mask = 1 << 1
	body_entered.connect(_on_body_entered)
	call_deferred("_cache_visual")

func _cache_visual() -> void:
	_visual_node = get_node_or_null("TinCanVisual")
	if _visual_node == null:
		for c in get_children():
			if c is Node3D and not (c is CollisionShape3D):
				_visual_node = c as Node3D
				break
	if _visual_node:
		_initial_visual_xform = _visual_node.transform
		_has_initial_xform = true

func _on_body_entered(body: Node3D) -> void:
	if _triggered or not body.is_in_group("player"):
		return
	# Crouch-creeping silently slips past the cans safely
	if body is ChotuController25D and (body as ChotuController25D).is_crouching:
		return
	_triggered = true
	GullyAudioManager.play_sfx("sfx_s2_tin_can_clatter_oneshot", global_position, true, 18.0)
	GullyEventBus.noise_emitted.emit(global_position, 0.85, 14.0, &"tin_can_trap")
	GullyEventBus.camera_trauma_requested.emit(0.15, global_position)
	if not _whisper_shown and not warning_whisper.is_empty():
		_whisper_shown = true
		GullyEventBus.story_whisper_requested.emit(warning_whisper, 3.8)
	_animate_can_scatter(body)

func _animate_can_scatter(body: Node3D) -> void:
	if _visual_node == null:
		_cache_visual()
	if _visual_node == null:
		return
	var dir := 1.0 if global_position.x >= body.global_position.x else -1.0
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(_visual_node, "position", _initial_visual_xform.origin + Vector3(dir * 0.72, 0.24, 0.16), 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(_visual_node, "rotation_degrees", Vector3(24.0, dir * 55.0, -dir * 42.0), 0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.chain().tween_property(_visual_node, "position", _initial_visual_xform.origin + Vector3(dir * 0.96, 0.0, 0.22), 0.18).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)

func reset_prop() -> void:
	_triggered = false
	if _visual_node and _has_initial_xform:
		_visual_node.transform = _initial_visual_xform
