class_name InteractableProp
extends RigidBody3D
## Pushable/Pullable 2.5D puzzle prop (RaddiCrate, BrassThaliStack, AluminumKettle) locked to Z=0.0.

@export var interact_label: String = "Grab"
@export var min_x_limit: float = -999.0
@export var max_x_limit: float = 999.0

var _initial_transform: Transform3D
var _is_grabbed: bool = false

func _ready() -> void:
	add_to_group("resettable_prop")
	_initial_transform = global_transform
	collision_layer = 1 << 3 # Layer 4: Interactable
	collision_mask = (1 << 0) | (1 << 1) | (1 << 3)
	axis_lock_linear_z = true
	axis_lock_angular_x = true
	axis_lock_angular_y = true
	axis_lock_angular_z = true

	var detector := Area3D.new()
	detector.name = "GrabDetector"
	detector.collision_layer = 1 << 4
	detector.collision_mask = 1 << 1
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.9, 1.4, 1.6)
	col.shape = box
	detector.add_child(col)
	add_child(detector)
	detector.body_entered.connect(_on_body_entered)
	detector.body_exited.connect(_on_body_exited)

func get_interact_label() -> String:
	return interact_label

func begin_grab(_player: Node) -> void:
	_is_grabbed = true

func end_grab() -> void:
	_is_grabbed = false
	linear_velocity.x = 0.0

func apply_push_pull(speed_x: float, delta: float) -> void:
	if not _is_grabbed:
		return
	var next_x := clampf(global_position.x + speed_x * delta, min_x_limit, max_x_limit)
	global_position.x = next_x
	linear_velocity.x = speed_x * 0.5

func reset_prop() -> void:
	_is_grabbed = false
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	global_transform = _initial_transform

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("register_interactable"):
		body.register_interactable(self)

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("unregister_interactable"):
		body.unregister_interactable(self)
