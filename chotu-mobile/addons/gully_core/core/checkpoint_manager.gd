extends Node
## CheckpointManager Autoload — Zero-HUD auto-save, instant respawn (<0.8s), and death tracking.

const SAVE_PATH := "user://chotu_save.json"

var active_checkpoint_id: String = "CP_01A"
var active_spawn_position: Vector3 = Vector3(0.5, 0.2, 0.0)
var active_stage_id: int = 1
var total_deaths: int = 0
var play_time_seconds: float = 0.0
var is_respawning: bool = false

func _ready() -> void:
	load_progress()
	GullyEventBus.checkpoint_activated.connect(_on_checkpoint_activated)
	GullyEventBus.player_died.connect(_on_player_died)

func _process(delta: float) -> void:
	if not get_tree().paused:
		play_time_seconds += delta

func set_stage_spawn(stage_id: int, checkpoint_id: String, spawn_pos: Vector3) -> void:
	active_stage_id = stage_id
	active_checkpoint_id = checkpoint_id
	active_spawn_position = spawn_pos

func _on_checkpoint_activated(checkpoint_id: String, world_pos: Vector3, stage_id: int) -> void:
	if checkpoint_id == active_checkpoint_id and stage_id == active_stage_id:
		return
	active_checkpoint_id = checkpoint_id
	active_spawn_position = world_pos
	active_stage_id = stage_id
	GullyAudioManager.play_ui("sfx_ui_checkpoint_ember_oneshot")
	save_progress()

func _on_player_died(_cause: StringName, _killer_pos: Vector3) -> void:
	if is_respawning:
		return
	is_respawning = true
	total_deaths += 1
	GullyAudioManager.play_ui("sfx_player_caught_hurt_oneshot")
	GullyEventBus.camera_trauma_requested.emit(0.65, active_spawn_position)
	PlatformBridge.trigger_haptic(140, 0.9)
	save_progress()

	# 0.75s visceral fail cut then instant respawn
	await get_tree().create_timer(0.75, false).timeout
	respawn_player_now()

func respawn_player_now() -> void:
	var players := get_tree().get_nodes_in_group("player")
	for p in players:
		if p is Node3D:
			p.global_position = active_spawn_position
		if p.has_method("reset_after_respawn"):
			p.reset_after_respawn(active_spawn_position)
	for enemy in get_tree().get_nodes_in_group("enemy"):
		if enemy.has_method("reset_to_anchor"):
			enemy.reset_to_anchor()
	for prop in get_tree().get_nodes_in_group("resettable_prop"):
		if prop.has_method("reset_prop"):
			prop.reset_prop()
	is_respawning = false
	GullyEventBus.player_respawned.emit(active_spawn_position)

func save_progress() -> void:
	var data := {
		"active_stage_id": active_stage_id,
		"active_checkpoint_id": active_checkpoint_id,
		"spawn": [active_spawn_position.x, active_spawn_position.y, active_spawn_position.z],
		"total_deaths": total_deaths,
		"play_time_seconds": play_time_seconds,
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data, "\t"))
		file.close()

func load_progress() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not file:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) == TYPE_DICTIONARY:
		active_stage_id = int(parsed.get("active_stage_id", 1))
		active_checkpoint_id = String(parsed.get("active_checkpoint_id", "CP_01A"))
		total_deaths = int(parsed.get("total_deaths", 0))
		play_time_seconds = float(parsed.get("play_time_seconds", 0.0))
		var sp: Variant = parsed.get("spawn", [0.5, 0.2, 0.0])
		if sp is Array and sp.size() == 3:
			active_spawn_position = Vector3(float(sp[0]), float(sp[1]), float(sp[2]))
