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

# Enemy Variant GLBs (10/10 total across AI scripts)
const ENEMY_CHAI_GIANT := "res://assets/enemies/chai_stall_giant_front.glb"
const ENEMY_DRAIN_SWARM := "res://assets/enemies/drain_swarm_front.glb"
const ENEMY_GIANT_SWEEPER := "res://assets/enemies/giant_sweeper_front.glb"
const ENEMY_GIANT_COLOSSUS := "res://assets/enemies/giant_colossus_front.glb"

var _world_env: WorldEnvironment
var _moonlight: DirectionalLight3D
var _giant_dread: float = 0.0
var _giant_dread_target: float = 0.0

func _ready() -> void:
	_moonlight = GrayboxStageFactory.setup_monsoon_environment(self)
	_world_env = get_node_or_null("WorldEnvironment") as WorldEnvironment
	GullyEventBus.giant_presence_changed.connect(_on_giant_presence_changed)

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
	cam.position = spawn_pos + Vector3(0.95, 1.52, 8.6)
	add_child(cam)
	cam.target_path = cam.get_path_to(chotu)

	var hud := HudPostProcessController.new()
	hud.name = "HudPostProcess"
	add_child(hud)

	CheckpointManager.set_stage_spawn(stage_id, "CP_%02dA" % stage_id, spawn_pos)
	if stage_id == 0:
		hud.show_stage_title("Mechanics Gym", "ACT I  ·  SANDBOX")
	else:
		var info := StageProgressManager.get_stage_info(stage_id)
		hud.show_stage_title(String(info["name"]), "ACT I  ·  STAGE %02d" % stage_id)
		if stage_id == 1:
			GullyEventBus.story_whisper_requested.emit("The monsoon broke fast. Stay low, hide when the alley stirs, and follow the Haveli lamp.", 5.2)
		elif stage_id == 2:
			GullyEventBus.story_whisper_requested.emit("Find a heavy breaker block to smash the electric meter — darkness blinds the yard hound.", 5.4)
		elif stage_id == 3:
			GullyEventBus.story_whisper_requested.emit("Boiling steam and glowing coals... slip into cover when the Chai Giant emerges from the side alley.", 5.6)
		elif stage_id == 4:
			GullyEventBus.story_whisper_requested.emit("Turmeric hangs thick in the lantern light... watch the ledges above for stalking cats.", 5.4)

func _on_giant_presence_changed(intensity: float, _world_pos: Vector3) -> void:
	_giant_dread_target = clampf(intensity, 0.0, 1.0)

