class_name StageRunner
extends Node3D
## Master Stage Controller attached to every Act I Stage (Stages 01-10 + Mechanics Gym).
## Spawns GLB-dressed Stage 01 & Stage 02 environments, all 10 rigged enemy GLBs,
## Chotu, CameraDirector, AAA HUD, AI threats, and triggers.

@export_range(0, 10) var stage_id: int = 1

const CHOTU_SCENE := preload("res://game/entities/chotu.tscn")
const DOG_SCENE := preload("res://game/entities/dog_stalker.tscn")
const CROW_SCENE := preload("res://game/entities/crow_sentry.tscn")
const RAT_SCENE := preload("res://game/entities/rat_swarm.tscn")
const GIANT_SCENE := preload("res://game/entities/giant_colossus.tscn")

# Stage 01 Real GLB Assets (10/10)
const S01_COBBLE := "res://assets/stage01/s01_wet_cobble_gutter_slab_34.glb"
const S01_WALL := "res://assets/stage01/s01_lakhori_brick_wall_34.glb"
const S01_GRATE := "res://assets/stage01/s01_rusted_storm_grate_34.glb"
const S01_SACKS := "res://assets/stage01/s01_jute_sacks_34.glb"
const S01_SHUTTER := "res://assets/stage01/s01_fallen_teal_shutter_34.glb"
const S01_DIYA := "res://assets/stage01/s01_extinguished_clay_diya_clue_34.glb"
const S01_PAAN := "res://assets/stage01/s01_shuttered_paan_stall_34.glb"
const S01_ARCH := "res://assets/stage01/s01_rat_drain_archway_34.glb"
const S01_STEPS := "res://assets/stage01/s01_mossy_stone_steps_34.glb"
const S01_BEACON := "res://assets/stage01/s01_haveli_beacon_window_34.glb"

# Stage 02 Real GLB Assets (10/10)
const S02_RICKSHAW := "res://assets/stage02/s02_delhi_auto_rickshaw_34.glb"
const S02_METER := "res://assets/stage02/s02_delhi_electric_meter_box_34.glb"
const S02_CANS := "res://assets/stage02/s02_tin_can_noise_trap_34.glb"
const S02_AWNING := "res://assets/stage02/s02_corrugated_dog_awning_34.glb"
const S02_TIRES := "res://assets/stage02/s02_scrap_tire_stack_34.glb"
const S02_VEG_CRATE := "res://assets/stage02/s02_overturned_veg_crate_34.glb"
const S02_SHELL := "res://assets/stage02/s02_tilted_rickshaw_shell_34.glb"
const S02_BENCH := "res://assets/stage02/s02_wooden_chai_bench_34.glb"
const S02_RADDI := "res://assets/stage02/s02_raddi_push_crate_34.glb"
const S02_LEDGE := "res://assets/stage02/s02_retaining_wall_ledge_34.glb"

# Stage 03 Real GLB Assets (10/10 — The Boiling Chai Bazaar)
const S03_COUNTER := "res://assets/stage03/s03_chai_stall_counter_34.glb"
const S03_SAMOVAR := "res://assets/stage03/s03_brass_samovar_boiler_34.glb"
const S03_ANGITHI := "res://assets/stage03/s03_charcoal_angithi_brazier_34.glb"
const S03_KULHAD_ALCOVE := "res://assets/stage03/s03_cracked_giant_kulhad_alcove_34.glb"
const S03_TUMBLERS := "res://assets/stage03/s03_stacked_steel_tumblers_34.glb"
const S03_KETTLE := "res://assets/stage03/s03_aluminum_chai_kettle_34.glb"
const S03_KULHAD_STEPS := "res://assets/stage03/s03_kulhad_step_platforms_34.glb"
const S03_BISCUIT_JARS := "res://assets/stage03/s03_parle_biscuit_jar_row_34.glb"
const S03_STEAM_VALVE := "res://assets/stage03/s03_red_steam_valve_34.glb"
const S03_TEA_TRAY := "res://assets/stage03/s03_tilted_metal_tea_tray_34.glb"

# Stage 04 Real GLB Assets (10/10 — The Halwai & Spice Lane)
const S04_MARBLE_SLAB := "res://assets/stage04/s04_halwai_marble_slab_34.glb"
const S04_SPICE_SACKS := "res://assets/stage04/s04_hanging_spice_sacks_34.glb"
const S04_KADHAI := "res://assets/stage04/s04_halwai_iron_kadhai_34.glb"
const S04_CAULDRON := "res://assets/stage04/s04_copper_milk_cauldron_34.glb"
const S04_CANDY_JARS := "res://assets/stage04/s04_glass_candy_jars_34.glb"
const S04_SPICE_SHELF := "res://assets/stage04/s04_spice_shelf_unit_34.glb"
const S04_TURMERIC_SACK := "res://assets/stage04/s04_open_turmeric_sack_34.glb"
const S04_SCALE := "res://assets/stage04/s04_brass_weighing_scale_34.glb"
const S04_SIGNBOARD := "res://assets/stage04/s04_painted_halwai_signboard_34.glb"
const S04_THALI_STACK := "res://assets/stage04/s04_brass_thali_stack_34.glb"

# Stage 05 Real GLB Assets (10/10 — The Tailor's Cloth Gully)
const S05_BAMBOO_RACK := "res://assets/stage05/s05_bamboo_drying_rack_34.glb"
const S05_BRASS_TRUNK := "res://assets/stage05/s05_brass_trunk_box_34.glb"
const S05_SEWING_TREADLE := "res://assets/stage05/s05_cast_iron_sewing_treadle_34.glb"
const S05_SARI_CURTAINS := "res://assets/stage05/s05_hanging_sari_curtains_34.glb"
const S05_TARP_CANOPY := "res://assets/stage05/s05_hanging_tarp_canopy_34.glb"
const S05_PRESSING_TABLE := "res://assets/stage05/s05_iron_pressing_table_34.glb"
const S05_PIGEON_RAFTER := "res://assets/stage05/s05_pigeon_rafter_beam_34.glb"
const S05_CLOTH_BOLTS := "res://assets/stage05/s05_stacked_cloth_bolts_34.glb"
const S05_TAILOR_ALCOVE := "res://assets/stage05/s05_tailor_alcove_shopfront_34.glb"
const S05_MANNEQUIN := "res://assets/stage05/s05_wooden_dress_mannequin_34.glb"

# Stage 06 Real GLB Assets (9/10 — The Tangled Wire Ascent)
const S06_POWER_CABLE := "res://assets/stage06/s06_catenary_power_cable_34.glb"
const S06_UTILITY_POLE := "res://assets/stage06/s06_delhi_tangled_utility_pole_34.glb"
const S06_SIGN_BRACKET := "res://assets/stage06/s06_hanging_sign_bracket_34.glb"
const S06_TROUGH_COVER := "res://assets/stage06/s06_rainwater_trough_cover_34.glb"
const S06_BICYCLE_LADDER := "res://assets/stage06/s06_roadster_bicycle_ladder_34.glb"
const S06_AC_LEDGE := "res://assets/stage06/s06_rusted_ac_unit_ledge_34.glb"
const S06_JUNCTION_BOX := "res://assets/stage06/s06_sparking_junction_box_34.glb"
const S06_TIN_ROOF := "res://assets/stage06/s06_tin_roof_ledge_34.glb"
const S06_UPPER_FACADE := "res://assets/stage06/s06_upper_colonial_facade_34.glb"

# Enemy Variant GLBs (10/10 total across AI scripts)
const ENEMY_CHAI_GIANT := "res://assets/enemies/chai_stall_giant_front.glb"
const ENEMY_DRAIN_SWARM := "res://assets/enemies/drain_swarm_front.glb"
const ENEMY_GIANT_SWEEPER := "res://assets/enemies/giant_sweeper_front.glb"
const ENEMY_GIANT_COLOSSUS := "res://assets/enemies/giant_colossus_front.glb"

var _hud: HudPostProcessController = null

func _ready() -> void:
	GullyAudioManager.stop_all_spatial_loops()
	TutorialPromptZone.reset_session_tutorials()
	GrayboxStageFactory.setup_monsoon_environment(self, stage_id)

	# Mount HUD BEFORE stage triggers & Chotu so initial key-hint prompts & ESC pause work from frame 1!
	_hud = HudPostProcessController.new()
	_hud.name = "HudPostProcess"
	add_child(_hud)

	var spawn_pos := _build_stage_layout(stage_id)

	var chotu := CHOTU_SCENE.instantiate() as ChotuController25D
	chotu.name = "Chotu"
	chotu.position = spawn_pos
	add_child(chotu)

	var rain := get_node_or_null("MonsoonRainRig") as MonsoonRainRig
	if rain:
		rain.target_path = rain.get_path_to(chotu)

	var cam := GullyCameraDirector.new()
	cam.name = "GullyCameraDirector"
	if stage_id == 1:
		cam.base_offset = Vector3(0.55, 1.06, 5.55)
		cam.base_fov = 42.5
		cam.pitch_degrees = -1.6
		cam.min_floor_y = -0.08
	cam.position = spawn_pos + cam.base_offset
	add_child(cam)
	cam.target_path = cam.get_path_to(chotu)

	CheckpointManager.set_stage_spawn(stage_id, "CP_%02dA" % stage_id, spawn_pos)
	if stage_id == 0:
		_hud.show_stage_title("Mechanics Gym", "ACT I  ·  SANDBOX")
	else:
		var info := StageProgressManager.get_stage_info(stage_id)
		_hud.show_stage_title(String(info["name"]), "ACT I  ·  STAGE %02d" % stage_id)
		if stage_id == 1:
			_start_stage_01_spatial_ambience()
			GullyEventBus.story_whisper_requested.emit("Bapu's last whisper echoes in the monsoon rain: 'Stay low in the dark, beta — follow the golden Haveli lantern home.'", 6.2)
		elif stage_id == 2:
			GullyEventBus.story_whisper_requested.emit("The auto-rickshaw yard ahead... hide beneath the chassis and throw a decoy to draw the hound away.", 5.4)
		elif stage_id == 3:
			GullyEventBus.story_whisper_requested.emit("Boiling steam and glowing coals... slip beneath the giant clay cups when the Chai Giant's lamp sweeps past.", 5.6)
		elif stage_id == 4:
			GullyEventBus.story_whisper_requested.emit("Turmeric hangs thick in the lantern light... leap the swaying spice sacks and creep quiet beneath the shelves.", 5.6)
		elif stage_id == 5:
			GullyEventBus.story_whisper_requested.emit("Wet saris hang heavy across the tailor's gully... duck beneath the iron pressing table and slip past the roosting pigeons.", 5.6)
		elif stage_id == 6:
			GullyEventBus.story_whisper_requested.emit("Sparks spit from tangled Delhi wires... climb the roadster bicycle and cross the wet tin roofs above the storm.", 5.6)

func _exit_tree() -> void:
	if has_node("/root/GullyAudioManager"):
		GullyAudioManager.stop_all_spatial_loops()

func _start_stage_01_spatial_ambience() -> void:
	GullyAudioManager.start_spatial_loop("amb_s1_tin_awning_patter_loop", "s01_awning", Vector3(8.2, 2.2, -0.5), 14.0, -2.0)
	GullyAudioManager.start_spatial_loop("amb_s1_gutter_water_rush_loop", "s01_gutter", Vector3(15.55, -0.2, 0.0), 15.0, -2.0)
	GullyAudioManager.start_spatial_loop("amb_s1_crawlspace_drip_loop", "s01_shutter", Vector3(32.0, 1.0, 0.0), 12.0, -3.0)
	GullyAudioManager.start_spatial_loop("amb_s1_archway_echo_loop", "s01_archway", Vector3(71.2, 1.6, -1.8), 16.0, -2.0)
	GullyAudioManager.start_spatial_loop("amb_s1_haveli_beacon_hum_loop", "s01_beacon", Vector3(99.0, 3.8, -1.6), 18.0, -3.0)

func _build_stage_layout(id: int) -> Vector3:
	match id:
		0:
			return _build_gym()
		1:
			return _build_stage_01()
		2:
			return _build_stage_02()
		3:
			return _build_stage_03()
		4:
			return _build_stage_04()
		5:
			return _build_stage_05()
		6:
			return _build_stage_06()
		7:
			return _build_stage_07()
		8:
			return _build_stage_08()
		9:
			return _build_stage_09()
		10:
			return _build_stage_10()
		_:
			return _build_stage_01()

func _build_gym() -> Vector3:
	GrayboxStageFactory.add_tiled_cobble_floor(self, "GymFloor", -5.0, 56.0, 0.0, 4.0, S01_COBBLE)
	GrayboxStageFactory.add_tiled_lakhori_walls(self, -6.0, 58.0, 0.0, -3.15, S01_WALL, Color(0.84, 0.78, 0.75))
	GrayboxStageFactory.add_alley_atmosphere_dressing(self, -5.0, 56.0, 0.0)
	GrayboxStageFactory.add_warm_lantern(self, "GymLantern_01", Vector3(4.0, 3.6, -2.2), Color(1.0, 0.68, 0.28), 2.5, 11.0)
	GrayboxStageFactory.add_warm_lantern(self, "GymLantern_02", Vector3(24.0, 3.6, -2.2), Color(1.0, 0.68, 0.28), 2.5, 11.0)
	GrayboxStageFactory.add_warm_lantern(self, "GymLantern_03", Vector3(42.0, 4.2, -2.2), Color(0.85, 0.90, 1.0), 2.0, 12.0)

	GrayboxStageFactory.add_puddle(self, "GymPuddle", 8.0, 0.0, 3.5)
	GrayboxStageFactory.add_glb_crawlspace(
		self, "GymCrawl", 16.0, 0.0, 4.3, 0.64, 1.55, S01_SHUTTER, 0.0, "sfx_s1_shutter_creak_oneshot",
		{
			"repeat_x": 2,
			"target_height": 1.70,
			"add_support_piers": true,
			"visual_z": -0.14,
			"roughness": 0.60,
		}
	)
	GrayboxStageFactory.add_glb_push_crate(self, "GymCrate", Vector3(24.0, 0.56, 0.0), 20.0, 33.4, S02_RADDI)
	GrayboxStageFactory.add_glb_prop(
		self, "GymLedge", Vector3(36.0, 0.0, 0.0), S02_LEDGE, 2.0, 0.0,
		{"box_size": Vector3(4.0, 2.0, 2.5), "solid_size": Vector3(4.0, 2.0, 2.5), "roughness": 0.75}
	)
	GrayboxStageFactory.add_climbable(self, "GymCable", Vector3(42.0, 2.2, 0.0), Vector3(1.0, 4.4, 1.2), "Climb Cable", "catenary_cable.glb")
	GrayboxStageFactory.add_awning_rain_runoff(self, "GymShutterRunoff", Vector3(16.0, 2.15, 0.6), 4.2)
	# Wide courtyard zone in the Gym for testing 4-directional W/A/S/D movement & 360 facing
	GrayboxStageFactory.add_depth_walk_zone(
		self, "DepthZone_GymCourtyard", "Sandbox Yard",
		Vector3(18.0, 1.2, 0.0), Vector3(26.0, 3.5, 4.0), -1.40, 1.35, 0.0
	)
	GrayboxStageFactory.add_carryable_prop(self, "GymKulhad", Vector3(5.5, 0.18, 0.0), "Clay Kulhad", "kulhad")
	GrayboxStageFactory.add_carryable_prop(self, "GymLota", Vector3(11.8, 0.18, -0.35), "Brass Lota", "lota")
	GrayboxStageFactory.add_carryable_prop(self, "GymBrick", Vector3(20.5, 0.16, 0.0), "Lakhori Brick", "brick")
	_spawn_ambient_pigeons("GymPigeons", Vector3(11.0, 0.0, -1.55), 3, 0.0, 1.6)
	_spawn_ambient_cat("GymCat", Vector3(16.0, 2.22, -0.14), 1.5, 1.5)
	_spawn_ambient_crow("GymCrow", Vector3(37.1, 2.0, -0.75))
	_spawn_ambient_rats("GymRats", Vector3(19.2, 0.0, -1.25), 4)
	var dog := DOG_SCENE.instantiate() as DogStalker
	dog.position = Vector3(48.0, 0.0, 0.0)
	dog.patrol_min_x = 40.0
	dog.patrol_max_x = 52.0
	add_child(dog)
	return Vector3(1.0, 0.12, 0.0)

