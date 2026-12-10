class_name RatSwarm
extends Area3D
## Living ground hazard (Stages 01, 06, 08, 09). Countered via timed storm-water flush, steam bursts, or high ledges.

@export var surge_warn_distance: float = 2.6
@export var flushed_y_offset: float = 2.35

var is_flushed: bool = false
var _origin_y: float = 0.0
var _hiss_cooldown: float = 0.0

func _ready() -> void:
	add_to_group("enemy")
	_origin_y = global_position.y
	collision_layer = 1 << 2
	collision_mask = 1 << 1
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	_hiss_cooldown = maxf(0.0, _hiss_cooldown - delta)
	var target_y := _origin_y + (flushed_y_offset if is_flushed else 0.0)
	global_position.y = lerpf(global_position.y, target_y, clampf(delta * 8.0, 0.0, 1.0))
	monitoring = not is_flushed

	var players := get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return
	var d := global_position.distance_to((players[0] as Node3D).global_position)
	var p := clampf(1.0 - (d / 10.0), 0.0, 0.85) if not is_flushed else 0.1
	GullyChaosDirector.register_predator_pressure(get_instance_id(), p)
	if not is_flushed and d < surge_warn_distance and _hiss_cooldown <= 0.0:
		_hiss_cooldown = 2.2
		GullyAudioManager.play_sfx("sfx_rat_swarm_hiss_surge_oneshot", global_position, true, 14.0)

func set_flushed(flushed: bool) -> void:
	is_flushed = flushed

func reset_to_anchor() -> void:
	is_flushed = false
	global_position.y = _origin_y
	GullyChaosDirector.register_predator_pressure(get_instance_id(), 0.0)

func _on_body_entered(body: Node3D) -> void:
	if not is_flushed and body.is_in_group("player"):
		GullyEventBus.player_died.emit(&"rat_swarm", global_position)