func _process(delta: float) -> void:
	if absf(_giant_dread - _giant_dread_target) < 0.004:
		return
	_giant_dread = lerpf(_giant_dread, _giant_dread_target, clampf(delta * 2.4, 0.0, 1.0))
	if _world_env and _world_env.environment:
		var env := _world_env.environment
		env.background_color = Color(0.015, 0.025, 0.048).lerp(Color(0.068, 0.014, 0.024), _giant_dread)
		env.fog_light_color = Color(0.032, 0.050, 0.088).lerp(Color(0.115, 0.022, 0.036), _giant_dread)
		env.fog_density = lerpf(0.022, 0.034, _giant_dread)
		env.ambient_light_color = Color(0.075, 0.115, 0.19).lerp(Color(0.14, 0.04, 0.05), _giant_dread)
	if _moonlight:
		_moonlight.light_color = Color(0.32, 0.46, 0.72).lerp(Color(0.62, 0.24, 0.26), _giant_dread)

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
		self, "GymCrawl", 16.0, 0.0, 4.3, 0.54, 1.55, S01_SHUTTER, 0.0, "sfx_s1_shutter_creak_oneshot",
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
	GrayboxStageFactory.add_ground_mist_band(self, "GymMist_01", Vector3(16.0, 0.22, -0.4), Vector2(28.0, 4.6), 0.16)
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
	# STAGE 01: THE FLOODED BACK-ALLEY (X = 0.0 -> 110.0) — ALL 10 GLB ASSETS
	# =========================================================================
	# Split Lakhori rear wall around X = 75.5..91.5 to open a rain-swept courtyard vista where the Giant Colossus looms!
	GrayboxStageFactory.add_tiled_lakhori_walls(self, -8.0, 75.5, 0.0, -3.15, S01_WALL, Color(0.86, 0.76, 0.70))
	GrayboxStageFactory.add_open_vista_parapet(self, "Stage01_ColossusParapet", 75.5, 91.5, 0.0, -2.75, Color(0.86, 0.76, 0.70))
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 91.5, 118.0, 0.0, -3.15, S01_WALL, Color(0.86, 0.76, 0.70))
	GrayboxStageFactory.add_alley_atmosphere_dressing(self, -6.0, 112.0, 0.0)

	# Left impassable alley storm grate (s01_rusted_storm_grate_34.glb, rotated 90 deg Y to block X)
	GrayboxStageFactory.add_glb_prop(
		self, "LeftStormGrate", Vector3(-2.4, 0.0, -0.10), S01_GRATE, 4.2, 90.0,
		{
			"solid_size": Vector3(1.0, 4.4, 3.6),
			"roughness": 0.62,
			"metallic": 0.35,
			"enable_rim": true,
		}
	)

	# Looming jute grain sacks tucked cleanly against the wet Lakhori brick wall (never protruding into walkable track!)
	GrayboxStageFactory.add_glb_prop(
		self, "JuteSacks_Spawn", Vector3(-0.35, 0.0, -2.18), S01_SACKS, 1.52, 14.0,
		{"roughness": 0.86, "solid_size": Vector3(1.45, 1.45, 1.15)}
	)
	GrayboxStageFactory.add_glb_prop(
		self, "JuteSacks_Gutter", Vector3(21.4, 0.0, -2.20), S01_SACKS, 1.46, -24.0,
		{"roughness": 0.86, "solid_size": Vector3(1.40, 1.40, 1.15)}
	)
	GrayboxStageFactory.add_glb_prop(
		self, "JuteSacks_StallFlank", Vector3(48.8, 0.0, -2.18), S01_SACKS, 1.54, 12.0,
		{"roughness": 0.86, "solid_size": Vector3(1.45, 1.48, 1.15)}
	)

	# WalkFloor_01A (-3.5..14.5) + GutterGap_01 (14.5..16.7) + WalkFloor_01B (16.7..111.5)
	GrayboxStageFactory.add_tiled_cobble_floor(self, "WalkFloor_01A", -3.5, 14.5, 0.0, 3.6, S01_COBBLE)
	GrayboxStageFactory.add_kill_pit(self, "GutterGap_01", Vector3(15.6, -0.82, 0.0), Vector3(2.2, 0.85, 3.4), &"gutter_fall")
	GrayboxStageFactory.add_tiled_cobble_floor(self, "WalkFloor_01B", 16.7, 111.5, 0.0, 3.6, S01_COBBLE)

	# Atmospheric Old Delhi wall-mounted sodium lamps with shadow-casting hero pools
	GrayboxStageFactory.add_warm_lantern(self, "AlleyLantern_Spawn", Vector3(2.2, 3.55, -2.08), Color(1.0, 0.66, 0.28), 2.3, 10.5, false, true, true)
	GrayboxStageFactory.add_warm_lantern(self, "AlleyLantern_Gutter", Vector3(15.6, 3.85, -2.08), Color(0.95, 0.70, 0.36), 2.0, 10.0)
	GrayboxStageFactory.add_warm_lantern(self, "AlleyLantern_Shutter", Vector3(31.2, 3.55, -2.08), Color(1.0, 0.62, 0.24), 2.3, 10.0, false, true, true)
	GrayboxStageFactory.add_warm_lantern(self, "AlleyLantern_Paan", Vector3(43.2, 4.35, -1.75), Color(1.0, 0.68, 0.26), 2.6, 12.0, false, true, true)
	GrayboxStageFactory.add_warm_lantern(self, "AlleyLantern_DrainWait", Vector3(58.5, 3.60, -2.08), Color(0.96, 0.66, 0.30), 2.1, 10.0)
	GrayboxStageFactory.add_warm_lantern(self, "AlleyLantern_DrainCold", Vector3(68.0, 3.45, -1.45), Color(0.45, 0.72, 0.96), 1.6, 8.8, false, false)
	GrayboxStageFactory.add_warm_lantern(self, "AlleyLantern_Steps", Vector3(92.0, 4.25, -2.08), Color(1.0, 0.68, 0.28), 2.6, 12.0, false, true, true)

	# Beat 1.1: Puddle, Checkpoint 01A & Gutter Jump Framing
	GrayboxStageFactory.add_checkpoint(self, "CP_01A", 1, Vector3(2.0, 0.2, 0.0))
	GrayboxStageFactory.add_puddle(self, "PuddleZone_01", 11.6, 0.0, 3.2)
	GrayboxStageFactory.add_puddle(self, "PuddleZone_01B", 23.4, 0.0, 2.8)
	GrayboxStageFactory.add_camera_zone(
		self, "CamZone_01_GutterLeap", Vector3(15.6, 1.5, 0.0), Vector3(7.0, 4.0, 3.0),
		Vector3(1.3, 1.75, 9.2), 38.0, -7.5
	)

	# Beat 1.2: Fallen Teal Shutter Crawlspace — snug 0.54m clearance blocking 0.64m standing Chotu, admitting 0.38m crouch!
	GrayboxStageFactory.add_glb_crawlspace(
		self, "FallenShutter_Gate", 32.0, 0.0, 4.4, 0.54, 1.65, S01_SHUTTER, 0.0, "sfx_s1_shutter_creak_oneshot",
		{
			"repeat_x": 2,
			"target_height": 1.74,
			"add_support_piers": true,
			"visual_z": -0.14,
			"roughness": 0.56,
			"metallic": 0.24,
			"enable_rim": true,
		}
	)
	GrayboxStageFactory.add_camera_zone(
		self, "CamZone_01_ShutterCrawl", Vector3(32.0, 1.0, 0.0), Vector3(6.8, 3.0, 3.0),
		Vector3(0.75, 1.12, 6.4), 34.0, -4.5
	)

	# Wayside stone plinth holding the Extinguished Clay Diya clue (grounded architectural vignette)
	GrayboxStageFactory.add_solid_box(self, "DiyaShrinePlinth", Vector3(36.4, 0.13, -0.82), Vector3(0.74, 0.26, 0.66), Color(0.26, 0.21, 0.19))
	GrayboxStageFactory.add_inspectable_clue(
		self,
		"StoryClue_ClayDiya",
		Vector3(36.4, 0.26, -0.82),
		"Examine Diya",
		"A clay diya still warm with mustard oil... someone fled deeper into the gully minutes ago.",
		S01_DIYA,
		0.40,
		-24.0,
		{
			"inspected_label": "Warm Clay Diya",
			"highlight_color": Color(1.0, 0.58, 0.20),
			"highlight_energy": 1.15,
			"roughness": 0.74,
			"enable_rim": true,
			"trigger_size": Vector3(2.0, 1.5, 2.2),
		}
	)

	# Monumental Shuttered Paan Stall flush against rear brick wall with clean wall-aligned collider (never blocks lane!)
	GrayboxStageFactory.add_glb_prop(
		self, "ShutteredPaanStall_Solid", Vector3(43.2, 0.0, -2.30), S01_PAAN, 4.10, 0.0,
		{"roughness": 0.66, "solid_size": Vector3(3.40, 4.05, 1.35)}
	)
	GrayboxStageFactory.add_inspectable_clue(
		self,
		"ShutteredPaanStall",
		Vector3(43.2, 0.0, -1.10),
		"Check Paan Stall",
		"Heavy teal shutters padlocked tight against the storm. Not a soul is out tonight.",
		"",
		0.6,
		0.0,
		{
			"inspected_label": "Padlocked Stall",
			"sfx_id": "sfx_s1_shutter_creak_oneshot",
			"emits_noise": true,
			"noise_intensity": 0.32,
			"highlight_color": Color(1.0, 0.72, 0.34),
			"highlight_energy": 0.65,
			"trigger_size": Vector3(3.2, 2.0, 2.4),
			"trigger_offset": Vector3(0.0, 0.85, 0.65),
		}
	)

	# Grounded Old Delhi wildlife: crows on wall brackets, active predator cat on Paan Stall roof, rats by sacks
	GrayboxStageFactory.add_decor_box(self, "CrowPerchBracket_01", Vector3(8.5, 4.10, -2.28), Vector3(1.1, 0.16, 0.75), Color(0.24, 0.20, 0.18))
	_spawn_ambient_crow("AmbientCrow_SpawnCable", Vector3(8.5, 4.18, -2.10))
	GrayboxStageFactory.add_decor_box(self, "CrowPerchBracket_02", Vector3(35.5, 4.10, -2.28), Vector3(1.1, 0.16, 0.75), Color(0.24, 0.20, 0.18))
	_spawn_ambient_crow("AmbientCrow_DiyaCable", Vector3(35.5, 4.18, -2.10))
	_spawn_ambient_rats("AmbientRats_JuteSacks", Vector3(22.2, 0.0, -1.35), 3)
	var paan_cat := AlleyCat.new()
	paan_cat.name = "PredatorCat_PaanRoof"
	paan_cat.position = Vector3(43.2, 4.08, -1.78)
	paan_cat.patrol_span_x = 1.65
	paan_cat.patrol_speed = 1.55
	paan_cat.detect_radius_x = 4.2
	paan_cat.floor_lane_y = 0.0
	paan_cat.ambient_prowl_only = false
	add_child(paan_cat)

	# Cross-stage rich Old Delhi alley props (real Stage 02 GLBs dressing Stage 01 corners)
	GrayboxStageFactory.add_glb_prop(self, "S01_AlleyTires", Vector3(10.8, 0.0, -2.20), S02_TIRES, 1.48, 28.0, {"roughness": 0.82, "solid_size": Vector3(1.30, 1.42, 1.10)})
	GrayboxStageFactory.add_glb_prop(self, "S01_OverturnedCrate", Vector3(53.2, 0.0, -2.15), S02_VEG_CRATE, 1.32, -16.0, {"roughness": 0.78, "solid_size": Vector3(1.25, 1.28, 1.05)})
	GrayboxStageFactory.add_glb_prop(self, "S01_AlleyBench", Vector3(74.2, 0.0, -2.12), S02_BENCH, 1.24, 6.0, {"roughness": 0.76})

	# Draggable crate + multiple pickable & throwable objects (Kulhad, Clay Diya, Brick, Brass Lota)
	GrayboxStageFactory.add_glb_push_crate(self, "S01_PushCrate", Vector3(25.2, 0.56, -0.55), 21.5, 29.2, S02_RADDI)
	GrayboxStageFactory.add_carryable_prop(self, "S01_CarryKulhad", Vector3(5.6, 0.16, -0.30), "Clay Kulhad", "kulhad")
	GrayboxStageFactory.add_carryable_prop(self, "S01_CarryDiya", Vector3(38.2, 0.16, -0.35), "Clay Diya", "diya", S01_DIYA)
	GrayboxStageFactory.add_carryable_prop(self, "S01_CarryLota", Vector3(47.2, 0.16, 0.35), "Brass Lota", "lota")
	GrayboxStageFactory.add_carryable_prop(self, "S01_CarryBrick", Vector3(58.4, 0.14, -0.22), "Lakhori Brick", "brick")

	# Contextual 4-Way Courtyard around the Diya & Shuttered Paan Stall (W/S unlocks full 3D walk & turning!)
	GrayboxStageFactory.add_depth_walk_zone(
		self, "DepthZone_S01_PaanCourtyard", "Paan Courtyard",
		Vector3(44.5, 1.2, 0.0), Vector3(18.0, 3.4, 4.0), -1.45, 1.25, 0.0
	)
	GrayboxStageFactory.add_ground_mist_band(self, "S01_Mist_Alley", Vector3(18.0, 0.22, -0.4), Vector2(30.0, 4.6), 0.14)
	GrayboxStageFactory.add_ground_mist_band(self, "S01_Mist_Drain", Vector3(68.0, 0.25, -0.3), Vector2(28.0, 4.8), 0.16, Color(0.38, 0.56, 0.74, 1.0))
	GrayboxStageFactory.add_awning_rain_runoff(self, "S01_ShutterRunoff", Vector3(32.0, 2.22, 0.62), 4.2)
	GrayboxStageFactory.add_awning_rain_runoff(self, "S01_PaanRunoff", Vector3(43.2, 3.96, -0.58), 3.8)

	# Beat 1.3: CP_01B + HidingSpot Shutter Nook right before charging RatSwarm_01!
	GrayboxStageFactory.add_checkpoint(self, "CP_01B", 1, Vector3(56.0, 0.2, 0.0))
	GrayboxStageFactory.add_hiding_spot(
		self, "HideSpot_S01_RatShutter", Vector3(61.4, 0.0, -1.58), "Shutter Alcove",
		S01_SHUTTER, 1.68, 14.0,
		{"hide_offset": Vector3(0.0, 0.0, -0.26), "exit_offset": Vector3(0.0, 0.0, 1.05)}
	)
	GrayboxStageFactory.add_glb_prop(
		self, "RatDrainArchway", Vector3(68.0, 0.0, -2.16), S01_ARCH, 5.10, 90.0,
		{"roughness": 0.74, "tint": Color(0.88, 0.86, 0.88)}
	)
	GrayboxStageFactory.add_camera_zone(
		self, "CamZone_01_RatDrain", Vector3(66.5, 1.6, 0.0), Vector3(18.0, 4.5, 3.0),
		Vector3(1.1, 1.85, 9.6), 39.0, -8.0
	)
	var rats := RAT_SCENE.instantiate() as RatSwarm
	rats.name = "RatSwarm_01"
	rats.position = Vector3(68.0, 0.0, 0.0)
	rats.charge_trigger_range = 11.5
	rats.charge_run_span = 11.0
	add_child(rats)
	var flush := DrainFlushController.new()
	flush.name = "DrainFlush_01"
	flush.position = Vector3(68.0, 0.05, 0.0)
	add_child(flush)
	flush.rat_swarm_path = flush.get_path_to(rats)

	# Towering Giant Colossus emerging from side alleyway, SMASHING BreakableWall, hunting across parapet!
	var s01_wall := GrayboxStageFactory.add_breakable_wall(
		self, "ColossusBreakWall_S01", Vector3(83.5, 0.0, -3.30), Vector3(4.2, 4.0, 0.72), S01_WALL
	)
	GrayboxStageFactory.add_hiding_spot(
		self, "HideSpot_S01_ColossusSacks", Vector3(79.2, 0.0, -1.62), "Grain Sacks",
		S01_SACKS, 1.52, 18.0,
		{"hide_offset": Vector3(0.0, 0.0, -0.24), "exit_offset": Vector3(0.0, 0.0, 0.95)}
	)
	var s01_colossus := GIANT_SCENE.instantiate() as GiantBrain
	s01_colossus.name = "GiantColossus_S01_Vista"
	s01_colossus.glb_model_path = ENEMY_GIANT_COLOSSUS
	s01_colossus.giant_height = 10.4
	s01_colossus.ambient_sighting_only = true
	s01_colossus.patrol_walk_span_x = 6.5
	s01_colossus.patrol_walk_speed = 1.65
	s01_colossus.hunt_trigger_radius = 18.5
	s01_colossus.alley_lurk_offset_z = -5.4
	s01_colossus.sweep_span_x = 9.0
	s01_colossus.position = Vector3(83.5, -0.40, -4.35)
	add_child(s01_colossus)
	s01_colossus.breakable_wall_path = s01_colossus.get_path_to(s01_wall)
	GrayboxStageFactory.add_camera_zone(
		self, "CamZone_01_ColossusVista", Vector3(83.5, 2.0, 0.0), Vector3(17.0, 5.2, 3.5),
		Vector3(1.4, 2.55, 11.4), 45.0, -3.5
	)

	# Beat 1.4: Real Tall Stepped Sandstone Stairs (3 x 0.40m risers — Chotu jumps/climbs with STAIR_CLIMB animation!)
	GrayboxStageFactory.add_stepped_stairs(self, "MossyStoneSteps_Tall", 91.4, 0.0, 3, 1.48, 0.40, 3.1, S01_STEPS)
	GrayboxStageFactory.add_tiled_cobble_floor(self, "ElevatedLanding_01", 95.8, 111.5, 1.2, 3.2, S01_COBBLE)

	# Glowing Golden Haveli Beacon Window (s01_haveli_beacon_window_34.glb) framing the vista!
	GrayboxStageFactory.add_haveli_beacon_landmark(self, Vector3(104.5, 5.2, -11.5), 4.8, -10.0)
	GrayboxStageFactory.add_haveli_beacon_landmark(self, Vector3(114.0, 14.5, -28.0), 6.6, 0.0)
	GrayboxStageFactory.add_camera_zone(
		self, "CamZone_01_HaveliVista", Vector3(102.0, 2.4, 0.0), Vector3(14.0, 5.0, 3.5),
		Vector3(1.8, 2.35, 10.6), 43.0, -4.0
	)

	# Grounded pigeons at step base + active debris-throwing Rooftop Bandar guarding the Haveli chhajja ledge!
	_spawn_ambient_pigeons("AmbientPigeons_Steps", Vector3(88.8, 0.0, -1.42), 4, 0.0, 1.8)
	GrayboxStageFactory.add_decor_box(self, "HaveliWallLedge_01", Vector3(100.5, 3.32, -2.25), Vector3(4.8, 0.24, 0.95), Color(0.28, 0.22, 0.20))
	var s01_bandar := RooftopBandar.new()
	s01_bandar.name = "HaveliSentryBandar_01"
	s01_bandar.position = Vector3(100.5, 3.44, -2.15)
	s01_bandar.patrol_span_x = 1.65
	s01_bandar.guard_radius = 7.8
	s01_bandar.ambient_watch_only = false
	add_child(s01_bandar)
	GrayboxStageFactory.add_depth_walk_zone(
		self, "DepthZone_S01_HaveliLanding", "Haveli Landing",
		Vector3(102.0, 2.4, 0.0), Vector3(11.0, 3.4, 3.4), -1.10, 1.10, 0.0
	)
	GrayboxStageFactory.add_ground_mist_band(self, "S01_Mist_Vista", Vector3(102.0, 1.42, -0.3), Vector2(18.0, 4.4), 0.14, Color(0.68, 0.58, 0.44, 1.0))

	GrayboxStageFactory.add_exit_portal(self, 1, Vector3(109.0, 2.8, 0.0))
	return Vector3(0.5, 0.12, 0.0)