func _build_stage_01() -> Vector3:
	# =========================================================================
	# STAGE 01: THE FLOODED BACK-ALLEY (X = 0.0 -> 110.0) — AAA 3D PARALLAX STEALTH
	# Deep Z-axis Old Delhi cross-alleyways with rat_drain_archway GLBs, foreground
	# parallax silhouettes, distant Mughal skyline, active GDD wildlife, timed Hide-or-Die
	# Rat Swarm ambush, wall-smashing Giant Colossus, and first-time button indicators.
	# =========================================================================
	var s01_wall_tint := Color(0.84, 0.75, 0.69)
	# Open-vista Old Delhi parallax architecture: <=27% localized masonry behind setpieces, >=73% low-parapet vistas!
	var s01_wall_opts := {"stage_01_hero": true}
	var s01_wall_skip_door := {"stage_01_hero": true, "skip_doors": true}
	var s01_parapet_opts := {"use_stage01_stone": true}
	GrayboxStageFactory.add_tiled_lakhori_walls(self, -4.0, 2.0, 0.0, -3.15, S01_WALL, s01_wall_tint, s01_wall_opts)
	GrayboxStageFactory.add_z_axis_side_alley(
		self, "ZAlley_S01_SpawnCross", 5.4, 0.0, 4.0, 13.5, true, true,
		{"wall_tint": s01_wall_tint, "lamp_color": Color(1.0, 0.68, 0.28), "lamp_energy": 2.4}
	)
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 7.4, 13.5, 0.0, -3.15, S01_WALL, s01_wall_tint, s01_wall_skip_door)
	# Wide open courtyard vista parapet (X = 13.5..31.0) revealing glowing Havelis, moon disc & deep 5-layer parallax!
	GrayboxStageFactory.add_open_vista_parapet(self, "Stage01_CourtyardVistaA", 13.5, 31.0, 0.0, -2.85, Color(0.42, 0.30, 0.24), s01_parapet_opts)
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 31.0, 34.3, 0.0, -3.15, S01_WALL, s01_wall_tint, s01_wall_opts)
	GrayboxStageFactory.add_z_axis_side_alley(
		self, "ZAlley_S01_DiyaLane", 36.2, 0.0, 3.8, 14.0, true, true,
		{"wall_tint": s01_wall_tint, "lamp_color": Color(1.0, 0.62, 0.24), "lamp_energy": 2.2}
	)
	GrayboxStageFactory.add_open_vista_parapet(self, "Stage01_PaanApproachVista", 38.1, 42.2, 0.0, -2.85, Color(0.42, 0.30, 0.24), s01_parapet_opts)
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 42.2, 46.6, 0.0, -3.15, S01_WALL, s01_wall_tint, s01_wall_opts)
	GrayboxStageFactory.add_open_vista_parapet(self, "Stage01_HoundYardVista", 46.6, 54.7, 0.0, -2.85, Color(0.42, 0.30, 0.24), s01_parapet_opts)
	GrayboxStageFactory.add_z_axis_side_alley(
		self, "ZAlley_S01_MidGully", 56.8, 0.0, 4.2, 14.5, true, true,
		{"wall_tint": s01_wall_tint, "lamp_color": Color(0.95, 0.66, 0.30), "lamp_energy": 2.3}
	)
	GrayboxStageFactory.add_open_vista_parapet(self, "Stage01_ShelterOpenVista", 58.9, 61.0, 0.0, -2.85, Color(0.42, 0.30, 0.24), s01_parapet_opts)
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 61.0, 65.0, 0.0, -3.15, S01_WALL, s01_wall_tint, s01_wall_opts)
	GrayboxStageFactory.add_open_vista_parapet(self, "Stage01_DrainApproachVista", 65.0, 69.0, 0.0, -2.85, Color(0.42, 0.30, 0.24), s01_parapet_opts)
	# Deep Rat-Drain Archway Cross-Alley along -Z (Rat Swarm emerges straight out of this 3D archway corridor!)
	GrayboxStageFactory.add_z_axis_side_alley(
		self, "ZAlley_S01_RatDrainTunnel", 71.2, 0.0, 4.4, 15.0, true, true,
		{"wall_tint": Color(0.76, 0.78, 0.84), "lamp_color": Color(0.45, 0.72, 0.98), "lamp_energy": 2.2, "second_archway": true}
	)
	GrayboxStageFactory.add_open_vista_parapet(self, "Stage01_ColossusCourtyardVista", 73.4, 92.5, 0.0, -2.85, Color(0.46, 0.34, 0.28), s01_parapet_opts)
	GrayboxStageFactory.add_open_vista_parapet(self, "Stage01_HaveliVistaB", 92.5, 102.5, 0.0, -2.85, Color(0.42, 0.30, 0.24), s01_parapet_opts)
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 102.5, 109.5, 0.0, -3.15, S01_WALL, s01_wall_tint, s01_wall_opts)

	# 3D Parallax Foreground Silhouettes (+Z) & 5-Layer Old Delhi Skyline (-Z)
	GrayboxStageFactory.add_foreground_parallax_framing(self, -4.0, 112.0, 0.0, "stage_01_hero")
	GrayboxStageFactory.add_distant_old_delhi_skyline(
		self, -8.0, 118.0, 0.0,
		{
			"stage_seed": 1,
			"skip_generic_midground": true,
			"wet_courtyard_shader": true,
			"skip_floating_window_boxes": true,
			"clocktower_x": 84.4,
			"moon_x": 22.8,
			"jama_xs": [16.4, 104.8],
		}
	)
	_build_stage_01_hero_parallax_dioramas()
	GrayboxStageFactory.add_alley_atmosphere_dressing(self, -6.0, 112.0, 0.0, false)

	# First-Time Contextual AAA Button Indicators along Stage 01
	GrayboxStageFactory.add_tutorial_prompt_zone(
		self, "s01_move", Vector3(1.1, 1.0, 0.0), Vector3(3.6, 2.6, 3.2),
		"A / D", "Move Through the Gully", "Walk slowly to stay quiet, or hold [SHIFT] to run.",
		&"", &"move_right"
	)
	GrayboxStageFactory.add_tutorial_prompt_zone(
		self, "s01_throw", Vector3(4.0, 1.0, 0.0), Vector3(2.4, 2.4, 3.0),
		"E  ·  HOLD F", "Pick Up & Throw Decoys", "Press [E] to grab the kulhad, then hold [F] to charge a throw.",
		&"", &"interact"
	)
	GrayboxStageFactory.add_tutorial_prompt_zone(
		self, "s01_crouch", Vector3(6.4, 1.0, 0.0), Vector3(2.4, 2.4, 3.0),
		"C", "Crouch & Crawl Under Cover", "Hold [C] to slip silently beneath the parked auto-rickshaw.",
		&"crouch", &"crouch"
	)
	GrayboxStageFactory.add_tutorial_prompt_zone(
		self, "s01_hide", Vector3(10.6, 1.0, 0.0), Vector3(2.5, 2.4, 3.0),
		"HOLD E / H", "Hide in Shadow Alcoves", "Hold [E] or [H] beside shadowed nooks to hide from predators.",
		&"hide_cover", &"hide_cover", "HOLD "
	)
	GrayboxStageFactory.add_tutorial_prompt_zone(
		self, "s01_jump", Vector3(14.0, 1.0, 0.0), Vector3(2.4, 2.4, 3.0),
		"SPACE", "Jump Over Obstacles", "Press [SPACE] to hop cleanly over rain puddles and low street cover.",
		&"jump", &"jump"
	)
	GrayboxStageFactory.add_tutorial_prompt_zone(
		self, "s01_depth_ws", Vector3(37.6, 1.0, 0.0), Vector3(3.2, 2.6, 3.4),
		"W / S", "Explore Open Courtyards", "In wider Old Delhi courtyards, use [W / S] to move in 3D depth.",
		&"", &"move_in"
	)
	GrayboxStageFactory.add_tutorial_prompt_zone(
		self, "s01_night_hound", Vector3(45.4, 1.0, 0.0), Vector3(2.8, 2.4, 3.2),
		"HOLD C", "Creep Past the Sleeping Hound", "A night hound sleeps under the roadside tin — hold [C] and creep silently away, or cut the meter lamp.",
		&"crouch", &"crouch"
	)

	# Atmospheric 5-Beat Stage 01 Monsoon Night Narration Triggers
	GrayboxStageFactory.add_story_whisper_zone(
		self, "Whisper_S01_CourtyardVista", Vector3(16.8, 1.2, 0.0), Vector3(2.8, 2.8, 3.2),
		"Through the mist, the old Haveli windows burn warm amber... keep low beneath the crow's stony perch.", 5.2
	)
	GrayboxStageFactory.add_story_whisper_zone(
		self, "Whisper_S01_SleepingHound", Vector3(44.4, 1.2, 0.0), Vector3(2.6, 2.8, 3.2),
		"Shhh... a stray night hound sleeps curled beneath the roadside tin. Crouch [C] and slip quietly away — wake it, and it will devour you.", 6.0
	)
	GrayboxStageFactory.add_story_whisper_zone(
		self, "Whisper_S01_RatArchway", Vector3(57.8, 1.2, 0.0), Vector3(2.8, 2.8, 3.2),
		"Wet claws echo inside the storm archway ahead... dive into the shelter crate [Hold E / H] before the swarm pours out.", 5.4
	)
	GrayboxStageFactory.add_story_whisper_zone(
		self, "Whisper_S01_ColossusVista", Vector3(76.6, 1.2, 0.0), Vector3(2.8, 2.8, 3.2),
		"Beyond the mossy parapet, a Giant sweeps his lantern through the rain... slip from crate to crate and climb to the Haveli light.", 5.8
	)

	# Left boundary kept as invisible collider into recessed misty alley silhouette (no blunt cement wall-gate!)
	GrayboxStageFactory.add_solid_box(self, "LeftBoundaryStop", Vector3(-3.2, 2.2, 0.0), Vector3(0.8, 5.0, 4.4), Color(0.05, 0.06, 0.09), "", false)

	# Canonically scaled Old Delhi street dressing + cross-stage lived-in props
	GrayboxStageFactory.add_glb_prop(
		self, "JuteSacks_Spawn", Vector3(0.42, 0.0, -1.74), S01_SACKS, 0.68, 14.0,
		{"roughness": 0.86, "fit_solid_to_aabb": true}
	)
	GrayboxStageFactory.add_glb_prop(
		self, "ScrapTires_SpawnAlley", Vector3(12.95, 0.0, -2.05), S02_TIRES, 0.86, 22.0,
		{"roughness": 0.84, "fit_solid_to_aabb": true}
	)
	GrayboxStageFactory.add_glb_prop(
		self, "JuteSacks_MidAlley", Vector3(60.2, 0.0, -2.02), S01_SACKS, 0.72, 12.0,
		{"roughness": 0.86, "fit_solid_to_aabb": true}
	)
	GrayboxStageFactory.add_glb_prop(
		self, "S01_CrossStage_TurmericSack", Vector3(49.2, 0.0, -2.10), S04_TURMERIC_SACK, 0.68, -22.0,
		{"roughness": 0.86, "fit_solid_to_aabb": true}
	)
	GrayboxStageFactory.add_glb_prop(
		self, "S01_CrossStage_BrassTrunk", Vector3(63.2, 0.0, -2.08), S05_BRASS_TRUNK, 0.72, 8.0,
		{"roughness": 0.44, "metallic": 0.56, "fit_solid_to_aabb": true}
	)

	# Continuous wet cobblestone street (GutterGap_01 floor trench & unneeded grates removed per improvement_v1.md!)
	GrayboxStageFactory.add_tiled_cobble_floor(self, "WalkFloor_01A", -3.5, 111.5, 0.0, 3.8, S01_COBBLE)
	GrayboxStageFactory.add_puddle(self, "PuddleZone_01_Crossing", 15.55, 0.0, 2.8)

	# Atmospheric Old Delhi wall-mounted sodium lamps — EVERY lamp anchored strictly onto a solid brick wall segment!
	GrayboxStageFactory.add_warm_lantern(self, "AlleyLantern_Spawn", Vector3(2.0, 3.45, -2.08), Color(1.0, 0.68, 0.30), 2.5, 11.0)
	GrayboxStageFactory.add_warm_lantern(self, "AlleyLantern_Auto", Vector3(9.0, 3.65, -2.08), Color(1.0, 0.66, 0.28), 2.4, 10.5)
	GrayboxStageFactory.add_warm_lantern(self, "AlleyLantern_Gutter", Vector3(14.3, 3.65, -2.08), Color(0.95, 0.72, 0.38), 2.3, 11.0)
	GrayboxStageFactory.add_warm_lantern(self, "AlleyLantern_Shutter", Vector3(31.4, 3.55, -2.08), Color(1.0, 0.64, 0.26), 2.5, 11.0)
	var paan_flood := GrayboxStageFactory.add_warm_lantern(self, "AlleyLantern_Paan", Vector3(44.4, 4.05, -1.78), Color(1.0, 0.70, 0.28), 2.9, 12.5)
	GrayboxStageFactory.add_warm_lantern(self, "AlleyLantern_Shelter", Vector3(63.4, 3.55, -2.02), Color(1.0, 0.68, 0.30), 2.6, 10.5)
	GrayboxStageFactory.add_warm_lantern(self, "AlleyLantern_DrainCold", Vector3(71.2, 3.45, -1.45), Color(0.42, 0.70, 0.96), 2.0, 9.5, false, false)
	GrayboxStageFactory.add_warm_lantern(self, "AlleyLantern_ColossusWall", Vector3(74.8, 3.85, -2.08), Color(1.0, 0.58, 0.26), 2.8, 13.5)
	GrayboxStageFactory.add_warm_lantern(self, "AlleyLantern_Steps", Vector3(103.2, 4.35, -2.08), Color(1.0, 0.70, 0.30), 2.8, 13.0)

	# Beat 1.1: Spawn + Startling Pigeon Flock + Parked Delhi Auto-Rickshaw Crawlspace & First Hiding Spot + Gutter Hop
	GrayboxStageFactory.add_checkpoint(self, "CP_01A", 1, Vector3(1.8, 0.2, 0.0))
	GrayboxStageFactory.add_carryable_prop(self, "S01_CarryKulhad", Vector3(4.0, 0.16, -0.30), "Clay Kulhad", "kulhad")

	# Active Pigeon Flock — startles explosively into flight when Chotu steps close!
	var s01_pigeons := PigeonFlock.new()
	s01_pigeons.name = "PigeonFlock_SpawnAlley"
	s01_pigeons.position = Vector3(5.4, 0.0, -0.85)
	s01_pigeons.pigeon_count = 4
	s01_pigeons.roost_y = 0.02
	s01_pigeons.roost_span_x = 1.9
	s01_pigeons.ambient_only = false
	var sp_col := CollisionShape3D.new()
	var sp_box := BoxShape3D.new()
	sp_box.size = Vector3(3.2, 2.0, 2.8)
	sp_col.shape = sp_box
	sp_col.position = Vector3(0.0, 1.0, 0.85)
	s01_pigeons.add_child(sp_col)
	add_child(s01_pigeons)

	# Parked Old Delhi Auto-Rickshaw right on Stage 1 (positioned cleanly past ZAlley_S01_SpawnCross mouth X=7.4!)
	var s01_auto := GrayboxStageFactory.add_glb_crawlspace(
		self, "Stage01_AutoRickshaw", 9.0, 0.0, 3.5, 0.64, 1.95, S02_RICKSHAW, 90.0, "sfx_s2_rickshaw_frame_creak_oneshot",
		{
			"target_height": 1.75,
			"ground_at_floor": true,
			"add_support_piers": false,
			"visual_y_offset": 0.01,
			"visual_z": -0.25,
			"roughness": 0.44,
			"metallic": 0.25,
			"enable_rim": true,
		}
	)
	var auto_hl := SpotLight3D.new()
	auto_hl.name = "S01_AutoHeadlight"
	auto_hl.position = Vector3(1.85, 0.88, 0.0)
	auto_hl.rotation_degrees = Vector3(-8.0, -90.0, 0.0)
	auto_hl.light_color = Color(1.0, 0.86, 0.54)
	auto_hl.light_energy = 2.6
	auto_hl.spot_range = 6.2
	auto_hl.spot_angle = 22.0
	s01_auto.add_child(auto_hl)
	GrayboxStageFactory.add_hiding_spot(
		self, "HideSpot_SpawnRickshaw", Vector3(11.8, 0.0, -0.68), "Rickshaw Crate",
		Vector3(0.0, 0.0, -0.52), Vector3(0.0, 0.0, 0.52), Vector3(2.1, 1.8, 2.2), "crate"
	)
	# Contextual 4D weave zone around Stage01_AutoRickshaw so Chotu can naturally sidestep around its solid front wheel!
	GrayboxStageFactory.add_depth_walk_zone(
		self, "DepthZone_S01_AutoWheel", "Auto-Rickshaw",
		Vector3(9.0, 1.0, 0.0), Vector3(6.2, 2.6, 3.2), -0.95, 0.95, 0.0
	)

	GrayboxStageFactory.add_puddle(self, "PuddleZone_01", 13.0, 0.0, 2.6)
	GrayboxStageFactory.add_camera_zone(
		self, "CamZone_01_GutterLeap", Vector3(15.55, 1.4, 0.0), Vector3(4.6, 3.8, 3.0),
		Vector3(0.65, 1.12, 5.80), 43.0, -2.2
	)
	# Demo 1 (00:07-00:09) Courtyard Vista A wide 5-layer camera framing the glowing Haveli, god-rays & Full Moon!
	GrayboxStageFactory.add_camera_zone(
		self, "CamZone_01_CourtyardVistaA", Vector3(22.4, 1.6, 0.0), Vector3(10.6, 4.4, 3.4),
		Vector3(0.70, 1.24, 6.45), 44.5, -0.6
	)

	# Beat 1.2: Active Crow Sentry anchored solidly onto the brick wall edge (X=14.6) watching the gutter & vista!
	const PX_CORBEL_S01 := "res://assets/parallax/px_mossy_stone_corbel_ledge_34.glb"
	if ResourceLoader.exists(PX_CORBEL_S01):
		GrayboxStageFactory.add_glb_prop(
			self, "CrowPerchBracket_01", Vector3(14.6, 2.85, -2.42), PX_CORBEL_S01, 0.80, 0.0,
			{"roughness": 0.80, "enable_rim": true, "fit_solid_to_aabb": true}
		)
	else:
		GrayboxStageFactory.add_solid_box(self, "CrowPerchBracket_01", Vector3(14.6, 3.55, -2.42), Vector3(1.15, 0.16, 0.78), Color(0.24, 0.20, 0.18))
	var s01_crow := CROW_SCENE.instantiate() as CrowSentry
	s01_crow.name = "CrowSentry_AlleyAlarm"
	s01_crow.position = Vector3(14.6, 3.65, -2.22)
	s01_crow.sweep_range_x = 4.2
	s01_crow.detect_half_width = 1.65
	s01_crow.ambient_perch_only = false
	add_child(s01_crow)

	GrayboxStageFactory.add_glb_crawlspace(
		self, "Stage01_ChaiBench", 19.6, 0.0, 2.6, 0.64, 0.85, S02_BENCH, 0.0, "",
		{
			"target_height": 0.85,
			"roof_top_y_override": 0.72,
			"ground_at_floor": true,
			"visual_z": -0.18,
			"roughness": 0.76,
			"enable_rim": true,
		}
	)

	# Tin Can Noise Trap right past the Chai Bench (alerts nearby Alley Cat & Hound if kicked!)
	var s01_cans := TinCanTrap.new()
	s01_cans.name = "TinCanTrap_S01"
	s01_cans.position = Vector3(22.4, 0.0, 0.08)
	var tc_col := CollisionShape3D.new()
	var tc_box := BoxShape3D.new()
	tc_box.size = Vector3(1.35, 0.48, 1.55)
	tc_col.shape = tc_box
	tc_col.position = Vector3(0.0, 0.24, 0.0)
	s01_cans.add_child(tc_col)
	GlbAssetLoader.mount_uniform_grounded(
		s01_cans, S02_CANS, 0.40, 18.0, Vector3.ZERO,
		{"name": "S01TinCanVisual", "roughness": 0.35, "metallic": 0.65, "enable_rim": true}
	)
	add_child(s01_cans)

	# Active prowling Alley Cat stalking the mid-alley timber crates!
	GrayboxStageFactory.add_glb_prop(
		self, "Stage01_CatCrate", Vector3(26.4, 0.0, -1.78), S02_VEG_CRATE, 1.05, 12.0,
		{"roughness": 0.80, "fit_solid_to_aabb": true}
	)
	var s01_cat := AlleyCat.new()
	s01_cat.name = "AlleyCat_Stage01"
	s01_cat.position = Vector3(26.6, 0.0, -0.38)
	s01_cat.patrol_span_x = 1.6
	s01_cat.territory_min_x = 22.0
	s01_cat.territory_max_x = 28.6
	s01_cat.patrol_speed = 1.04
	s01_cat.detect_radius_x = 2.45
	s01_cat.ambient_prowl_only = false
	add_child(s01_cat)
	GrayboxStageFactory.add_hiding_spot(
		self, "HideSpot_CatCrate", Vector3(24.4, 0.0, -0.68), "Wooden Crate",
		Vector3(0.0, 0.0, -0.44), Vector3(0.0, 0.0, 0.56), Vector3(2.2, 1.9, 2.2), "crate"
	)

	# Fallen Teal Shutter Crawlspace — framed cleanly along the solid Lakhori brick wall (X = 28.5..34.3)
	GrayboxStageFactory.add_glb_crawlspace(
		self, "FallenShutter_Gate", 31.4, 0.0, 4.2, 0.64, 1.65, S01_SHUTTER, 0.0, "sfx_s1_shutter_creak_oneshot",
		{
			"repeat_x": 2,
			"target_height": 1.68,
			"add_support_piers": true,
			"visual_z": -0.14,
			"roughness": 0.56,
			"metallic": 0.24,
			"enable_rim": true,
		}
	)
	GrayboxStageFactory.add_camera_zone(
		self, "CamZone_01_ShutterCrawl", Vector3(31.4, 1.0, 0.0), Vector3(6.4, 3.0, 3.0),
		Vector3(0.45, 0.96, 5.05), 40.5, -1.8
	)

	# Walkable low stone plinth supporting the realistically scaled extinguished Clay Diya (Demo 1 00:02-00:03)
	GrayboxStageFactory.add_solid_box(
		self, "DiyaStonePlinth", Vector3(37.3, 0.11, -1.15), Vector3(1.15, 0.22, 0.95), Color(0.26, 0.24, 0.22)
	)
	GrayboxStageFactory.add_inspectable_clue(
		self,
		"StoryClue_ClayDiya",
		Vector3(37.3, 0.22, -1.15),
		"Examine Diya",
		"An extinguished clay diya, wick soaked cold by the monsoon... a night hound sleeps just past the paan stall.",
		S01_DIYA,
		0.36,
		78.0,
		{
			"inspected_label": "Extinguished Clay Diya",
			"no_light": true,
			"highlight_energy": 0.0,
			"solid_body": true,
			"roughness": 0.72,
			"enable_rim": true,
			"trigger_size": Vector3(2.0, 1.5, 2.2),
		}
	)
	var diya_smoke := GPUParticles3D.new()
	diya_smoke.name = "S01_DiyaSmokeWisps"
	diya_smoke.position = Vector3(37.3, 0.36, -1.15)
	diya_smoke.amount = 14
	diya_smoke.lifetime = 2.4
	diya_smoke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var diya_pm := ParticleProcessMaterial.new()
	diya_pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	diya_pm.emission_sphere_radius = 0.08
	diya_pm.direction = Vector3(-0.18, 1.0, 0.05).normalized()
	diya_pm.spread = 14.0
	diya_pm.initial_velocity_min = 0.28
	diya_pm.initial_velocity_max = 0.55
	diya_pm.gravity = Vector3(-0.08, 0.12, 0.0)
	diya_pm.scale_min = 0.22
	diya_pm.scale_max = 0.65
	diya_pm.color = Color(0.82, 0.85, 0.90, 0.32)
	diya_smoke.process_material = diya_pm
	var diya_qm := QuadMesh.new()
	diya_qm.size = Vector2(0.45, 0.45)
	if ResourceLoader.exists("res://game/assets/vfx/steam_plume_soft.gdshader"):
		var dsh := ShaderMaterial.new()
		dsh.shader = load("res://game/assets/vfx/steam_plume_soft.gdshader")
		dsh.set_shader_parameter("steam_color", Color(0.84, 0.87, 0.92))
		dsh.set_shader_parameter("softness", 1.8)
		diya_qm.material = dsh
	diya_smoke.draw_pass_1 = diya_qm
	add_child(diya_smoke)

	# Beat 1.2B: Paan Courtyard — cleanly spaced Meter Box (39.6) -> Hide Crate (41.6) -> Shuttered Paan Stall (44.4) -> Sleeping Hound under 2.15m Tin Awning (49.2) -> Rickshaw Shell (53.0)
	GrayboxStageFactory.add_glb_prop(
		self, "ShutteredPaanStall_Solid", Vector3(44.4, 0.0, -2.05), S01_PAAN, 2.45, 0.0,
		{"roughness": 0.66, "fit_solid_to_aabb": true, "solid_margin_xz": 1.02}
	)
	GrayboxStageFactory.add_inspectable_clue(
		self,
		"ShutteredPaanStall",
		Vector3(44.4, 0.0, -0.58),
		"Check Paan Stall",
		"Heavy teal shutters padlocked tight against the storm. Duck into the side alcove if the hound wakes!",
		"",
		0.6,
		0.0,
		{
			"inspected_label": "Padlocked Stall",
			"sfx_id": "sfx_s1_shutter_creak_oneshot",
			"emits_noise": true,
			"noise_intensity": 0.30,
			"highlight_color": Color(1.0, 0.72, 0.34),
			"highlight_energy": 0.65,
			"trigger_size": Vector3(2.8, 2.0, 2.0),
			"trigger_offset": Vector3(0.0, 0.85, 0.55),
		}
	)
	GrayboxStageFactory.add_hiding_spot(
		self, "HideSpot_PaanAlcove", Vector3(41.4, 0.0, -0.78), "Paan Stall Crate",
		Vector3(0.0, 0.0, -0.50), Vector3(0.0, 0.0, 0.54), Vector3(1.9, 1.85, 2.0), "crate"
	)

	# Elevated Real GLB Electric Meter Box with built-in Wooden Ladder safely WEST of the sleeping Hound!
	var s01_meter_box := GrayboxStageFactory.add_inspectable_clue(
		self,
		"ElectricMeterBox_01",
		Vector3(39.6, 0.92, -2.26),
		"Cut Meter Wire",
		"Wire snipped! The courtyard sodium lamp sparks dark — slip past the stray hound in shadow.",
		S02_METER,
		1.38,
		0.0,
		{
			"inspected_label": "Reconnect Wire",
			"sfx_id": "sfx_s2_valve_wheel_turn_oneshot",
			"highlight_color": Color(0.55, 0.82, 1.0),
			"highlight_energy": 0.0,
			"no_light": true,
			"roughness": 0.52,
			"metallic": 0.4,
			"solid_body": true,
			"trigger_size": Vector3(2.1, 2.4, 2.1),
			"trigger_offset": Vector3(0.0, 0.25, 0.72),
		}
	)
	s01_meter_box.floor_y = 0.0
	s01_meter_box.stand_y_offset = -0.10
	s01_meter_box.stand_z_offset = 0.52
	s01_meter_box.toggle_light_paths.append(s01_meter_box.get_path_to(paan_flood))

	GrayboxStageFactory.add_carryable_prop(self, "S01_CarryLota", Vector3(38.2, 0.16, 0.28), "Brass Lota", "lota")

	# Demo-3 Low Roadside Night Shelter Awning (realistic 2.15m height matching demo_3.mp4 00:03-00:05!)
	GrayboxStageFactory.add_glb_prop(
		self, "DogRoadsideAwning_S01", Vector3(49.2, 0.0, -1.85), S02_AWNING, 2.15, 0.0,
		{
			"roughness": 0.56,
			"metallic": 0.36,
			"solid_size": Vector3(2.06, 0.36, 1.45),
			"solid_offset": Vector3(0.0, 1.94, 0.0),
		}
	)

	# Roadside Stray Hound curled ASLEEP on the street side (Z = -1.48) beneath the low tin awning at night!
	# Chotu crouching along the street (Z = 0.0, 1.48m away) creeps past safely; walking loud/sprinting wakes & devours him!
	var s01_dog := DOG_SCENE.instantiate() as DogStalker
	s01_dog.name = "DogStalker_S01"
	s01_dog.position = Vector3(49.2, 0.0, -1.48)
	s01_dog.patrol_min_x = 42.4
	s01_dog.patrol_max_x = 54.8
	s01_dog.patrol_min_z = -1.55
	s01_dog.patrol_max_z = 1.25
	s01_dog.start_sleeping = true
	s01_dog.street_side_sleeper = true
	s01_dog.ambient_only = false
	add_child(s01_dog)
	s01_dog.set_yard_floodlight(paan_flood)

	# Grounded Tilted Rickshaw Shell seated directly on cobblestones (zero floating SupportPier_L/R brick stands!)
	GrayboxStageFactory.add_glb_crawlspace(
		self, "Stage01_RickshawShell", 53.0, 0.0, 3.2, 0.64, 1.85, S02_SHELL, -90.0, "sfx_s2_rickshaw_frame_creak_oneshot",
		{
			"target_height": 1.55,
			"ground_at_floor": true,
			"add_support_piers": false,
			"visual_z": -0.18,
			"roughness": 0.56,
			"metallic": 0.30,
			"enable_rim": true,
		}
	)

	# Focused tactical 4D pocket strictly around the recessed Electric Meter Ladder (keeps 95% of Stage 01 crisp 2.5D!)
	GrayboxStageFactory.add_depth_walk_zone(
		self, "DepthZone_S01_MeterPocket", "Meter Alcove",
		Vector3(39.6, 1.2, 0.0), Vector3(5.6, 3.6, 4.0), -1.78, 0.85, 0.0
	)
	GrayboxStageFactory.add_camera_zone(
		self, "CamZone_01_PaanCourtyard", Vector3(46.0, 1.4, 0.0), Vector3(17.0, 4.2, 3.4),
		Vector3(0.65, 1.12, 5.85), 42.5, -1.6
	)

	GrayboxStageFactory.add_awning_rain_runoff(self, "S01_ShutterRunoff", Vector3(31.4, 2.20, 0.62), 4.0)
	GrayboxStageFactory.add_awning_rain_runoff(self, "S01_PaanRunoff", Vector3(44.4, 3.12, -0.68), 3.0)

	# =========================================================================
	# Beat 1.3: TIMED HIDE-OR-DIE RAT SWARM AMBUSH (X = 56.5 .. 73.5)
	# Crossing X = 60.5 triggers a directional RIGHT-SIDE crimson heartbeat warning
	# + 4.2s countdown prompting [HOLD E / H] to hide inside the Drain Shelter!
	# =========================================================================
	GrayboxStageFactory.add_checkpoint(self, "CP_01B", 1, Vector3(56.5, 0.2, 0.0))
	GrayboxStageFactory.add_carryable_prop(self, "S01_CarryBrick", Vector3(58.4, 0.14, -0.22), "Lakhori Brick", "brick")

	# Dedicated corrugated shelter awning (realistic 2.25m lean-to height) & shadowed hiding box!
	GrayboxStageFactory.add_glb_prop(
		self, "DrainShelterAwning", Vector3(63.4, 0.0, -2.05), S02_AWNING, 2.25, 0.0,
		{
			"roughness": 0.56,
			"metallic": 0.36,
			"solid_size": Vector3(2.15, 0.48, 1.35),
			"solid_offset": Vector3(0.0, 2.00, 0.0),
		}
	)
	GrayboxStageFactory.add_hiding_spot(
		self, "HideSpot_DrainShelter", Vector3(63.4, 0.0, -0.62), "Drain Hiding Box",
		Vector3(0.0, 0.0, -0.46), Vector3(0.0, 0.0, 0.58), Vector3(2.6, 2.0, 2.4), "crate"
	)

	# Demo 1 (00:04) floor-level rusted storm drain grate flush on the cobbles before the Rat Drain Archway!
	GrayboxStageFactory.add_glb_prop(
		self, "FloorStormDrainGrate_S01", Vector3(68.2, 0.02, -0.05), S01_GRATE, 1.45, 0.0,
		{"pitch_deg": 90.0, "roughness": 0.58, "metallic": 0.45, "no_collision": true}
	)

	# RatDrainArchway is now mounted as the full 3D receding ZAlley_S01_RatDrainTunnel archway at X = 71.2!
	GrayboxStageFactory.add_camera_zone(
		self, "CamZone_01_RatDrain", Vector3(65.5, 1.5, 0.0), Vector3(15.0, 4.4, 3.2),
		Vector3(0.65, 1.16, 5.95), 43.0, -1.6
	)
	var rats := RAT_SCENE.instantiate() as RatSwarm
	rats.name = "RatSwarm_01"
	rats.position = Vector3(71.2, 0.0, 0.0)
	rats.rat_count = 14
	rats.charge_speed = 6.2
	rats.charge_run_span = 16.5
	rats.retreat_z_offset = -3.65
	rats.require_timed_hide = true
	rats.hide_countdown_sec = 4.2
	rats.ambush_trigger_x = 60.5
	rats.ambush_charge_dir_x = -1.0
	add_child(rats)
	var flush := DrainFlushController.new()
	flush.name = "DrainFlush_01"
	flush.position = Vector3(71.2, 0.05, 0.0)
	add_child(flush)
	flush.rat_swarm_path = flush.get_path_to(rats)

	var arch_mist := GPUParticles3D.new()
	arch_mist.name = "S01_RatArchwayMist"
	arch_mist.position = Vector3(71.2, 0.55, -2.6)
	arch_mist.amount = 18
	arch_mist.lifetime = 3.6
	arch_mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var arch_pm := ParticleProcessMaterial.new()
	arch_pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	arch_pm.emission_box_extents = Vector3(1.1, 0.45, 2.2)
	arch_pm.direction = Vector3(0.0, 0.08, 1.0).normalized()
	arch_pm.spread = 18.0
	arch_pm.initial_velocity_min = 0.25
	arch_pm.initial_velocity_max = 0.55
	arch_pm.gravity = Vector3(0.0, 0.04, 0.0)
	arch_pm.scale_min = 0.85
	arch_pm.scale_max = 1.65
	arch_pm.color = Color(0.56, 0.72, 0.88, 0.22)
	arch_mist.process_material = arch_pm
	var arch_qm := QuadMesh.new()
	arch_qm.size = Vector2(1.4, 1.4)
	if ResourceLoader.exists("res://game/assets/vfx/steam_plume_soft.gdshader"):
		var ash := ShaderMaterial.new()
		ash.shader = load("res://game/assets/vfx/steam_plume_soft.gdshader")
		ash.set_shader_parameter("steam_color", Color(0.62, 0.76, 0.90))
		ash.set_shader_parameter("softness", 2.0)
		arch_qm.material = ash
	arch_mist.draw_pass_1 = arch_qm
	add_child(arch_mist)

	# =========================================================================
	# Beat 1.4: MIDGROUND GIANT COLOSSUS SEARCHLIGHT PATROL (X = 75.5 .. 92.5)
	# Demo-accurate encounter: Giant looms visibly in the misty midground courtyard behind the low parapet,
	# patrolling slowly while sweeping his golden volumetric lantern cone across Chotu's alley hiding crates!
	# =========================================================================
	GrayboxStageFactory.add_checkpoint(self, "CP_01C", 1, Vector3(75.5, 0.2, 0.0))

	# Physical 3D wooden hiding crates flanking both sides of the Colossus courtyard vista!
	GrayboxStageFactory.add_hiding_spot(
		self, "HideSpot_ColossusTimber", Vector3(80.2, 0.0, -0.58), "Timber Hiding Box",
		Vector3(0.0, 0.0, -0.46), Vector3(0.0, 0.0, 0.56), Vector3(2.3, 1.9, 2.2), "crate"
	)
	GrayboxStageFactory.add_hiding_spot(
		self, "HideSpot_StepsAlcove", Vector3(88.4, 0.0, -0.58), "Brass Hiding Trunk",
		Vector3(0.0, 0.0, -0.46), Vector3(0.0, 0.0, 0.56), Vector3(2.3, 1.9, 2.2), "trunk"
	)

	# Demo 4 calibrated scale: 4.0m Giant patrols behind the 1.18m parapet, standing well BELOW the 8.4m Old Delhi buildings!
	var s01_colossus := GIANT_SCENE.instantiate() as GiantBrain
	s01_colossus.name = "GiantColossus_S01_Hunter"
	s01_colossus.glb_model_path = ENEMY_GIANT_COLOSSUS
	s01_colossus.giant_height = 3.30
	s01_colossus.ambient_sighting_only = false
	s01_colossus.hunt_trigger_radius = 16.5
	s01_colossus.patrol_walk_span_x = 11.0
	s01_colossus.patrol_walk_speed = 1.15
	s01_colossus.sweep_span_x = 12.0
	s01_colossus.exposure_kill_sec = 1.35
	s01_colossus.position = Vector3(84.2, 0.0, -5.4)
	add_child(s01_colossus)

	GrayboxStageFactory.add_camera_zone(
		self, "CamZone_01_ColossusHunt", Vector3(84.2, 1.8, 0.0), Vector3(17.5, 5.0, 3.6),
		Vector3(0.75, 1.26, 6.35), 44.5, -0.5
	)

	# Beat 1.5: MossyStoneSteps + Active Rooftop Bandar + Haveli Beacon + SEALED Stage Exit!
	GrayboxStageFactory.add_smooth_step_ramp(self, "MossyStepsRamp", 91.0, 93.65, 0.0, 1.20, 3.2, 96.05)
	GrayboxStageFactory.add_glb_prop(
		self, "MossyStoneSteps_Visual", Vector3(93.6, 0.0, -0.05), S01_STEPS, 1.24, -90.0,
		{"box_size": Vector3(4.85, 1.24, 3.25), "roughness": 0.68, "enable_rim": true, "no_collision": true}
	)
	GrayboxStageFactory.add_tiled_cobble_floor(self, "ElevatedLanding_01", 95.9, 111.5, 1.2, 3.6, S01_COBBLE)

	# Glowing Golden Haveli Beacon Window (s01_haveli_beacon_window_34.glb) framing the vista!
	GrayboxStageFactory.add_haveli_beacon_landmark(self, Vector3(101.2, 4.8, -11.5), 4.6, -10.0)
	GrayboxStageFactory.add_haveli_beacon_landmark(self, Vector3(114.0, 14.5, -28.0), 6.6, 0.0)
	GrayboxStageFactory.add_camera_zone(
		self, "CamZone_01_HaveliVista", Vector3(101.8, 2.2, 0.0), Vector3(13.5, 4.8, 3.6),
		Vector3(0.85, 1.32, 6.45), 44.5, -0.5
	)

	# Active Rooftop Bandar anchored solidly onto the exit Lakhori brick wall (X = 104.2, wall starts at X = 102.5!)
	if ResourceLoader.exists(PX_CORBEL_S01):
		GrayboxStageFactory.add_glb_prop(
			self, "HaveliWallLedge_01", Vector3(104.2, 3.25, -2.42), PX_CORBEL_S01, 0.86, 0.0,
			{"roughness": 0.80, "enable_rim": true, "fit_solid_to_aabb": true}
		)
	else:
		GrayboxStageFactory.add_solid_box(self, "HaveliWallLedge_01", Vector3(104.2, 3.95, -2.42), Vector3(2.4, 0.24, 0.95), Color(0.28, 0.22, 0.20))
	var s01_bandar := RooftopBandar.new()
	s01_bandar.name = "RooftopBandar_HaveliWall"
	s01_bandar.position = Vector3(104.2, 4.10, -2.22)
	s01_bandar.guard_radius = 6.4
	s01_bandar.patrol_span_x = 1.6
	s01_bandar.patrol_speed = 1.25
	s01_bandar.ambient_watch_only = false
	add_child(s01_bandar)

	# Crisp 2.5D Haveli exit landing (no unnecessary Z-axis walking)

	# Warm backlit exit doorway portal + invisible right stop (no blunt cement wall-gate!)
	GrayboxStageFactory.add_exit_portal(self, 1, Vector3(107.8, 2.7, 0.0))
	GrayboxStageFactory.add_solid_box(self, "RightExitBoundaryStop", Vector3(110.6, 2.2, 0.0), Vector3(1.0, 5.2, 4.8), Color(0.05, 0.06, 0.09), "", false)
	return Vector3(0.5, 0.12, 0.0)

