class_name StageRunner
extends Node3D
## Master Stage Controller attached to every Act I Stage (Stages 01-10 + Mechanics Gym).
## Spawns exact graybox level geometry, Chotu, CameraDirector, HUD Post-Process, AI threats, and triggers.

@export_range(0, 10) var stage_id: int = 1

const CHOTU_SCENE := preload("res://game/entities/chotu.tscn")
const DOG_SCENE := preload("res://game/entities/dog_stalker.tscn")
const CROW_SCENE := preload("res://game/entities/crow_sentry.tscn")
const RAT_SCENE := preload("res://game/entities/rat_swarm.tscn")
const GIANT_SCENE := preload("res://game/entities/giant_colossus.tscn")

func _ready() -> void:
	GrayboxStageFactory.setup_monsoon_environment(self)

	var spawn_pos := _build_stage_layout(stage_id)

	var chotu := CHOTU_SCENE.instantiate() as ChotuController25D
	chotu.name = "Chotu"
	chotu.position = spawn_pos
	add_child(chotu)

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
		hud.show_stage_title("Mechanics Gym — Graybox Sandbox")
	else:
		var info := StageProgressManager.get_stage_info(stage_id)
		hud.show_stage_title("Stage %02d — %s" % [stage_id, String(info["name"])])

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
	GrayboxStageFactory.add_solid_box(self, "GymFloor", Vector3(25.0, -1.5, 0.0), Vector3(60.0, 3.0, 4.0), Color(0.14, 0.17, 0.22), "", true)
	GrayboxStageFactory.add_backdrop_walls(self, -4.0, 54.0, 0.0, Color(0.24, 0.18, 0.16))
	GrayboxStageFactory.add_puddle(self, "GymPuddle", 8.0, 0.0, 3.5)
	GrayboxStageFactory.add_crawlspace(self, "GymCrawl", 16.0, 0.0, 4.5, 0.72, 1.4, Color(0.18, 0.31, 0.32), "collapse_pan_gate.glb")
	GrayboxStageFactory.add_push_crate(self, "GymCrate", Vector3(24.0, 0.55, 0.0), 20.0, 34.0)
	GrayboxStageFactory.add_solid_box(self, "GymLedge", Vector3(36.0, 1.0, 0.0), Vector3(4.0, 2.0, 2.6), Color(0.32, 0.26, 0.23))
	GrayboxStageFactory.add_climbable(self, "GymCable", Vector3(42.0, 2.2, 0.0), Vector3(1.0, 4.4, 1.2), "Climb Cable", "catenary_cable.glb")
	var dog := DOG_SCENE.instantiate() as DogStalker
	dog.position = Vector3(48.0, 0.0, 0.0)
	dog.patrol_min_x = 40.0
	dog.patrol_max_x = 52.0
	add_child(dog)
	return Vector3(1.0, 0.2, 0.0)

