class_name SteamValve
extends Area3D
## Interactive red shutoff wheel turned by Chotu's bare hands to disable a linked SteamHazard.

@export var target_hazard_path: NodePath
@export var hold_duration: float = 1.2

var _progress: float = 0.0
var _is_closed: bool = false
var _wheel_node: Node3D

func _ready() -> void:
	collision_layer = 1 << 4
	collision_mask = 1 << 1
	_wheel_node = get_node_or_null("WheelVisual")
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func get_interact_label() -> String:
	return "Closed" if _is_closed else "Turn Valve"

func interact_hold(_player: Node, delta: float) -> void:
	if _is_closed:
		return
	if _progress == 0.0:
		GullyAudioManager.play_sfx("sfx_s2_valve_wheel_turn_oneshot", global_position, true, 12.0)
	_progress += delta
	if _wheel_node:
		_wheel_node.rotate_z(delta * 4.5)
	if _progress >= hold_duration:
		_is_closed = true
		var hazard := get_node_or_null(target_hazard_path)
		if hazard and hazard.has_method("shut_off"):
			hazard.shut_off()
		GullyEventBus.camera_trauma_requested.emit(0.18, global_position)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("register_interactable"):
		body.register_interactable(self)

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("unregister_interactable"):
		body.unregister_interactable(self)