func _build_stage_01_hero_parallax_dioramas() -> void:
	## Hand-crafted Demo-fidelity 5-layer 3D parallax setpieces strictly for Stage 01:
	## - Beat 0 (Spawn Alley, Demo 2 00:00-00:02): Left stone steps, side-on parked Cycle Rickshaw, recessed Haveli doorway
	## - Beat 1 (Courtyard Vista A, Demo 1 00:07-00:09): Glowing Haveli Jharokha + 3 golden window god-rays + Mughal right archway
	##   + rotated ±90° Colonial Streetlamp + Cycle Rickshaw + wind-swaying Peepal Tree (with Moon & Jama Masjid framed above!)
	## - Beat 2 (Z-Alley Peek-Throughs): Glowing Bazaar Stall Rows & Streetlamps deep down DiyaLane & MidGully corridors
	## - Beat 3 (Colossus Arena Vista, Demo 4): Flanking Bazaar Stall Rows & Streetlamps framing Giant Colossus & Ghanta Ghar Clocktower
	## - Beat 4 (Finale Haveli Vista B): Illuminated Haveli Jharokha + god-ray + swaying Peepal Tree framing Mossy Steps & Exit
	## - Auto-wired hooks (ResourceLoader.exists) for all 6 newly generated Stage 01 parallax GLBs!
	const PX_HAVELI := "res://assets/parallax/px_haveli_jharokha_facade_34.glb"
	const PX_MUGHAL_ARCH := "res://assets/parallax/px_mughal_cusped_archway_34.glb"
	const PX_HAVELI_DOOR := "res://assets/parallax/px_recessed_wooden_haveli_door_34.glb"
	const PX_MID_STALLS := "res://assets/parallax/px_mid_bazaar_stall_row_34.glb"
	const PX_MID_LAMP := "res://assets/parallax/px_mid_colonial_streetlamp_34.glb"
	const PX_MID_PEEPAL := "res://assets/parallax/px_mid_courtyard_peepal_tree_34.glb"
	const PX_CYCLE_RICK := "res://assets/parallax/px_old_delhi_cycle_rickshaw_34.glb"
	const PX_FG_EAVE := "res://assets/parallax/px_fg_corrugated_eave_drip_34.glb"
	const PX_FG_LANTERN := "res://assets/parallax/px_fg_hanging_lantern_hook_34.glb"
	const PX_FG_CRATE := "res://assets/parallax/px_fg_tea_kettle_crate_cluster_34.glb"
	const PX_FG_WHEEL := "res://assets/parallax/px_fg_bicycle_wheel_scrap_34.glb"
	const PX_CORBEL_LEDGE := "res://assets/parallax/px_mossy_stone_corbel_ledge_34.glb"
	const VOL_SHADER_PATH := "res://game/assets/vfx/volumetric_light_shaft.gdshader"

	var diorama := Node3D.new()
	diorama.name = "Stage01_HeroParallaxDioramas"
	add_child(diorama)

	var micro := ParallaxMicroAnimator.new()
	micro.name = "Stage01ParallaxMicroAnim"
	diorama.add_child(micro)

	var vol_shader: Shader = load(VOL_SHADER_PATH) if ResourceLoader.exists(VOL_SHADER_PATH) else null

	# Clean architectural GLB resolution: use only verified GLBs on disk
	var res_haveli := PX_HAVELI if ResourceLoader.exists(PX_HAVELI) else S06_UPPER_FACADE
	var res_mughal_arch := PX_MUGHAL_ARCH if ResourceLoader.exists(PX_MUGHAL_ARCH) else S01_ARCH
	var res_mid_stalls := PX_MID_STALLS if ResourceLoader.exists(PX_MID_STALLS) else S05_TAILOR_ALCOVE
	var res_mid_lamp := PX_MID_LAMP if ResourceLoader.exists(PX_MID_LAMP) else S06_UTILITY_POLE
	var res_fg_crate := PX_FG_CRATE if ResourceLoader.exists(PX_FG_CRATE) else S02_VEG_CRATE
	var res_fg_lantern := PX_FG_LANTERN if ResourceLoader.exists(PX_FG_LANTERN) else S06_SIGN_BRACKET
	var has_px_corbel := ResourceLoader.exists(PX_CORBEL_LEDGE)

	# -------------------------------------------------------------------------
	# BEAT 0: SPAWN ALLEY (X = -2.0 .. 15.0) — Demo 1 (00:00) Old Delhi Entry
	# -------------------------------------------------------------------------
	if ResourceLoader.exists(S01_STEPS):
		GrayboxStageFactory.add_glb_prop(
			self, "S01_SpawnLeftSteps", Vector3(-1.05, 0.0, -1.52), S01_STEPS, 0.96, 90.0,
			{"roughness": 0.72, "fit_solid_to_aabb": true}
		)
	if ResourceLoader.exists(PX_CYCLE_RICK):
		GrayboxStageFactory.add_glb_prop(
			self, "S01_SpawnCycleRickshaw", Vector3(2.24, 0.0, -1.66), PX_CYCLE_RICK, 1.68, 88.0,
			{"roughness": 0.62, "enable_rim": true, "fit_solid_to_aabb": true}
		)
	if ResourceLoader.exists(PX_HAVELI_DOOR):
		GlbAssetLoader.mount_uniform_grounded(
			diorama, PX_HAVELI_DOOR, 2.28, 0.0, Vector3(11.4, 0.0, -2.55),
			{"name": "S01_SpawnHaveliDoor", "roughness": 0.74, "cast_shadow": false}
		)
		var door_glow := OmniLight3D.new()
		door_glow.name = "S01_SpawnDoorAmberGlow"
		door_glow.position = Vector3(11.4, 2.35, -2.15)
		door_glow.light_color = Color(1.0, 0.68, 0.28)
		door_glow.light_energy = 1.6
		door_glow.omni_range = 6.2
		door_glow.shadow_enabled = false
		diorama.add_child(door_glow)

	# -------------------------------------------------------------------------
	# BEAT 1: HERO COURTYARD VISTA A (X = 15.0 .. 28.5) — Exact Demo 1 (00:07-00:09) 5-Layer Frame!
	# -------------------------------------------------------------------------
	if ResourceLoader.exists(res_haveli):
		GlbAssetLoader.mount_uniform_grounded(
			diorama, res_haveli, 8.1, -6.0, Vector3(21.6, -0.10, -10.2),
			{
				"name": "S01_HeroHaveli_VistaA",
				"roughness": 0.82,
				"keep_emissive": true,
				"emissive_energy": 2.4,
				"tint": Color(0.76, 0.80, 0.90),
				"cast_shadow": false,
			}
		)
		# Mount glowing Haveli Beacon window right onto the facade when using fallback facade
		if res_haveli != PX_HAVELI and ResourceLoader.exists(S01_BEACON):
			GlbAssetLoader.mount_uniform_grounded(
				diorama, S01_BEACON, 3.6, -6.0, Vector3(21.6, 3.15, -8.5),
				{"name": "S01_VistaABeaconWindow", "roughness": 0.74, "keep_emissive": true, "emissive_energy": 2.6, "cast_shadow": false}
			)
		var hav_a_light := OmniLight3D.new()
		hav_a_light.name = "S01_HeroHaveliWarmPool_A"
		hav_a_light.position = Vector3(21.6, 4.5, -6.6)
		hav_a_light.light_color = Color(1.0, 0.70, 0.30)
		hav_a_light.light_energy = 4.2
		hav_a_light.omni_range = 15.0
		hav_a_light.omni_attenuation = 1.35
		hav_a_light.shadow_enabled = false
		diorama.add_child(hav_a_light)

		# 3 angled golden volumetric window god-rays spilling from the Haveli Jharokha onto the wet courtyard!
		if vol_shader != null:
			for wi in range(-1, 2):
				var ray := MeshInstance3D.new()
				ray.name = "S01_VistaAGodRay_%d" % (wi + 1)
				var rcyl := CylinderMesh.new()
				rcyl.top_radius = 0.52
				rcyl.bottom_radius = 2.05
				rcyl.height = 7.4
				rcyl.radial_segments = 12
				ray.mesh = rcyl
				ray.position = Vector3(21.6 + float(wi) * 1.95, 2.85, -6.4)
				ray.rotation_degrees = Vector3(42.0, -5.0, float(wi) * 4.0)
				ray.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				var rmat := ShaderMaterial.new()
				rmat.shader = vol_shader
				rmat.set_shader_parameter("shaft_color", Color(1.0, 0.74, 0.32, 1.0))
				rmat.set_shader_parameter("intensity", 0.22 if wi == 0 else 0.16)
				rmat.set_shader_parameter("dust_speed", 0.25)
				ray.material_override = rmat
				diorama.add_child(ray)

	# Demo 1 (00:08) right-flank Mughal Courtyard Archway framing the right edge of Vista A
	if ResourceLoader.exists(res_mughal_arch):
		GlbAssetLoader.mount_uniform_grounded(
			diorama, res_mughal_arch, 4.75, -12.0, Vector3(27.5, -0.05, -9.2),
			{"name": "S01_VistaAMughalArchway", "roughness": 0.80, "tint": Color(0.68, 0.74, 0.84), "cast_shadow": false}
		)

	# Left-flank Colonial Streetlamp / Tangled Utility Pole + glowing amber pool
	if ResourceLoader.exists(res_mid_lamp):
		GlbAssetLoader.mount_uniform_grounded(
			diorama, res_mid_lamp, 4.95, 90.0 if res_mid_lamp == PX_MID_LAMP else 14.0, Vector3(16.6, -0.05, -7.6),
			{"name": "S01_VistaAColonialLamp", "roughness": 0.56, "keep_emissive": true, "emissive_energy": 2.8, "tint": Color(0.56, 0.62, 0.72), "cast_shadow": false}
		)
		var lpool_a := OmniLight3D.new()
		lpool_a.name = "S01_VistaALampPool"
		lpool_a.position = Vector3(17.4, 4.1, -7.2)
		lpool_a.light_color = Color(1.0, 0.72, 0.30)
		lpool_a.light_energy = 2.8
		lpool_a.omni_range = 10.5
		lpool_a.shadow_enabled = false
		diorama.add_child(lpool_a)

	# Parked Cycle Rickshaw / Auto silhouette on the wet midground courtyard street
	if ResourceLoader.exists(PX_CYCLE_RICK):
		GlbAssetLoader.mount_uniform_grounded(
			diorama, PX_CYCLE_RICK, 2.02, -84.0, Vector3(18.1, -0.05, -6.7),
			{"name": "S01_VistaACycleRickshaw", "roughness": 0.68, "tint": Color(0.50, 0.56, 0.66), "cast_shadow": false}
		)
	elif ResourceLoader.exists(S02_RICKSHAW):
		GlbAssetLoader.mount_uniform_grounded(
			diorama, S02_RICKSHAW, 2.12, -82.0, Vector3(18.1, -0.05, -6.9),
			{"name": "S01_VistaACycleRickshaw", "roughness": 0.64, "tint": Color(0.46, 0.52, 0.64), "cast_shadow": false}
		)

	# Wind-swaying gnarled Courtyard Peepal Tree (or monsoon hanging tarp canopy fallback)
	if ResourceLoader.exists(PX_MID_PEEPAL):
		var tree_a := Node3D.new()
		tree_a.name = "S01_VistaAPeepalPivot"
		tree_a.position = Vector3(14.1, -0.10, -11.4)
		diorama.add_child(tree_a)
		GlbAssetLoader.mount_uniform_grounded(
			tree_a, PX_MID_PEEPAL, 6.6, 18.0, Vector3.ZERO,
			{"name": "S01_VistaAPeepalTree", "roughness": 0.84, "tint": Color(0.46, 0.54, 0.58), "cast_shadow": false}
		)
		micro.register_sway(tree_a, 0.022, 0.76, 0.4, Vector3(0.15, 0.0, 1.0))
	elif ResourceLoader.exists(S05_TARP_CANOPY):
		var canopy_a := Node3D.new()
		canopy_a.name = "S01_VistaATarpPivot"
		canopy_a.position = Vector3(15.2, 4.4, -8.8)
		diorama.add_child(canopy_a)
		GlbAssetLoader.mount_uniform_grounded(
			canopy_a, S05_TARP_CANOPY, 2.4, 10.0, Vector3(0.0, -1.6, 0.0),
			{"name": "S01_VistaATarpCanopy", "roughness": 0.84, "tint": Color(0.42, 0.48, 0.58), "cast_shadow": false}
		)
		micro.register_sway(canopy_a, 0.030, 0.92, 0.4, Vector3(1.0, 0.0, 0.25))

	# Vista A Hero Foreground Silhouettes (Layer 0, Z = +3.16 — calibrated to outer ~16% corners of CamZone_01_CourtyardVistaA)
	if ResourceLoader.exists(PX_FG_EAVE):
		GlbAssetLoader.mount_uniform_grounded(
			diorama, PX_FG_EAVE, 0.88, 0.0, Vector3(16.4, 2.08, 3.18),
			{"name": "S01_VistaAFgEave", "roughness": 0.76, "tint": Color(0.05, 0.065, 0.10), "cast_shadow": false}
		)
	if ResourceLoader.exists(PX_FG_WHEEL):
		GlbAssetLoader.mount_uniform_grounded(
			diorama, PX_FG_WHEEL, 0.68, 78.0, Vector3(25.8, -0.16, 3.16),
			{"name": "S01_VistaAFgBikeWheel", "roughness": 0.82, "tint": Color(0.05, 0.065, 0.10), "cast_shadow": false}
		)

	# -------------------------------------------------------------------------
	# BEAT 2: DEEP Z-ALLEY PEEK-THROUGHS (DiyaLane X=36.2 & MidGully X=56.8)
	# Gives every receding Z-axis cross-alley glowing Old Delhi midground life!
	# -------------------------------------------------------------------------
	for peek in [
		{"tag": "DiyaPeek", "x": 36.2, "z": -12.4, "lamp_x": 37.2, "lamp_yaw": -90.0, "rick_x": 35.6},
		{"tag": "MidGullyPeek", "x": 56.8, "z": -12.8, "lamp_x": 55.6, "lamp_yaw": 90.0, "rick_x": 57.3},
	]:
		var px_x := float(peek["x"])
		var px_z := float(peek["z"])
		var tag := String(peek["tag"])
		if ResourceLoader.exists(res_mid_stalls):
			GlbAssetLoader.mount_uniform_grounded(
				diorama, res_mid_stalls, 4.3, 0.0, Vector3(px_x, -0.06, px_z),
				{"name": "S01_%sStalls" % tag, "roughness": 0.80, "keep_emissive": true, "emissive_energy": 1.8, "tint": Color(0.64, 0.70, 0.82), "cast_shadow": false}
			)
		if ResourceLoader.exists(res_mid_lamp):
			GlbAssetLoader.mount_uniform_grounded(
				diorama, res_mid_lamp, 4.65, float(peek["lamp_yaw"]) if res_mid_lamp == PX_MID_LAMP else 0.0, Vector3(float(peek["lamp_x"]), -0.05, px_z + 2.4),
				{"name": "S01_%sLamp" % tag, "roughness": 0.56, "keep_emissive": true, "emissive_energy": 2.4, "tint": Color(0.52, 0.58, 0.70), "cast_shadow": false}
			)
		if ResourceLoader.exists(PX_CYCLE_RICK):
			GlbAssetLoader.mount_uniform_grounded(
				diorama, PX_CYCLE_RICK, 1.85, 86.0 if tag == "DiyaPeek" else -86.0, Vector3(float(peek["rick_x"]), -0.05, px_z + 3.8),
				{"name": "S01_%sCycle" % tag, "roughness": 0.68, "tint": Color(0.42, 0.48, 0.58), "cast_shadow": false}
			)

	# -------------------------------------------------------------------------
	# BEAT 3: HERO COLOSSUS ARENA VISTA (X = 75.5 .. 92.5) — Exact Demo 4 Frame!
	# Towering 8.4m Old Delhi Multi-Story Buildings flank the 4.0m Giant Colossus (X=84.2)
	# so buildings clearly DWARF the Giant while the 14.2m Ghanta Ghar Clocktower rises dead-center!
	# -------------------------------------------------------------------------
	if ResourceLoader.exists(res_haveli):
		GlbAssetLoader.mount_uniform_grounded(
			diorama, res_haveli, 8.4, 8.0, Vector3(76.4, -0.08, -12.6),
			{"name": "S01_ColossusBuildingLeft", "roughness": 0.82, "keep_emissive": true, "emissive_energy": 1.9, "tint": Color(0.66, 0.72, 0.84), "cast_shadow": false}
		)
		GlbAssetLoader.mount_uniform_grounded(
			diorama, res_haveli, 8.6, -8.0, Vector3(92.0, -0.08, -12.4),
			{"name": "S01_ColossusBuildingRight", "roughness": 0.82, "keep_emissive": true, "emissive_energy": 1.9, "tint": Color(0.66, 0.72, 0.84), "cast_shadow": false}
		)
	if ResourceLoader.exists(res_mid_lamp):
		for ci_lamp in [
			{"tag": "L", "x": 76.2, "z": -8.2, "yaw": 90.0},
			{"tag": "R", "x": 91.6, "z": -8.4, "yaw": -90.0},
		]:
			var lx := float(ci_lamp["x"])
			var lz := float(ci_lamp["z"])
			var lyaw := float(ci_lamp["yaw"])
			GlbAssetLoader.mount_uniform_grounded(
				diorama, res_mid_lamp, 4.95, lyaw if res_mid_lamp == PX_MID_LAMP else (12.0 if lyaw > 0.0 else -12.0), Vector3(lx, -0.06, lz),
				{"name": "S01_ColossusLamp_%s" % String(ci_lamp["tag"]), "roughness": 0.56, "keep_emissive": true, "emissive_energy": 2.6, "tint": Color(0.54, 0.60, 0.72), "cast_shadow": false}
			)
			var cl_light := OmniLight3D.new()
			cl_light.name = "S01_ColossusLampPool_%s" % String(ci_lamp["tag"])
			cl_light.position = Vector3(lx + (0.82 if lyaw > 0.0 else -0.82), 4.2, lz + 0.35)
			cl_light.light_color = Color(1.0, 0.70, 0.30)
			cl_light.light_energy = 2.6
			cl_light.omni_range = 10.0
			cl_light.shadow_enabled = false
			diorama.add_child(cl_light)
	if ResourceLoader.exists(S02_RICKSHAW):
		GlbAssetLoader.mount_uniform_grounded(
			diorama, S02_RICKSHAW, 2.05, 78.0, Vector3(79.2, -0.06, -9.6),
			{"name": "S01_ColossusMidAuto", "roughness": 0.66, "tint": Color(0.42, 0.48, 0.58), "cast_shadow": false}
		)

	# Colossus Arena Hero Foreground Silhouettes (Layer 0, Z = +3.16 — calibrated to outer corners of CamZone_01_ColossusHunt)
	if ResourceLoader.exists(res_fg_crate):
		GlbAssetLoader.mount_uniform_grounded(
			diorama, res_fg_crate, 0.66, 74.0, Vector3(81.2, -0.16, 3.16),
			{"name": "S01_ColossusFgKettleCrate", "roughness": 0.80, "tint": Color(0.05, 0.065, 0.10), "cast_shadow": false}
		)
	if ResourceLoader.exists(res_fg_lantern):
		var col_lan := Node3D.new()
		col_lan.name = "S01_ColossusFgLanternPivot"
		col_lan.position = Vector3(88.2, 2.86, 3.18)
		diorama.add_child(col_lan)
		GlbAssetLoader.mount_uniform_grounded(
			col_lan, res_fg_lantern, 0.88, 88.0 if res_fg_lantern == PX_FG_LANTERN else 0.0, Vector3(0.0, -0.82, 0.0),
			{"name": "S01_ColossusFgLantern", "roughness": 0.66, "keep_emissive": true, "emissive_energy": 1.8, "tint": Color(0.10, 0.12, 0.16), "cast_shadow": false}
		)
		micro.register_sway(col_lan, 0.048, 1.48, 1.1, Vector3(0.0, 0.0, 1.0))

	# -------------------------------------------------------------------------
	# BEAT 4: FINALE ILLUMINATED HAVELI VISTA B (X = 92.5 .. 106.5)
	# -------------------------------------------------------------------------
	if ResourceLoader.exists(res_haveli):
		GlbAssetLoader.mount_uniform_grounded(
			diorama, res_haveli, 8.2, -8.0, Vector3(101.8, 0.20, -11.2),
			{
				"name": "S01_HeroHaveli_VistaB",
				"roughness": 0.82,
				"keep_emissive": true,
				"emissive_energy": 2.4,
				"tint": Color(0.76, 0.80, 0.90),
				"cast_shadow": false,
			}
		)
		var hav_b_light := OmniLight3D.new()
		hav_b_light.name = "S01_HeroHaveliWarmPool_B"
		hav_b_light.position = Vector3(101.8, 4.8, -7.6)
		hav_b_light.light_color = Color(1.0, 0.70, 0.30)
		hav_b_light.light_energy = 4.0
		hav_b_light.omni_range = 14.5
		hav_b_light.shadow_enabled = false
		diorama.add_child(hav_b_light)
		if vol_shader != null:
			var ray_b := MeshInstance3D.new()
			ray_b.name = "S01_VistaBGodRay"
			var rcyl_b := CylinderMesh.new()
			rcyl_b.top_radius = 0.72
			rcyl_b.bottom_radius = 2.65
			rcyl_b.height = 7.6
			rcyl_b.radial_segments = 12
			ray_b.mesh = rcyl_b
			ray_b.position = Vector3(101.8, 3.3, -7.4)
			ray_b.rotation_degrees = Vector3(42.0, -8.0, 0.0)
			ray_b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var rmat_b := ShaderMaterial.new()
			rmat_b.shader = vol_shader
			rmat_b.set_shader_parameter("shaft_color", Color(1.0, 0.74, 0.32, 1.0))
			rmat_b.set_shader_parameter("intensity", 0.22)
			rmat_b.set_shader_parameter("dust_speed", 0.24)
			ray_b.material_override = rmat_b
			diorama.add_child(ray_b)
	if ResourceLoader.exists(PX_MID_PEEPAL):
		var tree_b := Node3D.new()
		tree_b.name = "S01_VistaBPeepalPivot"
		tree_b.position = Vector3(95.8, 0.10, -11.6)
		diorama.add_child(tree_b)
		GlbAssetLoader.mount_uniform_grounded(
			tree_b, PX_MID_PEEPAL, 6.5, -24.0, Vector3.ZERO,
			{"name": "S01_VistaBPeepalTree", "roughness": 0.84, "tint": Color(0.46, 0.54, 0.58), "cast_shadow": false}
		)
		micro.register_sway(tree_b, 0.024, 0.82, 2.3, Vector3(0.15, 0.0, 1.0))
	if ResourceLoader.exists(res_mid_lamp):
		GlbAssetLoader.mount_uniform_grounded(
			diorama, res_mid_lamp, 4.85, 90.0 if res_mid_lamp == PX_MID_LAMP else 10.0, Vector3(98.2, 0.10, -8.2),
			{"name": "S01_VistaBColonialLamp", "roughness": 0.56, "keep_emissive": true, "emissive_energy": 2.6, "tint": Color(0.54, 0.60, 0.72), "cast_shadow": false}
		)

	# -------------------------------------------------------------------------
	# HERO ARCHITECTURAL CORBELS, DRAPES & SIGNAGE (100% VERIFIED EXISTING GLBs)
	# Placed strictly at intentional archway shoulders & overhead alley lines
	# -------------------------------------------------------------------------
	if has_px_corbel:
		var corbel_spots := [
			{"x": 68.7, "y": 3.45, "z": -2.72, "h": 0.78},
			{"x": 73.7, "y": 3.45, "z": -2.72, "h": 0.78},
		]
		for c_idx in range(corbel_spots.size()):
			var cs: Dictionary = corbel_spots[c_idx]
			GlbAssetLoader.mount_uniform_grounded(
				diorama, PX_CORBEL_LEDGE, float(cs["h"]), 0.0,
				Vector3(float(cs["x"]), float(cs["y"]), float(cs["z"])),
				{"name": "S01_MossyCorbelLedge_%d" % c_idx, "roughness": 0.80, "enable_rim": true, "cast_shadow": false}
			)
	if ResourceLoader.exists(S05_SARI_CURTAINS):
		for l_idx in range(2):
			var l_pivot := Node3D.new()
			l_pivot.name = "S01_MonsoonDrapesPivot_%d" % l_idx
			l_pivot.position = Vector3(17.8 if l_idx == 0 else 45.2, 4.10, -4.8 if l_idx == 0 else -4.4)
			diorama.add_child(l_pivot)
			GlbAssetLoader.mount_uniform_grounded(
				l_pivot, S05_SARI_CURTAINS, 1.55, 0.0, Vector3(0.0, -1.20, 0.0),
				{"name": "S01_MonsoonDrapes_%d" % l_idx, "roughness": 0.88, "tint": Color(0.64, 0.66, 0.74), "cast_shadow": false}
			)
			micro.register_sway(l_pivot, 0.055, 1.35, float(l_idx) * 1.4, Vector3(1.0, 0.0, 0.25))
	if ResourceLoader.exists(S02_RICKSHAW):
		GlbAssetLoader.mount_uniform_grounded(
			diorama, S02_RICKSHAW, 2.02, -78.0, Vector3(24.6, -0.05, -7.8),
			{"name": "S01_VistaADemo3Auto", "roughness": 0.66, "tint": Color(0.42, 0.48, 0.58), "cast_shadow": false}
		)

