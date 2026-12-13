extends Node
## CheckpointManager Autoload — Auto-save, dramatic slow-motion B&W death cadence,
## clean Engine.time_scale recovery, scene-change safety guard, manual checkpoint reload, and death tracking.

const SAVE_PATH := "user://chotu_save.json"
const DEATH_SEQUENCE_REAL_SEC := 2.38

var active_checkpoint_id: String = "CP_01A"
var active_spawn_position: Vector3 = Vector3(0.5, 0.2, 0.0)
var active_stage_id: int = 1
var total_deaths: int = 0
var play_time_seconds: float = 0.0
var is_respawning: bool = false

var _time_scale_tween: Tween = null
var _respawn_generation: int = 0
var _spawn_grace_until_ms: int = 0

func _ready() -> void:
	load_progress()
	GullyEventBus.checkpoint_activated.connect(_on_checkpoint_activated)
	GullyEventBus.player_died.connect(_on_player_died)

func _exit_tree() -> void:
	Engine.time_scale = 1.0

func _process(delta: float) -> void:
	if not get_tree().paused:
		play_time_seconds += delta

func is_in_spawn_grace() -> bool:
	return Time.get_ticks_msec() < _spawn_grace_until_ms

func set_stage_spawn(stage_id: int, checkpoint_id: String, spawn_pos: Vector3) -> void:
	_respawn_generation += 1
	_spawn_grace_until_ms = Time.get_ticks_msec() + 1450
	if _time_scale_tween and _time_scale_tween.is_running():
		_time_scale_tween.kill()
	Engine.time_scale = 1.0
	is_respawning = false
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

func _on_player_died(cause: StringName, killer_pos: Vector3) -> void:
	if is_respawning:
		return
	if cause != &"manual_reload" and is_in_spawn_grace():
		return
	is_respawning = true
	var my_gen := _respawn_generation
	if cause != &"manual_reload":
		total_deaths += 1
		GullyAudioManager.play_ui("sfx_player_caught_hurt_oneshot")
		GullyEventBus.camera_trauma_requested.emit(0.65, killer_pos)
		PlatformBridge.trigger_haptic(160, 0.92)
		save_progress()

	# Smoothly dilate time into dramatic slow motion while B&W shader drains color
	if _time_scale_tween and _time_scale_tween.is_running():
		_time_scale_tween.kill()
	_time_scale_tween = create_tween().set_ignore_time_scale(true)
	_time_scale_tween.tween_property(Engine, "time_scale", 0.24, 0.48).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	# Wait in real-time (ignore_time_scale = true) for the slow B&W + fade-to-black animation
	await get_tree().create_timer(DEATH_SEQUENCE_REAL_SEC, true, false, true).timeout
	if not is_inside_tree() or my_gen != _respawn_generation:
		Engine.time_scale = 1.0
		is_respawning = false
		return
	respawn_player_now()

func manual_reload_checkpoint() -> void:
	if is_respawning:
		return
	GullyEventBus.player_died.emit(&"manual_reload", active_spawn_position)

func respawn_player_now() -> void:
	_respawn_generation += 1
	_spawn_grace_until_ms = Time.get_ticks_msec() + 1450
	if _time_scale_tween and _time_scale_tween.is_running():
		_time_scale_tween.kill()
	Engine.time_scale = 1.0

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
