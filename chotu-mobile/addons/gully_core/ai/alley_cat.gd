class_name AlleyCat
extends Node3D
## Elevated Shelf Stalker (Stage 04 Halwai & Spice Lane). Patrols overhead spice shelves and pounces if Chotu stands upright.

@export var patrol_span_x: float = 8.0
@export var patrol_speed: float = 2.6
@export var detect_radius_x: float = 2.5

var _origin_x: float = 0.0
var _time: float = 0.0
var _pounce_timer: float = 0.0

func _ready() -> void:
	add_to_group("enemy")
	_origin_x = global_position.x

func _physics_process(delta: float) -> void:
	_time += delta
	global_position.x = _origin_x + sin(_time * 0.65) * patrol_span_x
	var players := get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return
	var player := players[0] as ChotuController25D
	if player == null:
		return
	var beneath := absf(player.global_position.x - global_position.x) < detect_radius_x
	var exposed := not player.is_in_crawlspace and not player.is_crouching
	GullyChaosDirector.register_predator_pressure(get_instance_id(), 0.85 if beneath else 0.15)
	if beneath and exposed:
		_pounce_timer += delta
		if _pounce_timer >= 0.55:
			_pounce_timer = 0.0
			GullyEventBus.player_died.emit(&"alley_cat", global_position)
	else:
		_pounce_timer = maxf(0.0, _pounce_timer - delta * 2.0)

func reset_to_anchor() -> void:
	_pounce_timer = 0.0
	GullyChaosDirector.register_predator_pressure(get_instance_id(), 0.0)