func _build_stage_02() -> Vector3:
	# =========================================================================
	# STAGE 02: COLD INDUSTRIAL AUTO-RICKSHAW SCRAPYARD (X = 110 -> 230)
	# Visually distinct cold slate-teal concrete yard with mercury-vapor lamps & tin repair sheds!
	# =========================================================================
	var s02_wall_tint := Color(0.46, 0.56, 0.62)
	# Open industrial scrapyard vistas: <=26% localized wall, >=74% low-parapet parallax vistas!
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 102.0, 109.0, 0.0, -3.15, S01_WALL, s02_wall_tint)
	GrayboxStageFactory.add_open_vista_parapet(self, "Stage02_EntryYardVista", 109.0, 120.8, 0.0, -2.85, Color(0.28, 0.34, 0.38))
	GrayboxStageFactory.add_z_axis_side_alley(
		self, "ZAlley_S02_YardEntry", 122.8, 0.0, 4.0, 13.5, true, true,
		{"wall_tint": s02_wall_tint, "lamp_color": Color(0.56, 0.88, 0.96), "lamp_energy": 2.4}
	)
	GrayboxStageFactory.add_open_vista_parapet(self, "Stage02_WestScrapVista", 124.8, 131.0, 0.0, -2.85, Color(0.28, 0.34, 0.38))
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 131.0, 137.0, 0.0, -3.15, S01_WALL, s02_wall_tint)
	GrayboxStageFactory.add_open_vista_parapet(self, "Stage02_MidScrapVista", 137.0, 140.7, 0.0, -2.85, Color(0.28, 0.34, 0.38))
	GrayboxStageFactory.add_z_axis_side_alley(
		self, "ZAlley_S02_FloodCross", 142.8, 0.0, 4.2, 14.5, true, true,
		{"wall_tint": s02_wall_tint, "lamp_color": Color(0.62, 0.92, 0.86), "lamp_energy": 2.2}
	)
	GrayboxStageFactory.add_open_vista_parapet(self, "Stage02_YardMoonVista", 144.9, 162.9, 0.0, -2.85, Color(0.28, 0.34, 0.38))
	GrayboxStageFactory.add_z_axis_side_alley(
		self, "ZAlley_S02_CrateLane", 165.0, 0.0, 4.2, 14.0, true, true,
		{"wall_tint": s02_wall_tint, "lamp_color": Color(0.84, 0.94, 0.68), "lamp_energy": 2.3}
	)
	GrayboxStageFactory.add_open_vista_parapet(self, "Stage02_TireOpenVista", 167.1, 170.0, 0.0, -2.85, Color(0.28, 0.34, 0.38))
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 170.0, 176.0, 0.0, -3.15, S01_WALL, s02_wall_tint)
	GrayboxStageFactory.add_open_vista_parapet(self, "Stage02_ColossusYardVista", 176.0, 198.7, 0.0, -2.85, Color(0.28, 0.34, 0.38))
	GrayboxStageFactory.add_z_axis_side_alley(
		self, "ZAlley_S02_BazaarPass", 200.8, 0.0, 4.2, 14.0, true, true,
		{"wall_tint": s02_wall_tint, "lamp_color": Color(0.58, 0.88, 0.96), "lamp_energy": 2.4}
	)
	GrayboxStageFactory.add_open_vista_parapet(self, "Stage02_EastPassVista", 202.9, 211.0, 0.0, -2.85, Color(0.28, 0.34, 0.38))
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 211.0, 218.0, 0.0, -3.15, S01_WALL, s02_wall_tint)
	GrayboxStageFactory.add_open_vista_parapet(self, "Stage02_ExitApproachVista", 218.0, 226.0, 0.0, -2.85, Color(0.28, 0.34, 0.38))
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 226.0, 234.0, 0.0, -3.15, S01_WALL, s02_wall_tint)

	# Cross-stage lived-in props for Old Delhi continuity
	GrayboxStageFactory.add_glb_prop(self, "S02_CrossStage_JuteSacks", Vector3(114.2, 0.0, -2.08), S01_SACKS, 0.70, 18.0, {"roughness": 0.86, "fit_solid_to_aabb": true})
	GrayboxStageFactory.add_glb_prop(self, "S02_CrossStage_BrassTrunk", Vector3(168.4, 0.0, -2.06), S05_BRASS_TRUNK, 0.72, -12.0, {"roughness": 0.44, "metallic": 0.56, "fit_solid_to_aabb": true})

	# Corrugated tin industrial scrapyard repair-bay overhangs along the yard wall (unmistakable Stage 02 silhouette!)
	GrayboxStageFactory.add_glb_prop(
		self, "YardRepairBayShed_01", Vector3(116.5, 0.0, -2.35), S02_AWNING, 3.65, 0.0,
		{"roughness": 0.58, "metallic": 0.42, "solid_size": Vector3(3.2, 0.75, 1.45), "solid_offset": Vector3(0.0, 3.15, 0.0)}
	)
	GrayboxStageFactory.add_glb_prop(
		self, "YardRepairBayShed_02", Vector3(135.2, 0.0, -2.35), S02_AWNING, 3.65, 0.0,
		{"roughness": 0.58, "metallic": 0.42, "solid_size": Vector3(3.2, 0.75, 1.45), "solid_offset": Vector3(0.0, 3.15, 0.0)}
	)
	GrayboxStageFactory.add_glb_prop(
		self, "YardRepairBayShed_03", Vector3(174.5, 0.0, -2.35), S02_AWNING, 3.65, 0.0,
		{"roughness": 0.58, "metallic": 0.42, "solid_size": Vector3(3.2, 0.75, 1.45), "solid_offset": Vector3(0.0, 3.15, 0.0)}
	)

	GrayboxStageFactory.add_tiled_cobble_floor(self, "WalkFloor_02A", 104.0, 236.0, 0.0, 3.8, S01_COBBLE)
	GrayboxStageFactory.add_foreground_parallax_framing(self, 108.0, 234.0, 0.0, "rickshaw_yard")
	GrayboxStageFactory.add_distant_old_delhi_skyline(self, 102.0, 238.0, 0.0, {"stage_seed": 2, "moon_x": 152.0, "clocktower_x": 196.0, "jama_xs": [126.0, 218.0]})
	GrayboxStageFactory.add_alley_atmosphere_dressing(self, 106.0, 232.0, 0.0, false)

	# First-Time Contextual AAA Button Indicators for Stage 02 mechanics
	GrayboxStageFactory.add_tutorial_prompt_zone(
		self, "s02_meter_power", Vector3(127.0, 1.0, 0.0), Vector3(3.4, 2.6, 3.6),
		"W  ·  E", "Cut Yard Floodlight Power", "Approach the wooden ladder and press [E] to climb and cut the meter wire.",
		&"", &"interact"
	)
	GrayboxStageFactory.add_tutorial_prompt_zone(
		self, "s02_push_crate", Vector3(203.2, 1.0, 0.0), Vector3(3.2, 2.6, 3.2),
		"HOLD E", "Push & Pull Heavy Crate", "Hold [E] beside the raddi crate and move [A / D] to slide it under the ledge.",
		&"interact", &"interact", "HOLD "
	)
	GrayboxStageFactory.add_tutorial_prompt_zone(
		self, "s02_turn_valve", Vector3(209.5, 1.0, 0.0), Vector3(2.8, 2.6, 3.0),
		"HOLD E", "Shut Off Steam Valve", "Hold [E] to crank the brass wheel and stop the scalding steam pipe.",
		&"interact", &"interact", "HOLD "
	)

	# Left yard boundary storm grate
	GrayboxStageFactory.add_glb_prop(
		self, "YardLeftGrate", Vector3(107.6, 0.0, -0.10), S01_GRATE, 3.8, 90.0,
		{"solid_size": Vector3(1.0, 4.2, 4.2), "roughness": 0.62, "metallic": 0.35}
	)

	# Cold Industrial Mercury-Vapor & Pale Sodium Yard Lighting Pools (unmistakably different from Stage 01!)
	GrayboxStageFactory.add_warm_lantern(self, "YardLantern_Entry", Vector3(114.0, 3.8, -2.20), Color(0.56, 0.88, 0.96), 2.5, 12.0)
	var yard_flood := GrayboxStageFactory.add_warm_lantern(self, "YardFloodlight_Switchable", Vector3(136.0, 4.7, -1.95), Color(0.76, 0.94, 1.0), 3.4, 15.5)
	GrayboxStageFactory.add_warm_lantern(self, "YardLantern_Awning", Vector3(154.0, 3.5, -1.55), Color(0.84, 0.96, 0.68), 2.4, 11.5)
	GrayboxStageFactory.add_warm_lantern(self, "YardLantern_Shell", Vector3(178.0, 3.8, -2.15), Color(0.54, 0.86, 0.96), 2.5, 12.0)
	GrayboxStageFactory.add_warm_lantern(self, "YardLantern_Chai", Vector3(198.0, 3.9, -2.10), Color(0.92, 0.88, 0.56), 2.7, 12.5)
	GrayboxStageFactory.add_warm_lantern(self, "YardLantern_Exit", Vector3(222.0, 5.2, -2.05), Color(0.62, 0.90, 1.0), 3.0, 14.0)

	# Beat 2A: Grounded DelhiAutoRickshaw_01 Crawlspace + HidingSpot
	var rickshaw_vis := GrayboxStageFactory.add_glb_crawlspace(
		self, "DelhiAutoRickshaw_01", 118.0, 0.0, 3.9, 0.64, 2.15, S02_RICKSHAW, 90.0, "sfx_s2_rickshaw_frame_creak_oneshot",
		{
			"target_height": 1.75,
			"ground_at_floor": true,
			"add_support_piers": false,
			"visual_y_offset": 0.0,
			"visual_z": -0.10,
			"roughness": 0.44,
			"metallic": 0.25,
			"enable_rim": true,
		}
	)
	var headlight := SpotLight3D.new()
	headlight.name = "RickshawHeadlight"
	headlight.position = Vector3(2.18, 0.98, 0.0)
	headlight.rotation_degrees = Vector3(-8.0, -90.0, 0.0)
	headlight.light_color = Color(1.0, 0.88, 0.56)
	headlight.light_energy = 2.8
	headlight.spot_range = 7.2
	headlight.spot_angle = 22.0
	rickshaw_vis.add_child(headlight)
	GrayboxStageFactory.add_hiding_spot(
		self, "HideSpot_YardAuto", Vector3(121.4, 0.0, -0.58), "Rickshaw Crate",
		Vector3(0.0, 0.0, -0.52), Vector3(0.0, 0.0, 0.52), Vector3(2.1, 1.85, 2.1), "crate"
	)
	# Contextual 4D weave zone around DelhiAutoRickshaw_01 so Chotu can sidestep cleanly around its collidable front wheel!
	GrayboxStageFactory.add_depth_walk_zone(
		self, "DepthZone_S02_AutoWheel", "Auto-Rickshaw",
		Vector3(118.0, 1.0, 0.0), Vector3(6.6, 2.6, 3.2), -0.95, 0.95, 0.0
	)

	GrayboxStageFactory.add_checkpoint(self, "CP_02A", 2, Vector3(118.0, 0.2, 0.0))

	# Elevated Real GLB Electric Meter Box with built-in Wooden Ladder & animated GLB front door!
	var meter_box := GrayboxStageFactory.add_inspectable_clue(
		self,
		"ElectricMeterBox_02",
		Vector3(127.0, 0.92, -2.26),
		"Cut Meter Wire",
		"Wire snipped! The harsh yard floodlight dies — shadows cover your approach.",
		S02_METER,
		1.55,
		0.0,
		{
			"inspected_label": "Reconnect Wire",
			"sfx_id": "sfx_s2_valve_wheel_turn_oneshot",
			"highlight_color": Color(0.55, 0.82, 1.0),
			"highlight_energy": 0.0,
			"no_light": true,
			"roughness": 0.52,
			"metallic": 0.4,
			"solid_body": true,
			"trigger_size": Vector3(2.2, 2.4, 2.1),
			"trigger_offset": Vector3(0.0, 0.25, 0.72),
		}
	)
	meter_box.floor_y = 0.0
	meter_box.stand_y_offset = -0.10
	meter_box.stand_z_offset = 0.52
	meter_box.toggle_light_paths.append(meter_box.get_path_to(yard_flood))

	# Focused tactical 4D pocket strictly around the recessed Meter Box Ladder!
	GrayboxStageFactory.add_depth_walk_zone(
		self, "DepthZone_S02_MeterPocket", "Meter Alcove",
		Vector3(127.0, 1.2, 0.0), Vector3(6.2, 3.6, 4.2), -1.72, 0.85, 0.0
	)
	# Purposeful throwables including Heavy Ghee Tin Canister (strained 2-hand carry & heavy heave throw!)
	GrayboxStageFactory.add_carryable_prop(self, "S02_CarryKulhad", Vector3(123.6, 0.16, -0.32), "Clay Kulhad", "kulhad")
	GrayboxStageFactory.add_carryable_prop(self, "HeavyGheeTin_S02", Vector3(135.2, 0.24, 0.14), "Heavy Ghee Tin", "heavy_tin")
	GrayboxStageFactory.add_carryable_prop(self, "S02_CarryLota", Vector3(145.6, 0.16, 0.45), "Brass Lota", "lota")
	GrayboxStageFactory.add_awning_rain_runoff(self, "S02_DogAwningRunoff", Vector3(154.0, 3.38, -0.58), 4.4)

	GrayboxStageFactory.add_puddle(self, "PuddleZone_02A", 132.0, 0.0, 2.8)

	# Tin Can Noise Trap
	var cans := TinCanTrap.new()
	cans.name = "TinCanTrap_02"
	cans.position = Vector3(138.0, 0.0, 0.0)
	var ccol := CollisionShape3D.new()
	var cbox := BoxShape3D.new()
	cbox.size = Vector3(1.5, 0.50, 1.7)
	ccol.shape = cbox
	ccol.position = Vector3(0.0, 0.25, 0.0)
	cans.add_child(ccol)
	GlbAssetLoader.mount_uniform_grounded(
		cans, S02_CANS, 0.46, 15.0, Vector3.ZERO,
		{
			"name": "TinCanVisual",
			"roughness": 0.35,
			"metallic": 0.65,
			"enable_rim": true,
		}
	)
	add_child(cans)
	GrayboxStageFactory.add_puddle(self, "PuddleZone_02B", 143.0, 0.0, 2.6)

	# Canonically scaled Scrap Tire Stacks tucked cleanly against rear parapet with exact AABB colliders + HideSpot!
	GrayboxStageFactory.add_glb_prop(self, "ScrapTires_01", Vector3(147.8, 0.0, -2.22), S02_TIRES, 0.88, 22.0, {"roughness": 0.82, "fit_solid_to_aabb": true})
	GrayboxStageFactory.add_hiding_spot(
		self, "HideSpot_YardTires", Vector3(147.8, 0.0, -0.65), "Tire Stack Shadow",
		Vector3(0.0, 0.0, -0.62), Vector3(0.0, 0.0, 0.48), Vector3(2.1, 1.85, 2.1)
	)
	GrayboxStageFactory.add_glb_prop(self, "ScrapTires_02", Vector3(171.4, 0.0, -2.22), S02_TIRES, 0.86, -38.0, {"roughness": 0.82, "fit_solid_to_aabb": true})
	GrayboxStageFactory.add_glb_prop(self, "ScrapTires_03", Vector3(190.2, 0.0, -2.22), S02_TIRES, 0.82, 58.0, {"roughness": 0.82, "fit_solid_to_aabb": true})

	# Beat 2B: Open-Underside Corrugated Dog Awning + Active DogStalker_02
	GrayboxStageFactory.add_glb_prop(
		self, "DogShelterAwning", Vector3(154.0, 0.0, -2.18), S02_AWNING, 3.55, 0.0,
		{
			"roughness": 0.56,
			"metallic": 0.38,
			"solid_size": Vector3(3.15, 0.85, 1.55),
			"solid_offset": Vector3(0.0, 3.05, 0.0),
		}
	)
	var yard_pigeons := PigeonFlock.new()
	yard_pigeons.name = "YardPigeons_Awning"
	yard_pigeons.position = Vector3(154.0, 0.0, -1.80)
	yard_pigeons.pigeon_count = 3
	yard_pigeons.roost_y = 3.52
	yard_pigeons.roost_span_x = 1.6
	yard_pigeons.ambient_only = false
	var yp_col := CollisionShape3D.new()
	var yp_box := BoxShape3D.new()
	yp_box.size = Vector3(3.6, 2.4, 2.8)
	yp_col.shape = yp_box
	yp_col.position = Vector3(0.0, 1.2, 1.4)
	yard_pigeons.add_child(yp_col)
	add_child(yard_pigeons)

	GrayboxStageFactory.add_camera_zone(
		self, "CamZone_02_DogYard", Vector3(158.0, 1.5, 0.0), Vector3(26.0, 4.6, 3.5),
		Vector3(0.95, 1.65, 7.15), 46.0, -3.0
	)
	var dog := DOG_SCENE.instantiate() as DogStalker
	dog.name = "DogStalker_02"
	dog.position = Vector3(154.0, 0.0, -0.62)
	dog.start_sleeping = false
	dog.ambient_only = false
	dog.patrol_min_x = 146.5
	dog.patrol_max_x = 162.5
	dog.patrol_min_z = -1.15
	dog.patrol_max_z = 1.15
	dog.vision_range = 8.8
	dog.chase_speed = 3.9
	add_child(dog)
	dog.set_yard_floodlight(yard_flood)

	# Active Yard Wildlife (Alley Cat + Crow Sentry alarm + Rat Swarm near tires)
	GrayboxStageFactory.add_decor_box(self, "YardWallLedge_02", Vector3(132.5, 2.78, -2.25), Vector3(5.2, 0.24, 0.95), Color(0.26, 0.21, 0.19))
	var yard_cat := AlleyCat.new()
	yard_cat.name = "AlleyCat_YardParapet"
	yard_cat.position = Vector3(132.5, 2.90, -2.18)
	yard_cat.patrol_span_x = 1.9
	yard_cat.territory_min_x = 130.1
	yard_cat.territory_max_x = 134.9
	yard_cat.patrol_speed = 1.08
	yard_cat.ambient_prowl_only = false
	add_child(yard_cat)

	GrayboxStageFactory.add_decor_box(self, "CrowPerchBracket_02A", Vector3(137.2, 4.10, -2.28), Vector3(1.1, 0.16, 0.75), Color(0.24, 0.20, 0.18))
	var yard_crow := CROW_SCENE.instantiate() as CrowSentry
	yard_crow.name = "CrowSentry_YardCable"
	yard_crow.position = Vector3(137.2, 4.18, -2.10)
	yard_crow.ambient_perch_only = false
	add_child(yard_crow)
	_spawn_ambient_rats("AmbientRats_ScrapTires", Vector3(172.0, 0.0, -1.25), 4)

	# Overturned Veg Crate Crawlspace (canonical 0.80m scale!)
	GrayboxStageFactory.add_glb_crawlspace(
		self, "OverturnedVegCrate", 165.0, 0.0, 1.9, 0.64, 0.80, S02_VEG_CRATE, 0.0, "",
		{
			"target_height": 0.80,
			"ground_at_floor": true,
			"add_support_piers": false,
			"visual_z": -0.10,
			"roughness": 0.78,
			"enable_rim": true,
		}
	)

	# Grounded Tilted Scrapped Rickshaw Shell Crawlspace (canonical 1.55m scale!) + CP_02B
	GrayboxStageFactory.add_glb_crawlspace(
		self, "ScrappedRickshaw_02", 178.0, 0.0, 3.6, 0.64, 1.55, S02_SHELL, -90.0, "sfx_s2_rickshaw_frame_creak_oneshot",
		{
			"target_height": 1.55,
			"ground_at_floor": true,
			"add_support_piers": false,
			"visual_y_offset": 0.0,
			"visual_z": -0.10,
			"roughness": 0.56,
			"metallic": 0.3,
			"enable_rim": true,
		}
	)
	GrayboxStageFactory.add_checkpoint(self, "CP_02B", 2, Vector3(178.0, 0.2, 0.0))

	# Beat 2C: Midground Giant Colossus Searchlight Patrol + Wooden Chai Bench + HidingSpot + Raddi Push Crate
	GrayboxStageFactory.add_hiding_spot(
		self, "HideSpot_YardColossus", Vector3(182.8, 0.0, -0.52), "Broken Chassis Shadow",
		Vector3(0.0, 0.0, -0.68), Vector3(0.0, 0.0, 0.48), Vector3(2.2, 1.9, 2.2)
	)
	GrayboxStageFactory.add_glb_crawlspace(
		self, "WoodenChaiBench", 194.0, 0.0, 2.8, 0.64, 0.85, S02_BENCH, 0.0, "",
		{
			"target_height": 0.85,
			"roof_top_y_override": 0.78,
			"ground_at_floor": true,
			"visual_z": -0.06,
			"roughness": 0.76,
			"enable_rim": true,
		}
	)
	var s02_colossus := GIANT_SCENE.instantiate() as GiantBrain
	s02_colossus.name = "GiantColossus_S02_Yard"
	s02_colossus.glb_model_path = ENEMY_GIANT_COLOSSUS
	s02_colossus.giant_height = 3.35
	s02_colossus.ambient_sighting_only = false
	s02_colossus.hunt_trigger_radius = 17.5
	s02_colossus.patrol_walk_span_x = 12.0
	s02_colossus.patrol_walk_speed = 1.20
	s02_colossus.sweep_span_x = 13.5
	s02_colossus.exposure_kill_sec = 1.35
	s02_colossus.position = Vector3(186.0, 0.0, -5.8)
	add_child(s02_colossus)

	GrayboxStageFactory.add_camera_zone(
		self, "CamZone_02_ColossusVista", Vector3(186.0, 1.9, 0.0), Vector3(19.5, 5.2, 3.6),
		Vector3(0.95, 1.85, 8.25), 47.0, -2.8
	)

	GrayboxStageFactory.add_glb_push_crate(self, "RaddiCrate_02", Vector3(204.0, 0.50, 0.0), 197.0, 217.5, S02_RADDI)
	GrayboxStageFactory.add_steam_and_valve(self, Vector3(212.0, 1.3, 0.0), Vector3(209.5, 1.45, -0.5), true, "", 0.0)
	GrayboxStageFactory.add_glb_prop(
		self, "OutskirtsPaanKiosk", Vector3(214.0, 0.0, -2.55), S01_PAAN, 2.45, 0.0,
		{"roughness": 0.68, "fit_solid_to_aabb": true, "solid_margin_xz": 1.04}
	)

	# Retaining Wall Ledge Ascent -> Exit Portal + Solid Right Boundary Wall
	GrayboxStageFactory.add_glb_prop(
		self, "KulhadStep_Low", Vector3(219.5, 0.0, 0.0), S02_LEDGE, 1.65, 0.0,
		{
			"box_size": Vector3(2.7, 1.65, 2.5),
			"solid_size": Vector3(2.6, 1.65, 2.4),
			"roughness": 0.72,
			"enable_rim": true,
		}
	)
	GrayboxStageFactory.add_glb_prop(
		self, "KulhadPlatform_Exit", Vector3(225.5, 0.0, 0.0), S02_LEDGE, 2.65, 0.0,
		{
			"box_size": Vector3(9.2, 2.65, 2.7),
			"solid_size": Vector3(9.0, 2.65, 2.6),
			"roughness": 0.72,
			"enable_rim": true,
		}
	)
	GrayboxStageFactory.add_haveli_beacon_landmark(self, Vector3(234.0, 13.0, -24.0), 6.2, 0.0)
	GrayboxStageFactory.add_camera_zone(
		self, "CamZone_02_ExitClimb", Vector3(221.0, 2.2, 0.0), Vector3(17.0, 5.5, 3.5),
		Vector3(0.95, 1.78, 7.35), 45.0, -3.4
	)
	GrayboxStageFactory.add_exit_portal(self, 2, Vector3(228.5, 4.1, 0.0))
	GrayboxStageFactory.add_glb_prop(
		self, "YardRightExitGrate", Vector3(231.2, 2.65, -0.10), S01_GRATE, 4.4, 90.0,
		{"solid_size": Vector3(1.2, 5.0, 4.8), "roughness": 0.62, "metallic": 0.35}
	)
	return Vector3(111.0, 0.12, 0.0)