func _build_stage_02() -> Vector3:
	# =========================================================================
	# STAGE 02: AUTO-RICKSHAW YARD & CHAI OUTSKIRTS (X = 110 -> 230) — ALL 10 GLBs
	# =========================================================================
	# Open courtyard parapet across X = 176..196 so the Giant Colossus stalks visibly behind the Auto-Rickshaw Yard!
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 102.0, 176.0, 0.0, -3.15, S01_WALL, Color(0.76, 0.70, 0.68))
	GrayboxStageFactory.add_open_vista_parapet(self, "Stage02_ColossusParapet", 176.0, 196.0, 0.0, -2.75, Color(0.76, 0.70, 0.68))
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 196.0, 236.0, 0.0, -3.15, S01_WALL, Color(0.76, 0.70, 0.68))
	GrayboxStageFactory.add_tiled_cobble_floor(self, "WalkFloor_02A", 104.0, 236.0, 0.0, 3.8, S01_COBBLE)
	GrayboxStageFactory.add_alley_atmosphere_dressing(self, 106.0, 232.0, 0.0)

	# Left yard boundary storm grate
	GrayboxStageFactory.add_glb_prop(
		self, "YardLeftGrate", Vector3(107.6, 0.0, -0.10), S01_GRATE, 3.8, 90.0,
		{"solid_size": Vector3(1.0, 4.2, 3.4), "roughness": 0.62, "metallic": 0.35}
	)

	# Yard Lighting Pools (including a bright shadow-casting floodlight permanently destroyed via BreakableMeterBox!)
	GrayboxStageFactory.add_warm_lantern(self, "YardLantern_Entry", Vector3(114.0, 3.8, -2.20), Color(1.0, 0.68, 0.28), 2.2, 10.5, false, true, true)
	var yard_flood := GrayboxStageFactory.add_warm_lantern(self, "YardFloodlight_Switchable", Vector3(136.0, 4.7, -1.95), Color(0.88, 0.94, 1.0), 3.4, 15.5, false, true, true)
	GrayboxStageFactory.add_warm_lantern(self, "YardLantern_Awning", Vector3(154.0, 3.5, -1.55), Color(1.0, 0.60, 0.22), 2.1, 10.0)
	GrayboxStageFactory.add_warm_lantern(self, "YardLantern_Shell", Vector3(178.0, 3.8, -2.15), Color(1.0, 0.66, 0.26), 2.2, 10.5, false, true, true)
	GrayboxStageFactory.add_warm_lantern(self, "YardLantern_Chai", Vector3(198.0, 3.9, -2.10), Color(1.0, 0.64, 0.24), 2.4, 11.5)
	GrayboxStageFactory.add_warm_lantern(self, "YardLantern_Exit", Vector3(222.0, 5.2, -2.05), Color(1.0, 0.70, 0.28), 2.7, 13.0, false, true, true)

	# Beat 2A: Towering DelhiAutoRickshaw_01 Crawlspace (2.65m tall = 4x Chotu!) with exact AABB collider & 0.55m crawl clearance!
	var rickshaw_vis := GrayboxStageFactory.add_glb_crawlspace(
		self, "DelhiAutoRickshaw_01", 118.0, 0.0, 3.9, 0.55, 2.15, S02_RICKSHAW, 90.0, "sfx_s2_rickshaw_frame_creak_oneshot",
		{
			"target_height": 2.65,
			"ground_at_floor": false,
			"add_support_piers": true,
			"visual_y_offset": -0.06,
			"visual_z": -0.10,
			"roughness": 0.44,
			"metallic": 0.25,
			"enable_rim": true,
		}
	)
	var headlight := SpotLight3D.new()
	headlight.name = "RickshawHeadlight"
	headlight.position = Vector3(1.90, 1.05, 0.0)
	headlight.rotation_degrees = Vector3(-12.0, -90.0, 0.0)
	headlight.light_color = Color(1.0, 0.88, 0.56)
	headlight.light_energy = 4.2
	headlight.spot_range = 15.0
	headlight.spot_angle = 32.0
	rickshaw_vis.add_child(headlight)

	GrayboxStageFactory.add_inspectable_clue(
		self,
		"RickshawClue_02",
		Vector3(115.0, 0.0, -0.35),
		"Check Rickshaw",
		"Engine ticking warm on brick repair blocks. Slip low beneath its chassis if the hound charges.",
		"",
		0.5,
		0.0,
		{
			"inspected_label": "Warm Auto-Rickshaw",
			"highlight_color": Color(1.0, 0.82, 0.36),
			"highlight_energy": 0.5,
			"trigger_size": Vector3(2.0, 1.8, 2.2),
		}
	)
	GrayboxStageFactory.add_checkpoint(self, "CP_02A", 2, Vector3(118.0, 0.2, 0.0))

	# Single-direction Breakable Delhi Electric Meter Box: smash permanently using the Heavy Breaker Block!
	var meter_spark_light := GrayboxStageFactory.add_warm_lantern(self, "MeterSparkLight", Vector3(127.0, 1.82, -1.78), Color(0.52, 0.84, 1.0), 1.4, 5.2, true, false)
	var meter_sparks := GrayboxStageFactory.add_meter_spark_vfx(self, "VFX_MeterBoxSparks_02", Vector3(127.0, 1.78, -1.80))
	GrayboxStageFactory.add_breakable_meter_box(
		self,
		"ElectricMeterBox_02",
		Vector3(127.0, 0.72, -2.18),
		[yard_flood, meter_spark_light],
		meter_sparks
	)

	# Wide Contextual 4-Way Yard covering Meter Box (X=127), Tin Cans (138), Dog Awning (154) & Veg Crate (165)!
	GrayboxStageFactory.add_depth_walk_zone(
		self, "DepthZone_S02_RickshawYard", "Rickshaw Yard",
		Vector3(148.0, 1.2, 0.0), Vector3(54.0, 3.6, 4.4), -1.75, 1.38, 0.0
	)
	# Heavy Breaker Blocks (to smash ElectricMeterBox_02) + multiple decoy throwables (Kulhad, Lota, Brick, Diya)
	GrayboxStageFactory.add_carryable_prop(self, "S02_HeavyBlock_A", Vector3(123.6, 0.20, -0.32), "Heavy Breaker Block", "heavy_block")
	GrayboxStageFactory.add_carryable_prop(self, "S02_HeavyBlock_B", Vector3(130.6, 0.20, 0.55), "Heavy Breaker Block", "heavy_block")
	GrayboxStageFactory.add_carryable_prop(self, "S02_CarryKulhad", Vector3(134.2, 0.16, -0.40), "Clay Kulhad", "kulhad")
	GrayboxStageFactory.add_carryable_prop(self, "S02_CarryLota", Vector3(145.6, 0.16, 0.45), "Brass Lota", "lota")
	GrayboxStageFactory.add_carryable_prop(self, "S02_CarryBrick", Vector3(160.8, 0.16, 0.35), "Lakhori Brick", "brick")
	GrayboxStageFactory.add_carryable_prop(self, "S02_CarryDiya", Vector3(174.5, 0.16, -0.25), "Clay Diya", "diya", S01_DIYA)
	GrayboxStageFactory.add_glb_prop(self, "S02_CrossSacks_A", Vector3(121.2, 0.0, -2.18), S01_SACKS, 1.50, 16.0, {"roughness": 0.86, "solid_size": Vector3(1.40, 1.45, 1.15)})
	GrayboxStageFactory.add_glb_prop(self, "S02_CrossSacks_B", Vector3(201.5, 0.0, -2.18), S01_SACKS, 1.52, -20.0, {"roughness": 0.86, "solid_size": Vector3(1.40, 1.45, 1.15)})
	GrayboxStageFactory.add_ground_mist_band(self, "S02_Mist_YardA", Vector3(135.0, 0.22, -0.35), Vector2(36.0, 4.8), 0.16)
	GrayboxStageFactory.add_ground_mist_band(self, "S02_Mist_YardB", Vector3(186.0, 0.22, -0.35), Vector2(38.0, 4.8), 0.15)
	GrayboxStageFactory.add_awning_rain_runoff(self, "S02_DogAwningRunoff", Vector3(154.0, 3.38, -0.58), 4.4)

	GrayboxStageFactory.add_puddle(self, "PuddleZone_02A", 132.0, 0.0, 2.8)

	# Tin Can Noise Trap (scaled large relative to tiny 0.66m Chotu!)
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

	# Looming Scrap Tire Stacks tucked cleanly against rear brick wall (front face stops at Z=-1.60!)
	GrayboxStageFactory.add_glb_prop(self, "ScrapTires_01", Vector3(147.8, 0.0, -2.22), S02_TIRES, 1.78, 22.0, {"roughness": 0.82, "solid_size": Vector3(1.45, 1.72, 1.20)})
	GrayboxStageFactory.add_glb_prop(self, "ScrapTires_02", Vector3(171.4, 0.0, -2.22), S02_TIRES, 1.70, -38.0, {"roughness": 0.82, "solid_size": Vector3(1.40, 1.65, 1.20)})
	GrayboxStageFactory.add_glb_prop(self, "ScrapTires_03", Vector3(186.2, 0.0, -2.22), S02_TIRES, 1.64, 58.0, {"roughness": 0.82, "solid_size": Vector3(1.40, 1.60, 1.20)})

	# Beat 2B: Open-Underside Corrugated Dog Awning (roof-only collider so it NEVER blocks the yard!) + Giant DogStalker_02 tucked under it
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
	yard_pigeons.ambient_only = true
	var yp_col := CollisionShape3D.new()
	var yp_box := BoxShape3D.new()
	yp_box.size = Vector3(3.6, 2.4, 2.8)
	yp_col.shape = yp_box
	yp_col.position = Vector3(0.0, 1.2, 1.4)
	yard_pigeons.add_child(yp_col)
	add_child(yard_pigeons)

	GrayboxStageFactory.add_camera_zone(
		self, "CamZone_02_DogYard", Vector3(158.0, 1.8, 0.0), Vector3(26.0, 5.0, 3.5),
		Vector3(1.8, 1.95, 10.4), 40.0, -8.0
	)
	# Dog sleeps tucked under its corrugated shelter at Z = -0.92, leaving a clear stealth curb along Z = +1.15..+1.35!
	var dog := DOG_SCENE.instantiate() as DogStalker
	dog.name = "DogStalker_02"
	dog.position = Vector3(154.0, 0.0, -0.92)
	dog.patrol_min_x = 130.0
	dog.patrol_max_x = 198.0
	dog.patrol_min_z = -1.35
	dog.patrol_max_z = 1.28
	add_child(dog)
	dog.set_yard_floodlight(yard_flood)

	# Grounded Old Delhi wildlife + HidingSpot behind Scrap Tires in Dog Yard!
	GrayboxStageFactory.add_hiding_spot(
		self, "HideSpot_S02_TireAlcove", Vector3(149.2, 0.0, -1.58), "Tire Stack Cover",
		S02_TIRES, 1.48, 22.0,
		{"hide_offset": Vector3(0.0, 0.0, -0.25), "exit_offset": Vector3(0.0, 0.0, 0.95)}
	)
	GrayboxStageFactory.add_decor_box(self, "YardWallLedge_02", Vector3(132.5, 2.78, -2.25), Vector3(5.2, 0.24, 0.95), Color(0.26, 0.21, 0.19))
	var yard_cat := AlleyCat.new()
	yard_cat.name = "PredatorCat_YardParapet"
	yard_cat.position = Vector3(132.5, 2.90, -2.18)
	yard_cat.patrol_span_x = 2.1
	yard_cat.patrol_speed = 1.60
	yard_cat.detect_radius_x = 4.0
	yard_cat.floor_lane_y = 0.0
	yard_cat.ambient_prowl_only = false
	add_child(yard_cat)
	GrayboxStageFactory.add_decor_box(self, "CrowPerchBracket_02A", Vector3(137.2, 4.10, -2.28), Vector3(1.1, 0.16, 0.75), Color(0.24, 0.20, 0.18))
	_spawn_ambient_crow("AmbientCrow_YardCable", Vector3(137.2, 4.18, -2.10))
	_spawn_ambient_rats("AmbientRats_ScrapTires", Vector3(185.2, 0.0, -1.25), 3)
	_spawn_ambient_dog("AmbientDog_OutskirtsNap", Vector3(213.6, 0.0, -1.15), 210.0, 217.0, true)

	# Overturned Veg Crate Crawlspace — exact AABB width + 0.54m snug clearance!
	GrayboxStageFactory.add_glb_crawlspace(
		self, "OverturnedVegCrate", 165.0, 0.0, 1.9, 0.54, 1.35, S02_VEG_CRATE, 0.0, "",
		{
			"target_height": 1.62,
			"ground_at_floor": false,
			"add_support_piers": true,
			"visual_z": -0.10,
			"roughness": 0.78,
			"enable_rim": true,
		}
	)

	# Tilted Scrapped Rickshaw Shell Crawlspace — exact AABB width + 0.55m clearance + CP_02B
	GrayboxStageFactory.add_glb_crawlspace(
		self, "ScrappedRickshaw_02", 178.0, 0.0, 3.6, 0.55, 1.95, S02_SHELL, 90.0, "sfx_s2_rickshaw_frame_creak_oneshot",
		{
			"target_height": 2.45,
			"ground_at_floor": false,
			"add_support_piers": true,
			"visual_y_offset": -0.05,
			"visual_z": -0.10,
			"roughness": 0.56,
			"metallic": 0.3,
			"enable_rim": true,
		}
	)
	GrayboxStageFactory.add_checkpoint(self, "CP_02B", 2, Vector3(178.0, 0.2, 0.0))

	# Beat 2C: Wooden Chai Bench (open-legged grounded uniform prop, 0.54m clearance) + Raddi Push Crate
	GrayboxStageFactory.add_glb_crawlspace(
		self, "WoodenChaiBench", 194.0, 0.0, 2.8, 0.54, 0.85, S02_BENCH, 0.0, "",
		{
			"target_height": 1.44,
			"ground_at_floor": true,
			"visual_z": -0.06,
			"roughness": 0.76,
			"enable_rim": true,
		}
	)
	# Towering Giant Colossus emerging from side alley, smashing BreakableWall, hunting across the yard!
	var s02_wall := GrayboxStageFactory.add_breakable_wall(
		self, "ColossusBreakWall_S02", Vector3(186.0, 0.0, -3.30), Vector3(4.4, 4.0, 0.72), S01_WALL
	)
	GrayboxStageFactory.add_hiding_spot(
		self, "HideSpot_S02_YardShutter", Vector3(182.2, 0.0, -1.62), "Corrugated Cover",
		S01_SHUTTER, 1.64, 16.0,
		{"hide_offset": Vector3(0.0, 0.0, -0.24), "exit_offset": Vector3(0.0, 0.0, 0.95)}
	)
	var s02_colossus := GIANT_SCENE.instantiate() as GiantBrain
	s02_colossus.name = "GiantColossus_S02_Yard"
	s02_colossus.glb_model_path = ENEMY_GIANT_COLOSSUS
	s02_colossus.giant_height = 10.6
	s02_colossus.ambient_sighting_only = false
	s02_colossus.patrol_walk_span_x = 7.5
	s02_colossus.patrol_walk_speed = 1.65
	s02_colossus.hunt_trigger_radius = 19.0
	s02_colossus.alley_lurk_offset_z = -5.4
	s02_colossus.sweep_span_x = 10.0
	s02_colossus.position = Vector3(186.0, -0.40, -4.40)
	add_child(s02_colossus)
	s02_colossus.breakable_wall_path = s02_colossus.get_path_to(s02_wall)
	GrayboxStageFactory.add_camera_zone(
		self, "CamZone_02_ColossusVista", Vector3(186.0, 2.0, 0.0), Vector3(20.0, 5.2, 3.6),
		Vector3(1.5, 2.55, 11.4), 45.0, -3.5
	)

	GrayboxStageFactory.add_glb_push_crate(self, "RaddiCrate_02", Vector3(204.0, 0.56, 0.0), 197.0, 217.5, S02_RADDI)
	# Repetitive Stage 02 Steam Valve REMOVED per design (#26 — only ONE working valve in Stage 03!)
	GrayboxStageFactory.add_glb_prop(self, "OutskirtsPaanKiosk", Vector3(214.0, 0.0, -2.32), S01_PAAN, 4.0, 0.0, {"roughness": 0.68, "solid_size": Vector3(3.30, 4.0, 1.35)})

	# Retaining Wall Ledge Ascent (s02_retaining_wall_ledge_34.glb) -> Exit Portal
	GrayboxStageFactory.add_glb_prop(
		self, "KulhadStep_Low", Vector3(219.5, 0.0, 0.0), S02_LEDGE, 1.85, 0.0,
		{
			"box_size": Vector3(2.7, 1.85, 2.5),
			"solid_size": Vector3(2.6, 1.85, 2.4),
			"roughness": 0.72,
			"enable_rim": true,
		}
	)
	GrayboxStageFactory.add_glb_prop(
		self, "KulhadPlatform_Exit", Vector3(225.5, 0.0, 0.0), S02_LEDGE, 2.90, 0.0,
		{
			"box_size": Vector3(9.2, 2.90, 2.7),
			"solid_size": Vector3(9.0, 2.90, 2.6),
			"roughness": 0.72,
			"enable_rim": true,
		}
	)
	GrayboxStageFactory.add_haveli_beacon_landmark(self, Vector3(234.0, 13.0, -24.0), 6.2, 0.0)
	GrayboxStageFactory.add_camera_zone(
		self, "CamZone_02_ExitClimb", Vector3(221.0, 2.4, 0.0), Vector3(18.0, 6.0, 3.5),
		Vector3(1.2, 2.45, 10.4), 41.0, -5.0
	)
	GrayboxStageFactory.add_exit_portal(self, 2, Vector3(229.0, 4.2, 0.0))
	return Vector3(111.0, 0.12, 0.0)