func _build_stage_01() -> Vector3:
	# Stage 01: The Flooded Back-Alley (X = 0.0 -> 110.0)
	GrayboxStageFactory.add_backdrop_walls(self, -6.0, 114.0, 0.0, Color(0.32, 0.21, 0.17))
	GrayboxStageFactory.add_solid_box(self, "LeftStormGrate", Vector3(-2.5, 2.0, 0.0), Vector3(1.0, 4.0, 2.4), Color(0.22, 0.24, 0.27), "arched_drainage.glb")
	GrayboxStageFactory.add_decor_box(self, "JuteSacks_Spawn", Vector3(0.0, 0.55, -0.7), Vector3(1.6, 1.1, 1.0), Color(0.48, 0.37, 0.24), "jute_sacks.glb")

	# WalkFloor_01A (-2..14.5) + GutterGap_01 (14.5..16.7) + WalkFloor_01B (16.7..110.0)
	GrayboxStageFactory.add_solid_box(self, "WalkFloor_01A", Vector3(6.25, -1.5, 0.0), Vector3(16.5, 3.0, 3.2), Color(0.14, 0.17, 0.22), "wet_cob.glb", true)
	GrayboxStageFactory.add_kill_pit(self, "GutterGap_01", Vector3(15.6, -0.85, 0.0), Vector3(2.2, 0.8, 3.0), &"gutter_fall")
	GrayboxStageFactory.add_solid_box(self, "WalkFloor_01B", Vector3(63.35, -1.5, 0.0), Vector3(93.3, 3.0, 3.2), Color(0.14, 0.17, 0.22), "wet_cob.glb", true)

	# Beat 1.1 Puddle & Checkpoint 01A
	GrayboxStageFactory.add_checkpoint(self, "CP_01A", 1, Vector3(2.0, 0.2, 0.0))
	GrayboxStageFactory.add_puddle(self, "PuddleZone_01", 11.6, 0.0, 3.2)

	# Beat 1.2 Fallen Teal Shutter Crawlspace + Extinguished Clay Diya Lore Clue
	GrayboxStageFactory.add_crawlspace(self, "FallenShutter_Gate", 32.0, 0.0, 5.2, 0.72, 1.5, Color(0.17, 0.30, 0.31), "collapse_pan_gate.glb", "sfx_s1_shutter_creak_oneshot")
	GrayboxStageFactory.add_decor_box(self, "StoryClue_ClayDiya", Vector3(33.5, 0.14, -0.5), Vector3(0.35, 0.22, 0.35), Color(0.62, 0.34, 0.22), "clay_diya.glb")
	GrayboxStageFactory.add_decor_box(self, "ShutteredPaanStall", Vector3(43.0, 1.8, -1.9), Vector3(4.2, 3.6, 1.2), Color(0.2, 0.32, 0.33), "shuttered_stall.glb")

	# Beat 1.3 CP_01B + RatDrainArchway + RatSwarm_01 + 7s Storm-Water Flush Controller
	GrayboxStageFactory.add_checkpoint(self, "CP_01B", 1, Vector3(56.0, 0.2, 0.0))
	GrayboxStageFactory.add_decor_box(self, "RatDrainArchway", Vector3(68.0, 2.2, -1.5), Vector3(8.5, 4.4, 1.2), Color(0.28, 0.21, 0.19), "arched_passage.glb")
	var rats := RAT_SCENE.instantiate() as RatSwarm
	rats.name = "RatSwarm_01"
	rats.position = Vector3(68.0, 0.0, 0.0)
	add_child(rats)
	var flush := DrainFlushController.new()
	flush.name = "DrainFlush_01"
	flush.position = Vector3(68.0, 0.05, 0.0)
	add_child(flush)
	flush.rat_swarm_path = flush.get_path_to(rats)

	# Beat 1.4 MossyStoneSteps (Y=0 -> 1.2u -> 0) & Exit Portal to Stage 02
	GrayboxStageFactory.add_solid_box(self, "MossyStep_1", Vector3(92.0, 0.15, 0.0), Vector3(1.5, 0.3, 2.8), Color(0.36, 0.31, 0.26), "stairs.glb")
	GrayboxStageFactory.add_solid_box(self, "MossyStep_2", Vector3(93.5, 0.35, 0.0), Vector3(1.5, 0.7, 2.8), Color(0.36, 0.31, 0.26))
	GrayboxStageFactory.add_solid_box(self, "MossyStep_3", Vector3(95.0, 0.55, 0.0), Vector3(1.5, 1.1, 2.8), Color(0.36, 0.31, 0.26))
	GrayboxStageFactory.add_solid_box(self, "ElevatedLanding_01", Vector3(101.5, 0.6, 0.0), Vector3(11.5, 1.2, 2.8), Color(0.28, 0.25, 0.23))
	GrayboxStageFactory.add_exit_portal(self, 1, Vector3(109.0, 1.5, 0.0))
	return Vector3(0.5, 0.2, 0.0)