func _build_stage_03() -> Vector3:
	# =========================================================================
	# STAGE 03: THE BOILING CHAI BAZAAR (X = 230 -> 350) — ALL 10 STAGE 03 GLBs
	# =========================================================================
	# Unique Stage 03 skyline + <=26% localized brick masonry (open bazaar terrace vistas >=74%!)
	GrayboxStageFactory.add_distant_old_delhi_skyline(self, 224.0, 356.0, 2.90, {"stage_seed": 3, "moon_x": 308.0, "clocktower_x": 266.0, "jama_xs": [244.0, 336.0]})
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 228.0, 236.0, 2.5, -3.15, S01_WALL, Color(0.34, 0.22, 0.16))
	GrayboxStageFactory.add_open_vista_parapet(self, "Stage03_EntryBazaarVista", 236.0, 252.0, 2.90, -2.75, Color(0.46, 0.30, 0.22))
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 252.0, 260.0, 2.5, -3.15, S01_WALL, Color(0.34, 0.22, 0.16))
	GrayboxStageFactory.add_open_vista_parapet(self, "Stage03_ChaiGiantParapet", 260.0, 320.0, 2.90, -2.75, Color(0.46, 0.30, 0.22))
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 320.0, 329.0, 2.5, -3.15, S01_WALL, Color(0.34, 0.22, 0.16))
	GrayboxStageFactory.add_open_vista_parapet(self, "Stage03_ExitBazaarVista", 329.0, 345.0, 2.90, -2.75, Color(0.46, 0.30, 0.22))
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 345.0, 354.0, 2.5, -3.15, S01_WALL, Color(0.34, 0.22, 0.16))
	GrayboxStageFactory.add_haveli_beacon_landmark(self, Vector3(344.0, 12.2, -16.0), 5.2, 0.0)
	GrayboxStageFactory.add_foreground_parallax_framing(self, 226.0, 352.0, 2.90, "chai_bazaar")
	GrayboxStageFactory.add_alley_atmosphere_dressing(self, 228.0, 350.0, 2.90, false)
	GrayboxStageFactory.add_tiled_deck_glb(
		self, "ChaiCounterDeck", 228.0, 352.0, 2.90, 3.5, S03_COUNTER, Color(0.24, 0.17, 0.13), 0.44, 3.2, -0.10
	)
	# Full unclipped chai stall corrugated awning silhouettes tucked along the rear wall for rich bazaar depth
	for booth_idx in range(3):
		var bx := 245.0 + float(booth_idx) * 42.0
		GrayboxStageFactory.add_glb_prop(
			self, "RearChaiBoothCanopy_%02d" % booth_idx, Vector3(bx, 2.90, -2.55), S03_COUNTER, 4.10, 0.0,
			{"roughness": 0.62, "metallic": 0.24, "no_collision": true}
		)
	# Cross-stage lived-in props
	GrayboxStageFactory.add_glb_prop(self, "S03_CrossStage_ChaiBench", Vector3(238.0, 2.90, -2.05), S02_BENCH, 0.85, 0.0, {"roughness": 0.78, "fit_solid_to_aabb": true})
	GrayboxStageFactory.add_glb_prop(self, "S03_CrossStage_TurmericSack", Vector3(279.0, 2.90, -2.08), S04_TURMERIC_SACK, 0.68, 22.0, {"roughness": 0.86, "fit_solid_to_aabb": true})
	GrayboxStageFactory.add_checkpoint(self, "CP_03A", 3, Vector3(234.0, 3.10, 0.0))

	# Warm amber bazaar lanterns + canonically scaled Parle biscuit jar rows & glowing Charcoal Angithi braziers
	GrayboxStageFactory.add_warm_lantern(self, "ChaiLantern_01", Vector3(244.0, 6.4, -2.08), Color(1.0, 0.66, 0.24), 2.8, 13.0)
	GrayboxStageFactory.add_warm_lantern(self, "ChaiLantern_02", Vector3(276.0, 6.5, -2.08), Color(1.0, 0.62, 0.22), 2.9, 13.5)
	GrayboxStageFactory.add_warm_lantern(self, "ChaiLantern_03", Vector3(308.0, 6.6, -2.08), Color(1.0, 0.64, 0.24), 3.0, 14.0)
	GrayboxStageFactory.add_warm_lantern(self, "ChaiLantern_Exit", Vector3(340.0, 6.8, -2.08), Color(1.0, 0.72, 0.30), 3.0, 14.0)

	# Canonically scaled glass Parle biscuit jars (0.62m)
	GrayboxStageFactory.add_glb_prop(
		self, "ParleBiscuitJars_A", Vector3(240.5, 2.90, -2.18), S03_BISCUIT_JARS, 0.62, 0.0,
		{"roughness": 0.24, "metallic": 0.10, "solid_size": Vector3(0.95, 0.62, 0.55), "enable_rim": true}
	)
	GrayboxStageFactory.add_glb_prop(
		self, "ParleBiscuitJars_B", Vector3(305.5, 2.90, -2.18), S03_BISCUIT_JARS, 0.62, 8.0,
		{"roughness": 0.24, "metallic": 0.10, "solid_size": Vector3(0.95, 0.62, 0.55), "enable_rim": true}
	)

	# Canonically scaled Charcoal Angithi Braziers (0.75m) with live rising embers
	GrayboxStageFactory.add_glb_prop(
		self, "CharcoalAngithi_01", Vector3(249.0, 2.90, -2.12), S03_ANGITHI, 0.75, 18.0,
		{"roughness": 0.78, "solid_size": Vector3(0.75, 0.75, 0.70), "keep_emissive": true, "emissive_energy": 1.6}
	)
	GrayboxStageFactory.add_angithi_ember_vfx(self, "VFX_AngithiEmbers_01", Vector3(249.0, 3.45, -1.96))

	GrayboxStageFactory.add_glb_prop(
		self, "CharcoalAngithi_02", Vector3(326.5, 2.90, -2.12), S03_ANGITHI, 0.75, -14.0,
		{"roughness": 0.78, "solid_size": Vector3(0.75, 0.75, 0.70), "keep_emissive": true, "emissive_energy": 1.6}
	)
	GrayboxStageFactory.add_angithi_ember_vfx(self, "VFX_AngithiEmbers_02", Vector3(326.5, 3.45, -1.96))

	# Canonically scaled Brass Samovar Boiler (1.35m) + wispy translucent steam
	GrayboxStageFactory.add_glb_prop(
		self, "BrassSamovar_01", Vector3(256.2, 2.90, -2.16), S03_SAMOVAR, 1.35, 0.0,
		{"roughness": 0.30, "metallic": 0.72, "solid_size": Vector3(0.85, 1.35, 0.75), "enable_rim": true}
	)
	GrayboxStageFactory.add_boiling_cauldron_vfx(self, "VFX_SamovarSteam_01", Vector3(256.2, 4.18, -1.92), 0.38, Color(0.95, 0.91, 0.84))
	GrayboxStageFactory.add_steam_and_valve(self, Vector3(256.0, 4.2, 0.0), Vector3(252.0, 3.9, -0.5), false, S03_STEAM_VALVE, 2.90)
	GrayboxStageFactory.add_horizontal_samovar_steam_jet(
		self, "SamovarHorizontalSteam_01", Vector3(261.2, 3.54, 0.0), 1.0, 3.4, 2.0, 3.2
	)

	# Stylized crawlable Kulhad Alcove (1.18m) & realistic Stacked Steel Tumblers (0.78m)
	GrayboxStageFactory.add_glb_crawlspace(
		self, "CrackedKulhadAlcove", 268.0, 2.90, 3.8, 0.64, 1.18, S03_KULHAD_ALCOVE, 0.0, "sfx_s2_kulhad_clink_oneshot",
		{
			"target_height": 1.18,
			"ground_at_floor": true,
			"visual_z": -0.10,
			"roughness": 0.74,
			"enable_rim": true,
		}
	)
	GrayboxStageFactory.add_glb_crawlspace(
		self, "StackedSteelTumblers", 286.0, 2.90, 3.6, 0.64, 0.78, S03_TUMBLERS, 0.0, "",
		{
			"target_height": 0.78,
			"ground_at_floor": true,
			"add_support_piers": false,
			"visual_z": -0.10,
			"roughness": 0.28,
			"metallic": 0.76,
			"enable_rim": true,
		}
	)

	GrayboxStageFactory.add_checkpoint(self, "CP_03B", 3, Vector3(292.0, 3.10, 0.0))

	# Chai Stall Giant calibrated to canonical 3.40m (~3x smaller than Havelis!)
	var giant := GIANT_SCENE.instantiate() as GiantBrain
	giant.name = "ChaiStallGiant"
	giant.glb_model_path = ENEMY_CHAI_GIANT
	giant.giant_height = 3.40
	giant.alley_lurk_offset_z = -5.2
	giant.hunt_trigger_radius = 28.0
	giant.patrol_walk_span_x = 16.0
	giant.patrol_walk_speed = 0.28
	giant.position = Vector3(296.0, 2.55, -5.2)
	giant.sweep_span_x = 24.0
	add_child(giant)
	GrayboxStageFactory.add_camera_zone(
		self, "CamZone_03_GiantSweep", Vector3(292.0, 4.4, 0.0), Vector3(44.0, 5.4, 3.6),
		Vector3(1.8, 2.55, 11.6), 44.0, -4.5
	)

	# Second Brass Samovar (canonical 1.35m) + Tilted Metal Tea Tray smooth ramp + Seesaw-Plank Set-Piece!
	GrayboxStageFactory.add_glb_prop(
		self, "BrassSamovar_02", Vector3(336.0, 2.90, -2.16), S03_SAMOVAR, 1.35, -12.0,
		{"roughness": 0.30, "metallic": 0.72, "solid_size": Vector3(0.85, 1.35, 0.75), "enable_rim": true}
	)
	GrayboxStageFactory.add_boiling_cauldron_vfx(self, "VFX_SamovarSteam_02", Vector3(336.0, 4.18, -1.92), 0.38, Color(0.95, 0.91, 0.84))

	GrayboxStageFactory.add_smooth_step_ramp(self, "TiltedTeaTrayRamp", 299.2, 303.6, 2.90, 3.45, 2.6)
	GrayboxStageFactory.add_glb_prop(
		self, "TiltedTeaTray_Visual", Vector3(301.4, 2.90, -0.04), S03_TEA_TRAY, 0.72, 0.0,
		{"box_size": Vector3(4.5, 0.65, 2.6), "roughness": 0.34, "metallic": 0.72, "enable_rim": true, "no_collision": true}
	)

	GrayboxStageFactory.add_seesaw_kettle_setpiece(self, 314.5, 2.90, S03_KETTLE, S03_STEAM_VALVE)
	GrayboxStageFactory.add_steam_and_valve(self, Vector3(336.0, 4.2, 0.0), Vector3(332.0, 4.35, -0.5), true, S03_STEAM_VALVE, 2.90)

	GrayboxStageFactory.add_smooth_step_ramp(self, "KulhadStepsRamp", 340.5, 345.0, 2.90, 4.05, 2.8)
	GrayboxStageFactory.add_glb_prop(
		self, "KulhadStepPlatforms_Exit", Vector3(342.8, 2.90, -0.06), S03_KULHAD_STEPS, 1.28, 0.0,
		{"box_size": Vector3(4.6, 1.24, 2.8), "roughness": 0.72, "enable_rim": true, "no_collision": true}
	)
	GrayboxStageFactory.add_tiled_deck_glb(
		self, "ChaiExitLanding", 345.0, 353.0, 4.05, 3.2, S03_COUNTER, Color(0.24, 0.17, 0.13), 0.44, 3.2, -0.10
	)

	# Crisp 2.5D Chai Counter lane + purposeful throwable decoys & Old Delhi wildlife
	GrayboxStageFactory.add_carryable_prop(self, "S03_CarryKulhad", Vector3(243.5, 3.06, 0.0), "Chai Kulhad", "kulhad")
	GrayboxStageFactory.add_carryable_prop(self, "S03_CarryLota", Vector3(282.5, 3.06, -0.30), "Steel Lota", "lota")
	_spawn_ambient_pigeons("S03_BazaarPigeons", Vector3(242.0, 2.90, -1.25), 4, 0.0, 1.8)
	_spawn_ambient_rats("S03_CounterRats", Vector3(276.0, 2.90, -1.15), 3)
	GrayboxStageFactory.add_decor_box(self, "S03_CatShelf", Vector3(322.0, 5.28, -2.20), Vector3(6.8, 0.22, 0.90), Color(0.28, 0.19, 0.14))
	_spawn_ambient_cat("S03_ShelfCat", Vector3(322.0, 5.39, -2.12), 2.7, 1.8)
	GrayboxStageFactory.add_exit_portal(self, 3, Vector3(349.0, 5.25, 0.0))
	return Vector3(232.0, 3.04, 0.0)