func _build_stage_03() -> Vector3:
	# =========================================================================
	# STAGE 03: THE BOILING CHAI BAZAAR (X = 230 -> 350) — ALL 10 STAGE 03 GLBs
	# =========================================================================
	# Open bazaar terrace parapet from X = 272..318 so the 10.4m Chai Stall Giant towers in clear sight over the boiling counter!
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 224.0, 272.0, 2.5, -3.15, S01_WALL, Color(0.34, 0.22, 0.16))
	GrayboxStageFactory.add_open_vista_parapet(self, "Stage03_ChaiGiantParapet", 272.0, 318.0, 2.90, -2.75, Color(0.46, 0.30, 0.22))
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 318.0, 354.0, 2.5, -3.15, S01_WALL, Color(0.34, 0.22, 0.16))
	GrayboxStageFactory.add_haveli_beacon_landmark(self, Vector3(344.0, 20.5, -34.0), 6.2, 0.0)
	GrayboxStageFactory.add_alley_atmosphere_dressing(self, 228.0, 350.0, 2.90)
	GrayboxStageFactory.add_tiled_deck_glb(
		self, "ChaiCounterDeck", 228.0, 352.0, 2.90, 3.5, S03_COUNTER, Color(0.24, 0.17, 0.13), 0.44, 5.2
	)
	GrayboxStageFactory.add_checkpoint(self, "CP_03A", 3, Vector3(234.0, 3.10, 0.0))

	# Warm amber bazaar lanterns + wall-flush Parle biscuit jar rows & glowing Charcoal Angithi braziers
	GrayboxStageFactory.add_warm_lantern(self, "ChaiLantern_01", Vector3(244.0, 6.4, -2.08), Color(1.0, 0.66, 0.24), 2.8, 13.0)
	GrayboxStageFactory.add_warm_lantern(self, "ChaiLantern_02", Vector3(276.0, 6.5, -2.08), Color(1.0, 0.62, 0.22), 2.9, 13.5)
	GrayboxStageFactory.add_warm_lantern(self, "ChaiLantern_03", Vector3(308.0, 6.6, -2.08), Color(1.0, 0.64, 0.24), 3.0, 14.0)
	GrayboxStageFactory.add_warm_lantern(self, "ChaiLantern_Exit", Vector3(340.0, 6.8, -2.08), Color(1.0, 0.72, 0.30), 3.0, 14.0)

	# Row of towering glass Parle biscuit jars lining the rear counter wall (clean box collider behind walkway!)
	GrayboxStageFactory.add_glb_prop(
		self, "ParleBiscuitJars_A", Vector3(240.5, 2.90, -2.18), S03_BISCUIT_JARS, 1.95, 0.0,
		{"roughness": 0.24, "metallic": 0.10, "solid_size": Vector3(2.2, 1.95, 1.15), "enable_rim": true}
	)
	GrayboxStageFactory.add_glb_prop(
		self, "ParleBiscuitJars_B", Vector3(305.5, 2.90, -2.18), S03_BISCUIT_JARS, 2.05, 8.0,
		{"roughness": 0.24, "metallic": 0.10, "solid_size": Vector3(2.2, 2.05, 1.15), "enable_rim": true}
	)

	# Glowing Charcoal Angithi Braziers with live rising embers, warm firelight & heat-haze distortion
	GrayboxStageFactory.add_glb_prop(
		self, "CharcoalAngithi_01", Vector3(249.0, 2.90, -2.12), S03_ANGITHI, 1.65, 18.0,
		{"roughness": 0.78, "solid_size": Vector3(1.45, 1.65, 1.20), "keep_emissive": true, "emissive_energy": 1.6}
	)
	GrayboxStageFactory.add_angithi_ember_vfx(self, "VFX_AngithiEmbers_01", Vector3(249.0, 3.85, -1.96))

	GrayboxStageFactory.add_glb_prop(
		self, "CharcoalAngithi_02", Vector3(326.5, 2.90, -2.12), S03_ANGITHI, 1.72, -14.0,
		{"roughness": 0.78, "solid_size": Vector3(1.50, 1.72, 1.20), "keep_emissive": true, "emissive_energy": 1.6}
	)
	GrayboxStageFactory.add_angithi_ember_vfx(self, "VFX_AngithiEmbers_02", Vector3(326.5, 3.92, -1.96))

	# Towering Brass Samovar Boiler steaming continuously along the rear deck (duplicate valve removed; ONLY ONE valve at X=332!)
	GrayboxStageFactory.add_glb_prop(
		self, "BrassSamovar_01", Vector3(256.2, 2.90, -2.16), S03_SAMOVAR, 3.45, 0.0,
		{"roughness": 0.30, "metallic": 0.72, "solid_size": Vector3(1.85, 3.45, 1.25), "enable_rim": true}
	)
	GrayboxStageFactory.add_boiling_cauldron_vfx(self, "VFX_SamovarSteam_01", Vector3(256.2, 5.95, -1.75), 0.75, Color(0.95, 0.91, 0.84))

	# Monumental Cracked Giant Kulhad Alcove & Stacked Steel Tumblers crawlspaces (0.54-0.55m snug clearance!)
	GrayboxStageFactory.add_glb_crawlspace(
		self, "CrackedKulhadAlcove", 268.0, 2.90, 3.8, 0.54, 1.80, S03_KULHAD_ALCOVE, 0.0, "sfx_s2_kulhad_clink_oneshot",
		{
			"target_height": 2.35,
			"ground_at_floor": true,
			"visual_z": -0.10,
			"roughness": 0.74,
			"enable_rim": true,
		}
	)
	GrayboxStageFactory.add_glb_crawlspace(
		self, "StackedSteelTumblers", 286.0, 2.90, 3.6, 0.55, 1.95, S03_TUMBLERS, 0.0, "",
		{
			"target_height": 2.45,
			"ground_at_floor": false,
			"add_support_piers": true,
			"visual_z": -0.10,
			"roughness": 0.28,
			"metallic": 0.76,
			"enable_rim": true,
		}
	)

	GrayboxStageFactory.add_checkpoint(self, "CP_03B", 3, Vector3(292.0, 3.10, 0.0))

	# Towering Chai Stall Giant emerging from alley & smashing BreakableWall + HidingSpot cover!
	var s03_wall := GrayboxStageFactory.add_breakable_wall(
		self, "ChaiGiantBreakWall_S03", Vector3(296.0, 2.90, -3.30), Vector3(4.2, 4.0, 0.72), S01_WALL
	)
	GrayboxStageFactory.add_hiding_spot(
		self, "HideSpot_S03_BazaarSacks", Vector3(281.5, 2.90, -1.55), "Spice Sacks",
		S01_SACKS, 1.50, 14.0,
		{"hide_offset": Vector3(0.0, 0.0, -0.24), "exit_offset": Vector3(0.0, 0.0, 0.90)}
	)
	var giant := GIANT_SCENE.instantiate() as GiantBrain
	giant.name = "ChaiStallGiant"
	giant.glb_model_path = ENEMY_CHAI_GIANT
	giant.giant_height = 10.4
	giant.patrol_walk_span_x = 9.0
	giant.patrol_walk_speed = 1.65
	giant.hunt_trigger_radius = 22.0
	giant.alley_lurk_offset_z = -5.4
	giant.position = Vector3(296.0, 1.35, -4.25)
	giant.sweep_span_x = 18.0
	add_child(giant)
	giant.breakable_wall_path = giant.get_path_to(s03_wall)
	GrayboxStageFactory.add_camera_zone(
		self, "CamZone_03_GiantSweep", Vector3(292.0, 4.4, 0.0), Vector3(44.0, 5.4, 3.6),
		Vector3(1.8, 2.55, 11.6), 44.0, -4.5
	)

	# Second Brass Samovar + Tilted Metal Tea Tray smooth ramp + Pushable Giant Aluminum Chai Kettle!
	GrayboxStageFactory.add_glb_prop(
		self, "BrassSamovar_02", Vector3(336.0, 2.90, -2.16), S03_SAMOVAR, 3.60, -12.0,
		{"roughness": 0.30, "metallic": 0.72, "solid_size": Vector3(1.85, 3.60, 1.25), "enable_rim": true}
	)
	GrayboxStageFactory.add_boiling_cauldron_vfx(self, "VFX_SamovarSteam_02", Vector3(336.0, 6.10, -1.75), 0.78, Color(0.95, 0.91, 0.84))

	GrayboxStageFactory.add_smooth_step_ramp(self, "TiltedTeaTrayRamp", 299.2, 303.6, 2.90, 3.45, 2.6)
	GrayboxStageFactory.add_glb_prop(
		self, "TiltedTeaTray_Visual", Vector3(301.4, 2.90, -0.04), S03_TEA_TRAY, 0.72, 0.0,
		{"box_size": Vector3(4.5, 0.65, 2.6), "roughness": 0.34, "metallic": 0.72, "enable_rim": true}
	)

	GrayboxStageFactory.add_glb_push_crate(self, "AluminumKettleProp", Vector3(316.0, 3.46, 0.0), 309.0, 333.5, S03_KETTLE)
	GrayboxStageFactory.add_steam_and_valve(self, Vector3(336.0, 4.2, 0.0), Vector3(332.0, 4.35, -0.5), true, S03_STEAM_VALVE, 2.90)

	# Stepped Kulhad Platforms ascending smoothly to the Stage 03 Exit Portal
	GrayboxStageFactory.add_smooth_step_ramp(self, "KulhadStepsRamp", 340.5, 345.0, 2.90, 4.05, 2.8)
	GrayboxStageFactory.add_glb_prop(
		self, "KulhadStepPlatforms_Exit", Vector3(342.8, 2.90, -0.06), S03_KULHAD_STEPS, 1.28, 0.0,
		{"box_size": Vector3(4.6, 1.24, 2.8), "roughness": 0.72, "enable_rim": true}
	)
	GrayboxStageFactory.add_tiled_deck_glb(
		self, "ChaiExitLanding", 345.0, 353.0, 4.05, 3.2, S03_COUNTER, Color(0.24, 0.17, 0.13), 0.44, 4.2
	)

	# Atmospheric mist, 4D counter plazas, purposeful throwable decoys & Old Delhi wildlife
	GrayboxStageFactory.add_ground_mist_band(self, "S03_SteamMist", Vector3(290.0, 3.12, -0.3), Vector2(68.0, 4.6), 0.16, Color(0.76, 0.68, 0.56, 1.0))
	GrayboxStageFactory.add_depth_walk_zone(self, "DepthZone_S03_ChaiPlazaA", "Chai Counter Plaza", Vector3(248.0, 4.1, 0.0), Vector3(24.0, 3.4, 3.6), -1.15, 1.15, 0.0)
	GrayboxStageFactory.add_depth_walk_zone(self, "DepthZone_S03_ChaiPlazaB", "Kettle Deck", Vector3(316.0, 4.1, 0.0), Vector3(24.0, 3.4, 3.6), -1.15, 1.15, 0.0)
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
	# STAGE 04: THE HALWAI & SPICE LANE (X = 350 -> 470) — ALL 10 STAGE 04 GLBs
	# =========================================================================
	GrayboxStageFactory.add_backdrop_walls(self, 344.0, 474.0, 2.0, Color(0.36, 0.24, 0.16))
	GrayboxStageFactory.add_alley_atmosphere_dressing(self, 348.0, 470.0, 2.90)
	GrayboxStageFactory.add_tiled_deck_glb(
		self, "SpiceEntryFloor", 348.0, 387.0, 2.90, 3.5, S04_MARBLE_SLAB, Color(0.28, 0.23, 0.19), 0.32, 4.8
	)
	GrayboxStageFactory.add_checkpoint(self, "CP_04A", 4, Vector3(354.0, 3.10, 0.0))

	# Warm golden Halwai lanterns & Painted Halwai Signboard hanging overhead
	GrayboxStageFactory.add_warm_lantern(self, "SpiceLantern_01", Vector3(366.0, 6.4, -2.08), Color(1.0, 0.68, 0.26), 2.8, 13.5)
	GrayboxStageFactory.add_warm_lantern(self, "SpiceLantern_Pit", Vector3(400.0, 6.8, -2.05), Color(1.0, 0.56, 0.20), 3.1, 15.0)
	GrayboxStageFactory.add_warm_lantern(self, "SpiceLantern_02", Vector3(434.0, 6.4, -2.08), Color(1.0, 0.66, 0.24), 2.8, 13.5)
	GrayboxStageFactory.add_warm_lantern(self, "SpiceLantern_Exit", Vector3(460.0, 6.5, -2.08), Color(1.0, 0.72, 0.28), 3.0, 14.0)

	GrayboxStageFactory.add_glb_prop(
		self, "PaintedHalwaiSignboard", Vector3(368.0, 5.25, -2.28), S04_SIGNBOARD, 2.15, 0.0,
		{"roughness": 0.58, "enable_rim": true}
	)

	# Open Turmeric Sacks & Steaming Copper Milk Cauldron on entry marble slab
	GrayboxStageFactory.add_glb_prop(
		self, "OpenTurmericSack_Entry", Vector3(360.5, 2.90, -2.16), S04_TURMERIC_SACK, 1.65, 18.0,
		{"roughness": 0.86, "solid_size": Vector3(1.45, 1.65, 1.20), "enable_rim": true}
	)
	GrayboxStageFactory.add_spice_dust_vfx(self, "VFX_TurmericDust_Entry", Vector3(364.0, 4.2, -0.8), 16.0, Color(0.98, 0.72, 0.18))

	GrayboxStageFactory.add_glb_prop(
		self, "CopperMilkCauldron_Entry", Vector3(379.5, 2.90, -2.14), S04_CAULDRON, 2.25, -14.0,
		{"roughness": 0.30, "metallic": 0.76, "solid_size": Vector3(1.80, 2.25, 1.25), "enable_rim": true}
	)
	GrayboxStageFactory.add_boiling_cauldron_vfx(self, "VFX_MilkCauldronSteam_01", Vector3(379.5, 4.75, -1.75), 0.92, Color(0.98, 0.95, 0.88))

	# Boiling Halwai Iron Kadhai Pit spanned by 4 Swaying Hanging Spice Sacks (real GLB + ceiling ropes!)
	GrayboxStageFactory.add_kill_pit(self, "SpicePit", Vector3(400.0, 0.65, 0.0), Vector3(26.0, 0.85, 3.4), &"kadhai_pit")
	for k in range(2):
		var kx := 394.5 + float(k) * 11.0
		GrayboxStageFactory.add_glb_prop(
			self, "BoilingIronKadhai_%02d" % k, Vector3(kx, 0.25, -0.35), S04_KADHAI, 2.45, float(k) * 28.0,
			{"roughness": 0.42, "metallic": 0.65}
		)
		GrayboxStageFactory.add_boiling_cauldron_vfx(self, "VFX_KadhaiSteam_%02d" % k, Vector3(kx, 1.75, -0.15), 2.1, Color(0.98, 0.84, 0.56))
		GrayboxStageFactory.add_angithi_ember_vfx(self, "VFX_KadhaiCoals_%02d" % k, Vector3(kx, 0.85, -0.35))

	GrayboxStageFactory.add_camera_zone(
		self, "CamZone_04_SpicePit", Vector3(400.0, 3.8, 0.0), Vector3(28.0, 5.5, 3.8),
		Vector3(1.5, 2.15, 10.8), 42.0, -8.5
	)

	var rope_mat := StandardMaterial3D.new()
	rope_mat.albedo_color = Color(0.32, 0.24, 0.16)
	rope_mat.roughness = 0.90
	for i in range(4):
		var sack := SwayingPlatform.new()
		sack.name = "HangingSpiceSack_%02d" % i
		sack.position = Vector3(391.2 + float(i) * 5.8, 2.85, 0.0)
		sack.sway_axis = Vector3(0.52, 0.10, 0.0)
		sack.phase_offset = float(i) * 1.1
		var col := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(2.45, 0.72, 2.1)
		col.shape = box
		sack.add_child(col)
		# Physical suspension rope up into the rafters
		var rope := MeshInstance3D.new()
		rope.name = "SuspensionRope"
		var rm := CylinderMesh.new()
		rm.top_radius = 0.04
		rm.bottom_radius = 0.04
		rm.height = 5.4
		rope.mesh = rm
		rope.position = Vector3(0.0, 2.95, 0.0)
		rope.material_override = rope_mat
		sack.add_child(rope)
		var sack_mount := Node3D.new()
		sack_mount.name = "ModelMount"
		sack.add_child(sack_mount)
		var mounted_sack: Node3D = null
		if ResourceLoader.exists(S04_SPICE_SACKS):
			mounted_sack = GlbAssetLoader.mount_box_fitted(
				sack_mount, S04_SPICE_SACKS, Vector3(2.50, 1.35, 2.15), float(i) * 14.0, Vector3(0.0, 0.36, 0.0),
				{"name": "SackGlb", "align_top": true, "roughness": 0.84, "enable_rim": true}
			)
		if mounted_sack == null:
			GrayboxStageFactory.add_decor_box(sack, "SackVisual", Vector3.ZERO, Vector3(2.45, 0.72, 2.1), Color(0.64, 0.45, 0.18), S04_SPICE_SACKS)
		add_child(sack)

	# Main Halwai Marble Slab Lane (X = 413 -> 472) with Spice Shelf Units, Glass Candy Jars, Brass Scale & Thali Stack
	GrayboxStageFactory.add_tiled_deck_glb(
		self, "SpiceLaneMain", 413.0, 472.0, 2.90, 3.5, S04_MARBLE_SLAB, Color(0.28, 0.23, 0.19), 0.32, 4.8
	)
	GrayboxStageFactory.add_checkpoint(self, "CP_04B", 4, Vector3(416.0, 3.10, 0.0))

	# Wall-flush towering Wooden Spice Shelf Units (clean wall-side colliders behind Z=-1.60!)
	GrayboxStageFactory.add_glb_prop(
		self, "SpiceShelfUnit_A", Vector3(424.5, 2.90, -2.32), S04_SPICE_SHELF, 4.25, 0.0,
		{"roughness": 0.72, "solid_size": Vector3(3.40, 4.25, 1.30), "enable_rim": true}
	)
	GrayboxStageFactory.add_glb_prop(
		self, "SpiceShelfUnit_B", Vector3(436.0, 2.90, -2.32), S04_SPICE_SHELF, 4.25, 0.0,
		{"roughness": 0.72, "solid_size": Vector3(3.40, 4.25, 1.30), "enable_rim": true}
	)
	GrayboxStageFactory.add_glb_prop(
		self, "SpiceShelfUnit_C", Vector3(447.5, 2.90, -2.32), S04_SPICE_SHELF, 4.25, 0.0,
		{"roughness": 0.72, "solid_size": Vector3(3.40, 4.25, 1.30), "enable_rim": true}
	)
	GrayboxStageFactory.add_glb_prop(
		self, "OpenTurmericSack_Lane", Vector3(419.0, 2.90, -2.18), S04_TURMERIC_SACK, 1.55, -24.0,
		{"roughness": 0.86, "solid_size": Vector3(1.40, 1.55, 1.15)}
	)
	GrayboxStageFactory.add_spice_dust_vfx(self, "VFX_TurmericDust_Lane", Vector3(438.0, 4.3, -0.6), 34.0, Color(0.96, 0.62, 0.18))

	# Glass Candy Jars GLB Crawlspace (0.54m snug clearance shielding Chotu from AlleyCat_04 overhead!)
	GrayboxStageFactory.add_glb_crawlspace(
		self, "GlassCandyJarsCover", 430.0, 2.90, 3.8, 0.54, 1.75, S04_CANDY_JARS, 0.0, "",
		{
			"target_height": 2.15,
			"ground_at_floor": false,
			"add_support_piers": true,
			"visual_z": -0.08,
			"roughness": 0.22,
			"metallic": 0.12,
			"enable_rim": true,
		}
	)

	# Active AlleyCat stalking along the high Halwai timber spice shelf beam & pouncing to the marble slab!
	GrayboxStageFactory.add_decor_box(self, "S04_SpiceCatShelf", Vector3(436.0, 5.10, -0.10), Vector3(17.2, 0.24, 1.15), Color(0.30, 0.20, 0.14))
	var cat := AlleyCat.new()
	cat.name = "AlleyCat_04"
	cat.position = Vector3(436.0, 5.22, 0.0)
	cat.floor_lane_y = 2.90
	add_child(cat)
	GrayboxStageFactory.add_hiding_spot(
		self, "HideSpot_S04_HalwaiSacks", Vector3(426.0, 2.90, -1.55), "Turmeric Sacks",
		S01_SACKS, 1.48, 12.0,
		{"hide_offset": Vector3(0.0, 0.0, -0.24), "exit_offset": Vector3(0.0, 0.0, 0.90)}
	)

	# Inspectable Brass Weighing Scale clue & Second Steaming Copper Milk Cauldron
	GrayboxStageFactory.add_inspectable_clue(
		self,
		"BrassWeighingScale_Clue",
		Vector3(443.5, 2.90, -1.25),
		"Examine Brass Scale",
		"The halwai's brass pan still swings with saffron threads... whoever weighed the spices ran out mid-pour.",
		S04_SCALE,
		1.42,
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
		self, "CopperMilkCauldron_Exit", Vector3(461.5, 2.90, -2.16), S04_CAULDRON, 2.35, 22.0,
		{"roughness": 0.30, "metallic": 0.76, "solid_size": Vector3(1.80, 2.35, 1.25), "enable_rim": true}
	)
	GrayboxStageFactory.add_boiling_cauldron_vfx(self, "VFX_MilkCauldronSteam_02", Vector3(461.5, 4.82, -1.78), 0.90, Color(0.98, 0.95, 0.88))

	# Pushable Brass Thali Stack (real GLB) + 4D Halwai Courtyard + throwable Spice Jar + Wildlife
	GrayboxStageFactory.add_ground_mist_band(self, "S04_SpiceMist", Vector3(440.0, 3.12, -0.3), Vector2(54.0, 4.6), 0.15, Color(0.76, 0.56, 0.32, 1.0))
	GrayboxStageFactory.add_depth_walk_zone(self, "DepthZone_S04_SpiceYard", "Halwai Courtyard", Vector3(438.0, 4.1, 0.0), Vector3(38.0, 3.4, 3.6), -1.15, 1.15, 0.0)
	GrayboxStageFactory.add_carryable_prop(self, "S04_SpicePot", Vector3(422.0, 3.06, 0.0), "Spice Jar", "kulhad")
	GrayboxStageFactory.add_carryable_prop(self, "S04_BrassLota", Vector3(446.0, 3.06, -0.35), "Halwai Lota", "lota")
	GrayboxStageFactory.add_decor_box(self, "S04_SignBeam", Vector3(372.0, 5.88, -2.15), Vector3(1.8, 0.22, 0.95), Color(0.28, 0.19, 0.14))
	_spawn_ambient_crow("S04_SpiceCrow", Vector3(372.0, 5.99, -2.05))
	_spawn_ambient_pigeons("S04_SpicePigeons", Vector3(420.0, 2.90, -1.20), 4, 0.0, 1.6)
	GrayboxStageFactory.add_decor_box(self, "S04_BandarShelf", Vector3(458.0, 5.28, -2.20), Vector3(2.2, 0.24, 0.95), Color(0.30, 0.22, 0.18))
	_spawn_ambient_bandar("S04_SpiceBandar", Vector3(458.0, 5.40, -2.12))
	GrayboxStageFactory.add_glb_push_crate(self, "BrassThaliStack", Vector3(452.0, 3.46, 0.0), 445.0, 463.5, S04_THALI_STACK)
	GrayboxStageFactory.add_exit_portal(self, 4, Vector3(468.0, 4.3, 0.0))
	return Vector3(352.0, 3.04, 0.0)

