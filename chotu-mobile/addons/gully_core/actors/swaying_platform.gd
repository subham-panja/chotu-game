class_name SwayingPlatform
extends AnimatableBody3D
## Oscillating 2.5D platform for hanging spice sacks (Stage 04), floating tea crates (Stage 08), and clotheslines (Stage 07).

@export var sway_axis: Vector3 = Vector3(0.45, 0.0, 0.0)
@export var sway_speed: float = 1.6
@export var phase_offset: float = 0.0

var _origin: Vector3
var _time: float = 0.0

func _ready() -> void:
	_origin = global_position
	sync_to_physics = true
	collision_layer = 1 << 0
	collision_mask = (1 << 1) | (1 << 2) | (1 << 3)

func _physics_process(delta: float) -> void:
	_time += delta
	global_position = _origin + sway_axis * sin(_time * sway_speed + phase_offset)
