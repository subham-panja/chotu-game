extends Node
## GullyAudioManager Autoload — Complete 8-Bus SFX, Spatial Foley & 4-Stem Adaptive Music Engine.
## Automatically loads ElevenLabs .wav/.ogg assets from res://game/assets/audio/ when present,
## and falls back cleanly to lightweight procedural tone/noise cues during graybox testing so zero errors occur.

const AUDIO_ROOT := "res://game/assets/audio/"

const SFX_CATALOG: Dictionary = {
	# Part A — Global Chotu Character Foley (30 files / 12 events)
	"sfx_chotu_step_wet_cobble_walk": {
		"paths": [
			"foley/chotu/sfx_chotu_step_wet_cobble_walk_01.wav",
			"foley/chotu/sfx_chotu_step_wet_cobble_walk_02.wav",
			"foley/chotu/sfx_chotu_step_wet_cobble_walk_03.wav",
			"foley/chotu/sfx_chotu_step_wet_cobble_walk_04.wav",
		],
		"bus": "Foley_Player", "db": -10.0, "pitch_min": 0.92, "pitch_max": 1.08, "synth_hz": 240.0, "synth_dur": 0.055, "synth_noise": true
	},
	"sfx_chotu_step_wet_cobble_crouch": {
		"paths": [
			"foley/chotu/sfx_chotu_step_wet_cobble_crouch_01.wav",
			"foley/chotu/sfx_chotu_step_wet_cobble_crouch_02.wav",
			"foley/chotu/sfx_chotu_step_wet_cobble_crouch_03.wav",
		],
		"bus": "Foley_Player", "db": -18.0, "pitch_min": 0.95, "pitch_max": 1.05, "synth_hz": 180.0, "synth_dur": 0.04, "synth_noise": true
	},
	"sfx_chotu_step_wet_cobble_sprint": {
		"paths": [
			"foley/chotu/sfx_chotu_step_wet_cobble_sprint_01.wav",
			"foley/chotu/sfx_chotu_step_wet_cobble_sprint_02.wav",
			"foley/chotu/sfx_chotu_step_wet_cobble_sprint_03.wav",
			"foley/chotu/sfx_chotu_step_wet_cobble_sprint_04.wav",
		],
		"bus": "Foley_Player", "db": -5.0, "pitch_min": 0.90, "pitch_max": 1.12, "synth_hz": 320.0, "synth_dur": 0.075, "synth_noise": true
	},
	"sfx_chotu_step_mossy_stone": {
		"paths": [
			"foley/chotu/sfx_chotu_step_mossy_stone_01.wav",
			"foley/chotu/sfx_chotu_step_mossy_stone_02.wav",
			"foley/chotu/sfx_chotu_step_mossy_stone_03.wav",
		],
		"bus": "Foley_Player", "db": -11.0, "pitch_min": 0.92, "pitch_max": 1.08, "synth_hz": 170.0, "synth_dur": 0.06, "synth_noise": true
	},
	"sfx_puddle_splash_step_walk": {
		"paths": [
			"foley/chotu/sfx_puddle_splash_step_walk_01.wav",
			"foley/chotu/sfx_puddle_splash_step_walk_02.wav",
			"foley/chotu/sfx_puddle_splash_step_walk_03.wav",
		],
		"bus": "Foley_Player", "db": -6.0, "pitch_min": 0.92, "pitch_max": 1.08, "synth_hz": 680.0, "synth_dur": 0.12, "synth_noise": true
	},
	"sfx_puddle_splash_step_sprint": {
		"paths": [
			"foley/chotu/sfx_puddle_splash_step_sprint_01.wav",
			"foley/chotu/sfx_puddle_splash_step_sprint_02.wav",
			"foley/chotu/sfx_puddle_splash_step_sprint_03.wav",
		],
		"bus": "Foley_Player", "db": -2.0, "pitch_min": 0.90, "pitch_max": 1.10, "synth_hz": 920.0, "synth_dur": 0.18, "synth_noise": true
	},
	"sfx_chotu_jump_takeoff": {
		"paths": [
			"foley/chotu/sfx_chotu_jump_takeoff_01.wav",
			"foley/chotu/sfx_chotu_jump_takeoff_02.wav",
		],
		"bus": "Foley_Player", "db": -9.0, "pitch_min": 0.95, "pitch_max": 1.06, "synth_hz": 280.0, "synth_dur": 0.09, "synth_noise": true
	},
	"sfx_chotu_land_wet_stone": {
		"paths": [
			"foley/chotu/sfx_chotu_land_wet_stone_01.wav",
			"foley/chotu/sfx_chotu_land_wet_stone_02.wav",
			"foley/chotu/sfx_chotu_land_wet_stone_03.wav",
		],
		"bus": "Foley_Player", "db": -6.0, "pitch_min": 0.92, "pitch_max": 1.08, "synth_hz": 160.0, "synth_dur": 0.11, "synth_noise": true
	},
	"sfx_chotu_ledge_grab_hoist": {
		"paths": ["foley/chotu/sfx_chotu_ledge_grab_hoist.wav"],
		"bus": "Foley_Player", "db": -8.0, "pitch_min": 0.96, "pitch_max": 1.04, "synth_hz": 210.0, "synth_dur": 0.18, "synth_noise": true
	},
	"sfx_chotu_raincoat_rustle": {
		"paths": [
			"foley/chotu/sfx_chotu_raincoat_rustle_01.wav",
			"foley/chotu/sfx_chotu_raincoat_rustle_02.wav",
		],
		"bus": "Foley_Player", "db": -14.0, "pitch_min": 0.94, "pitch_max": 1.06, "synth_hz": 440.0, "synth_dur": 0.09, "synth_noise": true
	},
	"sfx_player_caught_hurt_oneshot": {
		"paths": ["foley/chotu/sfx_player_caught_hurt_oneshot.wav"],
		"bus": "UI_Diegetic", "db": -1.0, "pitch_min": 1.0, "pitch_max": 1.0, "synth_hz": 92.0, "synth_dur": 0.45, "synth_noise": true
	},

	# Part B — Weather, Stage 01 World & Enemies
	"amb_distant_thunder_roll_oneshot": {
		"paths": [
			"ambience/global/amb_distant_thunder_roll_oneshot_01.wav",
			"ambience/global/amb_distant_thunder_roll_oneshot_02.wav",
			"ambience/global/amb_distant_thunder_roll_oneshot_03.wav",
		],
		"bus": "Ambience_Exterior", "db": -3.0, "pitch_min": 0.92, "pitch_max": 1.06, "synth_hz": 58.0, "synth_dur": 1.6, "synth_noise": true
	},
	"sfx_lightning_flash_crack_oneshot": {
		"paths": ["ambience/global/sfx_lightning_flash_crack_oneshot.wav"],
		"bus": "Ambience_Exterior", "db": -5.0, "pitch_min": 0.95, "pitch_max": 1.05, "synth_hz": 1200.0, "synth_dur": 0.28, "synth_noise": true
	},
	"sfx_s1_jute_sack_rustle_oneshot": {
		"paths": ["foley/stage01/sfx_s1_jute_sack_rustle_oneshot.wav"],
		"bus": "Foley_World", "db": -7.0, "pitch_min": 0.95, "pitch_max": 1.05, "synth_hz": 310.0, "synth_dur": 0.25, "synth_noise": true
	},
	"sfx_s1_storm_grate_rattle_oneshot": {
		"paths": ["foley/stage01/sfx_s1_storm_grate_rattle_oneshot.wav"],
		"bus": "Foley_World", "db": -8.0, "pitch_min": 0.95, "pitch_max": 1.05, "synth_hz": 195.0, "synth_dur": 0.22, "synth_noise": false
	},
	"sfx_s1_shutter_creak_oneshot": {
		"paths": [
			"foley/stage01/sfx_s1_shutter_creak_oneshot_01.wav",
			"foley/stage01/sfx_s1_shutter_creak_oneshot_02.wav",
		],
		"bus": "Foley_World", "db": -8.0, "pitch_min": 0.92, "pitch_max": 1.08, "synth_hz": 270.0, "synth_dur": 0.45, "synth_noise": false
	},
	"sfx_s1_story_diya_clue_chime": {
		"paths": ["foley/stage01/sfx_s1_story_diya_clue_chime.wav"],
		"bus": "UI_Diegetic", "db": -12.0, "pitch_min": 1.0, "pitch_max": 1.0, "synth_hz": 587.3, "synth_dur": 0.85, "synth_noise": false
	},
	"sfx_s1_drainpipe_drip_ping": {
		"paths": [
			"foley/stage01/sfx_s1_drainpipe_drip_ping_01.wav",
			"foley/stage01/sfx_s1_drainpipe_drip_ping_02.wav",
			"foley/stage01/sfx_s1_drainpipe_drip_ping_03.wav",
		],
		"bus": "Foley_World", "db": -11.0, "pitch_min": 0.90, "pitch_max": 1.14, "synth_hz": 880.0, "synth_dur": 0.08, "synth_noise": false
	},
	"sfx_s1_distant_dog_bark_foreshadow": {
		"paths": ["enemies/foreshadow/sfx_s1_distant_dog_bark_foreshadow.wav"],
		"bus": "Enemies", "db": -10.0, "pitch_min": 0.96, "pitch_max": 1.04, "synth_hz": 145.0, "synth_dur": 0.45, "synth_noise": true
	},
	"sfx_rat_swarm_hiss_surge_oneshot": {
		"paths": ["enemies/rats/sfx_rat_swarm_hiss_surge_oneshot.wav"],
		"bus": "Enemies", "db": -2.0, "pitch_min": 0.95, "pitch_max": 1.08, "synth_hz": 1400.0, "synth_dur": 0.35, "synth_noise": true
	},
	"sfx_rat_swarm_scatter_oneshot": {
		"paths": ["enemies/rats/sfx_rat_swarm_scatter_oneshot.wav"],
		"bus": "Enemies", "db": -3.0, "pitch_min": 0.94, "pitch_max": 1.08, "synth_hz": 1750.0, "synth_dur": 0.55, "synth_noise": true
	},

	# Stage 02 Delta & Multi-Stage Interactions
	"sfx_s2_rickshaw_frame_creak_oneshot": {
		"paths": ["foley/stage02/sfx_s2_rickshaw_frame_creak_oneshot.wav"],
		"bus": "Foley_World", "db": -9.0, "pitch_min": 0.94, "pitch_max": 1.06, "synth_hz": 220.0, "synth_dur": 0.32, "synth_noise": false
	},
	"sfx_s2_tin_can_clatter_oneshot": {
		"paths": ["foley/stage02/sfx_s2_tin_can_clatter_oneshot.wav"],
		"bus": "Foley_World", "db": -4.0, "pitch_min": 0.90, "pitch_max": 1.12, "synth_hz": 1120.0, "synth_dur": 0.38, "synth_noise": true
	},
	"sfx_s2_meter_box_spark_oneshot": {
		"paths": ["foley/stage02/sfx_s2_meter_box_spark_oneshot.wav"],
		"bus": "Foley_World", "db": -10.0, "pitch_min": 0.92, "pitch_max": 1.10, "synth_hz": 2200.0, "synth_dur": 0.12, "synth_noise": true
	},
	"sfx_dog_stalker_growl_alert_oneshot": {
		"paths": ["enemies/dog/sfx_dog_stalker_growl_alert_oneshot.wav"],
		"bus": "Enemies", "db": -4.0, "pitch_min": 0.94, "pitch_max": 1.04, "synth_hz": 110.0, "synth_dur": 0.55, "synth_noise": true
	},
	"sfx_dog_stalker_bark_aggro_oneshot": {
		"paths": ["enemies/dog/sfx_dog_stalker_bark_aggro_oneshot.wav"],
		"bus": "Enemies", "db": -2.0, "pitch_min": 0.92, "pitch_max": 1.08, "synth_hz": 165.0, "synth_dur": 0.30, "synth_noise": true
	},
	"sfx_dog_stalker_paw_steps": {
		"paths": [
			"enemies/dog/sfx_dog_stalker_paw_steps_01.wav",
			"enemies/dog/sfx_dog_stalker_paw_steps_02.wav",
			"enemies/dog/sfx_dog_stalker_paw_steps_03.wav",
		],
		"bus": "Enemies", "db": -8.0, "pitch_min": 0.90, "pitch_max": 1.10, "synth_hz": 125.0, "synth_dur": 0.08, "synth_noise": true
	},
	"sfx_s2_valve_wheel_turn_oneshot": {
		"paths": ["foley/stage02/sfx_s2_valve_wheel_turn_oneshot.wav"],
		"bus": "Foley_World", "db": -5.0, "pitch_min": 0.95, "pitch_max": 1.05, "synth_hz": 380.0, "synth_dur": 0.45, "synth_noise": false
	},
	"sfx_s2_kulhad_clink_oneshot": {
		"paths": ["foley/stage02/sfx_s2_kulhad_clink_oneshot.wav"],
		"bus": "Foley_World", "db": -7.0, "pitch_min": 0.92, "pitch_max": 1.08, "synth_hz": 740.0, "synth_dur": 0.14, "synth_noise": false
	},

	# UI & Diegetic Cues
	"sfx_ui_checkpoint_ember_oneshot": {
		"paths": ["ui/sfx_ui_checkpoint_ember_oneshot.wav"],
		"bus": "UI_Diegetic", "db": -10.0, "pitch_min": 1.0, "pitch_max": 1.0, "synth_hz": 440.0, "synth_dur": 0.55, "synth_noise": false
	},
	"sfx_ui_menu_hover_oneshot": {
		"paths": ["ui/sfx_ui_menu_hover_oneshot.wav"],
		"bus": "UI_Diegetic", "db": -14.0, "pitch_min": 0.98, "pitch_max": 1.02, "synth_hz": 520.0, "synth_dur": 0.04, "synth_noise": false
	},
	"sfx_ui_menu_select_oneshot": {
		"paths": ["ui/sfx_ui_menu_select_oneshot.wav"],
		"bus": "UI_Diegetic", "db": -9.0, "pitch_min": 1.0, "pitch_max": 1.0, "synth_hz": 330.0, "synth_dur": 0.18, "synth_noise": false
	},
	"sfx_ui_pause_open_close_oneshot": {
		"paths": ["ui/sfx_ui_pause_open_close_oneshot.wav"],
		"bus": "UI_Diegetic", "db": -12.0, "pitch_min": 1.0, "pitch_max": 1.0, "synth_hz": 220.0, "synth_dur": 0.14, "synth_noise": true
	},
}

