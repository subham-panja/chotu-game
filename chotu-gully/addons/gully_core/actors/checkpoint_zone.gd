class_name CheckpointZone
extends Area3D
## Invisible zero-HUD auto-save checkpoint trigger placed every 30-60s of progression.

@export var checkpoint_id: String = "CP_01A"
@export var stage_id: int = 1
@export var spawn_offset: Vector3 = Vector3(0.0, 0.25, 0.0)

var _activated: bool = false

func _ready() -> void:
	collision_layer = 1 << 4
	collision_mask = 1 << 1
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	if _activated or not body.is_in_group("player"):
		return
	_activated = true
	GullyEventBus.checkpoint_activated.emit(checkpoint_id, global_position + spawn_offset, stage_id)
