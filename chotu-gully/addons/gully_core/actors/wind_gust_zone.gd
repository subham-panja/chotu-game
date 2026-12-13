class_name WindGustZone
extends Area3D
## Periodic monsoon rooftop wind gust (Stage 07 Bandar Rooftops) pushing Chotu unless sheltered behind water tanks or chimneys.

@export var gust_force_x: float = -3.8
@export var gust_on_sec: float = 2.2
@export var gust_off_sec: float = 3.5

var _timer: float = 0.0
var _player_inside: ChotuController25D = null

func _ready() -> void:
	collision_layer = 1 << 4
	collision_mask = 1 << 1
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _physics_process(delta: float) -> void:
	_timer = fmod(_timer + delta, gust_on_sec + gust_off_sec)
	var gusting := _timer < gust_on_sec
	if _player_inside:
		var shielded := _player_inside.is_in_crawlspace
		_player_inside.set_external_wind(gust_force_x if (gusting and not shielded) else 0.0)

func _on_body_entered(body: Node3D) -> void:
	if body is ChotuController25D:
		_player_inside = body as ChotuController25D

func _on_body_exited(body: Node3D) -> void:
	if body == _player_inside:
		_player_inside.set_external_wind(0.0)
		_player_inside = null