const ADAPTIVE_STEM_PATHS: Array[String] = [
	"music/adaptive_act1/mus_act1_stem01_tanpura_drone_loop.ogg",
	"music/adaptive_act1/mus_act1_stem02_bansuri_motif_loop.ogg",
	"music/adaptive_act1/mus_act1_stem03_sarangi_dissonance_loop.ogg",
	"music/adaptive_act1/mus_act1_stem04_dholak_heartbeat_loop.ogg",
]

var _rain_player: AudioStreamPlayer
var _breath_player: AudioStreamPlayer
var _stem_players: Array[AudioStreamPlayer] = []
var _stream_cache: Dictionary = {}
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()
	_setup_global_loops()
	GullyEventBus.exposure_changed.connect(_on_exposure_changed)
	GullyEventBus.tension_changed.connect(_on_tension_changed)

func _setup_global_loops() -> void:
	_rain_player = AudioStreamPlayer.new()
	_rain_player.bus = &"Ambience_Exterior"
	_rain_player.volume_db = -6.0
	add_child(_rain_player)
	var rain_stream := _load_stream("ambience/global/amb_monsoon_alley_base_loop.ogg")
	if rain_stream:
		_rain_player.stream = rain_stream
		_rain_player.play()

	_breath_player = AudioStreamPlayer.new()
	_breath_player.bus = &"Foley_Player"
	_breath_player.volume_db = -80.0
	add_child(_breath_player)
	var breath_stream := _load_stream("foley/chotu/sfx_chotu_breath_tense_loop.ogg")
	if breath_stream:
		_breath_player.stream = breath_stream
		_breath_player.play()

	# Phase-locked 4-stem adaptive Indian horror score
	for rel_path in ADAPTIVE_STEM_PATHS:
		var p := AudioStreamPlayer.new()
		p.bus = &"Music_Adaptive"
		p.volume_db = -80.0
		add_child(p)
		var st := _load_stream(rel_path)
		if st:
			p.stream = st
			p.play()
		_stem_players.append(p)
	_update_adaptive_mix(0.0)