func _build_stage_04() -> Vector3:
	# =========================================================================
	# STAGE 04: THE GROUNDED HALWAI & SPICE LANE (X = 350 -> 470) — ALL 10 STAGE 04 GLBs
	# Zero floating spice sacks, zero void kadhais! Continuous grounded marble counters
	# with 2 brick-and-mud sizzling Kadhai hearths, spice sack steps, sweet trunk cover & alley cat!
	# =========================================================================
	const S04_KADHAI_HEARTH_GLB := "res://assets/stage04/s04_halwai_kadhai_hearth_34.glb"
	var s04_wall_tint := Color(0.62, 0.44, 0.30)
	# Unique Stage 04 skyline + <=26% localized brick masonry (open Halwai courtyard vistas >=74%!)
	GrayboxStageFactory.add_distant_old_delhi_skyline(self, 344.0, 476.0, 2.90, {"stage_seed": 4, "moon_x": 384.0, "clocktower_x": 438.0, "jama_xs": [368.0, 456.0]})
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 348.0, 356.0, 2.5, -3.15, S01_WALL, s04_wall_tint)
	GrayboxStageFactory.add_open_vista_parapet(self, "Stage04_EntrySpiceVista", 356.0, 365.0, 2.90, -2.85, Color(0.46, 0.30, 0.20))
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 365.0, 371.0, 2.5, -3.15, S01_WALL, s04_wall_tint)
	GrayboxStageFactory.add_z_axis_side_alley(
		self, "ZAlley_S04_HalwaiLane", 373.2, 2.90, 4.4, 14.0, true, true,
		{"wall_tint": s04_wall_tint, "lamp_color": Color(1.0, 0.68, 0.28), "lamp_energy": 2.6}
	)
	GrayboxStageFactory.add_open_vista_parapet(self, "Stage04_HalwaiCourtyardVista", 375.4, 419.0, 2.90, -2.85, Color(0.46, 0.30, 0.20))
	GrayboxStageFactory.add_z_axis_side_alley(
		self, "ZAlley_S04_SpiceBazaar", 421.2, 2.90, 4.4, 14.0, true, true,
		{"wall_tint": s04_wall_tint, "lamp_color": Color(1.0, 0.60, 0.24), "lamp_energy": 2.5}
	)
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 423.4, 432.0, 2.5, -3.15, S01_WALL, s04_wall_tint)
	GrayboxStageFactory.add_open_vista_parapet(self, "Stage04_EastSpiceVista", 432.0, 456.0, 2.90, -2.85, Color(0.46, 0.30, 0.20))
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 456.0, 466.0, 2.5, -3.15, S01_WALL, s04_wall_tint)
	GrayboxStageFactory.add_foreground_parallax_framing(self, 346.0, 472.0, 2.90, "halwai_lane")
	GrayboxStageFactory.add_alley_atmosphere_dressing(self, 348.0, 470.0, 2.90, false)

	# Continuous grounded Halwai marble slab (ZERO floor holes cut through the deck!)
	GrayboxStageFactory.add_tiled_deck_glb(
		self, "SpiceEntryFloor", 348.0, 472.0, 2.90, 3.5, S04_MARBLE_SLAB, Color(0.28, 0.23, 0.19), 0.30, 3.0
	)
	# Cross-stage props
	GrayboxStageFactory.add_glb_prop(self, "S04_CrossStage_ChaiBench", Vector3(356.0, 2.90, -2.05), S02_BENCH, 0.85, 0.0, {"roughness": 0.78, "fit_solid_to_aabb": true})
	GrayboxStageFactory.add_glb_prop(self, "S04_CrossStage_BrassTrunk", Vector3(454.0, 2.90, -2.06), S05_BRASS_TRUNK, 0.72, -14.0, {"roughness": 0.44, "metallic": 0.56, "fit_solid_to_aabb": true})
	GrayboxStageFactory.add_checkpoint(self, "CP_04A", 4, Vector3(354.0, 3.10, 0.0))

	# Warm golden Halwai lanterns & canonically scaled Painted Halwai Signboard mounted cleanly above doorway
	GrayboxStageFactory.add_warm_lantern(self, "SpiceLantern_01", Vector3(366.0, 6.4, -2.08), Color(1.0, 0.68, 0.26), 2.8, 13.5)
	GrayboxStageFactory.add_warm_lantern(self, "SpiceLantern_Hearths", Vector3(399.0, 6.8, -2.05), Color(1.0, 0.56, 0.20), 3.1, 15.0)
	GrayboxStageFactory.add_warm_lantern(self, "SpiceLantern_02", Vector3(434.0, 6.4, -2.08), Color(1.0, 0.66, 0.24), 2.8, 13.5)
	GrayboxStageFactory.add_warm_lantern(self, "SpiceLantern_Exit", Vector3(460.0, 6.5, -2.08), Color(1.0, 0.72, 0.28), 3.0, 14.0)

	GrayboxStageFactory.add_glb_prop(
		self, "PaintedHalwaiSignboard", Vector3(368.0, 5.85, -2.28), S04_SIGNBOARD, 1.10, 0.0,
		{"roughness": 0.58, "enable_rim": true, "no_collision": true}
	)

	# Canonically scaled Open Turmeric Sack (0.72m) & Copper Milk Cauldron (1.05m)
	GrayboxStageFactory.add_glb_prop(
		self, "OpenTurmericSack_Entry", Vector3(360.5, 2.90, -2.16), S04_TURMERIC_SACK, 0.72, 18.0,
		{"roughness": 0.86, "solid_size": Vector3(0.76, 0.72, 0.72), "enable_rim": true}
	)
	GrayboxStageFactory.add_glb_prop(
		self, "CopperMilkCauldron_Entry", Vector3(379.5, 2.90, -2.14), S04_CAULDRON, 1.05, -14.0,
		{"roughness": 0.30, "metallic": 0.76, "solid_size": Vector3(0.95, 1.05, 0.85), "enable_rim": true}
	)
	GrayboxStageFactory.add_boiling_cauldron_vfx(self, "VFX_MilkCauldronSteam_01", Vector3(379.5, 3.92, -1.90), 0.44, Color(0.98, 0.95, 0.88))

	# 2 Grounded Halwai Iron Kadhai Hearths seated SOLIDLY ATOP the continuous marble slab (zero floor cutouts!)
	var hearth_brick_mat := StandardMaterial3D.new()
	hearth_brick_mat.albedo_color = Color(0.32, 0.19, 0.15)
	hearth_brick_mat.roughness = 0.92
	var coal_glow_mat := StandardMaterial3D.new()
	coal_glow_mat.albedo_color = Color(1.0, 0.38, 0.10)
	coal_glow_mat.emission_enabled = true
	coal_glow_mat.emission = Color(1.0, 0.32, 0.08)
	coal_glow_mat.emission_energy_multiplier = 2.4

	var hearth_xs := [392.4, 405.4]
	for k in range(hearth_xs.size()):
		var kx: float = hearth_xs[k]
		if ResourceLoader.exists(S04_KADHAI_HEARTH_GLB):
			GrayboxStageFactory.add_glb_prop(
				self, "HalwaiKadhaiHearth_%02d" % k, Vector3(kx, 2.90, -1.35), S04_KADHAI_HEARTH_GLB, 1.25, 0.0,
				{"box_size": Vector3(1.55, 1.25, 1.35), "roughness": 0.55, "metallic": 0.35, "keep_emissive": true, "emissive_energy": 1.3, "fit_solid_to_aabb": true}
			)
		else:
			var pedestal := MeshInstance3D.new()
			pedestal.name = "KadhaiBrickHearth_%02d" % k
			var pbm := BoxMesh.new()
			pbm.size = Vector3(1.55, 0.85, 1.35)
			pedestal.mesh = pbm
			pedestal.position = Vector3(kx, 3.32, -1.35)
			pedestal.material_override = hearth_brick_mat
			add_child(pedestal)
			GrayboxStageFactory.add_glb_prop(
				self, "BoilingIronKadhai_%02d" % k, Vector3(kx, 3.74, -1.35), S04_KADHAI, 0.82, float(k) * 24.0,
				{"roughness": 0.42, "metallic": 0.65, "no_collision": true}
			)
		GrayboxStageFactory.add_boiling_cauldron_vfx(self, "VFX_KadhaiSteam_%02d" % k, Vector3(kx, 4.18, -1.35), 0.52, Color(0.98, 0.86, 0.58))
		GrayboxStageFactory.add_angithi_ember_vfx(self, "VFX_KadhaiCoals_%02d" % k, Vector3(kx, 3.35, -1.10))

	# Canonically scaled Burlap Spice Sack Clusters (0.70m) flush on marble counters
	var sack_spots := [
		Vector3(389.6, 2.90, -1.55),
		Vector3(395.2, 2.90, -1.55),
		Vector3(402.6, 2.90, -1.55),
		Vector3(408.2, 2.90, -1.55),
	]
	for si in range(sack_spots.size()):
		GrayboxStageFactory.add_glb_prop(
			self, "GroundedSpiceSacks_%02d" % si, sack_spots[si], S04_SPICE_SACKS, 0.70, float(si) * 28.0 - 20.0,
			{"roughness": 0.86, "solid_size": Vector3(0.85, 0.68, 0.80), "enable_rim": true}
		)

	GrayboxStageFactory.add_camera_zone(
		self, "CamZone_04_HalwaiHearths", Vector3(399.0, 4.1, 0.0), Vector3(26.0, 5.2, 3.8),
		Vector3(1.2, 1.92, 8.8), 45.0, -4.0
	)

	GrayboxStageFactory.add_checkpoint(self, "CP_04B", 4, Vector3(412.5, 3.10, 0.0))

	# Canonically scaled Wooden Spice Shelf Units (2.55m — single-story shop bay!)
	GrayboxStageFactory.add_glb_prop(
		self, "SpiceShelfUnit_A", Vector3(424.5, 2.90, -2.32), S04_SPICE_SHELF, 2.55, 0.0,
		{"roughness": 0.72, "solid_size": Vector3(2.20, 2.55, 0.95), "enable_rim": true}
	)
	GrayboxStageFactory.add_glb_prop(
		self, "SpiceShelfUnit_B", Vector3(436.0, 2.90, -2.32), S04_SPICE_SHELF, 2.55, 0.0,
		{"roughness": 0.72, "solid_size": Vector3(2.20, 2.55, 0.95), "enable_rim": true}
	)
	GrayboxStageFactory.add_glb_prop(
		self, "SpiceShelfUnit_C", Vector3(447.5, 2.90, -2.32), S04_SPICE_SHELF, 2.55, 0.0,
		{"roughness": 0.72, "solid_size": Vector3(2.20, 2.55, 0.95), "enable_rim": true}
	)
	GrayboxStageFactory.add_glb_prop(
		self, "OpenTurmericSack_Lane", Vector3(419.0, 2.90, -2.18), S04_TURMERIC_SACK, 0.68, -24.0,
		{"roughness": 0.86, "solid_size": Vector3(0.72, 0.68, 0.70)}
	)
	GrayboxStageFactory.add_hiding_spot(
		self, "HideSpot_HalwaiTrunk", Vector3(423.8, 2.90, -0.58), "Halwai Sweet Trunk",
		Vector3(0.0, 0.0, -0.46), Vector3(0.0, 0.0, 0.56), Vector3(2.2, 1.9, 2.2), "trunk"
	)

	GrayboxStageFactory.add_glb_crawlspace(
		self, "GlassCandyJarsCover", 430.0, 2.90, 3.8, 0.64, 1.75, S04_CANDY_JARS, 0.0, "",
		{
			"target_height": 1.45,
			"ground_at_floor": true,
			"add_support_piers": false,
			"visual_z": -0.08,
			"roughness": 0.22,
			"metallic": 0.12,
			"enable_rim": true,
		}
	)

	var cat := AlleyCat.new()
	cat.name = "AlleyCat_04"
	cat.position = Vector3(437.5, 2.90, -0.25)
	cat.patrol_span_x = 3.6
	cat.territory_min_x = 432.6
	cat.territory_max_x = 442.4
	cat.patrol_speed = 1.15
	cat.detect_radius_x = 2.85
	cat.ambient_prowl_only = false
	add_child(cat)

	# Inspectable Brass Weighing Scale (canonical 0.68m!) & Second Copper Milk Cauldron (1.05m!)
	GrayboxStageFactory.add_inspectable_clue(
		self,
		"BrassWeighingScale_Clue",
		Vector3(443.5, 2.90, -1.25),
		"Examine Brass Scale",
		"The halwai's brass pan still swings with saffron threads... whoever weighed the spices ran out mid-pour.",
		S04_SCALE,
		0.68,
		-18.0,
		{
			"inspected_label": "Brass Weighing Scale",
			"highlight_color": Color(1.0, 0.76, 0.30),
			"highlight_energy": 0.95,
			"roughness": 0.30,
			"metallic": 0.78,
			"enable_rim": true,
			"trigger_size": Vector3(2.2, 1.8, 2.4),
		}
	)
	GrayboxStageFactory.add_glb_prop(
		self, "CopperMilkCauldron_Exit", Vector3(461.5, 2.90, -2.16), S04_CAULDRON, 1.05, 22.0,
		{"roughness": 0.30, "metallic": 0.76, "solid_size": Vector3(0.95, 1.05, 0.85), "enable_rim": true}
	)
	GrayboxStageFactory.add_boiling_cauldron_vfx(self, "VFX_MilkCauldronSteam_02", Vector3(461.5, 3.92, -1.90), 0.44, Color(0.98, 0.95, 0.88))

	# Pushable Brass Thali Stack (real GLB) + crisp 2.5D Halwai lane + throwables + Wildlife
	GrayboxStageFactory.add_carryable_prop(self, "S04_SpicePot", Vector3(421.5, 3.06, 0.0), "Spice Jar", "kulhad")
	GrayboxStageFactory.add_carryable_prop(self, "S04_BrassLota", Vector3(446.0, 3.06, -0.35), "Halwai Lota", "lota")
	GrayboxStageFactory.add_decor_box(self, "S04_SignBeam", Vector3(372.0, 5.88, -2.15), Vector3(1.8, 0.22, 0.95), Color(0.28, 0.19, 0.14))
	_spawn_ambient_crow("S04_SpiceCrow", Vector3(372.0, 5.99, -2.05))
	_spawn_ambient_pigeons("S04_SpicePigeons", Vector3(418.0, 2.90, -1.20), 4, 0.0, 1.6)
	GrayboxStageFactory.add_decor_box(self, "S04_BandarShelf", Vector3(458.0, 5.28, -2.20), Vector3(2.2, 0.24, 0.95), Color(0.30, 0.22, 0.18))
	_spawn_ambient_bandar("S04_SpiceBandar", Vector3(458.0, 5.40, -2.12))
	GrayboxStageFactory.add_glb_push_crate(self, "BrassThaliStack", Vector3(452.0, 3.40, 0.0), 445.0, 463.5, S04_THALI_STACK)
	GrayboxStageFactory.add_exit_portal(self, 4, Vector3(468.0, 4.3, 0.0))
	return Vector3(352.0, 3.04, 0.0)

