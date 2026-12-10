class_name StageRunner
extends Node3D
## Master Stage Controller attached to every Act I Stage (Stages 01-10 + Mechanics Gym).
## Spawns GLB-dressed Stage 01 & Stage 02 environments, Chotu, CameraDirector, HUD, AI threats, and triggers.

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

func _ready() -> void:
	GrayboxStageFactory.setup_monsoon_environment(self)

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
	cam.position = spawn_pos + Vector3(0.8, 1.85, 7.8)
	add_child(cam)
	cam.target_path = cam.get_path_to(chotu)

	var hud := HudPostProcessController.new()
	hud.name = "HudPostProcess"
	add_child(hud)

	CheckpointManager.set_stage_spawn(stage_id, "CP_%02dA" % stage_id, spawn_pos)
	if stage_id == 0:
		hud.show_stage_title("Mechanics Gym — Old Delhi Sandbox")
	else:
		var info := StageProgressManager.get_stage_info(stage_id)
		hud.show_stage_title("Stage %02d — %s" % [stage_id, String(info["name"])])
		if stage_id == 1:
			GullyEventBus.story_whisper_requested.emit("The monsoon broke fast. Follow the golden Haveli lantern down the flooded alley.", 5.0)
		elif stage_id == 2:
			GullyEventBus.story_whisper_requested.emit("The auto-rickshaw yard ahead... crouch past tin cans and keep quiet near the hound.", 5.2)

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
	GrayboxStageFactory.add_tiled_lakhori_walls(self, -6.0, 58.0, 0.0, -2.55, S01_WALL, Color(0.84, 0.78, 0.75))
	GrayboxStageFactory.add_warm_lantern(self, "GymLantern_01", Vector3(4.0, 3.6, -1.5), Color(1.0, 0.68, 0.28), 2.5, 11.0)
	GrayboxStageFactory.add_warm_lantern(self, "GymLantern_02", Vector3(24.0, 3.6, -1.5), Color(1.0, 0.68, 0.28), 2.5, 11.0)
	GrayboxStageFactory.add_warm_lantern(self, "GymLantern_03", Vector3(42.0, 4.2, -1.5), Color(0.85, 0.90, 1.0), 2.0, 12.0)

	GrayboxStageFactory.add_puddle(self, "GymPuddle", 8.0, 0.0, 3.5)
	GrayboxStageFactory.add_glb_crawlspace(
		self, "GymCrawl", 16.0, 0.0, 4.5, 0.72, 1.4, S01_SHUTTER, 0.0, "sfx_s1_shutter_creak_oneshot",
		{"box_size": Vector3(4.8, 1.85, 1.9), "roughness": 0.62}
	)
	GrayboxStageFactory.add_glb_push_crate(self, "GymCrate", Vector3(24.0, 0.56, 0.0), 20.0, 34.0, S02_RADDI)
	GrayboxStageFactory.add_glb_prop(
		self, "GymLedge", Vector3(36.0, 0.0, 0.0), S02_LEDGE, 2.0, 0.0,
		{"box_size": Vector3(4.0, 2.0, 2.6), "solid_size": Vector3(4.0, 2.0, 2.6), "roughness": 0.75}
	)
	GrayboxStageFactory.add_climbable(self, "GymCable", Vector3(42.0, 2.2, 0.0), Vector3(1.0, 4.4, 1.2), "Climb Cable", "catenary_cable.glb")
	var dog := DOG_SCENE.instantiate() as DogStalker
	dog.position = Vector3(48.0, 0.0, 0.0)
	dog.patrol_min_x = 40.0
	dog.patrol_max_x = 52.0
	add_child(dog)
	return Vector3(1.0, 0.15, 0.0)