func _load_stream(rel_path: String) -> AudioStream:
	if _stream_cache.has(rel_path):
		return _stream_cache[rel_path]
	var full := AUDIO_ROOT + rel_path
	if ResourceLoader.exists(full):
		var res := ResourceLoader.load(full)
		if res is AudioStream:
			_stream_cache[rel_path] = res
			return res
	return null

func play_sfx(event_id: String, world_pos: Vector3 = Vector3.ZERO, spatial: bool = false, max_distance: float = 12.0) -> void:
	if not SFX_CATALOG.has(event_id):
		return
	var entry: Dictionary = SFX_CATALOG[event_id]
	var paths: Array = entry["paths"]
	var chosen_path: String = paths[_rng.randi() % paths.size()]
	var stream := _load_stream(chosen_path)

	if stream == null:
		stream = _build_procedural_fallback(
			float(entry.get("synth_hz", 300.0)),
			float(entry.get("synth_dur", 0.1)),
			bool(entry.get("synth_noise", false))
		)

	var pitch := _rng.randf_range(float(entry["pitch_min"]), float(entry["pitch_max"]))
	var vol_db := float(entry["db"])
	var bus_name := StringName(entry["bus"])

	if spatial:
		var p3 := AudioStreamPlayer3D.new()
		p3.bus = bus_name
		p3.volume_db = vol_db
		p3.pitch_scale = pitch
		p3.max_distance = max_distance
		p3.stream = stream
		get_tree().current_scene.add_child(p3)
		p3.global_position = world_pos
		p3.finished.connect(p3.queue_free)
		p3.play()
	else:
		var p2 := AudioStreamPlayer.new()
		p2.bus = bus_name
		p2.volume_db = vol_db
		p2.pitch_scale = pitch
		p2.stream = stream
		add_child(p2)
		p2.finished.connect(p2.queue_free)
		p2.play()