func _build_stage_05() -> Vector3:
	# Stage 05: The Tailor's Cloth Gully (X = 470 -> 590) — <=26% walls, >=74% open courtyard vistas + unique skyline!
	GrayboxStageFactory.add_distant_old_delhi_skyline(self, 464.0, 596.0, 0.0, {"stage_seed": 5, "moon_x": 548.0, "clocktower_x": 506.0, "jama_xs": [482.0, 576.0]})
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 468.0, 476.0, 0.0, -2.75, S01_WALL, Color(0.74, 0.64, 0.68))
	GrayboxStageFactory.add_open_vista_parapet(self, "Stage05_WestVista", 476.0, 480.0, 0.0, -2.75, Color(0.42, 0.32, 0.36))
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 480.0, 488.0, 0.0, -2.75, S01_WALL, Color(0.74, 0.64, 0.68))
	GrayboxStageFactory.add_open_vista_parapet(self, "Stage05_DyeCourtyardVista", 488.0, 502.8, 0.0, -2.75, Color(0.42, 0.32, 0.36))
	GrayboxStageFactory.add_z_axis_side_alley(self, "ZAlley_S05_DyersLane", 505.0, 0.0, 4.4, 14.0, true, true, {"lamp_color": Color(1.0, 0.60, 0.34)})
	GrayboxStageFactory.add_open_vista_parapet(self, "Stage05_CenterTailorVista", 507.2, 539.0, 0.0, -2.75, Color(0.42, 0.32, 0.36))
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 539.0, 547.0, 0.0, -2.75, S01_WALL, Color(0.74, 0.64, 0.68))
	GrayboxStageFactory.add_open_vista_parapet(self, "Stage05_EastTailorVista", 547.0, 563.2, 0.0, -2.75, Color(0.42, 0.32, 0.36))
	GrayboxStageFactory.add_z_axis_side_alley(self, "ZAlley_S05_ClothBazaar", 565.5, 0.0, 4.4, 14.0, true, true, {"lamp_color": Color(0.95, 0.68, 0.32)})
	GrayboxStageFactory.add_open_vista_parapet(self, "Stage05_ExitApproachVista", 567.8, 580.0, 0.0, -2.75, Color(0.42, 0.32, 0.36))
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 580.0, 589.0, 0.0, -2.75, S01_WALL, Color(0.74, 0.64, 0.68))
	GrayboxStageFactory.add_foreground_parallax_framing(self, 466.0, 592.0, 0.0)

	GrayboxStageFactory.add_tiled_cobble_floor(self, "TailorGullyFloor", 468.0, 592.0, 0.0, 3.8, S01_COBBLE)
	GrayboxStageFactory.add_checkpoint(self, "CP_05A", 5, Vector3(474.0, 0.2, 0.0))

	# Cross-stage props
	GrayboxStageFactory.add_glb_prop(self, "S05_CrossStage_JuteSacks", Vector3(476.5, 0.0, -2.06), S01_SACKS, 0.70, 12.0, {"roughness": 0.86, "fit_solid_to_aabb": true})
	GrayboxStageFactory.add_glb_prop(self, "S05_CrossStage_ChaiBench", Vector3(522.0, 0.0, -2.04), S02_BENCH, 0.85, 0.0, {"roughness": 0.78, "fit_solid_to_aabb": true})

	# Canonically scaled Tailor Shopfronts, Sewing Treadle (0.92m), Dress Mannequins (1.52m), Brass Trunks (0.72m)!
	GrayboxStageFactory.add_glb_prop(
		self, "TailorAlcoveShop_01", Vector3(482.5, 0.0, -2.35), S05_TAILOR_ALCOVE, 3.45, 0.0,
		{"roughness": 0.72, "fit_solid_to_aabb": true, "enable_rim": true}
	)
	GrayboxStageFactory.add_glb_prop(
		self, "SewingTreadle_01", Vector3(486.4, 0.0, -1.68), S05_SEWING_TREADLE, 0.92, 18.0,
		{"roughness": 0.45, "metallic": 0.55, "fit_solid_to_aabb": true}
	)
	GrayboxStageFactory.add_glb_prop(
		self, "WoodenMannequin_01", Vector3(489.2, 0.0, -1.92), S05_MANNEQUIN, 1.52, -16.0,
		{"roughness": 0.76, "fit_solid_to_aabb": true, "enable_rim": true}
	)
	GrayboxStageFactory.add_glb_prop(
		self, "HangingTarpCanopy_01", Vector3(494.0, 2.85, -0.65), S05_TARP_CANOPY, 1.65, 0.0,
		{"roughness": 0.82, "cast_shadow": false, "no_collision": true}
	)
	GrayboxStageFactory.add_glb_crawlspace(
		self, "HangingSariCover_01", 494.0, 0.0, 4.4, 0.64, 2.25, S05_SARI_CURTAINS, 0.0, "sfx_s1_jute_sack_rustle_oneshot",
		{"target_height": 2.35, "add_support_piers": true, "visual_z": -0.10, "roughness": 0.78, "enable_rim": true}
	)
	GrayboxStageFactory.add_glb_prop(
		self, "BambooDryingRack_01", Vector3(500.5, 0.0, -1.85), S05_BAMBOO_RACK, 2.15, 6.0,
		{"roughness": 0.84, "fit_solid_to_aabb": true}
	)

	var pigeons := PigeonFlock.new()
	pigeons.name = "PigeonFlock_05"
	pigeons.position = Vector3(514.0, 1.0, 0.0)
	pigeons.roost_y = 1.48
	pigeons.roost_span_x = 3.2
	var pcol := CollisionShape3D.new()
	var pbox := BoxShape3D.new()
	pbox.size = Vector3(4.5, 2.0, 2.2)
	pcol.shape = pbox
	pigeons.add_child(pcol)
	if ResourceLoader.exists(S05_PIGEON_RAFTER):
		GlbAssetLoader.mount_box_fitted(
			pigeons, S05_PIGEON_RAFTER, Vector3(4.9, 0.55, 1.4), 0.0, Vector3(0.0, 1.12, 0.0),
			{"name": "PigeonRafterGlb", "roughness": 0.82, "enable_rim": true}
		)
	else:
		GrayboxStageFactory.add_decor_box(pigeons, "RafterBeam", Vector3(0, 1.3, 0), Vector3(4.8, 0.35, 1.4), Color(0.28, 0.22, 0.18), S05_PIGEON_RAFTER)
	add_child(pigeons)

	GrayboxStageFactory.add_checkpoint(self, "CP_05B", 5, Vector3(528.0, 0.2, 0.0))
	GrayboxStageFactory.add_hiding_spot(
		self, "HideSpot_TailorTrunk_01", Vector3(536.0, 0.0, -0.52), "Tailor Brass Trunk",
		Vector3(0.0, 0.0, -0.46), Vector3(0.0, 0.0, 0.56), Vector3(2.2, 1.9, 2.2), "trunk"
	)
	GrayboxStageFactory.add_glb_prop(
		self, "TailorAlcoveShop_02", Vector3(542.0, 0.0, -2.35), S05_TAILOR_ALCOVE, 3.45, 0.0,
		{"roughness": 0.72, "fit_solid_to_aabb": true}
	)
	GrayboxStageFactory.add_glb_prop(
		self, "BrassTrunkProp_02", Vector3(549.5, 0.0, -1.78), S05_BRASS_TRUNK, 0.72, -14.0,
		{"roughness": 0.44, "metallic": 0.58, "fit_solid_to_aabb": true}
	)
	GrayboxStageFactory.add_glb_prop(
		self, "WoodenMannequin_02", Vector3(553.0, 0.0, -1.88), S05_MANNEQUIN, 1.52, 22.0,
		{"roughness": 0.76, "fit_solid_to_aabb": true}
	)
	var dog := DOG_SCENE.instantiate() as DogStalker
	dog.name = "DogStalker_05"
	dog.position = Vector3(546.0, 0.0, 0.0)
	dog.patrol_min_x = 524.0
	dog.patrol_max_x = 574.0
	add_child(dog)

	GrayboxStageFactory.add_warm_lantern(self, "TailorLantern_01", Vector3(484.0, 3.9, -2.05), Color(1.0, 0.62, 0.32), 2.6, 12.0)
	GrayboxStageFactory.add_warm_lantern(self, "TailorLantern_02", Vector3(514.0, 4.1, -2.05), Color(1.0, 0.66, 0.30), 2.4, 11.5)
	GrayboxStageFactory.add_warm_lantern(self, "TailorLantern_03", Vector3(548.0, 4.0, -2.05), Color(1.0, 0.68, 0.28), 2.8, 13.0)
	GrayboxStageFactory.add_warm_lantern(self, "TailorLantern_04", Vector3(578.0, 4.1, -2.05), Color(1.0, 0.70, 0.32), 2.6, 12.5)
	GrayboxStageFactory.add_carryable_prop(self, "S05_CarryLota", Vector3(531.5, 0.16, -0.30), "Brass Lota", "lota")
	GrayboxStageFactory.add_decor_box(self, "S05_TailorShelf", Vector3(506.0, 3.33, -2.20), Vector3(6.8, 0.24, 0.95), Color(0.26, 0.20, 0.22))
	_spawn_ambient_cat("S05_TailorCat", Vector3(506.0, 3.45, -2.12), 2.6, 1.7)
	_spawn_ambient_rats("S05_GullyRats", Vector3(534.0, 0.0, -1.15), 4)

	GrayboxStageFactory.add_glb_crawlspace(
		self, "IronPressingTable", 558.0, 0.0, 3.8, 0.64, 0.92, S05_PRESSING_TABLE, 0.0, "",
		{"target_height": 0.92, "ground_at_floor": true, "visual_z": -0.10, "roughness": 0.62, "metallic": 0.32, "enable_rim": true}
	)
	GrayboxStageFactory.add_glb_prop(
		self, "ClothBoltSteps", Vector3(578.0, 0.0, 0.0), S05_CLOTH_BOLTS, 1.15, 0.0,
		{"roughness": 0.80, "solid_size": Vector3(3.8, 1.15, 2.2), "enable_rim": true}
	)
	GrayboxStageFactory.add_exit_portal(self, 5, Vector3(588.0, 1.6, 0.0))
	return Vector3(472.0, 0.2, 0.0)

func _build_stage_06() -> Vector3:
	# Stage 06: The Tangled Wire Ascent (X = 590 -> 710) — <=27% walls, grounded upper facades & right-half base!
	GrayboxStageFactory.add_distant_old_delhi_skyline(self, 584.0, 716.0, 0.0, {"stage_seed": 6, "moon_x": 626.0, "clocktower_x": 688.0, "jama_xs": [602.0, 668.0]})
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 588.0, 596.0, 0.0, -2.85, S01_WALL, Color(0.66, 0.70, 0.78))
	GrayboxStageFactory.add_open_vista_parapet(self, "Stage06_WestWireVista", 596.0, 612.0, 0.0, -2.85, Color(0.32, 0.36, 0.44))
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 612.0, 620.0, 0.0, -2.85, S01_WALL, Color(0.66, 0.70, 0.78))
	GrayboxStageFactory.add_open_vista_parapet(self, "Stage06_MidWireVista", 620.0, 660.0, 0.0, -2.85, Color(0.32, 0.36, 0.44))
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 660.0, 668.0, 0.0, -2.85, S01_WALL, Color(0.66, 0.70, 0.78))
	GrayboxStageFactory.add_open_vista_parapet(self, "Stage06_EastWireVista", 668.0, 696.0, 0.0, -2.85, Color(0.32, 0.36, 0.44))
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 696.0, 706.0, 0.0, -2.85, S01_WALL, Color(0.66, 0.70, 0.78))
	GrayboxStageFactory.add_foreground_parallax_framing(self, 586.0, 712.0, 0.0)

	# Grounded lower-story masonry beneath every S06_UpperFacade so ZERO upper facades float!
	for fx in [602.0, 624.0, 646.0, 672.0, 696.0]:
		GrayboxStageFactory.add_solid_box(
			self, "S06_FacadeBasePillar_%d" % int(fx), Vector3(fx, 1.80, -3.25), Vector3(6.8, 3.80, 1.85), Color(0.16, 0.19, 0.25), "", false
		)
		GrayboxStageFactory.add_glb_prop(
			self, "S06_UpperFacade_%d" % int(fx), Vector3(fx, 3.6, -2.55), S06_UPPER_FACADE, 5.4, 0.0,
			{"roughness": 0.80, "enable_rim": true, "no_collision": true}
		)

	# Continuous grounded street/foundation base across ENTIRE Stage 06 (closes right-half black void X=626..712!)
	GrayboxStageFactory.add_tiled_cobble_floor(self, "WireBaseFloor", 588.0, 714.0, 0.0, 3.8, S01_COBBLE)
	GrayboxStageFactory.add_checkpoint(self, "CP_06A", 6, Vector3(594.0, 0.2, 0.0))
	GrayboxStageFactory.add_hiding_spot(
		self, "HideSpot_WireBaseCrate", Vector3(605.0, 0.0, -0.52), "Utility Hiding Crate",
		Vector3(0.0, 0.0, -0.46), Vector3(0.0, 0.0, 0.56), Vector3(2.2, 1.9, 2.2), "crate"
	)

	# Tangled Utility Poles (canonical 5.8-6.1m), Junction Boxes (0.68m), Hanging Sign & AC Units (0.78m)!
	GrayboxStageFactory.add_glb_prop(
		self, "S06_UtilityPole_01", Vector3(610.5, 0.0, -1.95), S06_UTILITY_POLE, 5.8, 8.0,
		{"roughness": 0.72, "metallic": 0.35, "enable_rim": true}
	)
	GrayboxStageFactory.add_glb_prop(
		self, "S06_JunctionBox_01", Vector3(632.0, 3.65, -1.85), S06_JUNCTION_BOX, 0.68, 0.0,
		{"roughness": 0.55, "metallic": 0.52, "enable_rim": true}
	)
	GrayboxStageFactory.add_glb_prop(
		self, "S06_HangingSign_01", Vector3(642.0, 4.9, -1.95), S06_SIGN_BRACKET, 1.15, 0.0,
		{"roughness": 0.65, "metallic": 0.45}
	)
	GrayboxStageFactory.add_glb_prop(
		self, "S06_UtilityPole_02", Vector3(664.0, 0.0, -1.95), S06_UTILITY_POLE, 6.1, -12.0,
		{"roughness": 0.72, "metallic": 0.35, "enable_rim": true}
	)
	GrayboxStageFactory.add_glb_prop(
		self, "S06_JunctionBox_02", Vector3(658.0, 3.85, -1.85), S06_JUNCTION_BOX, 0.68, 0.0,
		{"roughness": 0.55, "metallic": 0.52}
	)

	# Climbable vintage Roadster Bicycle Ladder (canonical 1.30m — never a giant 3.65m bike!)
	var bike_climb := GrayboxStageFactory.add_climbable(self, "RoadsterBicycleLadder", Vector3(616.0, 1.8, 0.0), Vector3(1.6, 3.8, 1.4), "Climb Bicycle", S06_BICYCLE_LADDER)
	if ResourceLoader.exists(S06_BICYCLE_LADDER):
		GlbAssetLoader.mount_uniform_grounded(
			bike_climb, S06_BICYCLE_LADDER, 1.30, 0.0, Vector3(0.0, -1.8, -0.15),
			{"name": "BicycleLadderGlb", "roughness": 0.52, "metallic": 0.55, "enable_rim": true}
		)

	# Tin Roof Ledge deck tiled with s06_tin_roof_ledge_34.glb + grounded masonry base + AC Unit ledges (0.78m!)
	GrayboxStageFactory.add_solid_box(self, "TinRoofLedge_SupportBase", Vector3(636.0, 1.25, 0.0), Vector3(34.0, 3.60, 2.55), Color(0.10, 0.12, 0.16), "", false)
	GrayboxStageFactory.add_tiled_deck_glb(
		self, "TinRoofLedge_01", 619.0, 653.0, 3.60, 2.8, S06_TIN_ROOF, Color(0.28, 0.32, 0.38), 0.48, 5.2
	)
	GrayboxStageFactory.add_glb_prop(
		self, "S06_ACUnitLedge_01", Vector3(626.0, 3.60, -1.35), S06_AC_LEDGE, 0.78, 0.0,
		{"roughness": 0.58, "metallic": 0.45, "fit_solid_to_aabb": true}
	)
	GrayboxStageFactory.add_glb_prop(
		self, "S06_ACUnitLedge_02", Vector3(648.5, 3.60, -1.35), S06_AC_LEDGE, 0.78, 0.0,
		{"roughness": 0.58, "metallic": 0.45, "fit_solid_to_aabb": true}
	)

	var cable_climb := GrayboxStageFactory.add_climbable(self, "CatenaryPowerCable", Vector3(658.0, 3.8, 0.0), Vector3(10.0, 1.2, 1.2), "Traverse Wire", S06_POWER_CABLE)
	if ResourceLoader.exists(S06_POWER_CABLE):
		GlbAssetLoader.mount_box_fitted(
			cable_climb, S06_POWER_CABLE, Vector3(10.6, 1.35, 1.1), 0.0, Vector3(0.0, -0.35, 0.0),
			{"name": "CatenaryCableGlb", "roughness": 0.55, "metallic": 0.35}
		)

	var crow := CROW_SCENE.instantiate() as CrowSentry
	crow.name = "CrowSentry_06"
	crow.position = Vector3(644.0, 6.4, 0.0)
	crow.sweep_range_x = 12.0
	add_child(crow)

	# Second high roof deck with grounded dark stone masonry support down to floor Y = 0.0
	GrayboxStageFactory.add_solid_box(self, "JharokhaBalcony_SupportBase", Vector3(686.0, 1.25, 0.0), Vector3(44.0, 3.60, 2.55), Color(0.11, 0.12, 0.15), "", false)
	GrayboxStageFactory.add_tiled_deck_glb(
		self, "JharokhaBalcony", 664.0, 708.0, 3.60, 2.8, S06_TIN_ROOF, Color(0.32, 0.28, 0.26), 0.54, 5.2
	)
	GrayboxStageFactory.add_checkpoint(self, "CP_06B", 6, Vector3(668.0, 3.8, 0.0))
	GrayboxStageFactory.add_awning_rain_runoff(self, "S06_TinRoofRunoff", Vector3(636.0, 3.6, 1.2), 14.0)
	GrayboxStageFactory.add_warm_lantern(self, "S06_WireLantern_01", Vector3(616.0, 4.8, -1.9), Color(1.0, 0.72, 0.34), 2.5, 12.0)
	GrayboxStageFactory.add_warm_lantern(self, "S06_WireLantern_02", Vector3(652.0, 6.2, -1.9), Color(0.56, 0.78, 1.0), 2.2, 12.0, true, true)
	GrayboxStageFactory.add_warm_lantern(self, "S06_WireLantern_03", Vector3(688.0, 6.0, -1.9), Color(1.0, 0.68, 0.30), 2.6, 12.5)
	GrayboxStageFactory.add_decor_box(self, "S06_CrowBeam", Vector3(692.0, 5.68, -2.10), Vector3(1.6, 0.16, 0.90), Color(0.24, 0.26, 0.30))
	_spawn_ambient_crow("S06_BalconyCrow", Vector3(692.0, 5.76, -1.95))
	_spawn_ambient_pigeons("S06_RoofPigeons", Vector3(626.0, 3.60, -0.95), 4, 0.0, 1.8)
	_spawn_ambient_bandar("S06_BalconyBandar", Vector3(698.0, 3.60, -1.05))
	GrayboxStageFactory.add_glb_crawlspace(
		self, "RainwaterTroughCover", 678.0, 3.6, 3.6, 0.64, 1.25, S06_TROUGH_COVER, 0.0, "",
		{"target_height": 1.65, "add_support_piers": true, "visual_z": -0.10, "roughness": 0.56, "metallic": 0.42, "enable_rim": true}
	)
	GrayboxStageFactory.add_exit_portal(self, 6, Vector3(706.0, 5.0, 0.0))
	return Vector3(592.0, 0.2, 0.0)

