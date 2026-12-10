class_name PuddleZone
extends Area3D
## Shallow rainwater puddle amplifying footsteps unless Chotu crouch-creeps.

func _ready() -> void:
	collision_layer = 1 << 4
	collision_mask = 1 << 1
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("enter_puddle"):
		body.enter_puddle()

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("exit_puddle"):
		body.exit_puddle()
