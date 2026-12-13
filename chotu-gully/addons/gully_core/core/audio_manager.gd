extends Node
## GullyAudioManager Autoload — Full Production Audio Engine.
## Stitches all 53+ authored .wav/.ogg assets in res://game/assets/audio/ across the
## 8-bus mixer layout (default_bus_layout.tres), with multi-variation pooling, spatial 3D
## emitters, 4-stem adaptive Indian monsoon score, tense breathing layer, lightning/thunder
## synchronization, crawlspace/hiding low-pass muffling, and graceful fallbacks for any
## not-yet-recorded later-stage SFX.

const AUDIO_ENABLED := true
const AUDIO_ROOT := "res://game/assets/audio/"

const POOL_2D_SIZE := 18
const POOL_3D_SIZE := 20

const AMBIENT_RAIN_LOOP_PATH := "ambience/global/amb_monsoon_alley_base_loop.ogg"
const TENSE_BREATH_LOOP_PATH := "foley/chotu/sfx_chotu_breath_tense_loop.ogg"

## Complete Master Audio Asset Registry — every gameplay sound event mapped to its
## exact authored path(s), mixer bus, target dB, pitch variance, and optional fallback.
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
		"bus": "Foley_Player", "db": -16.0, "pitch_min": 0.95, "pitch_max": 1.05,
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
		"bus": "Foley_Player", "db": -2.5, "pitch_min": 0.90, "pitch_max": 1.10,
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
		"fallback": "sfx_chotu_ledge_grab_hoist",
		"bus": "Foley_Player", "db": -9.0, "pitch_min": 0.88, "pitch_max": 0.96,
	},
	"sfx_chotu_stair_climb_step": {
		"paths": [
			"foley/chotu/sfx_chotu_stair_climb_step_01.wav",
			"foley/chotu/sfx_chotu_stair_climb_step_02.wav",
		],
		"fallback": "sfx_chotu_step_mossy_stone",
		"bus": "Foley_Player", "db": -8.0, "pitch_min": 0.94, "pitch_max": 1.06,
	},
	"sfx_chotu_raincoat_rustle": {
		"paths": [
			"foley/chotu/sfx_chotu_raincoat_rustle_01.wav",
			"foley/chotu/sfx_chotu_raincoat_rustle_02.wav",
		],
		"bus": "Foley_Player", "db": -12.0, "pitch_min": 0.94, "pitch_max": 1.06,
	},
	"sfx_chotu_pickup_prop": {
		"paths": ["foley/chotu/sfx_chotu_pickup_prop.wav"],
		"fallback": "sfx_s1_jute_sack_rustle_oneshot",
		"bus": "Foley_Player", "db": -9.0, "pitch_min": 1.04, "pitch_max": 1.14,
	},
	"sfx_chotu_pickup_heavy_block": {
		"paths": ["foley/chotu/sfx_chotu_pickup_heavy_block.wav"],
		"fallback": "sfx_chotu_land_wet_stone",
		"bus": "Foley_Player", "db": -7.0, "pitch_min": 0.78, "pitch_max": 0.86,
	},
	"sfx_chotu_throw_charge_strain": {
		"paths": ["foley/chotu/sfx_chotu_throw_charge_strain.wav"],
		"fallback": "sfx_chotu_raincoat_rustle",
		"bus": "Foley_Player", "db": -12.0, "pitch_min": 0.92, "pitch_max": 1.02,
	},
	"sfx_chotu_throw_release_whoosh": {
		"paths": ["foley/chotu/sfx_chotu_throw_release_whoosh.wav"],
		"fallback": "sfx_chotu_jump_takeoff",
		"bus": "Foley_Player", "db": -7.0, "pitch_min": 1.08, "pitch_max": 1.22,
	},
	"sfx_chotu_drag_crate_scrape": {
		"paths": ["foley/chotu/sfx_chotu_drag_crate_scrape.wav"],
		"fallback": "sfx_s1_shutter_creak_oneshot",
		"bus": "Foley_Player", "db": -9.0, "pitch_min": 0.78, "pitch_max": 0.92,
	},
	"sfx_chotu_hide_enter": {
		"paths": ["foley/chotu/sfx_chotu_hide_enter.wav"],
		"fallback": "sfx_s1_jute_sack_rustle_oneshot",
		"bus": "Foley_Player", "db": -8.0, "pitch_min": 0.92, "pitch_max": 1.00,
	},
	"sfx_chotu_hide_exit": {
		"paths": ["foley/chotu/sfx_chotu_hide_exit.wav"],
		"fallback": "sfx_chotu_raincoat_rustle",
		"bus": "Foley_Player", "db": -9.0, "pitch_min": 1.00, "pitch_max": 1.08,
	},
	"sfx_chotu_fear_shiver_whimper": {
		"paths": [
			"foley/chotu/sfx_chotu_fear_shiver_whimper_01.wav",
			"foley/chotu/sfx_chotu_fear_shiver_whimper_02.wav",
		],
		"fallback": "sfx_chotu_raincoat_rustle",
		"bus": "Foley_Player", "db": -13.0, "pitch_min": 0.95, "pitch_max": 1.05,
	},
	"sfx_player_caught_hurt_oneshot": {
		"paths": ["foley/chotu/sfx_player_caught_hurt_oneshot.wav"],
		"bus": "UI_Diegetic", "db": -1.5, "pitch_min": 0.98, "pitch_max": 1.02,
	},
	"sfx_player_death_collapse_oneshot": {
		"paths": ["foley/chotu/sfx_player_death_collapse_oneshot.wav"],
		"fallback": "sfx_player_caught_hurt_oneshot",
		"bus": "UI_Diegetic", "db": -2.5, "pitch_min": 0.85, "pitch_max": 0.92,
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
		"bus": "Ambience_Exterior", "db": -4.0, "pitch_min": 0.92, "pitch_max": 1.06,
	},
	"sfx_lightning_flash_crack_oneshot": {
		"paths": ["ambience/global/sfx_lightning_flash_crack_oneshot.wav"],
		"bus": "Ambience_Exterior", "db": -5.0, "pitch_min": 0.94, "pitch_max": 1.06,
	},
	"sfx_thunder_close_boom_oneshot": {
		"paths": [
			"ambience/global/sfx_thunder_close_boom_oneshot_01.wav",
			"ambience/global/sfx_thunder_close_boom_oneshot_02.wav",
		],
		"fallback": "amb_distant_thunder_roll_oneshot",
		"bus": "Ambience_Exterior", "db": -2.0, "pitch_min": 0.82, "pitch_max": 0.94,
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
		"bus": "Foley_World", "db": -7.5, "pitch_min": 0.95, "pitch_max": 1.05,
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
		"bus": "UI_Diegetic", "db": -10.0, "pitch_min": 1.0, "pitch_max": 1.0,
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
		"fallback": "sfx_s1_shutter_creak_oneshot",
		"bus": "Foley_World", "db": -9.0, "pitch_min": 0.90, "pitch_max": 1.04,
	},
	"sfx_s2_tin_can_clatter_oneshot": {
		"paths": ["foley/stage02/sfx_s2_tin_can_clatter_oneshot.wav"],
		"fallback": "sfx_s1_storm_grate_rattle_oneshot",
		"bus": "Foley_World", "db": -5.0, "pitch_min": 1.12, "pitch_max": 1.28,
	},
	"sfx_s2_meter_box_spark_oneshot": {
		"paths": ["foley/stage02/sfx_s2_meter_box_spark_oneshot.wav"],
		"fallback": "sfx_lightning_flash_crack_oneshot",
		"bus": "Foley_World", "db": -10.0, "pitch_min": 1.15, "pitch_max": 1.32,
	},
	"sfx_s2_meter_box_smash_explosion": {
		"paths": ["foley/stage02/sfx_s2_meter_box_smash_explosion.wav"],
		"fallback": "sfx_lightning_flash_crack_oneshot",
		"bus": "Foley_World", "db": -2.0, "pitch_min": 0.88, "pitch_max": 0.98,
	},
	"sfx_s2_heavy_block_thud": {
		"paths": ["foley/stage02/sfx_s2_heavy_block_thud.wav"],
		"fallback": "sfx_chotu_land_wet_stone",
		"bus": "Foley_World", "db": -3.0, "pitch_min": 0.68, "pitch_max": 0.78,
	},
	"sfx_s2_valve_wheel_turn_oneshot": {
		"paths": ["foley/stage03/sfx_s3_valve_wheel_turn_oneshot.wav"],
		"fallback": "sfx_s1_shutter_creak_oneshot",
		"bus": "Foley_World", "db": -6.0, "pitch_min": 0.85, "pitch_max": 0.98,
	},
	"sfx_s3_steam_jet_hiss_shutdown": {
		"paths": ["foley/stage03/sfx_s3_steam_jet_hiss_shutdown.wav"],
		"fallback": "sfx_rat_swarm_scatter_oneshot",
		"bus": "Foley_World", "db": -6.0, "pitch_min": 0.75, "pitch_max": 0.85,
	},
	"sfx_s2_kulhad_clink_oneshot": {
		"paths": ["foley/stage02/sfx_s2_kulhad_clink_oneshot.wav"],
		"fallback": "sfx_s1_drainpipe_drip_ping",
		"bus": "Foley_World", "db": -7.0, "pitch_min": 1.05, "pitch_max": 1.18,
	},
	"sfx_brick_impact_stone": {
		"paths": [
			"foley/global/sfx_brick_impact_stone_01.wav",
			"foley/global/sfx_brick_impact_stone_02.wav",
		],
		"fallback": "sfx_chotu_land_wet_stone",
		"bus": "Foley_World", "db": -5.0, "pitch_min": 0.78, "pitch_max": 0.92,
	},
	"sfx_wall_smash_collapse": {
		"paths": ["foley/global/sfx_wall_smash_collapse.wav"],
		"fallback": "amb_distant_thunder_roll_oneshot",
		"bus": "Foley_World", "db": 0.0, "pitch_min": 0.72, "pitch_max": 0.84,
	},

	# -------------------------------------------------------------------------
	# PART D — All Enemies (Rats, Dog, Giant Colossus, Cat, Bandar, Crow, Pigeon)
	# -------------------------------------------------------------------------
	"sfx_s1_distant_dog_bark_foreshadow": {
		"paths": ["enemies/foreshadow/sfx_s1_distant_dog_bark_foreshadow.wav"],
		"bus": "Enemies", "db": -8.0, "pitch_min": 0.96, "pitch_max": 1.04,
	},
	"sfx_rat_swarm_hiss_surge_oneshot": {
		"paths": ["enemies/rats/sfx_rat_swarm_hiss_surge_oneshot.wav"],
		"bus": "Enemies", "db": -2.0, "pitch_min": 0.95, "pitch_max": 1.08,
	},
	"sfx_rat_swarm_stampede_pass": {
		"paths": ["enemies/rats/sfx_rat_swarm_stampede_pass.wav"],
		"fallback": "sfx_rat_swarm_hiss_surge_oneshot",
		"bus": "Enemies", "db": -3.0, "pitch_min": 0.90, "pitch_max": 1.04,
	},
	"sfx_rat_swarm_scatter_oneshot": {
		"paths": ["enemies/rats/sfx_rat_swarm_scatter_oneshot.wav"],
		"bus": "Enemies", "db": -3.0, "pitch_min": 0.94, "pitch_max": 1.08,
	},
	"sfx_dog_stalker_growl_alert_oneshot": {
		"paths": ["enemies/dog/sfx_dog_stalker_growl_alert_oneshot.wav"],
		"fallback": "sfx_s1_distant_dog_bark_foreshadow",
		"bus": "Enemies", "db": -4.0, "pitch_min": 0.78, "pitch_max": 0.88,
	},
	"sfx_dog_stalker_bark_aggro_oneshot": {
		"paths": ["enemies/dog/sfx_dog_stalker_bark_aggro_oneshot.wav"],
		"fallback": "sfx_s1_distant_dog_bark_foreshadow",
		"bus": "Enemies", "db": -2.0, "pitch_min": 0.96, "pitch_max": 1.08,
	},
	"sfx_dog_stalker_paw_steps": {
		"paths": [
			"enemies/dog/sfx_dog_stalker_paw_steps_01.wav",
			"enemies/dog/sfx_dog_stalker_paw_steps_02.wav",
			"enemies/dog/sfx_dog_stalker_paw_steps_03.wav",
		],
		"fallback": "sfx_chotu_step_wet_cobble_sprint",
		"bus": "Enemies", "db": -9.0, "pitch_min": 1.05, "pitch_max": 1.18,
	},
	"sfx_giant_emerge_horror_horn": {
		"paths": ["enemies/giant/sfx_giant_emerge_horror_horn.wav"],
		"fallback": "amb_distant_thunder_roll_oneshot",
		"bus": "Enemies", "db": -1.0, "pitch_min": 0.62, "pitch_max": 0.72,
	},
	"sfx_giant_heavy_footstep": {
		"paths": [
			"enemies/giant/sfx_giant_heavy_footstep_01.wav",
			"enemies/giant/sfx_giant_heavy_footstep_02.wav",
			"enemies/giant/sfx_giant_heavy_footstep_03.wav",
		],
		"fallback": "sfx_chotu_land_wet_stone",
		"bus": "Enemies", "db": -1.5, "pitch_min": 0.52, "pitch_max": 0.62,
	},
	"sfx_giant_roar_hunt": {
		"paths": ["enemies/giant/sfx_giant_roar_hunt.wav"],
		"fallback": "amb_distant_thunder_roll_oneshot",
		"bus": "Enemies", "db": -1.0, "pitch_min": 0.66, "pitch_max": 0.76,
	},
	"sfx_alley_cat_hiss_telegraph": {
		"paths": ["enemies/cat/sfx_alley_cat_hiss_telegraph.wav"],
		"fallback": "sfx_rat_swarm_hiss_surge_oneshot",
		"bus": "Enemies", "db": -4.0, "pitch_min": 1.18, "pitch_max": 1.32,
	},
	"sfx_alley_cat_pounce_attack": {
		"paths": ["enemies/cat/sfx_alley_cat_pounce_attack.wav"],
		"fallback": "sfx_rat_swarm_scatter_oneshot",
		"bus": "Enemies", "db": -3.0, "pitch_min": 1.12, "pitch_max": 1.26,
	},
	"sfx_bandar_screech_alert": {
		"paths": ["enemies/bandar/sfx_bandar_screech_alert.wav"],
		"fallback": "sfx_rat_swarm_hiss_surge_oneshot",
		"bus": "Enemies", "db": -4.0, "pitch_min": 1.24, "pitch_max": 1.38,
	},
	"sfx_bandar_debris_throw": {
		"paths": ["enemies/bandar/sfx_bandar_debris_throw.wav"],
		"fallback": "sfx_chotu_jump_takeoff",
		"bus": "Enemies", "db": -5.0, "pitch_min": 0.90, "pitch_max": 1.04,
	},
	"sfx_crow_sentry_caw_alarm": {
		"paths": ["enemies/crow/sfx_crow_sentry_caw_alarm.wav"],
		"fallback": "sfx_rat_swarm_scatter_oneshot",
		"bus": "Enemies", "db": -4.0, "pitch_min": 1.16, "pitch_max": 1.30,
	},
	"sfx_pigeon_flock_wing_burst": {
		"paths": ["enemies/pigeon/sfx_pigeon_flock_wing_burst.wav"],
		"fallback": "sfx_s1_jute_sack_rustle_oneshot",
		"bus": "Foley_World", "db": -4.0, "pitch_min": 1.18, "pitch_max": 1.34,
	},

	# -------------------------------------------------------------------------
	# PART E — UI & Diegetic Cues
	# -------------------------------------------------------------------------
	"sfx_ui_checkpoint_ember_oneshot": {
		"paths": ["ui/sfx_ui_checkpoint_ember_oneshot.wav"],
		"bus": "UI_Diegetic", "db": -9.0, "pitch_min": 1.0, "pitch_max": 1.0,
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
		"bus": "UI_Diegetic", "db": -11.0, "pitch_min": 1.0, "pitch_max": 1.0,
	},
}

