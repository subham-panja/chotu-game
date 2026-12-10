extends Node
## StageProgressManager Autoload — Registry and seamless transitions across all 10 Act I Stages + Prologue + Gym.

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

var unlocked_stage_max: int = 10 # All 10 graybox stages accessible for testing/iteration
var current_stage_id: int = 1

func _ready() -> void:
	GullyEventBus.stage_transition_requested.connect(load_stage)
	GullyEventBus.stage_completed.connect(_on_stage_completed)

func get_stage_info(stage_id: int) -> Dictionary:
	for s in STAGES:
		if int(s["id"]) == stage_id:
			return s
	return STAGES[0]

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
	get_tree().paused = false
	if stage_id > 10:
		get_tree().change_scene_to_file.call_deferred(DEMO_END_SCENE)
		return
	var info := get_stage_info(clampi(stage_id, 1, 10))
	current_stage_id = int(info["id"])
	unlocked_stage_max = maxi(unlocked_stage_max, current_stage_id)
	get_tree().change_scene_to_file.call_deferred(String(info["scene"]))

func _on_stage_completed(stage_id: int) -> void:
	unlocked_stage_max = clampi(maxi(unlocked_stage_max, stage_id + 1), 1, 10)
	load_stage(stage_id + 1)
