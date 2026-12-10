class_name PigeonFlock
extends Area3D
## Acoustic Alarm Roost Flock (Stage 05 Tailor's Cloth Gully).
## Walking/sprinting beneath low rafters flushes pigeons, emitting N=0.90 alerting nearby dogs.

var _flushed: bool = false

func _ready() -> void:
	add_to_group("resettable_prop")
	collision_layer = 1 << 4
	collision_mask = 1 << 1
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	if _flushed or not body.is_in_group("player"):
		return
	if body is ChotuController25D and (body as ChotuController25D).is_crouching:
		return
	_flushed = true
	GullyAudioManager.play_sfx("sfx_chotu_raincoat_rustle", global_position, true, 18.0)
	GullyEventBus.noise_emitted.emit(global_position, 0.90, 20.0, &"pigeon_alarm")
	GullyChaosDirector.bump_tension(0.75)

func reset_prop() -> void:
	_flushed = false