func play_ui(event_id: String) -> void:
	play_sfx(event_id, Vector3.ZERO, false)

func _build_procedural_fallback(freq_hz: float, duration_sec: float, use_noise: bool) -> AudioStreamWAV:
	var mix_rate := 22050
	var sample_count := maxi(64, int(float(mix_rate) * duration_sec))
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	var phase := 0.0
	var inc := TAU * freq_hz / float(mix_rate)
	for i in range(sample_count):
		var env := pow(1.0 - float(i) / float(sample_count), 1.8)
		var tone := sin(phase)
		phase += inc
		var n := _rng.randf_range(-1.0, 1.0)
		var s := (tone * 0.45 + n * 0.55) if use_noise else tone
		var pcm := clampi(int(s * env * 12000.0), -32767, 32767)
		data.encode_s16(i * 2, pcm)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = mix_rate
	wav.stereo = false
	wav.data = data
	return wav

func set_crawlspace_muffle(enabled: bool) -> void:
	var ext_bus := AudioServer.get_bus_index("Ambience_Exterior")
	if ext_bus >= 0 and AudioServer.get_bus_effect_count(ext_bus) > 0:
		AudioServer.set_bus_effect_enabled(ext_bus, 0, enabled)

func _on_exposure_changed(_exposure: float, in_crawlspace: bool) -> void:
	set_crawlspace_muffle(in_crawlspace)

