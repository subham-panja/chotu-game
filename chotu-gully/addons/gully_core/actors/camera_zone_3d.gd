class_name CameraZone3D
extends Area3D
## Designer-placed camera framing override for vista reveals, crawlspaces, and puzzle tableaus.

@export var zone_id: String = "CameraZone_Default"
@export var camera_offset: Vector3 = Vector3(1.2, 2.0, 8.6)
@export var camera_fov: float = 40.0
@export var camera_pitch: float = -6.0

func _ready() -> void:
	collision_layer = 1 << 4
	collision_mask = 1 << 1
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		GullyEventBus.camera_zone_entered.emit({
			"id": zone_id,
			"offset": camera_offset,
			"fov": camera_fov,
			"pitch": camera_pitch,
		})

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		GullyEventBus.camera_zone_exited.emit(zone_id)
