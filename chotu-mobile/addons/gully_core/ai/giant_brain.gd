class_name GiantBrain
extends Node3D
## Colossal Environmental Boss (ChaiStallGiant Stage 03, GiantSweeper Stage 09, GiantColossus Stage 10).
## Sweeps searchlight/broom across Z=0.0; Chotu must duck into solid crawlspace cover before 0.7s exposure.

@export var sweep_span_x: float = 12.0
@export var sweep_speed: float = 0.75
@export var beam_half_width: float = 2.4
@export var exposure_kill_sec: float = 0.70
@export var stomp_interval_sec: float = 3.6

var _time: float = 0.0
var _stomp_timer: float = 0.0
var _caught_timer: float = 0.0
var _distract_timer: float = 0.0
var _distract_x: float = 0.0
var _beam_node: Node3D

func _ready() -> void:
	add_to_group("enemy")
	_beam_node = get_node_or_null("SearchlightBeam")
	GullyEventBus.noise_emitted.connect(_on_noise_emitted)

func _physics_process(delta: float) -> void:
	_time += delta
	_stomp_timer += delta
	if _stomp_timer >= stomp_interval_sec:
		_stomp_timer = 0.0
		GullyEventBus.camera_trauma_requested.emit(0.22, global_position)

	var beam_x := global_position.x + sin(_time * sweep_speed) * sweep_span_x
	if _distract_timer > 0.0:
		_distract_timer -= delta
		beam_x = lerpf(beam_x, _distract_x, 0.85)
	if _beam_node:
		_beam_node.global_position.x = beam_x

	var players := get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return
	var player := players[0] as ChotuController25D
	if player == null:
		return

	var dist_x := absf(player.global_position.x - beam_x)
	var in_beam := dist_x <= beam_half_width and not player.is_in_crawlspace
	var proximity_p := clampf(1.0 - (absf(player.global_position.x - global_position.x) / 28.0), 0.0, 0.9)
	GullyChaosDirector.register_predator_pressure(get_instance_id(), 1.0 if in_beam else proximity_p)

	if in_beam:
		_caught_timer += delta
		if _caught_timer >= exposure_kill_sec:
			_caught_timer = 0.0
			GullyEventBus.player_died.emit(&"giant_searchlight", global_position)
	else:
		_caught_timer = maxf(0.0, _caught_timer - delta * 2.0)

func _on_noise_emitted(world_pos: Vector3, _intensity: float, _radius: float, tag: StringName) -> void:
	if tag == &"decoy_clang":
		_distract_x = world_pos.x
		_distract_timer = 4.5

func reset_to_anchor() -> void:
	_caught_timer = 0.0
	_distract_timer = 0.0
	GullyChaosDirector.register_predator_pressure(get_instance_id(), 0.0)
