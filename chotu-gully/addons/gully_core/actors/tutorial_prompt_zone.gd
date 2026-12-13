class_name TutorialPromptZone
extends Area3D
## First-Time Contextual Gameplay Button Indicator Trigger.
## Fires once per session when Chotu reaches a mechanic for the first time,
## displaying a sleek AAA keycap + action callout that clears cleanly once performed.

@export var prompt_id: String = ""
@export var key_text: String = "A / D"
@export var action_name_for_glyph: StringName = &""
@export var key_prefix: String = ""
@export var headline: String = "Move Through the Gully"
@export var detail: String = "Step slowly to stay quiet on wet cobblestones."
@export var dismiss_action: StringName = &""
@export var one_shot_per_session: bool = true

static var _shown_prompt_ids: Dictionary = {}

var _player_inside: bool = false
var _dismissed: bool = false

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1 << 1
	monitoring = true
	monitorable = false
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_check_initial_player_overlap.call_deferred()

func _check_initial_player_overlap() -> void:
	if not is_inside_tree():
		return
	await get_tree().physics_frame
	if not is_inside_tree():
		return
	await get_tree().physics_frame
	if not is_inside_tree() or _dismissed or _player_inside:
		return
	for body in get_overlapping_bodies():
		if body is Node3D and body.is_in_group("player"):
			_on_body_entered(body as Node3D)
			return

static func reset_session_tutorials() -> void:
	_shown_prompt_ids.clear()

func _resolved_key_text() -> String:
	if action_name_for_glyph != &"":
		var gsm := get_node_or_null("/root/GameSettingsManager")
		if gsm and gsm.has_method("get_action_glyph"):
			var g := String(gsm.get_action_glyph(action_name_for_glyph))
			if not g.is_empty() and g != "UNBOUND" and g != "--":
				return ("%s%s" % [key_prefix, g]) if not key_prefix.is_empty() else g
	return key_text

func _on_body_entered(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return
	if _dismissed:
		return
	if one_shot_per_session and not prompt_id.is_empty() and _shown_prompt_ids.has(prompt_id):
		return
	_player_inside = true
	if not prompt_id.is_empty():
		_shown_prompt_ids[prompt_id] = true
	GullyEventBus.tutorial_prompt_requested.emit(
		prompt_id,
		_resolved_key_text(),
		headline,
		detail,
		dismiss_action
	)

func _on_body_exited(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return
	if _player_inside:
		_player_inside = false
		_dismissed = true
		GullyEventBus.tutorial_prompt_cleared.emit(prompt_id)