func _on_tension_changed(tension: float, _tier: int) -> void:
	_update_adaptive_mix(tension)

func _update_adaptive_mix(tension: float) -> void:
	if _stem_players.size() == 4:
		# Stem 01 Tanpura drone: always on (-14 dB)
		_stem_players[0].volume_db = -14.0
		# Stem 02 Bansuri motif: calm/vista (T 0.0 -> 0.35)
		var bansuri_w := clampf(1.0 - (tension / 0.35), 0.0, 1.0)
		_stem_players[1].volume_db = lerpf(-60.0, -12.0, bansuri_w)
		# Stem 03 Sarangi dissonance: threat (T 0.35 -> 1.0)
		var sarangi_w := clampf((tension - 0.30) / 0.55, 0.0, 1.0)
		_stem_players[2].volume_db = lerpf(-60.0, -8.0, sarangi_w)
		# Stem 04 Dholak heartbeat: pursuit panic (T 0.65 -> 1.0)
		var dholak_w := clampf((tension - 0.60) / 0.35, 0.0, 1.0)
		_stem_players[3].volume_db = lerpf(-60.0, -6.0, dholak_w)

	if _breath_player:
		var breath_w := clampf((tension - 0.40) / 0.60, 0.0, 1.0)
		_breath_player.volume_db = lerpf(-50.0, -10.0, breath_w) if breath_w > 0.02 else -80.0