const SPATIAL_LOOP_CATALOG: Dictionary = {
	"amb_s1_archway_echo_loop": {"path": "ambience/stage01/amb_s1_archway_echo_loop.ogg", "bus": "Ambience_Interior", "db": -10.0},
	"amb_s1_crawlspace_drip_loop": {"path": "ambience/stage01/amb_s1_crawlspace_drip_loop.ogg", "bus": "Ambience_Interior", "db": -8.0},
	"amb_s1_gutter_water_rush_loop": {"path": "ambience/stage01/amb_s1_gutter_water_rush_loop.ogg", "bus": "Ambience_Exterior", "db": -9.0},
	"amb_s1_haveli_beacon_hum_loop": {"path": "ambience/stage01/amb_s1_haveli_beacon_hum_loop.ogg", "bus": "Ambience_Exterior", "db": -11.0},
	"amb_s1_tin_awning_patter_loop": {"path": "ambience/stage01/amb_s1_tin_awning_patter_loop.ogg", "bus": "Ambience_Exterior", "db": -9.0},
	"sfx_rat_swarm_scurry_loop": {"path": "enemies/rats/sfx_rat_swarm_scurry_loop.ogg", "bus": "Enemies", "db": -6.0},
}

const ADAPTIVE_STEM_PATHS: Array[String] = [
	"music/adaptive_act1/mus_act1_stem01_tanpura_drone_loop.ogg",
	"music/adaptive_act1/mus_act1_stem02_bansuri_motif_loop.ogg",
	"music/adaptive_act1/mus_act1_stem03_sarangi_dissonance_loop.ogg",
	"music/adaptive_act1/mus_act1_stem04_dholak_heartbeat_loop.ogg",
]

