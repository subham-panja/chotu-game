class_name InspectableClueProp
extends Area3D
## Interactive environmental storytelling / utility prop (Clay Diya clue, Paan Stall check,
## Sparking Electric Meter Box toggle, Auto-Rickshaw headlight flicker).

@export var clue_id: String = ""
@export var interact_label: String = "Examine"
@export var inspected_label: String = ""
@export var whisper_text: String = ""
@export var whisper_duration: float = 4.2
@export var interact_sfx_id: String = "sfx_ui_menu_select_oneshot"
@export var noise_on_interact: float = 0.0
@export var noise_radius: float = 8.0
@export var trauma_amount: float = 0.08
@export var one_shot_pulse_light: bool = true
@export var toggle_light_path: NodePath
@export var toggle_light_paths: Array[NodePath] = []
@export var highlight_color: Color = Color(1.0, 0.68, 0.28)
@export var highlight_energy: float = 0.9

var _activated: bool = false
var _cooldown: float = 0.0
var _accent_light: OmniLight3D

func _ready() -> void:
	collision_layer = 1 << 4 # Layer 5: TriggerZone
	collision_mask = 1 << 1  # Layer 2: Player
	_accent_light = get_node_or_null("AccentLight")
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _physics_process(delta: float) -> void:
	if _cooldown > 0.0:
		_cooldown = maxf(0.0, _cooldown - delta)

func get_interact_label() -> String:
	if not toggle_light_path.is_empty() or not toggle_light_paths.is_empty():
		if _activated and not inspected_label.is_empty():
			return inspected_label
		return "Cut Power" if not _activated else "Restore Power"
	if _activated and not inspected_label.is_empty():
		return inspected_label
	return interact_label

func interact_hold(_player: Node, _delta: float) -> void:
	if _cooldown > 0.0:
		return
	_cooldown = 1.1
	_activated = not _activated

	if not interact_sfx_id.is_empty():
		GullyAudioManager.play_sfx(interact_sfx_id, global_position, true, 14.0)
	if noise_on_interact > 0.01:
		GullyEventBus.noise_emitted.emit(global_position, noise_on_interact, noise_radius, &"clue_interact")
	if trauma_amount > 0.0:
		GullyEventBus.camera_trauma_requested.emit(trauma_amount, global_position)
	if not clue_id.is_empty():
		GullyEventBus.story_clue_discovered.emit(clue_id)
	if not whisper_text.is_empty():
		GullyEventBus.story_whisper_requested.emit(whisper_text, whisper_duration)

	var toggled_any := false
	if not toggle_light_path.is_empty():
		var target := get_node_or_null(toggle_light_path)
		if target is Light3D:
			(target as Light3D).visible = not _activated
			toggled_any = true
	for path in toggle_light_paths:
		if not path.is_empty():
			var target := get_node_or_null(path)
			if target is Light3D:
				(target as Light3D).visible = not _activated
				toggled_any = true
	if not toggled_any and one_shot_pulse_light and _accent_light != null:
		var base_energy := _accent_light.light_energy
		var tw := create_tween()
		tw.tween_property(_accent_light, "light_energy", base_energy + 2.2, 0.25)
		tw.tween_property(_accent_light, "light_energy", maxf(base_energy, 0.55), 1.4)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("register_interactable"):
		body.register_interactable(self)

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("unregister_interactable"):
		body.unregister_interactable(self)