func _build_stage_01() -> Vector3:
	# =========================================================================
	# STAGE 01: THE FLOODED BACK-ALLEY (X = 0.0 -> 110.0) — ALL 10 GLB ASSETS
	# =========================================================================
	GrayboxStageFactory.add_tiled_lakhori_walls(self, -8.0, 118.0, 0.0, -2.45, S01_WALL, Color(0.86, 0.76, 0.70))

	# Left impassable alley storm grate (s01_rusted_storm_grate_34.glb, rotated 90 deg Y to block X)
	GrayboxStageFactory.add_glb_prop(
		self, "LeftStormGrate", Vector3(-2.4, 0.0, 0.0), S01_GRATE, 3.8, 90.0,
		{
			"solid_size": Vector3(1.0, 4.2, 3.2),
			"roughness": 0.62,
			"metallic": 0.35,
			"enable_rim": true,
		}
	)
	# Soft stacked jute sacks at spawn & alley corners (s01_jute_sacks_34.glb)
	GrayboxStageFactory.add_glb_prop(
		self, "JuteSacks_Spawn", Vector3(-0.35, 0.0, -0.95), S01_SACKS, 1.25, 18.0,
		{"roughness": 0.86}
	)
	GrayboxStageFactory.add_glb_prop(
		self, "JuteSacks_Gutter", Vector3(21.2, 0.0, -1.15), S01_SACKS, 1.15, -35.0,
		{"roughness": 0.86}
	)
	GrayboxStageFactory.add_glb_prop(
		self, "JuteSacks_StallFlank", Vector3(48.4, 0.0, -1.05), S01_SACKS, 1.30, 12.0,
		{"roughness": 0.86}
	)

	# WalkFloor_01A (-3.5..14.5) + GutterGap_01 (14.5..16.7) + WalkFloor_01B (16.7..111.5)
	GrayboxStageFactory.add_tiled_cobble_floor(self, "WalkFloor_01A", -3.5, 14.5, 0.0, 3.4, S01_COBBLE)
	GrayboxStageFactory.add_kill_pit(self, "GutterGap_01", Vector3(15.6, -0.82, 0.0), Vector3(2.2, 0.85, 3.2), &"gutter_fall")
	GrayboxStageFactory.add_tiled_cobble_floor(self, "WalkFloor_01B", 16.7, 111.5, 0.0, 3.4, S01_COBBLE)

	# Atmospheric Old Delhi warm sodium lamps & moonlight contrast across Stage 01
	GrayboxStageFactory.add_warm_lantern(self, "AlleyLantern_Spawn", Vector3(2.2, 3.6, -1.55), Color(1.0, 0.68, 0.30), 2.4, 10.5)
	GrayboxStageFactory.add_warm_lantern(self, "AlleyLantern_Gutter", Vector3(15.6, 3.9, -1.45), Color(0.95, 0.72, 0.38), 2.1, 10.0)
	GrayboxStageFactory.add_warm_lantern(self, "AlleyLantern_Shutter", Vector3(31.2, 3.5, -1.45), Color(1.0, 0.64, 0.26), 2.3, 9.5)
	GrayboxStageFactory.add_warm_lantern(self, "AlleyLantern_Paan", Vector3(43.2, 3.9, -1.10), Color(1.0, 0.70, 0.28), 2.8, 11.5)
	GrayboxStageFactory.add_warm_lantern(self, "AlleyLantern_DrainWait", Vector3(58.5, 3.6, -1.45), Color(0.96, 0.68, 0.32), 2.0, 10.0)
	GrayboxStageFactory.add_warm_lantern(self, "AlleyLantern_DrainCold", Vector3(68.0, 3.2, -0.85), Color(0.45, 0.72, 0.96), 1.6, 8.5, false, false)
	GrayboxStageFactory.add_warm_lantern(self, "AlleyLantern_Steps", Vector3(92.0, 4.2, -1.35), Color(1.0, 0.70, 0.30), 2.6, 12.0)

	# Beat 1.1: Puddle, Checkpoint 01A & Gutter Jump Framing
	GrayboxStageFactory.add_checkpoint(self, "CP_01A", 1, Vector3(2.0, 0.2, 0.0))
	GrayboxStageFactory.add_puddle(self, "PuddleZone_01", 11.6, 0.0, 3.2)
	GrayboxStageFactory.add_puddle(self, "PuddleZone_01B", 23.4, 0.0, 2.8)
	GrayboxStageFactory.add_camera_zone(
		self, "CamZone_01_GutterLeap", Vector3(15.6, 1.5, 0.0), Vector3(7.0, 4.0, 3.0),
		Vector3(1.4, 2.1, 8.4), 41.0, -7.5
	)

	# Beat 1.2: Fallen Teal Shutter Crawlspace (s01_fallen_teal_shutter_34.glb)
	GrayboxStageFactory.add_glb_crawlspace(
		self, "FallenShutter_Gate", 32.0, 0.0, 5.2, 0.72, 1.55, S01_SHUTTER, 0.0, "sfx_s1_shutter_creak_oneshot",
		{
			"box_size": Vector3(5.35, 1.95, 2.1),
			"roughness": 0.58,
			"metallic": 0.22,
			"enable_rim": true,
		}
	)
	GrayboxStageFactory.add_camera_zone(
		self, "CamZone_01_ShutterCrawl", Vector3(32.0, 1.2, 0.0), Vector3(7.0, 3.2, 3.0),
		Vector3(0.8, 1.35, 6.2), 36.0, -4.0
	)

	# Interactive Extinguished Clay Diya Lore Clue (s01_extinguished_clay_diya_clue_34.glb)
	GrayboxStageFactory.add_inspectable_clue(
		self,
		"StoryClue_ClayDiya",
		Vector3(35.6, 0.0, -0.45),
		"Examine Clay Diya",
		"A clay diya still warm with mustard oil... someone fled deeper into the gully minutes ago.",
		S01_DIYA,
		0.30,
		-28.0,
		{
			"inspected_label": "Warm Clay Diya",
			"highlight_color": Color(1.0, 0.58, 0.20),
			"highlight_energy": 1.15,
			"roughness": 0.74,
			"enable_rim": true,
			"trigger_size": Vector3(2.2, 1.6, 2.4),
		}
	)

	# Interactive Shuttered Paan Stall (s01_shuttered_paan_stall_34.glb)
	GrayboxStageFactory.add_inspectable_clue(
		self,
		"ShutteredPaanStall",
		Vector3(43.0, 0.0, -1.45),
		"Check Paan Stall",
		"Heavy teal shutters padlocked tight against the storm. Not a soul is out tonight.",
		S01_PAAN,
		3.85,
		0.0,
		{
			"inspected_label": "Padlocked Paan Stall",
			"sfx_id": "sfx_s1_shutter_creak_oneshot",
			"emits_noise": true,
			"noise_intensity": 0.32,
			"highlight_color": Color(1.0, 0.72, 0.34),
			"highlight_energy": 0.65,
			"roughness": 0.66,
			"trigger_size": Vector3(3.4, 2.2, 3.0),
			"trigger_offset": Vector3(0.0, 1.0, 1.1),
		}
	)

	# Beat 1.3: CP_01B + RatDrainArchway (s01_rat_drain_archway_34.glb) + RatSwarm_01 + 7s Storm-Water Flush
	GrayboxStageFactory.add_checkpoint(self, "CP_01B", 1, Vector3(56.0, 0.2, 0.0))
	GrayboxStageFactory.add_glb_prop(
		self, "RatDrainArchway", Vector3(68.0, 0.0, -1.45), S01_ARCH, 4.7, 90.0,
		{"roughness": 0.74, "tint": Color(0.88, 0.86, 0.88)}
	)
	GrayboxStageFactory.add_camera_zone(
		self, "CamZone_01_RatDrain", Vector3(68.0, 1.8, 0.0), Vector3(14.0, 4.5, 3.0),
		Vector3(1.1, 2.25, 9.4), 43.0, -8.0
	)
	var rats := RAT_SCENE.instantiate() as RatSwarm
	rats.name = "RatSwarm_01"
	rats.position = Vector3(68.0, 0.0, 0.0)
	add_child(rats)
	var flush := DrainFlushController.new()
	flush.name = "DrainFlush_01"
	flush.position = Vector3(68.0, 0.05, 0.0)
	add_child(flush)
	flush.rat_swarm_path = flush.get_path_to(rats)

	# Beat 1.4: MossyStoneSteps (s01_mossy_stone_steps_34.glb) + Elevated Landing + Haveli Beacon Hero Reveal
	GrayboxStageFactory.add_solid_box(self, "MossyStep_Col1", Vector3(92.0, 0.15, 0.0), Vector3(1.5, 0.3, 2.8), Color(0.36, 0.31, 0.26))
	GrayboxStageFactory.add_solid_box(self, "MossyStep_Col2", Vector3(93.5, 0.35, 0.0), Vector3(1.5, 0.7, 2.8), Color(0.36, 0.31, 0.26))
	GrayboxStageFactory.add_solid_box(self, "MossyStep_Col3", Vector3(95.0, 0.55, 0.0), Vector3(1.5, 1.1, 2.8), Color(0.36, 0.31, 0.26))
	for step_name in ["MossyStep_Col1", "MossyStep_Col2", "MossyStep_Col3"]:
		var st := get_node_or_null(step_name)
		if st:
			var gm := st.get_node_or_null("GrayboxMesh") as Node3D
			if gm:
				gm.visible = false
	GrayboxStageFactory.add_glb_prop(
		self, "MossyStoneSteps_Visual", Vector3(93.5, 0.0, 0.0), S01_STEPS, 1.35, 0.0,
		{"box_size": Vector3(4.8, 1.32, 3.15), "roughness": 0.68, "enable_rim": true}
	)
	GrayboxStageFactory.add_tiled_cobble_floor(self, "ElevatedLanding_01", 95.8, 111.5, 1.2, 3.1, S01_COBBLE)

	# Glowing Golden Haveli Beacon Window (s01_haveli_beacon_window_34.glb) framing the vista!
	GrayboxStageFactory.add_haveli_beacon_landmark(self, Vector3(104.5, 5.2, -11.5), 4.6, -10.0)
	GrayboxStageFactory.add_haveli_beacon_landmark(self, Vector3(114.0, 14.5, -28.0), 6.4, 0.0)
	GrayboxStageFactory.add_camera_zone(
		self, "CamZone_01_HaveliVista", Vector3(102.0, 2.4, 0.0), Vector3(14.0, 5.0, 3.5),
		Vector3(1.8, 2.65, 10.6), 46.0, -3.5
	)

	GrayboxStageFactory.add_exit_portal(self, 1, Vector3(109.0, 2.8, 0.0))
	return Vector3(0.5, 0.15, 0.0)