var _stream_cache: Dictionary = {}
var _missing_paths: Dictionary = {}
var _pool_2d: Array[AudioStreamPlayer] = []
var _pool_3d: Array[AudioStreamPlayer3D] = []
var _pool_2d_cursor: int = 0
var _pool_3d_cursor: int = 0

var _rain_loop_player: AudioStreamPlayer = null
var _breath_loop_player: AudioStreamPlayer = null
var _stem_players: Array[AudioStreamPlayer] = []
var _named_loops_3d: Dictionary = {}

var _target_tension: float = 0.0
var _current_tension: float = 0.0
var _target_giant_dread: float = 0.0
var _current_giant_dread: float = 0.0
var _muffle_target: float = 0.0
var _muffle_current: float = 0.0
var _in_crawlspace: bool = false
var _in_hiding_box: bool = false
var _exterior_lpf_idx: int = -1
var _exterior_bus_idx: int = -1
var _ambush_boost: float = 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not AUDIO_ENABLED:
		return
	_setup_pools()
	_setup_exterior_muffle_filter()
	_setup_global_loops()
	_connect_event_bus()

func _setup_pools() -> void:
	for i in range(POOL_2D_SIZE):
		var p := AudioStreamPlayer.new()
		p.name = "Sfx2D_%02d" % i
		p.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(p)
		_pool_2d.append(p)
	for i in range(POOL_3D_SIZE):
		var p3 := AudioStreamPlayer3D.new()
		p3.name = "Sfx3D_%02d" % i
		p3.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		p3.unit_size = 5.5
		p3.max_distance = 18.0
		p3.process_mode = Node.PROCESS_MODE_PAUSABLE
		add_child(p3)
		_pool_3d.append(p3)

