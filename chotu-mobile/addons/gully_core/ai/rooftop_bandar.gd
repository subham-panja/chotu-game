class_name RooftopBandar
extends Node3D
## Territorial Old Delhi Rhesus Macaque (Stage 07 Bandar Rooftops).
## Guards rooftop gaps and hurls clay flowerpot hazards if Chotu sprints noisily in front of it.

@export var guard_radius: float = 7.5
@export var cooldown_sec: float = 2.8

var _cooldown: float = 0.0

func _ready() -> void:
	add_to_group("enemy")

func _physics_process(delta: float) -> void:
	_cooldown = maxf(0.0, _cooldown - delta)
	var players := get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return
	var player := players[0] as ChotuController25D
	if player == null:
		return
	var d := global_position.distance_to(player.global_position)
	if d < guard_radius and not player.is_in_crawlspace:
		GullyChaosDirector.register_predator_pressure(get_instance_id(), 0.75)
		if player.is_sprinting and _cooldown <= 0.0:
			_cooldown = cooldown_sec
			GullyAudioManager.play_sfx("sfx_s2_kulhad_clink_oneshot", player.global_position, true, 16.0)
			GullyEventBus.camera_trauma_requested.emit(0.35, global_position)
			if d < 2.2:
				GullyEventBus.player_died.emit(&"rooftop_bandar", global_position)
	else:
		GullyChaosDirector.register_predator_pressure(get_instance_id(), 0.0)

func reset_to_anchor() -> void:
	_cooldown = 0.0
	GullyChaosDirector.register_predator_pressure(get_instance_id(), 0.0)