func _build_stage_05() -> Vector3:
	# Stage 05: The Tailor's Cloth Gully (X = 470 -> 590, hanging saris + PigeonFlock alarm + DogStalker + cloth bolts)
	GrayboxStageFactory.add_backdrop_walls(self, 464.0, 594.0, 0.0, Color(0.28, 0.18, 0.22))
	GrayboxStageFactory.add_tiled_cobble_floor(self, "TailorGullyFloor", 468.0, 592.0, 0.0, 3.6, S01_COBBLE)
	GrayboxStageFactory.add_checkpoint(self, "CP_05A", 5, Vector3(474.0, 0.2, 0.0))
	GrayboxStageFactory.add_hiding_spot(self, "HideSpot_S05_SariAlcove", Vector3(536.0, 0.0, -1.58), "Cloth Sacks", S01_SACKS, 1.52, 16.0)
	GrayboxStageFactory.add_glb_crawlspace(self, "HangingSariCover_01", 494.0, 0.0, 4.4, 0.54, 1.65, S01_SHUTTER, 0.0, "sfx_s1_shutter_creak_oneshot", {"repeat_x": 2, "target_height": 1.72, "add_support_piers": true, "visual_z": -0.12})

	# Roosting PigeonFlock acoustic alarm beam (mounts rigged pigeon_flock_front.glb cleanly on top of RafterBeam!)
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
	GrayboxStageFactory.add_decor_box(pigeons, "RafterBeam", Vector3(0, 1.3, 0), Vector3(4.8, 0.35, 1.4), Color(0.28, 0.22, 0.18), "s05_pigeon_rafter_beam.glb")
	add_child(pigeons)

	GrayboxStageFactory.add_checkpoint(self, "CP_05B", 5, Vector3(528.0, 0.2, 0.0))
	var dog := DOG_SCENE.instantiate() as DogStalker
	dog.name = "DogStalker_05"
	dog.position = Vector3(546.0, 0.0, 0.0)
	dog.patrol_min_x = 520.0
	dog.patrol_max_x = 576.0
	add_child(dog)
	GrayboxStageFactory.add_warm_lantern(self, "TailorLantern_01", Vector3(494.0, 4.2, -2.1), Color(1.0, 0.62, 0.32), 2.6, 12.0)
	GrayboxStageFactory.add_warm_lantern(self, "TailorLantern_02", Vector3(554.0, 4.2, -2.1), Color(1.0, 0.68, 0.28), 2.8, 13.0)
	GrayboxStageFactory.add_ground_mist_band(self, "S05_ClothMist", Vector3(536.0, 0.22, -0.3), Vector2(56.0, 4.6), 0.15)
	GrayboxStageFactory.add_depth_walk_zone(self, "DepthZone_S05_TailorYard", "Tailor's Courtyard", Vector3(550.0, 1.2, 0.0), Vector3(42.0, 3.4, 3.8), -1.25, 1.20, 0.0)
	GrayboxStageFactory.add_carryable_prop(self, "S05_CarryLota", Vector3(531.5, 0.16, -0.30), "Brass Lota", "lota")
	GrayboxStageFactory.add_decor_box(self, "S05_TailorShelf", Vector3(506.0, 3.33, -2.20), Vector3(6.8, 0.24, 0.95), Color(0.26, 0.20, 0.22))
	_spawn_ambient_cat("S05_TailorCat", Vector3(506.0, 3.45, -2.12), 2.6, 1.7)
	_spawn_ambient_rats("S05_GullyRats", Vector3(534.0, 0.0, -1.15), 4)
	GrayboxStageFactory.add_crawlspace(self, "IronPressingTable", 558.0, 0.0, 4.0, 0.54, 1.15, Color(0.32, 0.24, 0.18), "s05_iron_pressing_table.glb")
	GrayboxStageFactory.add_solid_box(self, "ClothBoltSteps", Vector3(578.0, 0.65, 0.0), Vector3(4.5, 1.3, 2.4), Color(0.38, 0.18, 0.22), "s05_stacked_cloth_bolts.glb")
	GrayboxStageFactory.add_exit_portal(self, 5, Vector3(588.0, 1.6, 0.0))
	return Vector3(472.0, 0.2, 0.0)

