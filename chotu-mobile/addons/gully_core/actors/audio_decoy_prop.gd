class_name AudioDecoyProp
extends Area3D
## Interactive brass lota / tin decoy (Stage 09) pushed off ledges to distract GiantSweeper or DogStalker.

var _used: bool = false

func _ready() -> void:
	add_to_group("resettable_prop")
	collision_layer = 1 << 4
	collision_mask = 1 << 1
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func get_interact_label() -> String:
	return "Push Decoy"

func interact_hold(_player: Node, _delta: float) -> void:
	if _used:
		return
	_used = true
	GullyAudioManager.play_sfx("sfx_s2_tin_can_clatter_oneshot", global_position, true, 22.0)
	GullyEventBus.noise_emitted.emit(global_position + Vector3(3.0, 0.0, 0.0), 0.92, 22.0, &"decoy_clang")

func reset_prop() -> void:
	_used = false

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("register_interactable"):
		body.register_interactable(self)

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("unregister_interactable"):
		body.unregister_interactable(self)
