class_name DepthWalkZone
extends Area3D
## Contextual 4-Directional (W/A/S/D) Depth Movement Zone.
## Outside a DepthWalkZone, Chotu moves strictly 2-directionally (A/D along X) with W/S disabled.
## Inside a DepthWalkZone (courtyards, intersections, auto-rickshaw bays, bazaar plazas),
## W/S activates full 4-directional / 360-degree movement and Chotu turns his face/body
## smoothly toward his exact 3D travel direction like a full 3D game.

@export var zone_id: String = "DepthZone_Default"
@export var zone_label: String = "Courtyard"
@export var z_min: float = -1.45
@export var z_max: float = 1.35
@export var return_z_center: float = 0.0

func _ready() -> void:
	collision_layer = 1 << 4 # Layer 5: TriggerZone
	collision_mask = 1 << 1  # Layer 2: Player
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func get_zone_config() -> Dictionary:
	return {
		"id": zone_id,
		"label": zone_label,
		"z_min": z_min,
		"z_max": z_max,
		"return_z": return_z_center,
	}

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("enter_depth_zone"):
		body.enter_depth_zone(get_zone_config())

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("exit_depth_zone"):
		body.exit_depth_zone(zone_id)