func _build_stage_06() -> Vector3:
	# Stage 06: The Tangled Wire Ascent (X = 590 -> 710, bicycle ladder + overhead catenary cables + CrowSentry)
	GrayboxStageFactory.add_backdrop_walls(self, 584.0, 714.0, 0.0, Color(0.22, 0.25, 0.30))
	GrayboxStageFactory.add_solid_box(self, "WireBaseFloor", Vector3(608.0, -1.5, 0.0), Vector3(40.0, 3.0, 3.2), Color(0.14, 0.17, 0.22), "wet_cob.glb", true)
	GrayboxStageFactory.add_checkpoint(self, "CP_06A", 6, Vector3(594.0, 0.2, 0.0))
	GrayboxStageFactory.add_climbable(self, "RoadsterBicycleLadder", Vector3(616.0, 1.8, 0.0), Vector3(1.6, 3.8, 1.4), "Climb Bicycle", "s06_roadster_bicycle_ladder.glb")
	GrayboxStageFactory.add_solid_box(self, "TinRoofLedge_01", Vector3(636.0, 3.2, 0.0), Vector3(34.0, 0.8, 2.8), Color(0.30, 0.34, 0.38), "s06_tin_roof_ledge.glb")
	GrayboxStageFactory.add_climbable(self, "CatenaryPowerCable", Vector3(658.0, 3.8, 0.0), Vector3(10.0, 1.2, 1.2), "Traverse Wire", "s06_catenary_power_cable.glb")

	var crow := CROW_SCENE.instantiate() as CrowSentry
	crow.name = "CrowSentry_06"
	crow.position = Vector3(644.0, 6.4, 0.0)
	crow.sweep_range_x = 12.0
	add_child(crow)

	GrayboxStageFactory.add_solid_box(self, "JharokhaBalcony", Vector3(686.0, 3.2, 0.0), Vector3(44.0, 0.8, 2.8), Color(0.36, 0.26, 0.22), "s06_collapsed_jharokha_balcony.glb")
	GrayboxStageFactory.add_checkpoint(self, "CP_06B", 6, Vector3(668.0, 3.8, 0.0))
	GrayboxStageFactory.add_meter_spark_vfx(self, "S06_WireSparks_01", Vector3(632.0, 4.4, -0.4))
	GrayboxStageFactory.add_meter_spark_vfx(self, "S06_WireSparks_02", Vector3(658.0, 4.2, -0.4))
	GrayboxStageFactory.add_awning_rain_runoff(self, "S06_TinRoofRunoff", Vector3(636.0, 3.6, 1.2), 14.0)
	GrayboxStageFactory.add_decor_box(self, "S06_CrowBeam", Vector3(692.0, 5.68, -2.10), Vector3(1.6, 0.16, 0.90), Color(0.24, 0.26, 0.30))
	_spawn_ambient_crow("S06_BalconyCrow", Vector3(692.0, 5.76, -1.95))
	_spawn_ambient_pigeons("S06_RoofPigeons", Vector3(626.0, 3.60, -0.95), 4, 0.0, 1.8)
	_spawn_ambient_bandar("S06_BalconyBandar", Vector3(698.0, 3.60, -1.05))
	GrayboxStageFactory.add_crawlspace(self, "RainwaterTroughCover", 678.0, 3.6, 3.6, 0.54, 1.25, Color(0.32, 0.36, 0.40), "s06_rainwater_trough_cover.glb")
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

	GrayboxStageFactory.add_crawlspace(self, "BlackSintexWaterTank", 734.0, 3.8, 4.2, 0.56, 2.6, Color(0.11, 0.13, 0.16), "s07_black_sintex_water_tank.glb")
	GrayboxStageFactory.add_crawlspace(self, "BrickChimneyShelter", 760.0, 3.8, 3.4, 0.56, 2.2, Color(0.38, 0.22, 0.18), "s07_brick_chimney_stack.glb")
	GrayboxStageFactory.add_climbable(self, "ClotheslineSpan", Vector3(780.0, 4.6, 0.0), Vector3(9.0, 1.2, 1.2), "Cross Clothesline", "s07_swaying_clothesline_span.glb")
	GrayboxStageFactory.add_checkpoint(self, "CP_07B", 7, Vector3(788.0, 4.0, 0.0))

	var bandar := RooftopBandar.new()
	bandar.name = "RooftopBandar_07"
	bandar.position = Vector3(804.0, 3.8, 0.0)
	add_child(bandar)
	_spawn_ambient_bandar("AmbientBandar_TankWatch", Vector3(734.2, 6.96, -0.35))
	_spawn_ambient_cat("AmbientCat_Parapet", Vector3(750.0, 3.80, -1.25), 5.0, 1.8)
	_spawn_ambient_crow("AmbientCrow_Chimney", Vector3(760.2, 6.56, -0.55))
	GrayboxStageFactory.add_depth_walk_zone(self, "DepthZone_S07_Terrace", "Rooftop Terrace", Vector3(804.0, 5.0, 0.0), Vector3(32.0, 3.4, 3.6), -1.15, 1.15, 0.0)
	GrayboxStageFactory.add_ground_mist_band(self, "S07_RooftopMist", Vector3(772.0, 4.1, -0.3), Vector2(64.0, 4.8), 0.16)
	GrayboxStageFactory.add_crawlspace(self, "BambooCharpaiCover", 814.0, 3.8, 3.6, 0.54, 0.72, Color(0.42, 0.32, 0.22), "s07_bamboo_charpai_bed.glb")
	GrayboxStageFactory.add_exit_portal(self, 7, Vector3(828.0, 5.2, 0.0))
	return Vector3(712.0, 4.0, 0.0)

