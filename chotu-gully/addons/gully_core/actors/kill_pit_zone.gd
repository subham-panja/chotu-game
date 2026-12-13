class_name KillPitZone
extends Area3D
## Instant-respawn lethal hazard pit (rushing gutter drain, sizzling kadhai pit, flooded storm nala).

@export var cause_tag: StringName = &"gutter_fall"

func _ready() -> void:
	collision_layer = 1 << 2
	collision_mask = 1 << 1
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and not GullyCheckpointManager.is_in_spawn_grace():
		GullyEventBus.player_died.emit(cause_tag, global_position)