func _build_stage_02() -> Vector3:
	# Stage 02: The Auto-Rickshaw Yard & Chai Outskirts (X = 110.0 -> 230.0)
	GrayboxStageFactory.add_backdrop_walls(self, 104.0, 234.0, 0.0, Color(0.26, 0.21, 0.19))
	GrayboxStageFactory.add_solid_box(self, "WalkFloor_02A", Vector3(170.0, -1.5, 0.0), Vector3(132.0, 3.0, 3.6), Color(0.14, 0.17, 0.22), "wet_cob.glb", true)

	# Beat 2A: DelhiAutoRickshaw_01 Crawlspace (CP_02A) + Puddles + TinCanTrap_02
	GrayboxStageFactory.add_crawlspace(self, "DelhiAutoRickshaw_01", 118.0, 0.0, 4.4, 0.76, 1.85, Color(0.12, 0.32, 0.24), "rickshaw.glb", "sfx_s2_rickshaw_frame_creak_oneshot")
	GrayboxStageFactory.add_checkpoint(self, "CP_02A", 2, Vector3(118.0, 0.2, 0.0))
	GrayboxStageFactory.add_puddle(self, "PuddleZone_02A", 132.0, 0.0, 2.8)
	var cans := TinCanTrap.new()
	cans.name = "TinCanTrap_02"
	cans.position = Vector3(138.0, 0.2, 0.0)
	var ccol := CollisionShape3D.new()
	var cbox := BoxShape3D.new()
	cbox.size = Vector3(1.6, 0.5, 1.8)
	ccol.shape = cbox
	cans.add_child(ccol)
	GrayboxStageFactory.add_decor_box(cans, "TinCanMesh", Vector3.ZERO, Vector3(0.7, 0.28, 0.7), Color(0.55, 0.58, 0.62), "tin_cans.glb")
	add_child(cans)
	GrayboxStageFactory.add_puddle(self, "PuddleZone_02B", 143.0, 0.0, 2.6)

	# Beat 2B: Sleeping DogStalker_02 + OverturnedVegCrate + ScrappedRickshaw_02 (CP_02B)
	GrayboxStageFactory.add_decor_box(self, "DogShelterAwning", Vector3(154.0, 2.8, -0.6), Vector3(4.5, 0.22, 2.2), Color(0.32, 0.35, 0.38), "corrogated_tin.glb")
	var dog := DOG_SCENE.instantiate() as DogStalker
	dog.name = "DogStalker_02"
	dog.position = Vector3(154.0, 0.0, 0.0)
	dog.patrol_min_x = 128.0
	dog.patrol_max_x = 205.0
	add_child(dog)

	GrayboxStageFactory.add_crawlspace(self, "OverturnedVegCrate", 165.0, 0.0, 2.4, 0.72, 1.1, Color(0.42, 0.31, 0.21), "overturned_crate.glb")
	GrayboxStageFactory.add_crawlspace(self, "ScrappedRickshaw_02", 178.0, 0.0, 4.2, 0.75, 1.6, Color(0.18, 0.31, 0.25), "rickshaw_scrapped.glb", "sfx_s2_rickshaw_frame_creak_oneshot")
	GrayboxStageFactory.add_checkpoint(self, "CP_02B", 2, Vector3(178.0, 0.2, 0.0))

	# Beat 2C: WoodenChaiBench + RaddiCrate_02 + SteamValve_02 + BoilingPipe + Kulhad Steps Climb
	GrayboxStageFactory.add_crawlspace(self, "WoodenChaiBench", 194.0, 0.0, 3.4, 0.74, 0.45, Color(0.32, 0.22, 0.16), "tea_shop_bench.glb")
	GrayboxStageFactory.add_push_crate(self, "RaddiCrate_02", Vector3(204.0, 0.55, 0.0), 197.0, 217.5)
	GrayboxStageFactory.add_steam_and_valve(self, Vector3(212.0, 1.3, 0.0), Vector3(209.5, 1.65, -0.5), true)
	GrayboxStageFactory.add_decor_box(self, "OutskirtsChaiCounter", Vector3(214.0, 0.9, -1.9), Vector3(5.0, 1.8, 1.2), Color(0.28, 0.22, 0.18), "chai_counter.glb")
	GrayboxStageFactory.add_decor_box(self, "BrassSamovar_02", Vector3(215.5, 2.3, -1.6), Vector3(1.1, 1.5, 1.1), Color(0.68, 0.44, 0.22), "samovar_kettle.glb")

	# KulhadStep_Low (top Y=1.85) -> KulhadPlatform_Exit (top Y=2.90)
	GrayboxStageFactory.add_solid_box(self, "KulhadStep_Low", Vector3(219.5, 0.925, 0.0), Vector3(2.6, 1.85, 2.4), Color(0.62, 0.35, 0.23), "kulhad_step.glb")
	GrayboxStageFactory.add_solid_box(self, "KulhadPlatform_Exit", Vector3(225.5, 1.45, 0.0), Vector3(9.0, 2.90, 2.6), Color(0.58, 0.32, 0.21), "kulhad_platforms.glb")
	GrayboxStageFactory.add_exit_portal(self, 2, Vector3(229.0, 4.2, 0.0))
	return Vector3(111.0, 0.2, 0.0)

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
