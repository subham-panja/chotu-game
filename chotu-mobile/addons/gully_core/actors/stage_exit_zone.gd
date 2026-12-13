class_name StageExitZone
extends Area3D
## Seamless stage completion portal transitioning from Stage N to Stage N+1 (or Demo End after Stage 10).

@export var completed_stage_id: int = 1

var _triggered: bool = false

func _ready() -> void:
	collision_layer = 1 << 4
	collision_mask = 1 << 1
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	if _triggered or not body.is_in_group("player"):
		return
	_triggered = true
	if body is CharacterBody3D:
		(body as CharacterBody3D).velocity = Vector3.ZERO
	body.set_physics_process(false)
	GullyEventBus.stage_completed.emit(completed_stage_id)