func _setup_exterior_muffle_filter() -> void:
	_exterior_bus_idx = AudioServer.get_bus_index("Ambience_Exterior")
	if _exterior_bus_idx < 0:
		return
	for i in range(AudioServer.get_bus_effect_count(_exterior_bus_idx)):
		if AudioServer.get_bus_effect(_exterior_bus_idx, i) is AudioEffectLowPassFilter:
			_exterior_lpf_idx = i
			return
	var lpf := AudioEffectLowPassFilter.new()
	lpf.cutoff_hz = 18000.0
	lpf.resonance = 0.55
	AudioServer.add_bus_effect(_exterior_bus_idx, lpf)
	_exterior_lpf_idx = AudioServer.get_bus_effect_count(_exterior_bus_idx) - 1

func _setup_global_loops() -> void:
	var rain_stream := _load_stream(AMBIENT_RAIN_LOOP_PATH)
	if rain_stream:
		_enable_stream_loop(rain_stream)
		_rain_loop_player = AudioStreamPlayer.new()
		_rain_loop_player.name = "AmbMonsoonRainBase"
		_rain_loop_player.bus = _safe_bus("Ambience_Exterior")
		_rain_loop_player.stream = rain_stream
		_rain_loop_player.volume_db = -12.0
		_rain_loop_player.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(_rain_loop_player)
		_rain_loop_player.play()

	var breath_stream := _load_stream(TENSE_BREATH_LOOP_PATH)
	if breath_stream:
		_enable_stream_loop(breath_stream)
		_breath_loop_player = AudioStreamPlayer.new()
		_breath_loop_player.name = "ChotuTenseBreathLoop"
		_breath_loop_player.bus = _safe_bus("Foley_Player")
		_breath_loop_player.stream = breath_stream
		_breath_loop_player.volume_db = -50.0
		_breath_loop_player.process_mode = Node.PROCESS_MODE_PAUSABLE
		add_child(_breath_loop_player)
		_breath_loop_player.play()

	for i in range(ADAPTIVE_STEM_PATHS.size()):
		var p := AudioStreamPlayer.new()
		p.name = "AdaptiveStem_%02d" % i
		p.bus = _safe_bus("Music_Adaptive")
		p.volume_db = -50.0
		p.process_mode = Node.PROCESS_MODE_ALWAYS
		var s := _load_stream(ADAPTIVE_STEM_PATHS[i])
		if s:
			_enable_stream_loop(s)
			p.stream = s
		add_child(p)
		_stem_players.append(p)
		if p.stream:
			p.play()

