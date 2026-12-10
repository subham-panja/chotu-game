class_name TinCanTrap
extends Area3D
## Acoustic tripwire (Stage 02 X=138.0). Walking/sprinting upright clatters cans (N=0.85) waking DogStalker.

var _triggered: bool = false

func _ready() -> void:
	add_to_group("resettable_prop")
	collision_layer = 1 << 4
	collision_mask = 1 << 1
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	if _triggered or not body.is_in_group("player"):
		return
	# Crouch-creeping silently slips past the cans safely
	if body is ChotuController25D and (body as ChotuController25D).is_crouching:
		return
	_triggered = true
	GullyAudioManager.play_sfx("sfx_s2_tin_can_clatter_oneshot", global_position, true, 18.0)
	GullyEventBus.noise_emitted.emit(global_position, 0.85, 14.0, &"tin_can_trap")

func reset_prop() -> void:
	_triggered = false