func _build_stage_07() -> Vector3:
	# Stage 07: The Bandar Rooftops (X = 710 -> 830, wind gusts + Sintex water tank shelters + RooftopBandar)
	GrayboxStageFactory.add_backdrop_walls(self, 704.0, 834.0, 4.0, Color(0.18, 0.22, 0.30))
	GrayboxStageFactory.add_solid_box(self, "RooftopParapet_A", Vector3(742.0, 3.2, 0.0), Vector3(68.0, 1.2, 3.4), Color(0.34, 0.25, 0.22), "s07_sandstone_rooftop_parapet.glb")
	GrayboxStageFactory.add_solid_box(self, "RooftopParapet_B", Vector3(808.0, 3.2, 0.0), Vector3(48.0, 1.2, 3.4), Color(0.34, 0.25, 0.22), "s07_sandstone_rooftop_parapet.glb")
	GrayboxStageFactory.add_kill_pit(self, "RooftopGap_07", Vector3(780.0, 0.8, 0.0), Vector3(8.0, 1.0, 3.2), &"rooftop_fall")

	GrayboxStageFactory.add_checkpoint(self, "CP_07A", 7, Vector3(714.0, 4.0, 0.0))
	var wind := WindGustZone.new()
	wind.name = "MonsoonWindZone"
	wind.position = Vector3(765.0, 5.5, 0.0)
	var wcol := CollisionShape3D.new()
	var wbox := BoxShape3D.new()
	wbox.size = Vector3(95.0, 6.0, 4.0)
	wcol.shape = wbox
	wind.add_child(wcol)
	add_child(wind)

	GrayboxStageFactory.add_crawlspace(self, "BlackSintexWaterTank", 734.0, 3.8, 4.2, 0.64, 2.6, Color(0.11, 0.13, 0.16), "s07_black_sintex_water_tank.glb")
	GrayboxStageFactory.add_crawlspace(self, "BrickChimneyShelter", 760.0, 3.8, 3.4, 0.64, 2.2, Color(0.38, 0.22, 0.18), "s07_brick_chimney_stack.glb")
	GrayboxStageFactory.add_climbable(self, "ClotheslineSpan", Vector3(780.0, 4.6, 0.0), Vector3(9.0, 1.2, 1.2), "Cross Clothesline", "s07_swaying_clothesline_span.glb")
	GrayboxStageFactory.add_checkpoint(self, "CP_07B", 7, Vector3(788.0, 4.0, 0.0))

	var bandar := RooftopBandar.new()
	bandar.name = "RooftopBandar_07"
	bandar.position = Vector3(804.0, 3.8, 0.0)
	add_child(bandar)
	_spawn_ambient_bandar("AmbientBandar_TankWatch", Vector3(734.2, 6.96, -0.35))
	_spawn_ambient_cat("AmbientCat_Parapet", Vector3(750.0, 3.80, -1.25), 5.0, 1.8)
	_spawn_ambient_crow("AmbientCrow_Chimney", Vector3(760.2, 6.56, -0.55))
	GrayboxStageFactory.add_crawlspace(self, "BambooCharpaiCover", 814.0, 3.8, 3.6, 0.64, 0.72, Color(0.42, 0.32, 0.22), "s07_bamboo_charpai_bed.glb")
	GrayboxStageFactory.add_exit_portal(self, 7, Vector3(828.0, 5.2, 0.0))
	return Vector3(712.0, 4.0, 0.0)

func _build_stage_08() -> Vector3:
	# Stage 08: The Flooded Storm Nala (X = 830 -> 950, floating tea crates/drums + DrainSwarm + culvert exit)
	GrayboxStageFactory.add_backdrop_walls(self, 824.0, 954.0, -1.0, Color(0.22, 0.16, 0.15))
	GrayboxStageFactory.add_solid_box(self, "NalaStartPier", Vector3(840.0, -1.0, 0.0), Vector3(22.0, 2.0, 3.2), Color(0.28, 0.30, 0.32), "s08_broken_concrete_culvert_pier.glb")
	GrayboxStageFactory.add_kill_pit(self, "FloodedNalaWater", Vector3(892.0, -1.2, 0.0), Vector3(86.0, 1.0, 3.6), &"nala_flood")
	GrayboxStageFactory.add_checkpoint(self, "CP_08A", 8, Vector3(834.0, 0.2, 0.0))

	for i in range(15):
		var raft := SwayingPlatform.new()
		raft.name = "FloatingDebris_%02d" % i
		raft.position = Vector3(854.25 + float(i) * 4.95, -0.15, 0.0)
		raft.sway_axis = Vector3(0.0, 0.20, 0.0)
		raft.sway_speed = 1.8
		raft.phase_offset = float(i) * 0.75
		var col := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(3.7, 0.65, 2.2)
		col.shape = box
		raft.add_child(col)
		var is_drum := (i % 2 == 1)
		GrayboxStageFactory.add_decor_box(
			raft,
			"RaftVisual",
			Vector3.ZERO,
			Vector3(3.7, 0.65, 2.2),
			Color(0.14, 0.28, 0.42) if is_drum else Color(0.34, 0.24, 0.17),
			"s08_blue_plastic_drum.glb" if is_drum else "s08_floating_tea_crate.glb"
		)
		add_child(raft)

	GrayboxStageFactory.add_solid_box(self, "NalaExitPier", Vector3(938.0, -1.0, 0.0), Vector3(24.0, 2.0, 3.2), Color(0.28, 0.30, 0.32), "s08_broken_concrete_culvert_pier.glb")
	GrayboxStageFactory.add_checkpoint(self, "CP_08B", 8, Vector3(928.0, 0.2, 0.0))

	# Drain Swarm blocking the exit culvert pier (uses drain_swarm_front.glb!)
	var drain_swarm := RAT_SCENE.instantiate() as RatSwarm
	drain_swarm.name = "DrainSwarm_08"
	drain_swarm.glb_model_path = ENEMY_DRAIN_SWARM
	drain_swarm.rat_count = 6
	drain_swarm.position = Vector3(935.5, 0.0, 0.0)
	add_child(drain_swarm)
	var drain_flush := DrainFlushController.new()
	drain_flush.name = "DrainFlush_08"
	drain_flush.position = Vector3(935.5, 0.05, 0.0)
	add_child(drain_flush)
	drain_flush.rat_swarm_path = drain_flush.get_path_to(drain_swarm)

	_spawn_ambient_rats("S08_PierRats", Vector3(842.0, 0.0, -1.10), 4)
	GrayboxStageFactory.add_decor_box(self, "S08_DrainPipePerch", Vector3(890.0, 2.92, -2.25), Vector3(1.6, 0.24, 1.0), Color(0.24, 0.26, 0.28))
	_spawn_ambient_crow("S08_NalaCrow", Vector3(890.0, 3.04, -2.05))
	GrayboxStageFactory.add_climbable(self, "CulvertExitLadder", Vector3(944.0, 2.2, 0.0), Vector3(1.2, 4.6, 1.2), "Climb Out", "s08_culvert_exit_grate_ladder.glb")
	GrayboxStageFactory.add_exit_portal(self, 8, Vector3(948.0, 2.5, 0.0))
	return Vector3(832.0, 0.2, 0.0)

func _build_stage_09() -> Vector3:
	# Stage 09: The Raddi Press & Giant Sweeper (X = 950 -> 1070, newspaper towers + pallet hollows + brass lota decoy + GiantSweeper)
	# Open courtyard parapet from X = 1004..1056 so GiantSweeper_09 towers in plain view!
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 944.0, 1004.0, 0.0, -3.15, S01_WALL, Color(0.32, 0.30, 0.26))
	GrayboxStageFactory.add_open_vista_parapet(self, "Stage09_SweeperParapet", 1004.0, 1056.0, 0.0, -2.75, Color(0.40, 0.36, 0.32))
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 1056.0, 1074.0, 0.0, -3.15, S01_WALL, Color(0.32, 0.30, 0.26))
	GrayboxStageFactory.add_haveli_beacon_landmark(self, Vector3(1064.0, 18.0, -34.0), 6.2, 0.0)
	GrayboxStageFactory.add_solid_box(self, "RaddiFloor", Vector3(1010.0, -1.5, 0.0), Vector3(124.0, 3.0, 3.4), Color(0.18, 0.19, 0.22), "wet_cob.glb", true)
	GrayboxStageFactory.add_checkpoint(self, "CP_09A", 9, Vector3(954.0, 0.2, 0.0))
	GrayboxStageFactory.add_crawlspace(self, "PalletHollow_01", 974.0, 0.0, 3.8, 0.64, 1.35, Color(0.38, 0.29, 0.20), "s09_wooden_pallet_hollow.glb")
	GrayboxStageFactory.add_crawlspace(self, "HandcartThela", 996.0, 0.0, 4.4, 0.64, 1.55, Color(0.34, 0.24, 0.18), "s09_handcart_thela.glb")
	GrayboxStageFactory.add_checkpoint(self, "CP_09B", 9, Vector3(1008.0, 0.2, 0.0))

	var decoy := AudioDecoyProp.new()
	decoy.name = "BrassLotaDecoy"
	decoy.position = Vector3(1018.0, 0.4, 0.0)
	var dcol := CollisionShape3D.new()
	var dbox := BoxShape3D.new()
	dbox.size = Vector3(1.5, 1.2, 1.5)
	dcol.shape = dbox
	decoy.add_child(dcol)
	GrayboxStageFactory.add_decor_box(decoy, "LotaVisual", Vector3.ZERO, Vector3(0.45, 0.55, 0.45), Color(0.74, 0.54, 0.24), "s09_brass_lota_decoy.glb")
	add_child(decoy)

	var sweeper := GIANT_SCENE.instantiate() as GiantBrain
	sweeper.name = "GiantSweeper_09"
	sweeper.glb_model_path = ENEMY_GIANT_SWEEPER
	sweeper.giant_height = 4.1
	sweeper.patrol_walk_span_x = 9.0
	sweeper.patrol_walk_speed = 0.25
	sweeper.position = Vector3(1030.0, 0.0, -4.4)
	sweeper.sweep_span_x = 22.0
	add_child(sweeper)
	GrayboxStageFactory.add_camera_zone(
		self, "CamZone_09_GiantSweeper", Vector3(1030.0, 2.0, 0.0), Vector3(48.0, 5.4, 3.6),
		Vector3(1.8, 2.55, 11.6), 44.0, -4.0
	)
	GrayboxStageFactory.add_warm_lantern(self, "RaddiLantern_01", Vector3(984.0, 4.4, -2.1), Color(1.0, 0.70, 0.30), 2.8, 13.0)
	GrayboxStageFactory.add_warm_lantern(self, "RaddiLantern_02", Vector3(1036.0, 4.6, -2.1), Color(1.0, 0.66, 0.26), 2.8, 13.0)
	GrayboxStageFactory.add_carryable_prop(self, "S09_CarryLota", Vector3(1012.0, 0.16, 0.0), "Brass Lota", "lota")
	_spawn_ambient_rats("S09_PaperRats", Vector3(982.0, 0.0, -1.15), 4)
	_spawn_ambient_pigeons("S09_PressPigeons", Vector3(1054.0, 0.0, -1.30), 4, 0.0, 1.8)
	GrayboxStageFactory.add_decor_box(self, "S09_PressShelf", Vector3(968.0, 3.28, -2.20), Vector3(6.4, 0.24, 0.95), Color(0.30, 0.26, 0.22))
	_spawn_ambient_cat("S09_PressCat", Vector3(968.0, 3.40, -2.12), 2.5, 1.7)
	GrayboxStageFactory.add_crawlspace(self, "PalletHollow_02", 1044.0, 0.0, 3.8, 0.64, 1.35, Color(0.38, 0.29, 0.20), "s09_wooden_pallet_hollow.glb")
	GrayboxStageFactory.add_exit_portal(self, 9, Vector3(1068.0, 1.5, 0.0))
	return Vector3(952.0, 0.16, 0.0)

func _build_stage_10() -> Vector3:
	# Stage 10: The Haveli Courtyard & Escape (X = 1070 -> 1200, GiantColossus + DogStalker chase + tin barrier + Haveli drainpipe climb)
	# Open Haveli courtyard parapet from X = 1084..1138 so GiantColossus_10 patrols beneath the towering Haveli skyline!
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 1064.0, 1084.0, 0.0, -3.15, S01_WALL, Color(0.34, 0.22, 0.19))
	GrayboxStageFactory.add_open_vista_parapet(self, "Stage10_ColossusParapet", 1084.0, 1138.0, 0.0, -2.75, Color(0.44, 0.30, 0.25))
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 1138.0, 1204.0, 0.0, -3.15, S01_WALL, Color(0.34, 0.22, 0.19))
	GrayboxStageFactory.add_haveli_beacon_landmark(self, Vector3(1194.0, 18.0, -34.0), 6.2, 0.0)
	GrayboxStageFactory.add_solid_box(self, "CourtyardFlagstones", Vector3(1135.0, -1.5, 0.0), Vector3(134.0, 3.0, 3.8), Color(0.14, 0.17, 0.22), "s10_flooded_courtyard_flagstones.glb", true)
	GrayboxStageFactory.add_checkpoint(self, "CP_10A", 10, Vector3(1074.0, 0.2, 0.0))
	GrayboxStageFactory.add_crawlspace(self, "OverturnedMetalTub", 1094.0, 0.0, 3.6, 0.64, 1.35, Color(0.34, 0.38, 0.42), "s10_overturned_metal_tub.glb")

	var colossus := GIANT_SCENE.instantiate() as GiantBrain
	colossus.name = "GiantColossus_10"
	colossus.glb_model_path = ENEMY_GIANT_COLOSSUS
	colossus.giant_height = 4.3
	colossus.patrol_walk_span_x = 10.0
	colossus.patrol_walk_speed = 0.26
	colossus.position = Vector3(1112.0, 0.0, -4.8)
	colossus.sweep_span_x = 24.0
	add_child(colossus)
	GrayboxStageFactory.add_camera_zone(
		self, "CamZone_10_ColossusCourtyard", Vector3(1112.0, 2.2, 0.0), Vector3(52.0, 5.6, 3.8),
		Vector3(1.8, 2.65, 12.0), 45.0, -3.8
	)

	GrayboxStageFactory.add_checkpoint(self, "CP_10B", 10, Vector3(1130.0, 0.2, 0.0))
	var dog := DOG_SCENE.instantiate() as DogStalker
	dog.name = "DogStalker_10"
	dog.position = Vector3(1124.0, 0.0, 0.0)
	dog.start_sleeping = false
	dog.patrol_min_x = 1120.0
	dog.patrol_max_x = 1184.0
	add_child(dog)

	GrayboxStageFactory.add_warm_lantern(self, "HaveliLantern_01", Vector3(1088.0, 4.6, -2.1), Color(1.0, 0.72, 0.30), 3.0, 14.0)
	GrayboxStageFactory.add_warm_lantern(self, "HaveliLantern_02", Vector3(1148.0, 4.6, -2.1), Color(1.0, 0.68, 0.28), 3.0, 14.0)
	GrayboxStageFactory.add_carryable_prop(self, "S10_CarryLota", Vector3(1086.0, 0.16, -0.35), "Brass Lota", "lota")
	_spawn_ambient_pigeons("S10_CourtyardPigeons", Vector3(1084.0, 0.0, -1.45), 4, 0.0, 2.0)
	GrayboxStageFactory.add_decor_box(self, "S10_CrowBracket", Vector3(1156.0, 4.38, -2.20), Vector3(1.6, 0.22, 0.95), Color(0.28, 0.20, 0.18))
	_spawn_ambient_crow("S10_HaveliCrow", Vector3(1156.0, 4.49, -2.02))
	# Sprint-jump hurdle + Tin sheet chase crawl barrier + Haveli iron grate escape + Final Drainpipe Climb
	GrayboxStageFactory.add_solid_box(self, "KulhadShardBarrier", Vector3(1148.0, 0.35, 0.0), Vector3(1.6, 0.7, 2.4), Color(0.58, 0.30, 0.20), "s10_kulhad_shard_barrier.glb")
	GrayboxStageFactory.add_crawlspace(self, "TinSheetBarrier", 1164.0, 0.0, 4.4, 0.64, 1.75, Color(0.35, 0.39, 0.42), "s10_tin_sheet_barrier.glb")
	GrayboxStageFactory.add_crawlspace(self, "HaveliIronGrateEscape", 1184.0, 0.0, 2.4, 0.64, 3.6, Color(0.20, 0.22, 0.25), "s10_haveli_iron_grate_escape.glb")
	_spawn_ambient_bandar("S10_HaveliBandar", Vector3(1184.0, 4.14, -0.45))
	GrayboxStageFactory.add_climbable(self, "HaveliDrainpipe", Vector3(1194.0, 3.5, 0.0), Vector3(1.2, 7.2, 1.4), "Climb Drainpipe", "s10_haveli_drainpipe.glb")
	GrayboxStageFactory.add_exit_portal(self, 10, Vector3(1196.0, 6.2, 0.0))
	return Vector3(1072.0, 0.16, 0.0)

# =============================================================================
# AMBIENT OLD DELHI WILDLIFE SPAWN HELPERS
# =============================================================================

func _spawn_ambient_crow(node_name: String, pos: Vector3) -> CrowSentry:
	var crow := CROW_SCENE.instantiate() as CrowSentry
	crow.name = node_name
	crow.position = pos
	crow.ambient_perch_only = true
	add_child(crow)
	return crow

func _spawn_ambient_pigeons(node_name: String, pos: Vector3, count: int = 4, y_off: float = 0.02, span_x: float = 2.4) -> PigeonFlock:
	var flock := PigeonFlock.new()
	flock.name = node_name
	flock.position = pos
	flock.pigeon_count = count
	flock.roost_y = y_off
	flock.roost_span_x = span_x
	flock.ambient_only = true
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(span_x + 1.2, 2.2, 2.8)
	col.shape = box
	col.position = Vector3(0.0, 1.1, 1.0)
	flock.add_child(col)
	add_child(flock)
	return flock

func _spawn_ambient_cat(node_name: String, pos: Vector3, span_x: float = 5.5, speed: float = 2.2) -> AlleyCat:
	var cat := AlleyCat.new()
	cat.name = node_name
	cat.position = pos
	cat.patrol_span_x = span_x
	cat.patrol_speed = speed
	cat.ambient_prowl_only = true
	add_child(cat)
	return cat

func _spawn_ambient_rats(node_name: String, pos: Vector3, count: int = 4) -> RatSwarm:
	var rats := RAT_SCENE.instantiate() as RatSwarm
	rats.name = node_name
	rats.position = pos
	rats.rat_count = count
	rats.ambient_scurry_only = true
	add_child(rats)
	return rats

func _spawn_ambient_bandar(node_name: String, pos: Vector3) -> RooftopBandar:
	var bandar := RooftopBandar.new()
	bandar.name = node_name
	bandar.position = pos
	bandar.ambient_watch_only = true
	add_child(bandar)
	return bandar

func _spawn_ambient_dog(node_name: String, pos: Vector3, min_x: float, max_x: float, sleeping: bool = true) -> DogStalker:
	var dog := DOG_SCENE.instantiate() as DogStalker
	dog.name = node_name
	dog.position = pos
	dog.patrol_min_x = min_x
	dog.patrol_max_x = max_x
	dog.start_sleeping = sleeping
	dog.ambient_only = true
	add_child(dog)
	return dog