func _connect_event_bus() -> void:
	var bus := get_node_or_null("/root/GullyEventBus")
	if bus == null:
		return
	if bus.has_signal("lightning_flashed"):
		bus.lightning_flashed.connect(_on_lightning_flashed)
	if bus.has_signal("giant_presence_changed"):
		bus.giant_presence_changed.connect(_on_giant_presence_changed)
	if bus.has_signal("exposure_changed"):
		bus.exposure_changed.connect(_on_exposure_changed)
	if bus.has_signal("hide_state_changed"):
		bus.hide_state_changed.connect(_on_hide_state_changed)
	if bus.has_signal("tension_changed"):
		bus.tension_changed.connect(_on_tension_changed)
	if bus.has_signal("survival_countdown_changed"):
		bus.survival_countdown_changed.connect(_on_survival_countdown_changed)
	if bus.has_signal("player_respawned"):
		bus.player_respawned.connect(_on_player_respawned)

func _process(delta: float) -> void:
	if not AUDIO_ENABLED:
		return
	var chaos := get_node_or_null("/root/GullyChaosDirector")
	if chaos and "tension" in chaos:
		_target_tension = maxf(_target_tension * 0.92, float(chaos.tension))
	_ambush_boost = maxf(0.0, _ambush_boost - delta * 0.45)

	_current_tension = lerpf(_current_tension, clampf(maxf(_target_tension, _ambush_boost), 0.0, 1.0), minf(1.0, delta * 2.4))
	_current_giant_dread = lerpf(_current_giant_dread, clampf(_target_giant_dread, 0.0, 1.0), minf(1.0, delta * 2.2))
	_muffle_current = lerpf(_muffle_current, _muffle_target, minf(1.0, delta * 4.5))

	# Adaptive 4-stem Act 1 Indian monsoon score mixing
	# Stem 0: Tanpura drone (always gently present)
	# Stem 1: Bansuri motif (haunting exploration when tension is low-to-mid)
	# Stem 2: Sarangi dissonance (rises with danger / stealth tension / giant)
	# Stem 3: Dholak heartbeat (surges during rat ambush countdown & giant chase)
	var danger := maxf(_current_tension, maxf(_current_giant_dread, _ambush_boost))
	var stem_gains: Array[float] = [
		0.34 + 0.14 * (1.0 - danger),
		clampf(0.28 * (1.0 - danger * 0.72), 0.0, 0.35),
		clampf((danger - 0.18) * 0.72, 0.0, 0.62),
		clampf((maxf(_ambush_boost, maxf(_current_giant_dread, _current_tension - 0.25))) * 0.82, 0.0, 0.78),
		clampf(_current_giant_dread * 0.75, 0.0, 0.75),
	]
	for i in range(mini(_stem_players.size(), stem_gains.size())):
		var sp := _stem_players[i]
		if sp and sp.stream:
			var g := stem_gains[i]
			sp.volume_db = -55.0 if g <= 0.01 else linear_to_db(g) - 6.0

	if _breath_loop_player and _breath_loop_player.stream:
		var breath_lvl := clampf((danger - 0.32) * 0.62, 0.0, 0.48)
		_breath_loop_player.volume_db = -55.0 if breath_lvl <= 0.01 else linear_to_db(breath_lvl) - 8.0

	if _exterior_bus_idx >= 0 and _exterior_lpf_idx >= 0:
		var eff := AudioServer.get_bus_effect(_exterior_bus_idx, _exterior_lpf_idx)
		if eff is AudioEffectLowPassFilter:
			eff.cutoff_hz = lerpf(18000.0, 780.0, _muffle_current)

	if _rain_loop_player and _rain_loop_player.stream:
		var target_rain_db := lerpf(-11.5, -18.5, _muffle_current)
		_rain_loop_player.volume_db = lerpf(_rain_loop_player.volume_db, target_rain_db, minf(1.0, delta * 3.5))

