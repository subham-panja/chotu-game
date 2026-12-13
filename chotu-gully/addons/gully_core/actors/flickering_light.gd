class_name FlickeringLight
extends OmniLight3D
## Subtle warm lantern breathe or electrical fault spark flicker for Old Delhi streets.

@export var base_energy: float = 2.0
@export var flicker_amplitude: float = 0.22
@export var flicker_speed: float = 4.2
@export var spark_mode: bool = false

var _time: float = 0.0
var _phase: float = 0.0

func _ready() -> void:
	_phase = fmod(absf(global_position.x * 1.37 + global_position.y * 0.73), TAU)
	light_energy = base_energy

func _process(delta: float) -> void:
	if not visible:
		return
	_time += delta
	if spark_mode:
		var burst := sin(_time * 21.0 + _phase) * sin(_time * 7.3 + _phase * 1.7)
		if burst > 0.72:
			light_energy = base_energy + flicker_amplitude * 2.8
		elif burst < -0.65:
			light_energy = maxf(0.05, base_energy * 0.25)
		else:
			light_energy = base_energy * 0.55
	else:
		var wave := sin(_time * flicker_speed + _phase) * 0.65 + sin(_time * flicker_speed * 2.3 + _phase) * 0.35
		light_energy = maxf(0.1, base_energy + wave * flicker_amplitude)
