class_name CrowSentry
extends Node3D
## Aerial Alarm Sentinel perched on overhead wires/eaves (Stage 06).
## Sweeps downward gaze cone; 0.8s wing-flare telegraph before cawing alarm (T -> 0.90).

@export var sweep_range_x: float = 5.5
@export var sweep_speed: float = 1.15
@export var detect_half_width: float = 1.8
@export var flare_duration: float = 0.8

var _time: float = 0.0
var _spot_timer: float = 0.0
var _alarm_cooldown: float = 0.0
var _beam_node: Node3D

func _ready() -> void:
	add_to_group("enemy")
	_beam_node = get_node_or_null("GazeBeam")

func _physics_process(delta: float) -> void:
	_time += delta
	_alarm_cooldown = maxf(0.0, _alarm_cooldown - delta)
	var scan_x := global_position.x + sin(_time * sweep_speed) * sweep_range_x
	if _beam_node:
		_beam_node.global_position.x = scan_x

	var players := get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return
	var player := players[0] as ChotuController25D
	if player == null:
		return

	var in_beam := absf(player.global_position.x - scan_x) <= detect_half_width
	var exposed := not player.is_in_crawlspace and (not player.is_crouching or absf(player.velocity.x) > 0.25 or GullyChaosDirector.lightning_timer > 0.0)

	if in_beam and exposed:
		_spot_timer += delta
		GullyChaosDirector.register_predator_pressure(get_instance_id(), clampf(_spot_timer / flare_duration, 0.35, 1.0))
		if _spot_timer >= flare_duration and _alarm_cooldown <= 0.0:
			_alarm_cooldown = 4.0
			_spot_timer = 0.0
			GullyEventBus.crow_alarm_triggered.emit(player.global_position)
			GullyAudioManager.play_sfx("sfx_rat_swarm_hiss_surge_oneshot", global_position, true, 24.0)
	else:
		_spot_timer = maxf(0.0, _spot_timer - delta * 2.0)
		GullyChaosDirector.register_predator_pressure(get_instance_id(), 0.0)

func reset_to_anchor() -> void:
	_spot_timer = 0.0
	_alarm_cooldown = 0.0
	GullyChaosDirector.register_predator_pressure(get_instance_id(), 0.0)
