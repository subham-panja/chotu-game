extends Node
## GullyAudioManager Autoload — Silent Integration Stub + Complete Master SFX Catalog.
## Per production direction, ALL runtime audio playback and procedural synthesis are
## completely disabled (AUDIO_ENABLED = false) until final authored .wav/.ogg assets
## are generated from docs/chotu_sound_design_gemini_studio_sfx_prompts.md and stitched in.

const AUDIO_ENABLED := false
const AUDIO_ROOT := "res://game/assets/audio/"

## Complete Master Audio Asset Registry — every gameplay sound event mapped to its
## exact future file path, mixer bus, target dB, pitch variance, and spatial defaults.
const SFX_CATALOG: Dictionary = {
	# -------------------------------------------------------------------------
	# PART A — Global Chotu Character Foley & Actions
	# -------------------------------------------------------------------------
	"sfx_chotu_step_wet_cobble_walk": {
		"paths": [
			"foley/chotu/sfx_chotu_step_wet_cobble_walk_01.wav",
			"foley/chotu/sfx_chotu_step_wet_cobble_walk_02.wav",
			"foley/chotu/sfx_chotu_step_wet_cobble_walk_03.wav",
			"foley/chotu/sfx_chotu_step_wet_cobble_walk_04.wav",
		],
		"bus": "Foley_Player", "db": -10.0, "pitch_min": 0.92, "pitch_max": 1.08,
	},
	"sfx_chotu_step_wet_cobble_crouch": {
		"paths": [
			"foley/chotu/sfx_chotu_step_wet_cobble_crouch_01.wav",
			"foley/chotu/sfx_chotu_step_wet_cobble_crouch_02.wav",
			"foley/chotu/sfx_chotu_step_wet_cobble_crouch_03.wav",
		],
		"bus": "Foley_Player", "db": -18.0, "pitch_min": 0.95, "pitch_max": 1.05,
	},
	"sfx_chotu_step_wet_cobble_sprint": {
		"paths": [
			"foley/chotu/sfx_chotu_step_wet_cobble_sprint_01.wav",
			"foley/chotu/sfx_chotu_step_wet_cobble_sprint_02.wav",
			"foley/chotu/sfx_chotu_step_wet_cobble_sprint_03.wav",
			"foley/chotu/sfx_chotu_step_wet_cobble_sprint_04.wav",
		],
		"bus": "Foley_Player", "db": -5.0, "pitch_min": 0.90, "pitch_max": 1.12,
	},
	"sfx_chotu_step_mossy_stone": {
		"paths": [
			"foley/chotu/sfx_chotu_step_mossy_stone_01.wav",
			"foley/chotu/sfx_chotu_step_mossy_stone_02.wav",
			"foley/chotu/sfx_chotu_step_mossy_stone_03.wav",
		],
		"bus": "Foley_Player", "db": -11.0, "pitch_min": 0.92, "pitch_max": 1.08,
	},
	"sfx_puddle_splash_step_walk": {
		"paths": [
			"foley/chotu/sfx_puddle_splash_step_walk_01.wav",
			"foley/chotu/sfx_puddle_splash_step_walk_02.wav",
			"foley/chotu/sfx_puddle_splash_step_walk_03.wav",
		],
		"bus": "Foley_Player", "db": -6.0, "pitch_min": 0.92, "pitch_max": 1.08,
	},
	"sfx_puddle_splash_step_sprint": {
		"paths": [
			"foley/chotu/sfx_puddle_splash_step_sprint_01.wav",
			"foley/chotu/sfx_puddle_splash_step_sprint_02.wav",
			"foley/chotu/sfx_puddle_splash_step_sprint_03.wav",
		],
		"bus": "Foley_Player", "db": -2.0, "pitch_min": 0.90, "pitch_max": 1.10,
	},
	"sfx_chotu_jump_takeoff": {
		"paths": [
			"foley/chotu/sfx_chotu_jump_takeoff_01.wav",
			"foley/chotu/sfx_chotu_jump_takeoff_02.wav",
		],
		"bus": "Foley_Player", "db": -9.0, "pitch_min": 0.95, "pitch_max": 1.06,
	},
	"sfx_chotu_land_wet_stone": {
		"paths": [
			"foley/chotu/sfx_chotu_land_wet_stone_01.wav",
			"foley/chotu/sfx_chotu_land_wet_stone_02.wav",
			"foley/chotu/sfx_chotu_land_wet_stone_03.wav",
		],
		"bus": "Foley_Player", "db": -6.0, "pitch_min": 0.92, "pitch_max": 1.08,
	},
	"sfx_chotu_ledge_grab_hoist": {
		"paths": ["foley/chotu/sfx_chotu_ledge_grab_hoist.wav"],
		"bus": "Foley_Player", "db": -8.0, "pitch_min": 0.96, "pitch_max": 1.04,
	},
	"sfx_chotu_ledge_climb_down": {
		"paths": ["foley/chotu/sfx_chotu_ledge_climb_down.wav"],
		"bus": "Foley_Player", "db": -9.0, "pitch_min": 0.95, "pitch_max": 1.05,
	},
	"sfx_chotu_stair_climb_step": {
		"paths": [
			"foley/chotu/sfx_chotu_stair_climb_step_01.wav",
			"foley/chotu/sfx_chotu_stair_climb_step_02.wav",
		],
		"bus": "Foley_Player", "db": -8.0, "pitch_min": 0.94, "pitch_max": 1.06,
	},
	"sfx_chotu_raincoat_rustle": {
		"paths": [
			"foley/chotu/sfx_chotu_raincoat_rustle_01.wav",
			"foley/chotu/sfx_chotu_raincoat_rustle_02.wav",
		],
		"bus": "Foley_Player", "db": -14.0, "pitch_min": 0.94, "pitch_max": 1.06,
	},
	"sfx_chotu_pickup_prop": {
		"paths": ["foley/chotu/sfx_chotu_pickup_prop.wav"],
		"bus": "Foley_Player", "db": -9.0, "pitch_min": 0.94, "pitch_max": 1.06,
	},
	"sfx_chotu_pickup_heavy_block": {
		"paths": ["foley/chotu/sfx_chotu_pickup_heavy_block.wav"],
		"bus": "Foley_Player", "db": -6.0, "pitch_min": 0.95, "pitch_max": 1.04,
	},
	"sfx_chotu_throw_charge_strain": {
		"paths": ["foley/chotu/sfx_chotu_throw_charge_strain.wav"],
		"bus": "Foley_Player", "db": -12.0, "pitch_min": 0.96, "pitch_max": 1.04,
	},
	"sfx_chotu_throw_release_whoosh": {
		"paths": ["foley/chotu/sfx_chotu_throw_release_whoosh.wav"],
		"bus": "Foley_Player", "db": -7.0, "pitch_min": 0.92, "pitch_max": 1.12,
	},
	"sfx_chotu_drag_crate_scrape": {
		"paths": ["foley/chotu/sfx_chotu_drag_crate_scrape.wav"],
		"bus": "Foley_Player", "db": -7.0, "pitch_min": 0.92, "pitch_max": 1.06,
	},
	"sfx_chotu_hide_enter": {
		"paths": ["foley/chotu/sfx_chotu_hide_enter.wav"],
		"bus": "Foley_Player", "db": -8.0, "pitch_min": 0.96, "pitch_max": 1.04,
	},
	"sfx_chotu_hide_exit": {
		"paths": ["foley/chotu/sfx_chotu_hide_exit.wav"],
		"bus": "Foley_Player", "db": -9.0, "pitch_min": 0.96, "pitch_max": 1.04,
	},
	"sfx_chotu_fear_shiver_whimper": {
		"paths": [
			"foley/chotu/sfx_chotu_fear_shiver_whimper_01.wav",
			"foley/chotu/sfx_chotu_fear_shiver_whimper_02.wav",
		],
		"bus": "Foley_Player", "db": -11.0, "pitch_min": 0.95, "pitch_max": 1.05,
	},
	"sfx_player_caught_hurt_oneshot": {
		"paths": ["foley/chotu/sfx_player_caught_hurt_oneshot.wav"],
		"bus": "UI_Diegetic", "db": -1.0, "pitch_min": 1.0, "pitch_max": 1.0,
	},
	"sfx_player_death_collapse_oneshot": {
		"paths": ["foley/chotu/sfx_player_death_collapse_oneshot.wav"],
		"bus": "UI_Diegetic", "db": -2.0, "pitch_min": 1.0, "pitch_max": 1.0,
	},

	# -------------------------------------------------------------------------
	# PART B — Global Weather & Monsoon Ambience
	# -------------------------------------------------------------------------
	"amb_distant_thunder_roll_oneshot": {
		"paths": [
			"ambience/global/amb_distant_thunder_roll_oneshot_01.wav",
			"ambience/global/amb_distant_thunder_roll_oneshot_02.wav",
			"ambience/global/amb_distant_thunder_roll_oneshot_03.wav",
		],
		"bus": "Ambience_Exterior", "db": -3.0, "pitch_min": 0.92, "pitch_max": 1.06,
	},
	"sfx_lightning_flash_crack_oneshot": {
		"paths": ["ambience/global/sfx_lightning_flash_crack_oneshot.wav"],
		"bus": "Ambience_Exterior", "db": -4.0, "pitch_min": 0.95, "pitch_max": 1.05,
	},
	"sfx_thunder_close_boom_oneshot": {
		"paths": [
			"ambience/global/sfx_thunder_close_boom_oneshot_01.wav",
			"ambience/global/sfx_thunder_close_boom_oneshot_02.wav",
		],
		"bus": "Ambience_Exterior", "db": -1.5, "pitch_min": 0.92, "pitch_max": 1.04,
	},

	# -------------------------------------------------------------------------
	# PART C — World Props, Stage Puzzles & Destruction
	# -------------------------------------------------------------------------
	"sfx_s1_jute_sack_rustle_oneshot": {
		"paths": ["foley/stage01/sfx_s1_jute_sack_rustle_oneshot.wav"],
		"bus": "Foley_World", "db": -7.0, "pitch_min": 0.95, "pitch_max": 1.05,
	},
	"sfx_s1_storm_grate_rattle_oneshot": {
		"paths": ["foley/stage01/sfx_s1_storm_grate_rattle_oneshot.wav"],
		"bus": "Foley_World", "db": -8.0, "pitch_min": 0.95, "pitch_max": 1.05,
	},
	"sfx_s1_shutter_creak_oneshot": {
		"paths": [
			"foley/stage01/sfx_s1_shutter_creak_oneshot_01.wav",
			"foley/stage01/sfx_s1_shutter_creak_oneshot_02.wav",
		],
		"bus": "Foley_World", "db": -8.0, "pitch_min": 0.92, "pitch_max": 1.08,
	},
	"sfx_s1_story_diya_clue_chime": {
		"paths": ["foley/stage01/sfx_s1_story_diya_clue_chime.wav"],
		"bus": "UI_Diegetic", "db": -12.0, "pitch_min": 1.0, "pitch_max": 1.0,
	},
	"sfx_s1_drainpipe_drip_ping": {
		"paths": [
			"foley/stage01/sfx_s1_drainpipe_drip_ping_01.wav",
			"foley/stage01/sfx_s1_drainpipe_drip_ping_02.wav",
			"foley/stage01/sfx_s1_drainpipe_drip_ping_03.wav",
		],
		"bus": "Foley_World", "db": -11.0, "pitch_min": 0.90, "pitch_max": 1.14,
	},
	"sfx_s2_rickshaw_frame_creak_oneshot": {
		"paths": ["foley/stage02/sfx_s2_rickshaw_frame_creak_oneshot.wav"],
		"bus": "Foley_World", "db": -9.0, "pitch_min": 0.94, "pitch_max": 1.06,
	},
	"sfx_s2_tin_can_clatter_oneshot": {
		"paths": ["foley/stage02/sfx_s2_tin_can_clatter_oneshot.wav"],
		"bus": "Foley_World", "db": -4.0, "pitch_min": 0.90, "pitch_max": 1.12,
	},
	"sfx_s2_meter_box_spark_oneshot": {
		"paths": ["foley/stage02/sfx_s2_meter_box_spark_oneshot.wav"],
		"bus": "Foley_World", "db": -10.0, "pitch_min": 0.92, "pitch_max": 1.10,
	},
	"sfx_s2_meter_box_smash_explosion": {
		"paths": ["foley/stage02/sfx_s2_meter_box_smash_explosion.wav"],
		"bus": "Foley_World", "db": -1.5, "pitch_min": 0.96, "pitch_max": 1.04,
	},
	"sfx_s2_heavy_block_thud": {
		"paths": ["foley/stage02/sfx_s2_heavy_block_thud.wav"],
		"bus": "Foley_World", "db": -3.0, "pitch_min": 0.92, "pitch_max": 1.06,
	},
	"sfx_s2_valve_wheel_turn_oneshot": {
		"paths": ["foley/stage03/sfx_s3_valve_wheel_turn_oneshot.wav"],
		"bus": "Foley_World", "db": -5.0, "pitch_min": 0.95, "pitch_max": 1.05,
	},
	"sfx_s3_steam_jet_hiss_shutdown": {
		"paths": ["foley/stage03/sfx_s3_steam_jet_hiss_shutdown.wav"],
		"bus": "Foley_World", "db": -4.0, "pitch_min": 0.96, "pitch_max": 1.04,
	},
	"sfx_s2_kulhad_clink_oneshot": {
		"paths": ["foley/stage02/sfx_s2_kulhad_clink_oneshot.wav"],
		"bus": "Foley_World", "db": -7.0, "pitch_min": 0.92, "pitch_max": 1.08,
	},
	"sfx_brick_impact_stone": {
		"paths": [
			"foley/global/sfx_brick_impact_stone_01.wav",
			"foley/global/sfx_brick_impact_stone_02.wav",
		],
		"bus": "Foley_World", "db": -5.0, "pitch_min": 0.92, "pitch_max": 1.08,
	},
	"sfx_wall_smash_collapse": {
		"paths": ["foley/global/sfx_wall_smash_collapse.wav"],
		"bus": "Foley_World", "db": 0.0, "pitch_min": 0.94, "pitch_max": 1.04,
	},

	# -------------------------------------------------------------------------
	# PART D — All Enemies (Rats, Dog, Giant Colossus, Cat, Bandar, Crow, Pigeon)
	# -------------------------------------------------------------------------
	"sfx_s1_distant_dog_bark_foreshadow": {
		"paths": ["enemies/foreshadow/sfx_s1_distant_dog_bark_foreshadow.wav"],
		"bus": "Enemies", "db": -10.0, "pitch_min": 0.96, "pitch_max": 1.04,
	},
	"sfx_rat_swarm_hiss_surge_oneshot": {
		"paths": ["enemies/rats/sfx_rat_swarm_hiss_surge_oneshot.wav"],
		"bus": "Enemies", "db": -2.0, "pitch_min": 0.95, "pitch_max": 1.08,
	},
	"sfx_rat_swarm_stampede_pass": {
		"paths": ["enemies/rats/sfx_rat_swarm_stampede_pass.wav"],
		"bus": "Enemies", "db": -3.0, "pitch_min": 0.94, "pitch_max": 1.06,
	},
	"sfx_rat_swarm_scatter_oneshot": {
		"paths": ["enemies/rats/sfx_rat_swarm_scatter_oneshot.wav"],
		"bus": "Enemies", "db": -3.0, "pitch_min": 0.94, "pitch_max": 1.08,
	},
	"sfx_dog_stalker_growl_alert_oneshot": {
		"paths": ["enemies/dog/sfx_dog_stalker_growl_alert_oneshot.wav"],
		"bus": "Enemies", "db": -4.0, "pitch_min": 0.94, "pitch_max": 1.04,
	},
	"sfx_dog_stalker_bark_aggro_oneshot": {
		"paths": ["enemies/dog/sfx_dog_stalker_bark_aggro_oneshot.wav"],
		"bus": "Enemies", "db": -2.0, "pitch_min": 0.92, "pitch_max": 1.08,
	},
	"sfx_dog_stalker_paw_steps": {
		"paths": [
			"enemies/dog/sfx_dog_stalker_paw_steps_01.wav",
			"enemies/dog/sfx_dog_stalker_paw_steps_02.wav",
			"enemies/dog/sfx_dog_stalker_paw_steps_03.wav",
		],
		"bus": "Enemies", "db": -8.0, "pitch_min": 0.90, "pitch_max": 1.10,
	},
	"sfx_giant_emerge_horror_horn": {
		"paths": ["enemies/giant/sfx_giant_emerge_horror_horn.wav"],
		"bus": "Enemies", "db": -1.0, "pitch_min": 0.96, "pitch_max": 1.03,
	},
	"sfx_giant_heavy_footstep": {
		"paths": [
			"enemies/giant/sfx_giant_heavy_footstep_01.wav",
			"enemies/giant/sfx_giant_heavy_footstep_02.wav",
			"enemies/giant/sfx_giant_heavy_footstep_03.wav",
		],
		"bus": "Enemies", "db": -2.0, "pitch_min": 0.90, "pitch_max": 1.05,
	},
	"sfx_giant_roar_hunt": {
		"paths": ["enemies/giant/sfx_giant_roar_hunt.wav"],
		"bus": "Enemies", "db": -1.5, "pitch_min": 0.94, "pitch_max": 1.04,
	},
	"sfx_alley_cat_hiss_telegraph": {
		"paths": ["enemies/cat/sfx_alley_cat_hiss_telegraph.wav"],
		"bus": "Enemies", "db": -4.0, "pitch_min": 0.94, "pitch_max": 1.08,
	},
	"sfx_alley_cat_pounce_attack": {
		"paths": ["enemies/cat/sfx_alley_cat_pounce_attack.wav"],
		"bus": "Enemies", "db": -3.0, "pitch_min": 0.95, "pitch_max": 1.06,
	},
	"sfx_bandar_screech_alert": {
		"paths": ["enemies/bandar/sfx_bandar_screech_alert.wav"],
		"bus": "Enemies", "db": -3.0, "pitch_min": 0.92, "pitch_max": 1.08,
	},
	"sfx_bandar_debris_throw": {
		"paths": ["enemies/bandar/sfx_bandar_debris_throw.wav"],
		"bus": "Enemies", "db": -5.0, "pitch_min": 0.94, "pitch_max": 1.06,
	},
	"sfx_crow_sentry_caw_alarm": {
		"paths": ["enemies/crow/sfx_crow_sentry_caw_alarm.wav"],
		"bus": "Enemies", "db": -3.0, "pitch_min": 0.92, "pitch_max": 1.08,
	},
	"sfx_pigeon_flock_wing_burst": {
		"paths": ["enemies/pigeon/sfx_pigeon_flock_wing_burst.wav"],
		"bus": "Foley_World", "db": -5.0, "pitch_min": 0.94, "pitch_max": 1.06,
	},

	# -------------------------------------------------------------------------
	# PART E — UI & Diegetic Cues
	# -------------------------------------------------------------------------
	"sfx_ui_checkpoint_ember_oneshot": {
		"paths": ["ui/sfx_ui_checkpoint_ember_oneshot.wav"],
		"bus": "UI_Diegetic", "db": -10.0, "pitch_min": 1.0, "pitch_max": 1.0,
	},
	"sfx_ui_menu_hover_oneshot": {
		"paths": ["ui/sfx_ui_menu_hover_oneshot.wav"],
		"bus": "UI_Diegetic", "db": -14.0, "pitch_min": 0.98, "pitch_max": 1.02,
	},
	"sfx_ui_menu_select_oneshot": {
		"paths": ["ui/sfx_ui_menu_select_oneshot.wav"],
		"bus": "UI_Diegetic", "db": -9.0, "pitch_min": 1.0, "pitch_max": 1.0,
	},
	"sfx_ui_pause_open_close_oneshot": {
		"paths": ["ui/sfx_ui_pause_open_close_oneshot.wav"],
		"bus": "UI_Diegetic", "db": -12.0, "pitch_min": 1.0, "pitch_max": 1.0,
	},
}

const ADAPTIVE_STEM_PATHS: Array[String] = [
	"music/adaptive_act1/mus_act1_stem01_tanpura_drone_loop.ogg",
	"music/adaptive_act1/mus_act1_stem02_bansuri_motif_loop.ogg",
	"music/adaptive_act1/mus_act1_stem03_sarangi_dissonance_loop.ogg",
	"music/adaptive_act1/mus_act1_stem04_dholak_heartbeat_loop.ogg",
	"music/adaptive_act1/mus_giant_dread_horror_drone_loop.ogg",
]

func _ready() -> void:
	# All audio playback is intentionally disabled until user-generated audio files are stitched in.
	pass

func play_sfx(_event_id: String, _world_pos: Vector3 = Vector3.ZERO, _spatial: bool = false, _max_distance: float = 12.0) -> void:
	if not AUDIO_ENABLED:
		return

func play_ui(_event_id: String) -> void:
	if not AUDIO_ENABLED:
		return

func set_crawlspace_muffle(_enabled: bool) -> void:
	if not AUDIO_ENABLED:
		return

func set_tension(_tension: float) -> void:
	if not AUDIO_ENABLED:
		return

func set_giant_dread(_intensity: float) -> void:
	if not AUDIO_ENABLED:
		return
