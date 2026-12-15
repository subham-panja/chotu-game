class_name StoryWhisperZone
extends Area3D
## One-shot atmospheric narrative whisper trigger along a stage's story beats.

@export var whisper_text: String = ""
@export var duration_sec: float = 5.0
@export var trigger_once: bool = true

var _triggered: bool = false

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1 << 1 # Layer 2: Chotu
	monitoring = true
	monitorable = false
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	if _triggered and trigger_once:
		return
	if not body.is_in_group("player"):
		return
	if whisper_text.is_empty():
		return
	_triggered = true
	GullyEventBus.story_whisper_requested.emit(whisper_text, duration_sec)