func _build_stage_02() -> Vector3:
	# =========================================================================
	# STAGE 02: AUTO-RICKSHAW YARD & CHAI OUTSKIRTS (X = 110 -> 230) — ALL 10 GLBs
	# =========================================================================
	GrayboxStageFactory.add_tiled_lakhori_walls(self, 102.0, 236.0, 0.0, -2.55, S01_WALL, Color(0.76, 0.70, 0.68))
	GrayboxStageFactory.add_tiled_cobble_floor(self, "WalkFloor_02A", 104.0, 236.0, 0.0, 3.8, S01_COBBLE)

	# Left yard boundary storm grate
	GrayboxStageFactory.add_glb_prop(
		self, "YardLeftGrate", Vector3(107.6, 0.0, 0.0), S01_GRATE, 3.8, 90.0,
		{"solid_size": Vector3(1.0, 4.2, 3.4), "roughness": 0.62, "metallic": 0.35}
	)

	# Yard Lighting Pools (including a bright floodlight controlled by the Electric Meter Box!)
	GrayboxStageFactory.add_warm_lantern(self, "YardLantern_Entry", Vector3(114.0, 3.8, -1.5), Color(1.0, 0.70, 0.30), 2.3, 10.5)
	var yard_flood := GrayboxStageFactory.add_warm_lantern(self, "YardFloodlight_Switchable", Vector3(136.0, 4.6, -1.2), Color(0.88, 0.94, 1.0), 3.4, 15.0)
	GrayboxStageFactory.add_warm_lantern(self, "YardLantern_Awning", Vector3(154.0, 3.3, -1.1), Color(1.0, 0.62, 0.24), 2.2, 10.0)
	GrayboxStageFactory.add_warm_lantern(self, "YardLantern_Shell", Vector3(178.0, 3.8, -1.4), Color(1.0, 0.68, 0.28), 2.4, 11.0)
	GrayboxStageFactory.add_warm_lantern(self, "YardLantern_Chai", Vector3(198.0, 3.9, -1.3), Color(1.0, 0.66, 0.26), 2.7, 12.0)
	GrayboxStageFactory.add_warm_lantern(self, "YardLantern_Exit", Vector3(222.0, 5.2, -1.3), Color(1.0, 0.72, 0.30), 3.0, 14.0)

	# Beat 2A: DelhiAutoRickshaw_01 Crawlspace (s02_delhi_auto_rickshaw_34.glb, rotated 90 deg Y!) + Headlight
	var rickshaw_vis := GrayboxStageFactory.add_glb_crawlspace(
		self, "DelhiAutoRickshaw_01", 118.0, 0.0, 4.4, 0.76, 1.9, S02_RICKSHAW, 90.0, "sfx_s2_rickshaw_frame_creak_oneshot",
		{
			"box_size": Vector3(4.55, 2.32, 2.15),
			"ground_at_floor": true,
			"roughness": 0.44,
			"metallic": 0.25,
			"enable_rim": true,
		}
	)
	var headlight := SpotLight3D.new()
	headlight.name = "RickshawHeadlight"
	headlight.position = Vector3(2.25, 1.05, 0.0)
	headlight.rotation_degrees = Vector3(-10.0, -90.0, 0.0)
	headlight.light_color = Color(1.0, 0.88, 0.56)
	headlight.light_energy = 4.2
	headlight.spot_range = 15.0
	headlight.spot_angle = 32.0
	rickshaw_vis.add_child(headlight)

	GrayboxStageFactory.add_inspectable_clue(
		self,
		"RickshawClue_02",
		Vector3(115.4, 0.0, -0.3),
		"Check Auto-Rickshaw",
		"Engine ticking warm in the downpour. Slip low beneath its chassis if anything hunts you.",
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

	# Interactive Sparking Delhi Electric Meter Box (s02_delhi_electric_meter_box_34.glb)
	var meter_box := GrayboxStageFactory.add_inspectable_clue(
		self,
		"ElectricMeterBox_02",
		Vector3(127.0, 0.72, -1.65),
		"Pull Fuse Lever",
		"Fuse snapped! The harsh yard floodlight dies — shadows cover your approach.",
		S02_METER,
		1.85,
		0.0,
		{
			"inspected_label": "Restore Yard Power",
			"sfx_id": "sfx_s2_valve_wheel_turn_oneshot",
			"highlight_color": Color(0.55, 0.82, 1.0),
			"highlight_energy": 1.2,
			"roughness": 0.52,
			"metallic": 0.4,
			"trigger_size": Vector3(2.4, 2.2, 3.0),
			"trigger_offset": Vector3(0.0, 0.4, 1.2),
		}
	)
	meter_box.toggle_light_paths.append(meter_box.get_path_to(yard_flood))
	GrayboxStageFactory.add_warm_lantern(self, "MeterSparkLight", Vector3(127.0, 1.65, -1.1), Color(0.52, 0.84, 1.0), 1.4, 5.2, true, false)

	GrayboxStageFactory.add_puddle(self, "PuddleZone_02A", 132.0, 0.0, 2.8)

	# Tin Can Noise Trap (s02_tin_can_noise_trap_34.glb)
	var cans := TinCanTrap.new()
	cans.name = "TinCanTrap_02"
	cans.position = Vector3(138.0, 0.0, 0.0)
	var ccol := CollisionShape3D.new()
	var cbox := BoxShape3D.new()
	cbox.size = Vector3(1.6, 0.55, 1.8)
	ccol.shape = cbox
	ccol.position = Vector3(0.0, 0.25, 0.0)
	cans.add_child(ccol)
	GlbAssetLoader.mount_uniform_grounded(
		cans, S02_CANS, 0.36, 15.0, Vector3.ZERO,
		{
			"name": "TinCanVisual",
			"roughness": 0.35,
			"metallic": 0.65,
			"enable_rim": true,
		}
	)
	add_child(cans)
	GrayboxStageFactory.add_puddle(self, "PuddleZone_02B", 143.0, 0.0, 2.6)

	# Scrap Tire Stacks Yard Dressing (s02_scrap_tire_stack_34.glb)
	GrayboxStageFactory.add_glb_prop(self, "ScrapTires_01", Vector3(147.8, 0.0, -1.35), S02_TIRES, 1.55, 22.0, {"roughness": 0.82})
	GrayboxStageFactory.add_glb_prop(self, "ScrapTires_02", Vector3(171.4, 0.0, -1.30), S02_TIRES, 1.45, -40.0, {"roughness": 0.82})
	GrayboxStageFactory.add_glb_prop(self, "ScrapTires_03", Vector3(186.2, 0.0, -1.25), S02_TIRES, 1.35, 65.0, {"roughness": 0.82})

	# Beat 2B: Corrugated Dog Awning (s02_corrugated_dog_awning_34.glb) + Sleeping DogStalker_02
	GrayboxStageFactory.add_glb_prop(
		self, "DogShelterAwning", Vector3(154.0, 0.0, -1.15), S02_AWNING, 3.2, 0.0,
		{"roughness": 0.56, "metallic": 0.38}
	)
	GrayboxStageFactory.add_camera_zone(
		self, "CamZone_02_DogYard", Vector3(158.0, 2.0, 0.0), Vector3(26.0, 5.0, 3.5),
		Vector3(1.8, 2.3, 10.0), 44.0, -8.0
	)
	var dog := DOG_SCENE.instantiate() as DogStalker
	dog.name = "DogStalker_02"
	dog.position = Vector3(154.0, 0.0, 0.0)
	dog.patrol_min_x = 128.0
	dog.patrol_max_x = 205.0
	add_child(dog)

	# Overturned Veg Crate Crawlspace (s02_overturned_veg_crate_34.glb)
	GrayboxStageFactory.add_glb_crawlspace(
		self, "OverturnedVegCrate", 165.0, 0.0, 2.5, 0.72, 1.15, S02_VEG_CRATE, 0.0, "",
		{
			"box_size": Vector3(2.65, 1.85, 2.1),
			"ground_at_floor": true,
			"roughness": 0.78,
			"enable_rim": true,
		}
	)

	# Tilted Scrapped Rickshaw Shell Crawlspace (s02_tilted_rickshaw_shell_34.glb, rotated 90 deg Y!) + CP_02B
	GrayboxStageFactory.add_glb_crawlspace(
		self, "ScrappedRickshaw_02", 178.0, 0.0, 4.2, 0.75, 1.65, S02_SHELL, 90.0, "sfx_s2_rickshaw_frame_creak_oneshot",
		{
			"box_size": Vector3(4.35, 2.25, 2.15),
			"ground_at_floor": true,
			"roughness": 0.56,
			"metallic": 0.3,
			"enable_rim": true,
		}
	)
	GrayboxStageFactory.add_checkpoint(self, "CP_02B", 2, Vector3(178.0, 0.2, 0.0))

	# Beat 2C: Wooden Chai Bench (s02_wooden_chai_bench_34.glb) + Raddi Push Crate (s02_raddi_push_crate_34.glb)
	GrayboxStageFactory.add_glb_crawlspace(
		self, "WoodenChaiBench", 194.0, 0.0, 3.4, 0.74, 0.52, S02_BENCH, 0.0, "",
		{
			"box_size": Vector3(3.55, 1.32, 1.55),
			"ground_at_floor": true,
			"roughness": 0.76,
			"enable_rim": true,
		}
	)
	GrayboxStageFactory.add_glb_push_crate(self, "RaddiCrate_02", Vector3(204.0, 0.56, 0.0), 197.0, 217.5, S02_RADDI)
	GrayboxStageFactory.add_steam_and_valve(self, Vector3(212.0, 1.3, 0.0), Vector3(209.5, 1.65, -0.5), true)
	GrayboxStageFactory.add_glb_prop(self, "OutskirtsPaanKiosk", Vector3(214.0, 0.0, -1.75), S01_PAAN, 3.6, 0.0, {"roughness": 0.68})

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
	GrayboxStageFactory.add_haveli_beacon_landmark(self, Vector3(234.0, 13.0, -24.0), 6.0, 0.0)
	GrayboxStageFactory.add_camera_zone(
		self, "CamZone_02_ExitClimb", Vector3(221.0, 2.5, 0.0), Vector3(18.0, 6.0, 3.5),
		Vector3(1.2, 2.8, 10.2), 44.0, -5.0
	)
	GrayboxStageFactory.add_exit_portal(self, 2, Vector3(229.0, 4.2, 0.0))
	return Vector3(111.0, 0.15, 0.0)


func _build_stage_03() -> Vector3:
	# Stage 03: The Boiling Chai Bazaar (X = 230 -> 350, elevated counters + ChaiStallGiant searchlight + rhythmic steam)
	GrayboxStageFactory.add_backdrop_walls(self, 224.0, 354.0, 2.5, Color(0.30, 0.20, 0.16))
	GrayboxStageFactory.add_solid_box(self, "ChaiCounterDeck", Vector3(290.0, 1.4, 0.0), Vector3(124.0, 3.0, 3.2), Color(0.24, 0.18, 0.14), "chai_counter.glb", true)
	GrayboxStageFactory.add_checkpoint(self, "CP_03A", 3, Vector3(234.0, 3.1, 0.0))
	GrayboxStageFactory.add_steam_and_valve(self, Vector3(256.0, 4.2, 0.0), Vector3(252.0, 3.9, -0.5), false)
	GrayboxStageFactory.add_crawlspace(self, "CrackedKulhadAlcove", 268.0, 2.9, 3.6, 0.72, 1.5, Color(0.61, 0.33, 0.21), "s03_cracked_giant_kulhad_alcove.glb")
	GrayboxStageFactory.add_crawlspace(self, "StackedSteelTumblers", 286.0, 2.9, 3.4, 0.74, 1.7, Color(0.52, 0.56, 0.60), "s03_stacked_steel_tumblers.glb")
	GrayboxStageFactory.add_checkpoint(self, "CP_03B", 3, Vector3(292.0, 3.1, 0.0))
	var giant := GIANT_SCENE.instantiate() as GiantBrain
	giant.name = "ChaiStallGiant"
	giant.position = Vector3(296.0, 1.0, -5.5)
	giant.sweep_span_x = 18.0
	add_child(giant)
	GrayboxStageFactory.add_push_crate(self, "AluminumKettleProp", Vector3(316.0, 3.45, 0.0), 310.0, 332.0)
	GrayboxStageFactory.add_steam_and_valve(self, Vector3(336.0, 4.2, 0.0), Vector3(332.0, 4.5, -0.5), true)
	GrayboxStageFactory.add_exit_portal(self, 3, Vector3(348.0, 4.3, 0.0))
	return Vector3(232.0, 3.1, 0.0)

func _build_stage_04() -> Vector3:
	# Stage 04: The Halwai & Spice Lane (X = 350 -> 470, swaying spice sacks + AlleyCat + kadhai pit + brass thali ramp)
	GrayboxStageFactory.add_backdrop_walls(self, 344.0, 474.0, 2.0, Color(0.36, 0.24, 0.16))
	GrayboxStageFactory.add_solid_box(self, "SpiceEntryFloor", Vector3(368.0, 1.4, 0.0), Vector3(38.0, 3.0, 3.2), Color(0.24, 0.19, 0.16), "s04_halwai_marble_slab.glb", true)
	GrayboxStageFactory.add_checkpoint(self, "CP_04A", 4, Vector3(354.0, 3.1, 0.0))

	# Swaying Hanging Spice Sacks over gutter pit
	GrayboxStageFactory.add_kill_pit(self, "SpicePit", Vector3(400.0, 0.6, 0.0), Vector3(26.0, 0.8, 3.2), &"kadhai_pit")
	for i in range(4):
		var sack := SwayingPlatform.new()
		sack.name = "HangingSpiceSack_%02d" % i
		sack.position = Vector3(391.0 + i * 5.8, 2.8, 0.0)
		sack.sway_axis = Vector3(0.55, 0.12, 0.0)
		sack.phase_offset = float(i) * 1.1
		var col := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(2.4, 0.8, 2.0)
		col.shape = box
		sack.add_child(col)
		GrayboxStageFactory.add_decor_box(sack, "SackVisual", Vector3.ZERO, Vector3(2.4, 0.8, 2.0), Color(0.64, 0.45, 0.18), "s04_hanging_spice_sacks.glb")
		add_child(sack)

	GrayboxStageFactory.add_solid_box(self, "SpiceLaneMain", Vector3(441.5, 1.4, 0.0), Vector3(57.0, 3.0, 3.2), Color(0.24, 0.19, 0.16), "s04_halwai_marble_slab.glb", true)
	GrayboxStageFactory.add_checkpoint(self, "CP_04B", 4, Vector3(416.0, 3.1, 0.0))
	GrayboxStageFactory.add_crawlspace(self, "GlassCandyJarsCover", 430.0, 2.9, 3.6, 0.72, 1.5, Color(0.45, 0.56, 0.52), "s04_glass_candy_jars.glb")
	var cat := AlleyCat.new()
	cat.name = "AlleyCat_04"
	cat.position = Vector3(436.0, 5.4, 0.0)
	GrayboxStageFactory.add_decor_box(cat, "CatVisual", Vector3.ZERO, Vector3(1.4, 0.7, 0.6), Color(0.18, 0.19, 0.22), "cat.glb")
	add_child(cat)
	GrayboxStageFactory.add_push_crate(self, "BrassThaliStack", Vector3(452.0, 3.45, 0.0), 446.0, 462.0)
	GrayboxStageFactory.add_exit_portal(self, 4, Vector3(468.0, 4.3, 0.0))
	return Vector3(352.0, 3.1, 0.0)

func _build_stage_05() -> Vector3:
	# Stage 05: The Tailor's Cloth Gully (X = 470 -> 590, hanging saris + PigeonFlock alarm + DogStalker + cloth bolts)
	GrayboxStageFactory.add_backdrop_walls(self, 464.0, 594.0, 0.0, Color(0.28, 0.18, 0.22))
	GrayboxStageFactory.add_solid_box(self, "TailorGullyFloor", Vector3(530.0, -1.5, 0.0), Vector3(124.0, 3.0, 3.4), Color(0.14, 0.17, 0.22), "wet_cob.glb", true)
	GrayboxStageFactory.add_checkpoint(self, "CP_05A", 5, Vector3(474.0, 0.2, 0.0))
	GrayboxStageFactory.add_crawlspace(self, "HangingSariCover_01", 494.0, 0.0, 4.8, 0.74, 2.2, Color(0.44, 0.15, 0.18), "s05_hanging_sari_curtains.glb")

	# Roosting PigeonFlock acoustic alarm beam
	var pigeons := PigeonFlock.new()
	pigeons.name = "PigeonFlock_05"
	pigeons.position = Vector3(514.0, 1.0, 0.0)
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
	GrayboxStageFactory.add_crawlspace(self, "IronPressingTable", 558.0, 0.0, 4.0, 0.74, 1.0, Color(0.32, 0.24, 0.18), "s05_iron_pressing_table.glb")
	GrayboxStageFactory.add_solid_box(self, "ClothBoltSteps", Vector3(578.0, 0.65, 0.0), Vector3(4.5, 1.3, 2.4), Color(0.38, 0.18, 0.22), "s05_stacked_cloth_bolts.glb")
	GrayboxStageFactory.add_exit_portal(self, 5, Vector3(588.0, 1.6, 0.0))
	return Vector3(472.0, 0.2, 0.0)

func _build_stage_06() -> Vector3:
	# Stage 06: The Tangled Wire Ascent (X = 590 -> 710, bicycle ladder + overhead catenary cables + CrowSentry + RatSwarm balcony)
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
	GrayboxStageFactory.add_crawlspace(self, "RainwaterTroughCover", 678.0, 3.6, 3.6, 0.72, 1.1, Color(0.32, 0.36, 0.40), "s06_rainwater_trough_cover.glb")
	GrayboxStageFactory.add_exit_portal(self, 6, Vector3(706.0, 5.0, 0.0))
	return Vector3(592.0, 0.2, 0.0)

func _build_stage_07() -> Vector3:
	# Stage 07: The Bandar Rooftops (X = 710 -> 830, wind gusts + Sintex water tank shelters + RooftopBandar + exit chute)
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

	GrayboxStageFactory.add_crawlspace(self, "BlackSintexWaterTank", 734.0, 3.8, 4.2, 0.76, 2.6, Color(0.11, 0.13, 0.16), "s07_black_sintex_water_tank.glb")
	GrayboxStageFactory.add_crawlspace(self, "BrickChimneyShelter", 760.0, 3.8, 3.4, 0.76, 2.2, Color(0.38, 0.22, 0.18), "s07_brick_chimney_stack.glb")
	GrayboxStageFactory.add_climbable(self, "ClotheslineSpan", Vector3(780.0, 4.6, 0.0), Vector3(9.0, 1.2, 1.2), "Cross Clothesline", "s07_swaying_clothesline_span.glb")
	GrayboxStageFactory.add_checkpoint(self, "CP_07B", 7, Vector3(788.0, 4.0, 0.0))

	var bandar := RooftopBandar.new()
	bandar.name = "RooftopBandar_07"
	bandar.position = Vector3(804.0, 4.3, 0.0)
	GrayboxStageFactory.add_decor_box(bandar, "BandarVisual", Vector3.ZERO, Vector3(1.2, 1.1, 0.9), Color(0.36, 0.28, 0.22), "monkey.glb")
	add_child(bandar)
	GrayboxStageFactory.add_crawlspace(self, "BambooCharpaiCover", 814.0, 3.8, 3.6, 0.74, 0.55, Color(0.42, 0.32, 0.22), "s07_bamboo_charpai_bed.glb")
	GrayboxStageFactory.add_exit_portal(self, 7, Vector3(828.0, 5.2, 0.0))
	return Vector3(712.0, 4.0, 0.0)

func _build_stage_08() -> Vector3:
	# Stage 08: The Flooded Storm Nala (X = 830 -> 950, floating tea crates/drums + iron rungs + culvert exit)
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
	GrayboxStageFactory.add_climbable(self, "CulvertExitLadder", Vector3(944.0, 2.2, 0.0), Vector3(1.2, 4.6, 1.2), "Climb Out", "s08_culvert_exit_grate_ladder.glb")
	GrayboxStageFactory.add_exit_portal(self, 8, Vector3(948.0, 2.5, 0.0))
	return Vector3(832.0, 0.2, 0.0)

func _build_stage_09() -> Vector3:
	# Stage 09: The Raddi Press & Giant Sweeper (X = 950 -> 1070, newspaper towers + pallet hollows + brass lota decoy + GiantSweeper)
	GrayboxStageFactory.add_backdrop_walls(self, 944.0, 1074.0, 0.0, Color(0.32, 0.30, 0.26))
	GrayboxStageFactory.add_solid_box(self, "RaddiFloor", Vector3(1010.0, -1.5, 0.0), Vector3(124.0, 3.0, 3.4), Color(0.18, 0.19, 0.22), "wet_cob.glb", true)
	GrayboxStageFactory.add_checkpoint(self, "CP_09A", 9, Vector3(954.0, 0.2, 0.0))
	GrayboxStageFactory.add_crawlspace(self, "PalletHollow_01", 974.0, 0.0, 3.8, 0.72, 1.2, Color(0.38, 0.29, 0.20), "s09_wooden_pallet_hollow.glb")
	GrayboxStageFactory.add_crawlspace(self, "HandcartThela", 996.0, 0.0, 4.4, 0.74, 1.4, Color(0.34, 0.24, 0.18), "s09_handcart_thela.glb")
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
	sweeper.position = Vector3(1030.0, 0.0, -4.5)
	sweeper.sweep_span_x = 22.0
	add_child(sweeper)
	GrayboxStageFactory.add_crawlspace(self, "PalletHollow_02", 1044.0, 0.0, 3.8, 0.72, 1.2, Color(0.38, 0.29, 0.20), "s09_wooden_pallet_hollow.glb")
	GrayboxStageFactory.add_exit_portal(self, 9, Vector3(1068.0, 1.5, 0.0))
	return Vector3(952.0, 0.2, 0.0)

func _build_stage_10() -> Vector3:
	# Stage 10: The Haveli Courtyard & Escape (X = 1070 -> 1200, GiantColossus + DogStalker chase + tin barrier + Haveli drainpipe climb)
	GrayboxStageFactory.add_backdrop_walls(self, 1064.0, 1204.0, 0.0, Color(0.34, 0.22, 0.19))
	GrayboxStageFactory.add_solid_box(self, "CourtyardFlagstones", Vector3(1135.0, -1.5, 0.0), Vector3(134.0, 3.0, 3.8), Color(0.14, 0.17, 0.22), "s10_flooded_courtyard_flagstones.glb", true)
	GrayboxStageFactory.add_checkpoint(self, "CP_10A", 10, Vector3(1074.0, 0.2, 0.0))
	GrayboxStageFactory.add_crawlspace(self, "OverturnedMetalTub", 1094.0, 0.0, 3.6, 0.72, 1.2, Color(0.34, 0.38, 0.42), "s10_overturned_metal_tub.glb")

	var colossus := GIANT_SCENE.instantiate() as GiantBrain
	colossus.name = "GiantColossus_10"
	colossus.position = Vector3(1112.0, 0.0, -6.5)
	colossus.sweep_span_x = 24.0
	add_child(colossus)

	GrayboxStageFactory.add_checkpoint(self, "CP_10B", 10, Vector3(1130.0, 0.2, 0.0))
	var dog := DOG_SCENE.instantiate() as DogStalker
	dog.name = "DogStalker_10"
	dog.position = Vector3(1124.0, 0.0, 0.0)
	dog.start_sleeping = false
	dog.patrol_min_x = 1120.0
	dog.patrol_max_x = 1184.0
	add_child(dog)

	# Sprint-jump hurdle + Tin sheet chase crawl barrier + Haveli iron grate escape + Final Drainpipe Climb
	GrayboxStageFactory.add_solid_box(self, "KulhadShardBarrier", Vector3(1148.0, 0.35, 0.0), Vector3(1.6, 0.7, 2.4), Color(0.58, 0.30, 0.20), "s10_kulhad_shard_barrier.glb")
	GrayboxStageFactory.add_crawlspace(self, "TinSheetBarrier", 1164.0, 0.0, 4.4, 0.72, 1.6, Color(0.35, 0.39, 0.42), "s10_tin_sheet_barrier.glb")
	GrayboxStageFactory.add_crawlspace(self, "HaveliIronGrateEscape", 1184.0, 0.0, 2.4, 0.70, 3.6, Color(0.20, 0.22, 0.25), "s10_haveli_iron_grate_escape.glb")
	GrayboxStageFactory.add_climbable(self, "HaveliDrainpipe", Vector3(1194.0, 3.5, 0.0), Vector3(1.2, 7.2, 1.4), "Climb Drainpipe", "s10_haveli_drainpipe.glb")
	GrayboxStageFactory.add_exit_portal(self, 10, Vector3(1196.0, 6.2, 0.0))
	return Vector3(1072.0, 0.2, 0.0)
