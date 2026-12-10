class_name ClimbableCable
extends Area3D
## Climbable overhead power cable, bicycle ladder, iron wall rungs, or Haveli drainpipe.

@export var label: String = "Climb"

func _ready() -> void:
	collision_layer = 1 << 4
	collision_mask = 1 << 1
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func get_interact_label() -> String:
	return label

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("register_interactable"):
		body.register_interactable(self)

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("unregister_interactable"):
		body.unregister_interactable(self)