func _on_lightning_flashed(_duration: float, intensity: float) -> void:
	if intensity >= 0.45:
		play_sfx("sfx_lightning_flash_crack_oneshot", Vector3.ZERO, false)
	var delay := randf_range(0.35, 1.05)
	get_tree().create_timer(delay, true).timeout.connect(func() -> void:
		if is_inside_tree():
			play_sfx("amb_distant_thunder_roll_oneshot", Vector3.ZERO, false)
	)

func _on_giant_presence_changed(intensity: float, _world_pos: Vector3) -> void:
	set_giant_dread(intensity)

func _on_exposure_changed(_exposure: float, in_crawlspace: bool) -> void:
	_in_crawlspace = in_crawlspace
	set_crawlspace_muffle(_in_crawlspace or _in_hiding_box)

func _on_hide_state_changed(is_hidden: bool, _spot_label: String) -> void:
	_in_hiding_box = is_hidden
	set_crawlspace_muffle(_in_crawlspace or _in_hiding_box)

func _on_tension_changed(tension: float, _tier: int) -> void:
	set_tension(tension)

func _on_survival_countdown_changed(active: bool, seconds_left: float, total_seconds: float, _threat_dir_x: float, _action_prompt: String) -> void:
	if active:
		var urgency := 1.0 - clampf(seconds_left / maxf(total_seconds, 0.1), 0.0, 1.0)
		_ambush_boost = maxf(_ambush_boost, clampf(0.45 + urgency * 0.55, 0.0, 1.0))

