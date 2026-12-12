extends Node
## StageProgressManager Autoload — Registry, strict progressive stage unlocking, and persistent save across Act I Stages 01-10.

const STAGES: Array[Dictionary] = [
	{"id": 1, "name": "The Flooded Back-Alley", "scene": "res://game/levels/stage01_flooded_alley.tscn", "x_range": Vector2(0.0, 110.0)},
	{"id": 2, "name": "The Auto-Rickshaw Yard", "scene": "res://game/levels/stage02_rickshaw_yard.tscn", "x_range": Vector2(110.0, 230.0)},
	{"id": 3, "name": "The Boiling Chai Bazaar", "scene": "res://game/levels/stage03_chai_bazaar.tscn", "x_range": Vector2(230.0, 350.0)},
	{"id": 4, "name": "The Halwai & Spice Lane", "scene": "res://game/levels/stage04_halwai_spice_lane.tscn", "x_range": Vector2(350.0, 470.0)},
	{"id": 5, "name": "The Tailor's Cloth Gully", "scene": "res://game/levels/stage05_tailor_cloth_gully.tscn", "x_range": Vector2(470.0, 590.0)},
	{"id": 6, "name": "The Tangled Wire Ascent", "scene": "res://game/levels/stage06_tangled_wire_ascent.tscn", "x_range": Vector2(590.0, 710.0)},
	{"id": 7, "name": "The Bandar Rooftops", "scene": "res://game/levels/stage07_bandar_rooftops.tscn", "x_range": Vector2(710.0, 830.0)},
	{"id": 8, "name": "The Flooded Storm Nala", "scene": "res://game/levels/stage08_flooded_storm_nala.tscn", "x_range": Vector2(830.0, 950.0)},
	{"id": 9, "name": "The Raddi Press & Giant Sweeper", "scene": "res://game/levels/stage09_raddi_press.tscn", "x_range": Vector2(950.0, 1070.0)},
	{"id": 10, "name": "The Haveli Courtyard & Escape", "scene": "res://game/levels/stage10_haveli_courtyard.tscn", "x_range": Vector2(1070.0, 1200.0)},
]

const PROLOGUE_SCENE := "res://game/levels/prologue_sequence.tscn"
const GYM_SCENE := "res://game/levels/gym_mechanics_test.tscn"
const MAIN_MENU_SCENE := "res://game/ui/main_menu_diorama.tscn"
const DEMO_END_SCENE := "res://game/ui/demo_end_overlay.tscn"
const PROGRESS_PATH := "user://chotu_progress.cfg"

# Testing toggle: keep all 10 chapters unlocked for QA & playtesting (set false later to enforce strict progression).
const UNLOCK_ALL_STAGES_FOR_TESTING := true

var unlocked_stage_max: int = 10 if UNLOCK_ALL_STAGES_FOR_TESTING else 1
var current_stage_id: int = 1
var completed_stages: Dictionary = {}

func _ready() -> void:
	load_progress()
	GullyEventBus.stage_transition_requested.connect(load_stage)
	GullyEventBus.stage_completed.connect(_on_stage_completed)

func get_stage_info(stage_id: int) -> Dictionary:
	for s in STAGES:
		if int(s["id"]) == stage_id:
			return s
	return STAGES[0]

func is_stage_unlocked(stage_id: int) -> bool:
	if UNLOCK_ALL_STAGES_FOR_TESTING:
		return stage_id >= 1 and stage_id <= STAGES.size()
	return stage_id >= 1 and stage_id <= unlocked_stage_max

func is_stage_completed(stage_id: int) -> bool:
	return bool(completed_stages.get(stage_id, false))

func get_unlocked_count() -> int:
	if UNLOCK_ALL_STAGES_FOR_TESTING:
		return STAGES.size()
	return clampi(unlocked_stage_max, 1, STAGES.size())

func get_continue_stage_id() -> int:
	var candidate := CheckpointManager.active_stage_id if has_node("/root/CheckpointManager") else current_stage_id
	return clampi(candidate, 1, get_unlocked_count())

func load_prologue() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(PROLOGUE_SCENE)

func load_gym() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(GYM_SCENE)

func load_main_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)

func load_stage(stage_id: int) -> void:
	if stage_id > 10:
		if is_stage_completed(10):
			get_tree().paused = false
			get_tree().change_scene_to_file.call_deferred(DEMO_END_SCENE)
		return
	var target_id := clampi(stage_id, 1, 10)
	if not is_stage_unlocked(target_id):
		return
	get_tree().paused = false
	var info := get_stage_info(target_id)
	current_stage_id = int(info["id"])
	get_tree().change_scene_to_file.call_deferred(String(info["scene"]))

func _on_stage_completed(stage_id: int) -> void:
	var sid := clampi(stage_id, 1, 10)
	completed_stages[sid] = true
	unlocked_stage_max = clampi(maxi(unlocked_stage_max, sid + 1), 1, 10)
	save_progress()
	load_stage(sid + 1)

func save_progress() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "unlocked_stage_max", unlocked_stage_max)
	var done_ids: Array[int] = []
	for k in completed_stages.keys():
		if bool(completed_stages[k]):
			done_ids.append(int(k))
	done_ids.sort()
	cfg.set_value("progress", "completed_stages", done_ids)
	cfg.save(PROGRESS_PATH)

func load_progress() -> void:
	unlocked_stage_max = 10 if UNLOCK_ALL_STAGES_FOR_TESTING else 1
	completed_stages.clear()
	var cfg := ConfigFile.new()
	if cfg.load(PROGRESS_PATH) != OK:
		return
	var saved_max := clampi(int(cfg.get_value("progress", "unlocked_stage_max", 1)), 1, 10)
	unlocked_stage_max = 10 if UNLOCK_ALL_STAGES_FOR_TESTING else saved_max
	var raw_done = cfg.get_value("progress", "completed_stages", [])
	if raw_done is Array:
		for item in raw_done:
			var sid := clampi(int(item), 1, 10)
			completed_stages[sid] = true

func reset_progress() -> void:
	unlocked_stage_max = 10 if UNLOCK_ALL_STAGES_FOR_TESTING else 1
	current_stage_id = 1
	completed_stages.clear()
	save_progress()
