class_name SteamHazard
extends Area3D
## Lethal scalding steam jet (continuous or rhythmic cycle) shut off by a linked SteamValve.

@export var is_continuous: bool = true
@export var cycle_on_sec: float = 2.6
@export var cycle_off_sec: float = 2.4
@export var disabled: bool = false

var _timer: float = 0.0
var _jet_active: bool = true
var _visual_mesh: MeshInstance3D

func _ready() -> void:
	collision_layer = 1 << 2
	collision_mask = 1 << 1
	_visual_mesh = get_node_or_null("SteamVisual")
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	if disabled:
		_set_active(false)
		return
	if is_continuous:
		_set_active(true)
	else:
		_timer += delta
		var total := cycle_on_sec + cycle_off_sec
		var phase := fmod(_timer, total)
		_set_active(phase < cycle_on_sec)

func shut_off() -> void:
	disabled = true
	_set_active(false)

func _set_active(active: bool) -> void:
	_jet_active = active
	monitoring = active
	if _visual_mesh:
		_visual_mesh.visible = active

func _on_body_entered(body: Node3D) -> void:
	if _jet_active and body.is_in_group("player"):
		GullyEventBus.player_died.emit(&"steam_scald", global_position)