func _on_player_respawned(_spawn_pos: Vector3) -> void:
	_target_tension = 0.0
	_target_giant_dread = 0.0
	_ambush_boost = 0.0
	_in_crawlspace = false
	_in_hiding_box = false
	_muffle_target = 0.0

func play_sfx(event_id: String, world_pos: Vector3 = Vector3.ZERO, spatial: bool = false, max_distance: float = 14.0) -> void:
	if not AUDIO_ENABLED:
		return
	var entry: Dictionary = SFX_CATALOG.get(event_id, {})
	if entry.is_empty():
		return
	var resolved := _resolve_stream_and_entry(entry)
	var stream: AudioStream = resolved.get("stream", null)
	if stream == null:
		return
	var bus_name := _safe_bus(String(entry.get("bus", "Foley_World")))
	var db := float(entry.get("db", -6.0))
	var p_min := float(entry.get("pitch_min", 0.96))
	var p_max := float(entry.get("pitch_max", 1.04))
	var pitch := randf_range(p_min, p_max) if p_max > p_min else p_min

	if spatial and world_pos != Vector3.ZERO:
		var p3 := _next_3d_player()
		p3.stop()
		p3.stream = stream
		p3.bus = bus_name
		p3.volume_db = db
		p3.pitch_scale = pitch
		p3.max_distance = maxf(6.0, max_distance)
		p3.global_position = world_pos
		p3.play()
	else:
		var p2 := _next_2d_player()
		p2.stop()
		p2.stream = stream
		p2.bus = bus_name
		p2.volume_db = db
		p2.pitch_scale = pitch
		p2.play()

func play_ui(event_id: String) -> void:
	if not AUDIO_ENABLED:
		return
	play_sfx(event_id, Vector3.ZERO, false)