func _build_stage_08() -> Vector3:
	# Stage 08: The Flooded Storm Nala (X = 830 -> 950, floating tea crates/drums + DrainSwarm + culvert exit)
	GrayboxStageFactory.add_backdrop_walls(self, 824.0, 954.0, -1.0, Color(0.22, 0.16, 0.15))
	GrayboxStageFactory.add_solid_box(self, "NalaStartPier", Vector3(840.0, -1.0, 0.0), Vector3(22.0, 2.0, 3.2), Color(0.28, 0.30, 0.32), "s08_broken_concrete_culvert_pier.glb")
	GrayboxStageFactory.add_kill_pit(self, "FloodedNalaWater", Vector3(892.0, -1.2, 0.0), Vector3(86.0, 1.0, 3.6), &"nala_flood")
	GrayboxStageFactory.add_checkpoint(self, "CP_08A", 8, Vector3(834.0, 0.2, 0.0))

	for i in range(9):
		var raft := SwayingPlatform.new()
		raft.name = "FloatingDebris_%02d" % i
		raft.position = Vector3(856.0 + i * 7.5, -0.15, 0.0)
		raft.sway_axis = Vector3(0.0, 0.25, 0.0)
		raft.sway_speed = 1.9
		raft.phase_offset = float(i) * 0.85
		var col := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(3.6, 0.65, 2.2)
		col.shape = box
		raft.add_child(col)
		var is_drum := (i % 2 == 1)
		GrayboxStageFactory.add_decor_box(
			raft,
			"RaftVisual",
			Vector3.ZERO,
			Vector3(3.6, 0.65, 2.2),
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
	GrayboxStageFactory.add_ground_mist_band(self, "S08_NalaMist", Vector3(892.0, -0.55, -0.2), Vector2(88.0, 5.2), 0.16, Color(0.36, 0.54, 0.70, 1.0))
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
	GrayboxStageFactory.add_tiled_cobble_floor(self, "RaddiFloor", 948.0, 1072.0, 0.0, 3.6, S01_COBBLE)
	GrayboxStageFactory.add_checkpoint(self, "CP_09A", 9, Vector3(954.0, 0.2, 0.0))
	GrayboxStageFactory.add_glb_crawlspace(self, "PalletHollow_01", 974.0, 0.0, 3.6, 0.54, 1.35, S02_VEG_CRATE, 0.0, "", {"target_height": 1.68, "add_support_piers": true, "visual_z": -0.10})
	GrayboxStageFactory.add_glb_crawlspace(self, "HandcartThela", 996.0, 0.0, 3.9, 0.55, 1.65, S02_SHELL, 90.0, "sfx_s2_rickshaw_frame_creak_oneshot", {"target_height": 2.25, "add_support_piers": true, "visual_z": -0.10})
	GrayboxStageFactory.add_checkpoint(self, "CP_09B", 9, Vector3(1008.0, 0.2, 0.0))
	GrayboxStageFactory.add_hiding_spot(self, "HideSpot_S09_RaddiCover", Vector3(1024.0, 0.0, -1.60), "Raddi Bales", S01_SACKS, 1.54, 14.0)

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

	var s09_wall := GrayboxStageFactory.add_breakable_wall(self, "SweeperBreakWall_S09", Vector3(1030.0, 0.0, -3.30), Vector3(4.4, 4.0, 0.72), S01_WALL)
	var sweeper := GIANT_SCENE.instantiate() as GiantBrain
	sweeper.name = "GiantSweeper_09"
	sweeper.glb_model_path = ENEMY_GIANT_SWEEPER
	sweeper.giant_height = 10.4
	sweeper.patrol_walk_span_x = 9.0
	sweeper.patrol_walk_speed = 1.65
	sweeper.hunt_trigger_radius = 22.0
	sweeper.alley_lurk_offset_z = -5.4
	sweeper.position = Vector3(1030.0, -0.25, -4.15)
	sweeper.sweep_span_x = 22.0
	add_child(sweeper)
	sweeper.breakable_wall_path = sweeper.get_path_to(s09_wall)
	GrayboxStageFactory.add_camera_zone(
		self, "CamZone_09_GiantSweeper", Vector3(1030.0, 2.0, 0.0), Vector3(48.0, 5.4, 3.6),
		Vector3(1.8, 2.55, 11.6), 44.0, -4.0
	)
	GrayboxStageFactory.add_warm_lantern(self, "RaddiLantern_01", Vector3(984.0, 4.4, -2.1), Color(1.0, 0.70, 0.30), 2.8, 13.0)
	GrayboxStageFactory.add_warm_lantern(self, "RaddiLantern_02", Vector3(1036.0, 4.6, -2.1), Color(1.0, 0.66, 0.26), 2.8, 13.0)
	GrayboxStageFactory.add_ground_mist_band(self, "S09_PressMist", Vector3(1018.0, 0.22, -0.3), Vector2(56.0, 4.8), 0.16)
	GrayboxStageFactory.add_depth_walk_zone(self, "DepthZone_S09_RaddiYard", "Raddi Press Yard", Vector3(1022.0, 1.2, 0.0), Vector3(34.0, 3.4, 3.6), -1.20, 1.20, 0.0)
	GrayboxStageFactory.add_carryable_prop(self, "S09_CarryLota", Vector3(1012.0, 0.16, 0.0), "Brass Lota", "lota")
	_spawn_ambient_rats("S09_PaperRats", Vector3(982.0, 0.0, -1.15), 4)
	_spawn_ambient_pigeons("S09_PressPigeons", Vector3(1054.0, 0.0, -1.30), 4, 0.0, 1.8)
	GrayboxStageFactory.add_decor_box(self, "S09_PressShelf", Vector3(968.0, 3.28, -2.20), Vector3(6.4, 0.24, 0.95), Color(0.30, 0.26, 0.22))
	_spawn_ambient_cat("S09_PressCat", Vector3(968.0, 3.40, -2.12), 2.5, 1.7)
	GrayboxStageFactory.add_crawlspace(self, "PalletHollow_02", 1044.0, 0.0, 3.8, 0.54, 1.35, Color(0.38, 0.29, 0.20), "s09_wooden_pallet_hollow.glb")
	GrayboxStageFactory.add_exit_portal(self, 9, Vector3(1068.0, 1.5, 0.0))
	return Vector3(952.0, 0.16, 0.0)

func _build_stage_10() -> Vector3:
	# Stage 10: The Haveli Courtyard & Escape (X = 1070 -> 1200, GiantColossus + DogStalker chase + tin barrier + Haveli drainpipe climb)
	# Open Haveli courtyard parapet from X = 1084..1138 so GiantColossus_10 dominates the finale skyline!
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 1064.0, 1084.0, 0.0, -3.15, S01_WALL, Color(0.34, 0.22, 0.19))
	GrayboxStageFactory.add_open_vista_parapet(self, "Stage10_ColossusParapet", 1084.0, 1138.0, 0.0, -2.75, Color(0.44, 0.30, 0.25))
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 1138.0, 1204.0, 0.0, -3.15, S01_WALL, Color(0.34, 0.22, 0.19))
	GrayboxStageFactory.add_haveli_beacon_landmark(self, Vector3(1194.0, 18.0, -34.0), 6.2, 0.0)
	GrayboxStageFactory.add_tiled_cobble_floor(self, "CourtyardFlagstones", 1068.0, 1202.0, 0.0, 3.8, S01_COBBLE)
	GrayboxStageFactory.add_checkpoint(self, "CP_10A", 10, Vector3(1074.0, 0.2, 0.0))
	GrayboxStageFactory.add_glb_crawlspace(self, "OverturnedMetalTub", 1094.0, 0.0, 3.4, 0.54, 1.45, S02_VEG_CRATE, 0.0, "", {"target_height": 1.68, "add_support_piers": true, "visual_z": -0.10})
	GrayboxStageFactory.add_hiding_spot(self, "HideSpot_S10_HaveliShutter", Vector3(1106.0, 0.0, -1.62), "Haveli Shutter", S01_SHUTTER, 1.66, 16.0)

	var s10_wall := GrayboxStageFactory.add_breakable_wall(self, "ColossusBreakWall_S10", Vector3(1112.0, 0.0, -3.30), Vector3(4.6, 4.2, 0.75), S01_WALL)
	var colossus := GIANT_SCENE.instantiate() as GiantBrain
	colossus.name = "GiantColossus_10"
	colossus.glb_model_path = ENEMY_GIANT_COLOSSUS
	colossus.giant_height = 11.4
	colossus.patrol_walk_span_x = 10.0
	colossus.patrol_walk_speed = 1.75
	colossus.hunt_trigger_radius = 24.0
	colossus.alley_lurk_offset_z = -5.5
	colossus.position = Vector3(1112.0, -0.35, -4.35)
	colossus.sweep_span_x = 24.0
	add_child(colossus)
	colossus.breakable_wall_path = colossus.get_path_to(s10_wall)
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
	GrayboxStageFactory.add_ground_mist_band(self, "S10_HaveliMist", Vector3(1134.0, 0.24, -0.3), Vector2(76.0, 5.2), 0.16)
	GrayboxStageFactory.add_depth_walk_zone(self, "DepthZone_S10_HaveliCourtyard", "Haveli Courtyard", Vector3(1102.0, 1.2, 0.0), Vector3(50.0, 3.6, 4.0), -1.40, 1.35, 0.0)
	GrayboxStageFactory.add_carryable_prop(self, "S10_CarryLota", Vector3(1086.0, 0.16, -0.35), "Brass Lota", "lota")
	_spawn_ambient_pigeons("S10_CourtyardPigeons", Vector3(1084.0, 0.0, -1.45), 4, 0.0, 2.0)
	GrayboxStageFactory.add_decor_box(self, "S10_CrowBracket", Vector3(1156.0, 4.38, -2.20), Vector3(1.6, 0.22, 0.95), Color(0.28, 0.20, 0.18))
	_spawn_ambient_crow("S10_HaveliCrow", Vector3(1156.0, 4.49, -2.02))
	# Sprint-jump hurdle + Tin sheet chase crawl barrier + Haveli iron grate escape + Final Drainpipe Climb
	GrayboxStageFactory.add_solid_box(self, "KulhadShardBarrier", Vector3(1148.0, 0.35, 0.0), Vector3(1.6, 0.7, 2.4), Color(0.58, 0.30, 0.20), "s10_kulhad_shard_barrier.glb")
	GrayboxStageFactory.add_crawlspace(self, "TinSheetBarrier", 1164.0, 0.0, 4.4, 0.54, 1.75, Color(0.35, 0.39, 0.42), "s10_tin_sheet_barrier.glb")
	GrayboxStageFactory.add_crawlspace(self, "HaveliIronGrateEscape", 1184.0, 0.0, 2.4, 0.54, 3.6, Color(0.20, 0.22, 0.25), "s10_haveli_iron_grate_escape.glb")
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