func start_spatial_loop(loop_id: String, loop_key: String, world_pos: Vector3, max_distance: float = 14.0, db_offset: float = 0.0) -> AudioStreamPlayer3D:
	if not AUDIO_ENABLED:
		return null
	stop_spatial_loop(loop_key)
	var entry: Dictionary = SPATIAL_LOOP_CATALOG.get(loop_id, {})
	if entry.is_empty():
		return null
	var stream := _load_stream(String(entry.get("path", "")))
	if stream == null:
		return null
	_enable_stream_loop(stream)
	var p3 := AudioStreamPlayer3D.new()
	p3.name = "SpatialLoop_" + loop_key
	p3.stream = stream
	p3.bus = _safe_bus(String(entry.get("bus", "Ambience_Exterior")))
	p3.volume_db = float(entry.get("db", -10.0)) + db_offset
	p3.unit_size = 4.5
	p3.max_distance = maxf(6.0, max_distance)
	p3.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	p3.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(p3)
	p3.global_position = world_pos
	p3.play()
	_named_loops_3d[loop_key] = p3
	return p3

func update_spatial_loop_position(loop_key: String, world_pos: Vector3) -> void:
	if not _named_loops_3d.has(loop_key):
		return
	var p3 := _named_loops_3d[loop_key] as AudioStreamPlayer3D
	if is_instance_valid(p3):
		p3.global_position = world_pos

func stop_spatial_loop(loop_key: String) -> void:
	if not _named_loops_3d.has(loop_key):
		return
	var p3 := _named_loops_3d[loop_key] as AudioStreamPlayer3D
	_named_loops_3d.erase(loop_key)
	if is_instance_valid(p3):
		p3.stop()
		p3.queue_free()

func stop_all_spatial_loops() -> void:
	for k in _named_loops_3d.keys():
		var p3 := _named_loops_3d[k] as AudioStreamPlayer3D
		if is_instance_valid(p3):
			p3.stop()
			p3.queue_free()
	_named_loops_3d.clear()

func set_crawlspace_muffle(enabled: bool) -> void:
	if not AUDIO_ENABLED:
		return
	_muffle_target = 1.0 if enabled else 0.0

func set_tension(tension: float) -> void:
	if not AUDIO_ENABLED:
		return
	_target_tension = clampf(tension, 0.0, 1.0)

func set_giant_dread(intensity: float) -> void:
	if not AUDIO_ENABLED:
		return
	_target_giant_dread = clampf(intensity, 0.0, 1.0)

func _resolve_stream_and_entry(entry: Dictionary) -> Dictionary:
	var paths: Array = entry.get("paths", [])
	var available: Array[AudioStream] = []
	for rel_p in paths:
		var s := _load_stream(String(rel_p))
		if s != null:
			available.append(s)
	if not available.is_empty():
		return {"stream": available[randi() % available.size()]}
	var fb_id := String(entry.get("fallback", ""))
	if not fb_id.is_empty() and SFX_CATALOG.has(fb_id):
		var fb_entry: Dictionary = SFX_CATALOG[fb_id]
		var fb_paths: Array = fb_entry.get("paths", [])
		var fb_avail: Array[AudioStream] = []
		for rel_p in fb_paths:
			var s := _load_stream(String(rel_p))
			if s != null:
				fb_avail.append(s)
		if not fb_avail.is_empty():
			return {"stream": fb_avail[randi() % fb_avail.size()]}
	return {"stream": null}

func _load_stream(rel_path: String) -> AudioStream:
	if rel_path.is_empty():
		return null
	if _stream_cache.has(rel_path):
		return _stream_cache[rel_path] as AudioStream
	if _missing_paths.has(rel_path):
		return null
	var full := AUDIO_ROOT + rel_path
	if not ResourceLoader.exists(full):
		_missing_paths[rel_path] = true
		return null
	var res := load(full)
	if res is AudioStream:
		_stream_cache[rel_path] = res
		return res
	_missing_paths[rel_path] = true
	return null

func _enable_stream_loop(stream: AudioStream) -> void:
	if stream is AudioStreamOggVorbis:
		stream.loop = true
	elif stream is AudioStreamWAV:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD

func _safe_bus(bus_name: String) -> String:
	return bus_name if AudioServer.get_bus_index(bus_name) >= 0 else "Master"

func _next_2d_player() -> AudioStreamPlayer:
	for p in _pool_2d:
		if not p.playing:
			return p
	var chosen := _pool_2d[_pool_2d_cursor % _pool_2d.size()]
	_pool_2d_cursor += 1
	return chosen

func _next_3d_player() -> AudioStreamPlayer3D:
	for p in _pool_3d:
		if not p.playing:
			return p
	var chosen := _pool_3d[_pool_3d_cursor % _pool_3d.size()]
	_pool_3d_cursor += 1
	return chosen
