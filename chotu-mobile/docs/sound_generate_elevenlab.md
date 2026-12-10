Save both files below into your project root (alongside your `res://` folder). The pipeline supports two workflows:

1. **End-to-End Automated Batch:** Calls ElevenLabs' Sound Effects endpoint (`POST [https://api.elevenlabs.io/v1/sound-generation](https://api.elevenlabs.io/v1/sound-generation)`) directly for all **60 assets**, caches raw `.mp3` files (`mp3_44100_128`), and converts them via FFmpeg into Godot `4.7.2`-ready `48 kHz` Mono `.wav` and `.ogg` files.
2. **Post-Process Only (`--process-only`):** If you generate the raw `.mp3` files through `elevenlabs-mcp` in your IDE first, run the script with `--process-only` to batch-convert, trim silence, normalize loudness, and place all 60 files into `res://game/assets/audio/`.

---

### 1. Batch Manifest (`chotu_stage01_audio_manifest.json`)

Contains all **30 Global Character sounds** (reusable across Stages 01–10) and **30 Stage 01 sounds** (**60 files total**).

```json
{
  "project": "Chotu",
  "version": "2.0-elevenlabs-stage01",
  "raw_dir": "raw_audio/stage01",
  "output_root": "res/game/assets/audio",
  "sample_rate": 48000,
  "assets": [
    {
      "id": "sfx_chotu_step_wet_cobble_walk_01",
      "group": "global_character",
      "bus": "Foley_Player",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 0.5,
      "prompt_influence": 0.70,
      "loop": false,
      "trim_silence": true,
      "target_tp": -3.0,
      "output_rel_path": "foley/chotu/sfx_chotu_step_wet_cobble_walk_01.wav",
      "prompt": "Single delicate bare footstep of a tiny miniature child stepping softly on wet cobblestone. Light damp skin tap with microscopic water film squish, ultra-small scale, quiet crisp transient, isolated dry studio foley, no heavy boot thud, no rain, no reverb, no music."
    },
    {
      "id": "sfx_chotu_step_wet_cobble_walk_02",
      "group": "global_character",
      "bus": "Foley_Player",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 0.5,
      "prompt_influence": 0.70,
      "loop": false,
      "trim_silence": true,
      "target_tp": -3.0,
      "output_rel_path": "foley/chotu/sfx_chotu_step_wet_cobble_walk_02.wav",
      "prompt": "Single delicate bare footstep of a tiny miniature child stepping softly on wet cobblestone. Light damp skin tap with microscopic water film squish, ultra-small scale, quiet crisp transient, isolated dry studio foley, no heavy boot thud, no rain, no reverb, no music."
    },
    {
      "id": "sfx_chotu_step_wet_cobble_walk_03",
      "group": "global_character",
      "bus": "Foley_Player",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 0.5,
      "prompt_influence": 0.70,
      "loop": false,
      "trim_silence": true,
      "target_tp": -3.0,
      "output_rel_path": "foley/chotu/sfx_chotu_step_wet_cobble_walk_03.wav",
      "prompt": "Single delicate bare footstep of a tiny miniature child stepping softly on wet cobblestone. Light damp skin tap with microscopic water film squish, ultra-small scale, quiet crisp transient, isolated dry studio foley, no heavy boot thud, no rain, no reverb, no music."
    },
    {
      "id": "sfx_chotu_step_wet_cobble_walk_04",
      "group": "global_character",
      "bus": "Foley_Player",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 0.5,
      "prompt_influence": 0.70,
      "loop": false,
      "trim_silence": true,
      "target_tp": -3.0,
      "output_rel_path": "foley/chotu/sfx_chotu_step_wet_cobble_walk_04.wav",
      "prompt": "Single delicate bare footstep of a tiny miniature child stepping softly on wet cobblestone. Light damp skin tap with microscopic water film squish, ultra-small scale, quiet crisp transient, isolated dry studio foley, no heavy boot thud, no rain, no reverb, no music."
    },
    {
      "id": "sfx_chotu_step_wet_cobble_crouch_01",
      "group": "global_character",
      "bus": "Foley_Player",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 0.5,
      "prompt_influence": 0.75,
      "loop": false,
      "trim_silence": true,
      "target_tp": -4.0,
      "output_rel_path": "foley/chotu/sfx_chotu_step_wet_cobble_crouch_01.wav",
      "prompt": "Whisper-quiet close-mic foley of a tiny bare foot creeping stealthily onto damp stone. Barely audible soft skin brush and tiny water tension sound, miniature scale, zero impact thud, completely dry isolated foley, no background noise, no reverb."
    },
    {
      "id": "sfx_chotu_step_wet_cobble_crouch_02",
      "group": "global_character",
      "bus": "Foley_Player",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 0.5,
      "prompt_influence": 0.75,
      "loop": false,
      "trim_silence": true,
      "target_tp": -4.0,
      "output_rel_path": "foley/chotu/sfx_chotu_step_wet_cobble_crouch_02.wav",
      "prompt": "Whisper-quiet close-mic foley of a tiny bare foot creeping stealthily onto damp stone. Barely audible soft skin brush and tiny water tension sound, miniature scale, zero impact thud, completely dry isolated foley, no background noise, no reverb."
    },
    {
      "id": "sfx_chotu_step_wet_cobble_crouch_03",
      "group": "global_character",
      "bus": "Foley_Player",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 0.5,
      "prompt_influence": 0.75,
      "loop": false,
      "trim_silence": true,
      "target_tp": -4.0,
      "output_rel_path": "foley/chotu/sfx_chotu_step_wet_cobble_crouch_03.wav",
      "prompt": "Whisper-quiet close-mic foley of a tiny bare foot creeping stealthily onto damp stone. Barely audible soft skin brush and tiny water tension sound, miniature scale, zero impact thud, completely dry isolated foley, no background noise, no reverb."
    },
    {
      "id": "sfx_chotu_step_wet_cobble_sprint_01",
      "group": "global_character",
      "bus": "Foley_Player",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 0.5,
      "prompt_influence": 0.65,
      "loop": false,
      "trim_silence": true,
      "target_tp": -2.5,
      "output_rel_path": "foley/chotu/sfx_chotu_step_wet_cobble_sprint_01.wav",
      "prompt": "Quick, sharp close-mic foley of a tiny barefoot figure running on wet cobblestone. Crisp wet foot slap with a small energetic splash of surface water droplets, light miniature weight, urgent and snappy, isolated studio foley, no rain, no reverb."
    },
    {
      "id": "sfx_chotu_step_wet_cobble_sprint_02",
      "group": "global_character",
      "bus": "Foley_Player",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 0.5,
      "prompt_influence": 0.65,
      "loop": false,
      "trim_silence": true,
      "target_tp": -2.5,
      "output_rel_path": "foley/chotu/sfx_chotu_step_wet_cobble_sprint_02.wav",
      "prompt": "Quick, sharp close-mic foley of a tiny barefoot figure running on wet cobblestone. Crisp wet foot slap with a small energetic splash of surface water droplets, light miniature weight, urgent and snappy, isolated studio foley, no rain, no reverb."
    },
    {
      "id": "sfx_chotu_step_wet_cobble_sprint_03",
      "group": "global_character",
      "bus": "Foley_Player",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 0.5,
      "prompt_influence": 0.65,
      "loop": false,
      "trim_silence": true,
      "target_tp": -2.5,
      "output_rel_path": "foley/chotu/sfx_chotu_step_wet_cobble_sprint_03.wav",
      "prompt": "Quick, sharp close-mic foley of a tiny barefoot figure running on wet cobblestone. Crisp wet foot slap with a small energetic splash of surface water droplets, light miniature weight, urgent and snappy, isolated studio foley, no rain, no reverb."
    },
    {
      "id": "sfx_chotu_step_wet_cobble_sprint_04",
      "group": "global_character",
      "bus": "Foley_Player",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 0.5,
      "prompt_influence": 0.65,
      "loop": false,
      "trim_silence": true,
      "target_tp": -2.5,
      "output_rel_path": "foley/chotu/sfx_chotu_step_wet_cobble_sprint_04.wav",
      "prompt": "Quick, sharp close-mic foley of a tiny barefoot figure running on wet cobblestone. Crisp wet foot slap with a small energetic splash of surface water droplets, light miniature weight, urgent and snappy, isolated studio foley, no rain, no reverb."
    },
    {
      "id": "sfx_chotu_step_mossy_stone_01",
      "group": "global_character",
      "bus": "Foley_Player",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 0.5,
      "prompt_influence": 0.68,
      "loop": false,
      "trim_silence": true,
      "target_tp": -3.0,
      "output_rel_path": "foley/chotu/sfx_chotu_step_mossy_stone_01.wav",
      "prompt": "Soft close-mic foley of a tiny bare foot stepping onto damp moss-covered sandstone. Muted earthy squish blended with fine wet sand grit, small miniature scale, quiet tactile texture, isolated dry studio recording, no background ambience."
    },
    {
      "id": "sfx_chotu_step_mossy_stone_02",
      "group": "global_character",
      "bus": "Foley_Player",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 0.5,
      "prompt_influence": 0.68,
      "loop": false,
      "trim_silence": true,
      "target_tp": -3.0,
      "output_rel_path": "foley/chotu/sfx_chotu_step_mossy_stone_02.wav",
      "prompt": "Soft close-mic foley of a tiny bare foot stepping onto damp moss-covered sandstone. Muted earthy squish blended with fine wet sand grit, small miniature scale, quiet tactile texture, isolated dry studio recording, no background ambience."
    },
    {
      "id": "sfx_chotu_step_mossy_stone_03",
      "group": "global_character",
      "bus": "Foley_Player",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 0.5,
      "prompt_influence": 0.68,
      "loop": false,
      "trim_silence": true,
      "target_tp": -3.0,
      "output_rel_path": "foley/chotu/sfx_chotu_step_mossy_stone_03.wav",
      "prompt": "Soft close-mic foley of a tiny bare foot stepping onto damp moss-covered sandstone. Muted earthy squish blended with fine wet sand grit, small miniature scale, quiet tactile texture, isolated dry studio recording, no background ambience."
    },
    {
      "id": "sfx_puddle_splash_step_walk_01",
      "group": "global_character",
      "bus": "Foley_Player",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 0.6,
      "prompt_influence": 0.62,
      "loop": false,
      "trim_silence": true,
      "target_tp": -2.5,
      "output_rel_path": "foley/chotu/sfx_puddle_splash_step_walk_01.wav",
      "prompt": "Crisp close-mic water foley of a tiny foot stepping into a shallow rainwater puddle on stone. Distinct liquid plop and gentle rippling splash, miniature scale, clear water droplets settling, isolated studio foley, no rain, no reverb."
    },
    {
      "id": "sfx_puddle_splash_step_walk_02",
      "group": "global_character",
      "bus": "Foley_Player",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 0.6,
      "prompt_influence": 0.62,
      "loop": false,
      "trim_silence": true,
      "target_tp": -2.5,
      "output_rel_path": "foley/chotu/sfx_puddle_splash_step_walk_02.wav",
      "prompt": "Crisp close-mic water foley of a tiny foot stepping into a shallow rainwater puddle on stone. Distinct liquid plop and gentle rippling splash, miniature scale, clear water droplets settling, isolated studio foley, no rain, no reverb."
    },
    {
      "id": "sfx_puddle_splash_step_walk_03",
      "group": "global_character",
      "bus": "Foley_Player",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 0.6,
      "prompt_influence": 0.62,
      "loop": false,
      "trim_silence": true,
      "target_tp": -2.5,
      "output_rel_path": "foley/chotu/sfx_puddle_splash_step_walk_03.wav",
      "prompt": "Crisp close-mic water foley of a tiny foot stepping into a shallow rainwater puddle on stone. Distinct liquid plop and gentle rippling splash, miniature scale, clear water droplets settling, isolated studio foley, no rain, no reverb."
    },
    {
      "id": "sfx_puddle_splash_step_sprint_01",
      "group": "global_character",
      "bus": "Foley_Player",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 0.7,
      "prompt_influence": 0.60,
      "loop": false,
      "trim_silence": true,
      "target_tp": -1.5,
      "output_rel_path": "foley/chotu/sfx_puddle_splash_step_sprint_01.wav",
      "prompt": "Sharp close-mic foley of a small figure splashing rapidly through a shallow rainwater puddle. Energetic spray of water droplets hitting wet stone, high-frequency liquid burst, urgent stealth-breaking splash, isolated studio foley, no background ambience."
    },
    {
      "id": "sfx_puddle_splash_step_sprint_02",
      "group": "global_character",
      "bus": "Foley_Player",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 0.7,
      "prompt_influence": 0.60,
      "loop": false,
      "trim_silence": true,
      "target_tp": -1.5,
      "output_rel_path": "foley/chotu/sfx_puddle_splash_step_sprint_02.wav",
      "prompt": "Sharp close-mic foley of a small figure splashing rapidly through a shallow rainwater puddle. Energetic spray of water droplets hitting wet stone, high-frequency liquid burst, urgent stealth-breaking splash, isolated studio foley, no background ambience."
    },
    {
      "id": "sfx_puddle_splash_step_sprint_03",
      "group": "global_character",
      "bus": "Foley_Player",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 0.7,
      "prompt_influence": 0.60,
      "loop": false,
      "trim_silence": true,
      "target_tp": -1.5,
      "output_rel_path": "foley/chotu/sfx_puddle_splash_step_sprint_03.wav",
      "prompt": "Sharp close-mic foley of a small figure splashing rapidly through a shallow rainwater puddle. Energetic spray of water droplets hitting wet stone, high-frequency liquid burst, urgent stealth-breaking splash, isolated studio foley, no background ambience."
    },
    {
      "id": "sfx_chotu_jump_takeoff_01",
      "group": "global_character",
      "bus": "Foley_Player",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 0.5,
      "prompt_influence": 0.65,
      "loop": false,
      "trim_silence": true,
      "target_tp": -3.0,
      "output_rel_path": "foley/chotu/sfx_chotu_jump_takeoff_01.wav",
      "prompt": "Quick subtle foley of a tiny figure springing upward from wet stone: a light bare-foot push-off combined with a brief rustle of a damp cotton jute hood and a soft muffled exhale of effort. Miniature scale, snappy and clean, isolated dry foley."
    },
    {
      "id": "sfx_chotu_jump_takeoff_02",
      "group": "global_character",
      "bus": "Foley_Player",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 0.5,
      "prompt_influence": 0.65,
      "loop": false,
      "trim_silence": true,
      "target_tp": -3.0,
      "output_rel_path": "foley/chotu/sfx_chotu_jump_takeoff_02.wav",
      "prompt": "Quick subtle foley of a tiny figure springing upward from wet stone: a light bare-foot push-off combined with a brief rustle of a damp cotton jute hood and a soft muffled exhale of effort. Miniature scale, snappy and clean, isolated dry foley."
    },
    {
      "id": "sfx_chotu_land_wet_stone_01",
      "group": "global_character",
      "bus": "Foley_Player",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 0.5,
      "prompt_influence": 0.65,
      "loop": false,
      "trim_silence": true,
      "target_tp": -2.5,
      "output_rel_path": "foley/chotu/sfx_chotu_land_wet_stone_01.wav",
      "prompt": "Tactile close-mic foley of a tiny barefoot figure landing from a short jump onto wet cobblestone. Double wet foot slap with a brief damp cloth settle and tiny water spray, light miniature weight, crisp transient, no heavy bass thud, isolated foley."
    },
    {
      "id": "sfx_chotu_land_wet_stone_02",
      "group": "global_character",
      "bus": "Foley_Player",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 0.5,
      "prompt_influence": 0.65,
      "loop": false,
      "trim_silence": true,
      "target_tp": -2.5,
      "output_rel_path": "foley/chotu/sfx_chotu_land_wet_stone_02.wav",
      "prompt": "Tactile close-mic foley of a tiny barefoot figure landing from a short jump onto wet cobblestone. Double wet foot slap with a brief damp cloth settle and tiny water spray, light miniature weight, crisp transient, no heavy bass thud, isolated foley."
    },
    {
      "id": "sfx_chotu_land_wet_stone_03",
      "group": "global_character",
      "bus": "Foley_Player",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 0.5,
      "prompt_influence": 0.65,
      "loop": false,
      "trim_silence": true,
      "target_tp": -2.5,
      "output_rel_path": "foley/chotu/sfx_chotu_land_wet_stone_03.wav",
      "prompt": "Tactile close-mic foley of a tiny barefoot figure landing from a short jump onto wet cobblestone. Double wet foot slap with a brief damp cloth settle and tiny water spray, light miniature weight, crisp transient, no heavy bass thud, isolated foley."
    },
    {
      "id": "sfx_chotu_ledge_grab_hoist",
      "group": "global_character",
      "bus": "Foley_Player",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 0.6,
      "prompt_influence": 0.65,
      "loop": false,
      "trim_silence": true,
      "target_tp": -3.0,
      "output_rel_path": "foley/chotu/sfx_chotu_ledge_grab_hoist.wav",
      "prompt": "Close-mic foley of tiny hands slapping and gripping a wet stone ledge, followed by a brief damp fabric scrape as a small hooded figure pulls themselves up onto the stone. Subtle physical effort, tactile wet brick friction, isolated studio foley."
    },
    {
      "id": "sfx_chotu_raincoat_rustle_01",
      "group": "global_character",
      "bus": "Foley_Player",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 0.5,
      "prompt_influence": 0.70,
      "loop": false,
      "trim_silence": true,
      "target_tp": -3.5,
      "output_rel_path": "foley/chotu/sfx_chotu_raincoat_rustle_01.wav",
      "prompt": "Delicate close-mic foley of a tiny damp stitched jute and heavy cotton hooded raincoat rustling softly while crouching down. Organic woven cloth friction, quiet and subtle, no plastic vinyl crinkle, isolated dry foley."
    },
    {
      "id": "sfx_chotu_raincoat_rustle_02",
      "group": "global_character",
      "bus": "Foley_Player",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 0.5,
      "prompt_influence": 0.70,
      "loop": false,
      "trim_silence": true,
      "target_tp": -3.5,
      "output_rel_path": "foley/chotu/sfx_chotu_raincoat_rustle_02.wav",
      "prompt": "Delicate close-mic foley of a tiny damp stitched jute and heavy cotton hooded raincoat rustling softly while crouching down. Organic woven cloth friction, quiet and subtle, no plastic vinyl crinkle, isolated dry foley."
    },
    {
      "id": "sfx_chotu_breath_tense_loop",
      "group": "global_character",
      "bus": "Foley_Player",
      "format": "ogg",
      "channels": 1,
      "duration_seconds": 6.0,
      "prompt_influence": 0.55,
      "loop": true,
      "trim_silence": false,
      "target_tp": -3.0,
      "output_rel_path": "foley/chotu/sfx_chotu_breath_tense_loop.ogg",
      "prompt": "Intimate, quiet, anxious breathing of a small frightened child hiding in the dark. Soft, slightly rapid muffled inhales and exhales through the nose, vulnerable and tense, no crying or screaming, clean dry vocal foley, no background noise."
    },
    {
      "id": "sfx_player_caught_hurt_oneshot",
      "group": "global_character",
      "bus": "UI_Diegetic",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 1.2,
      "prompt_influence": 0.50,
      "loop": false,
      "trim_silence": true,
      "target_tp": -1.0,
      "output_rel_path": "foley/chotu/sfx_player_caught_hurt_oneshot.wav",
      "prompt": "Visceral dark indie horror fail-state sting: a sudden sharp low-frequency sub-bass impact combined with a brief dissonant bowed metallic screech and a quick muffled gasp cutting abruptly to silence. Punchy 1.2-second horror cue."
    },
    {
      "id": "amb_monsoon_alley_base_loop",
      "group": "stage01",
      "bus": "Ambience_Exterior",
      "format": "ogg",
      "channels": 2,
      "duration_seconds": 30.0,
      "prompt_influence": 0.40,
      "loop": true,
      "trim_silence": false,
      "target_tp": -3.0,
      "output_rel_path": "ambience/global/amb_monsoon_alley_base_loop.ogg",
      "prompt": "Continuous midnight monsoon rain pouring steadily into a narrow echoing stone back-alley. Sheets of heavy rain hitting wet cobblestones, distant corrugated tin roofs, and overflowing gutters. Dark moody atmospheric soundscape, no thunderclaps, no traffic, no voices."
    },
    {
      "id": "amb_distant_thunder_roll_oneshot_01",
      "group": "stage01",
      "bus": "Ambience_Exterior",
      "format": "wav",
      "channels": 2,
      "duration_seconds": 6.5,
      "prompt_influence": 0.45,
      "loop": false,
      "trim_silence": true,
      "target_tp": -1.5,
      "output_rel_path": "ambience/global/amb_distant_thunder_roll_oneshot_01.wav",
      "prompt": "Deep, ominous rolling monsoon thunder echoing across dense stone rooftops at midnight. Begins with a distant atmospheric crack and decays into a long cavernous sub-bass rumble. Cinematic dark horror atmosphere, clean decay."
    },
    {
      "id": "amb_distant_thunder_roll_oneshot_02",
      "group": "stage01",
      "bus": "Ambience_Exterior",
      "format": "wav",
      "channels": 2,
      "duration_seconds": 6.5,
      "prompt_influence": 0.45,
      "loop": false,
      "trim_silence": true,
      "target_tp": -1.5,
      "output_rel_path": "ambience/global/amb_distant_thunder_roll_oneshot_02.wav",
      "prompt": "Deep, ominous rolling monsoon thunder echoing across dense stone rooftops at midnight. Begins with a distant atmospheric crack and decays into a long cavernous sub-bass rumble. Cinematic dark horror atmosphere, clean decay."
    },
    {
      "id": "amb_distant_thunder_roll_oneshot_03",
      "group": "stage01",
      "bus": "Ambience_Exterior",
      "format": "wav",
      "channels": 2,
      "duration_seconds": 6.5,
      "prompt_influence": 0.45,
      "loop": false,
      "trim_silence": true,
      "target_tp": -1.5,
      "output_rel_path": "ambience/global/amb_distant_thunder_roll_oneshot_03.wav",
      "prompt": "Deep, ominous rolling monsoon thunder echoing across dense stone rooftops at midnight. Begins with a distant atmospheric crack and decays into a long cavernous sub-bass rumble. Cinematic dark horror atmosphere, clean decay."
    },
    {
      "id": "sfx_lightning_flash_crack_oneshot",
      "group": "stage01",
      "bus": "Ambience_Exterior",
      "format": "wav",
      "channels": 2,
      "duration_seconds": 1.8,
      "prompt_influence": 0.55,
      "loop": false,
      "trim_silence": true,
      "target_tp": -1.5,
      "output_rel_path": "ambience/global/sfx_lightning_flash_crack_oneshot.wav",
      "prompt": "Sharp electric high-voltage sky crack of sheet lightning splitting the night sky during a storm, brief static snap followed by a quick atmospheric air whoosh. Crisp and dramatic."
    },
    {
      "id": "sfx_s1_jute_sack_rustle_oneshot",
      "group": "stage01",
      "bus": "Foley_World",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 1.1,
      "prompt_influence": 0.65,
      "loop": false,
      "trim_silence": true,
      "target_tp": -3.0,
      "output_rel_path": "foley/stage01/sfx_s1_jute_sack_rustle_oneshot.wav",
      "prompt": "Coarse tactile close-mic foley of a tiny figure crawling out of a heavy damp burlap jute grain sack. Rough fibrous fabric scraping, shifting weight, and a soft damp thump as the sack settles. Isolated studio foley, no background rain."
    },
    {
      "id": "sfx_s1_storm_grate_rattle_oneshot",
      "group": "stage01",
      "bus": "Foley_World",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 0.85,
      "prompt_influence": 0.65,
      "loop": false,
      "trim_silence": true,
      "target_tp": -3.0,
      "output_rel_path": "foley/stage01/sfx_s1_storm_grate_rattle_oneshot.wav",
      "prompt": "Heavy rusted iron storm-drain grate rattling slightly when nudged. Hollow metallic clank with damp stone resonance, old and immovable, dark underground atmosphere, isolated foley, no rain."
    },
    {
      "id": "amb_s1_gutter_water_rush_loop",
      "group": "stage01",
      "bus": "Ambience_Exterior",
      "format": "ogg",
      "channels": 1,
      "duration_seconds": 10.0,
      "prompt_influence": 0.45,
      "loop": true,
      "trim_silence": false,
      "target_tp": -3.0,
      "output_rel_path": "ambience/stage01/amb_s1_gutter_water_rush_loop.ogg",
      "prompt": "Turbulent fast-flowing rainwater rushing through a narrow stone storm gutter drain at night. Swirling gurgling dark water current echoing against wet brick walls, ominous and dangerous from a miniature perspective."
    },
    {
      "id": "amb_s1_haveli_beacon_hum_loop",
      "group": "stage01",
      "bus": "Ambience_Exterior",
      "format": "ogg",
      "channels": 1,
      "duration_seconds": 12.0,
      "prompt_influence": 0.40,
      "loop": true,
      "trim_silence": false,
      "target_tp": -4.0,
      "output_rel_path": "ambience/stage01/amb_s1_haveli_beacon_hum_loop.ogg",
      "prompt": "Ethereal, hauntingly warm distant harmonic resonance glowing from a high ancient window in the night. Subtle glassy singing-bowl shimmer blended with a faint warm low-mid drone, mysterious and inviting."
    },
    {
      "id": "sfx_s1_shutter_creak_oneshot_01",
      "group": "stage01",
      "bus": "Foley_World",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 1.8,
      "prompt_influence": 0.60,
      "loop": false,
      "trim_silence": true,
      "target_tp": -3.0,
      "output_rel_path": "foley/stage01/sfx_s1_shutter_creak_oneshot_01.wav",
      "prompt": "Eerie slow creaking of old rain-swollen wooden shop shutters groaning on rusted iron hinges in a midnight wind gust. Deep woody strain with a tiny metallic hinge squeak, horror atmosphere, isolated foley."
    },
    {
      "id": "sfx_s1_shutter_creak_oneshot_02",
      "group": "stage01",
      "bus": "Foley_World",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 1.8,
      "prompt_influence": 0.60,
      "loop": false,
      "trim_silence": true,
      "target_tp": -3.0,
      "output_rel_path": "foley/stage01/sfx_s1_shutter_creak_oneshot_02.wav",
      "prompt": "Eerie slow creaking of old rain-swollen wooden shop shutters groaning on rusted iron hinges in a midnight wind gust. Deep woody strain with a tiny metallic hinge squeak, horror atmosphere, isolated foley."
    },
    {
      "id": "amb_s1_crawlspace_drip_loop",
      "group": "stage01",
      "bus": "Ambience_Interior",
      "format": "ogg",
      "channels": 1,
      "duration_seconds": 8.0,
      "prompt_influence": 0.45,
      "loop": true,
      "trim_silence": false,
      "target_tp": -3.0,
      "output_rel_path": "ambience/stage01/amb_s1_crawlspace_drip_loop.ogg",
      "prompt": "Claustrophobic intimate close-mic ambience inside a narrow sheltered wooden crawlspace during a rainstorm. Soft muffled drumming above with slow distinct echoing water droplets dripping onto wet stone nearby. Safe yet eerie."
    },
    {
      "id": "sfx_s1_story_diya_clue_chime",
      "group": "stage01",
      "bus": "UI_Diegetic",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 2.4,
      "prompt_influence": 0.45,
      "loop": false,
      "trim_silence": true,
      "target_tp": -3.0,
      "output_rel_path": "foley/stage01/sfx_s1_story_diya_clue_chime.wav",
      "prompt": "Melancholic ghostly environmental storytelling audio cue: a single soft hollow terracotta clay tap dissolving into a faint sorrowful breathy bamboo flute harmonic that fades away. Subtle and emotional, not a bright video-game pickup chime."
    },
    {
      "id": "amb_s1_tin_awning_patter_loop",
      "group": "stage01",
      "bus": "Ambience_Exterior",
      "format": "ogg",
      "channels": 1,
      "duration_seconds": 10.0,
      "prompt_influence": 0.50,
      "loop": true,
      "trim_silence": false,
      "target_tp": -3.0,
      "output_rel_path": "ambience/stage01/amb_s1_tin_awning_patter_loop.ogg",
      "prompt": "Heavy monsoon raindrops drumming sharply on a rusted corrugated tin shop awning. Crisp metallic rhythmic patter with hollow resonant vibration, authentic street monsoon rain."
    },
    {
      "id": "amb_s1_archway_echo_loop",
      "group": "stage01",
      "bus": "Ambience_Interior",
      "format": "ogg",
      "channels": 1,
      "duration_seconds": 10.0,
      "prompt_influence": 0.45,
      "loop": true,
      "trim_silence": false,
      "target_tp": -3.5,
      "output_rel_path": "ambience/stage01/amb_s1_archway_echo_loop.ogg",
      "prompt": "Hollow damp acoustic resonance inside a dark stone drainage archway at night. Slow echoing water drips and a faint low subterranean air draft, eerie and cavernous."
    },
    {
      "id": "sfx_rat_swarm_scurry_loop",
      "group": "stage01",
      "bus": "Enemies",
      "format": "ogg",
      "channels": 1,
      "duration_seconds": 6.0,
      "prompt_influence": 0.55,
      "loop": true,
      "trim_silence": false,
      "target_tp": -2.5,
      "output_rel_path": "enemies/rats/sfx_rat_swarm_scurry_loop.ogg",
      "prompt": "Unsettling dense swarm of wet alley rats skittering and chittering in a dark stone drain. Dozens of tiny claws scratching rapidly on wet stone, overlapping agitated squeaks and wet fur rustling. Creepy stealth-horror threat."
    },
    {
      "id": "sfx_rat_swarm_hiss_surge_oneshot",
      "group": "stage01",
      "bus": "Enemies",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 1.1,
      "prompt_influence": 0.60,
      "loop": false,
      "trim_silence": true,
      "target_tp": -1.5,
      "output_rel_path": "enemies/rats/sfx_rat_swarm_hiss_surge_oneshot.wav",
      "prompt": "Aggressive collective hiss and frantic surging screech of a rat swarm lunging forward in the dark. Sharp wet chittering warning burst with rapid claw scrabbling, terrifying and immediate."
    },
    {
      "id": "sfx_rat_swarm_scatter_oneshot",
      "group": "stage01",
      "bus": "Enemies",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 1.8,
      "prompt_influence": 0.55,
      "loop": false,
      "trim_silence": true,
      "target_tp": -2.0,
      "output_rel_path": "enemies/rats/sfx_rat_swarm_scatter_oneshot.wav",
      "prompt": "Panicked high-pitched squealing and chaotic scattering of dozens of rats fleeing rapidly away into a stone drainpipe. Rapid wet paw patter fading quickly into echoing distance, satisfying relief."
    },
    {
      "id": "sfx_s1_drainpipe_drip_ping_01",
      "group": "stage01",
      "bus": "Foley_World",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 0.6,
      "prompt_influence": 0.65,
      "loop": false,
      "trim_silence": true,
      "target_tp": -3.0,
      "output_rel_path": "foley/stage01/sfx_s1_drainpipe_drip_ping_01.wav",
      "prompt": "Single heavy rainwater drop falling from a roof and striking a hollow rusted cast-iron drainpipe with a resonant metallic water ping. Clear atmospheric night detail, isolated foley, no background rain."
    },
    {
      "id": "sfx_s1_drainpipe_drip_ping_02",
      "group": "stage01",
      "bus": "Foley_World",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 0.6,
      "prompt_influence": 0.65,
      "loop": false,
      "trim_silence": true,
      "target_tp": -3.0,
      "output_rel_path": "foley/stage01/sfx_s1_drainpipe_drip_ping_02.wav",
      "prompt": "Single heavy rainwater drop falling from a roof and striking a hollow rusted cast-iron drainpipe with a resonant metallic water ping. Clear atmospheric night detail, isolated foley, no background rain."
    },
    {
      "id": "sfx_s1_drainpipe_drip_ping_03",
      "group": "stage01",
      "bus": "Foley_World",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 0.6,
      "prompt_influence": 0.65,
      "loop": false,
      "trim_silence": true,
      "target_tp": -3.0,
      "output_rel_path": "foley/stage01/sfx_s1_drainpipe_drip_ping_03.wav",
      "prompt": "Single heavy rainwater drop falling from a roof and striking a hollow rusted cast-iron drainpipe with a resonant metallic water ping. Clear atmospheric night detail, isolated foley, no background rain."
    },
    {
      "id": "sfx_s1_distant_dog_bark_foreshadow",
      "group": "stage01",
      "bus": "Enemies",
      "format": "wav",
      "channels": 1,
      "duration_seconds": 2.2,
      "prompt_influence": 0.55,
      "loop": false,
      "trim_silence": true,
      "target_tp": -2.5,
      "output_rel_path": "enemies/foreshadow/sfx_s1_distant_dog_bark_foreshadow.wav",
      "prompt": "Distant, hollow, menacing double bark and low growl of a large feral street dog echoing down a rain-soaked brick alleyway at midnight. Muffled by distance and wet stone walls, ominous horror foreshadowing."
    },
    {
      "id": "mus_act1_stem01_tanpura_drone_loop",
      "group": "stage01",
      "bus": "Music_Adaptive",
      "format": "ogg",
      "channels": 2,
      "duration_seconds": 30.0,
      "prompt_influence": 0.35,
      "loop": true,
      "trim_silence": false,
      "target_tp": -3.0,
      "output_rel_path": "music/adaptive_act1/mus_act1_stem01_tanpura_drone_loop.ogg",
      "prompt": "Dark minimalist Indian horror ambient drone at 60 BPM in D Phrygian. Deep resonant low-pitched acoustic tanpura drone blended with a warm dark sub-bass hum, very sparse, haunting, cavernous night atmosphere, no percussion, no melody."
    },
    {
      "id": "mus_act1_stem02_bansuri_motif_loop",
      "group": "stage01",
      "bus": "Music_Adaptive",
      "format": "ogg",
      "channels": 2,
      "duration_seconds": 30.0,
      "prompt_influence": 0.35,
      "loop": true,
      "trim_silence": false,
      "target_tp": -3.0,
      "output_rel_path": "music/adaptive_act1/mus_act1_stem02_bansuri_motif_loop.ogg",
      "prompt": "Eerie solitary breathy Indian bamboo bansuri flute playing a very sparse slow melancholic 3-note motif in D Phrygian at 60 BPM with long pauses of silence and dark hall reverb. Bittersweet, fragile cinematic horror, no drums."
    },
    {
      "id": "mus_act1_stem03_sarangi_dissonance_loop",
      "group": "stage01",
      "bus": "Music_Adaptive",
      "format": "ogg",
      "channels": 2,
      "duration_seconds": 30.0,
      "prompt_influence": 0.35,
      "loop": true,
      "trim_silence": false,
      "target_tp": -3.0,
      "output_rel_path": "music/adaptive_act1/mus_act1_stem03_sarangi_dissonance_loop.ogg",
      "prompt": "Tense unsettling bowed Indian sarangi strings playing slow scraping microtonal dissonant swells and eerie glissandos in D Phrygian at 60 BPM. Dark psychological horror score, creeping dread, raw horsehair bow texture, no percussion."
    },
    {
      "id": "mus_act1_stem04_dholak_heartbeat_loop",
      "group": "stage01",
      "bus": "Music_Adaptive",
      "format": "ogg",
      "channels": 2,
      "duration_seconds": 30.0,
      "prompt_influence": 0.35,
      "loop": true,
      "trim_silence": false,
      "target_tp": -2.5,
      "output_rel_path": "music/adaptive_act1/mus_act1_stem04_dholak_heartbeat_loop.ogg",
      "prompt": "Low muffled visceral heartbeat-like percussion played on a heavily damped bass dholak drum at 60 BPM. Deep double-thump pulse with subtle dark tension tremolo, ominous stealth-horror pursuit energy, dry low-end focus."
    },
    {
      "id": "sfx_ui_checkpoint_ember_oneshot",
      "group": "stage01",
      "bus": "UI_Diegetic",
      "format": "wav",
      "channels": 2,
      "duration_seconds": 1.5,
      "prompt_influence": 0.55,
      "loop": false,
      "trim_silence": true,
      "target_tp": -3.0,
      "output_rel_path": "ui/sfx_ui_checkpoint_ember_oneshot.wav",
      "prompt": "Subtle warm barely-there diegetic checkpoint sound: a soft ember crackle paired with a single quiet muted brass bell harmonic that decays warmly. Non-intrusive, atmospheric dark fantasy."
    },
    {
      "id": "sfx_ui_menu_hover_oneshot",
      "group": "stage01",
      "bus": "UI_Diegetic",
      "format": "wav",
      "channels": 2,
      "duration_seconds": 0.5,
      "prompt_influence": 0.75,
      "loop": false,
      "trim_silence": true,
      "target_tp": -4.0,
      "output_rel_path": "ui/sfx_ui_menu_hover_oneshot.wav",
      "prompt": "Ultra-subtle tactile UI hover sound: a tiny single soft dry wooden tap, dark and minimalist, completely dry studio foley, no reverb."
    },
    {
      "id": "sfx_ui_menu_select_oneshot",
      "group": "stage01",
      "bus": "UI_Diegetic",
      "format": "wav",
      "channels": 2,
      "duration_seconds": 0.65,
      "prompt_influence": 0.60,
      "loop": false,
      "trim_silence": true,
      "target_tp": -3.0,
      "output_rel_path": "ui/sfx_ui_menu_select_oneshot.wav",
      "prompt": "Minimalist atmospheric UI confirm sound: a gentle low resonant terracotta clay and muted brass strike with a short warm decay, somber and handcrafted."
    },
    {
      "id": "sfx_ui_pause_open_close_oneshot",
      "group": "stage01",
      "bus": "UI_Diegetic",
      "format": "wav",
      "channels": 2,
      "duration_seconds": 0.5,
      "prompt_influence": 0.65,
      "loop": false,
      "trim_silence": true,
      "target_tp": -3.5,
      "output_rel_path": "ui/sfx_ui_pause_open_close_oneshot.wav",
      "prompt": "Soft low-passed air whoosh like stepping behind a heavy cloth curtain, subtle, smooth, and warm, isolated foley."
    }
  ]
}

```

---

### 2. Python Batch Generator & FFmpeg Post-Processor (`build_chotu_stage01_audio.py`)

Uses only Python's standard library (`urllib.request`, `json`, `subprocess`, `pathlib`) plus `ffmpeg` in your system `PATH`. It skips files that already exist so you can safely resume if you hit rate limits or run in batches.

```python
#!/usr/bin/env python3
"""
Chotu — ElevenLabs Sound Effects Batch Generator & Godot 4.7+ FFmpeg Post-Processor
Processes all 60 Stage 01 & Global Character audio assets from chotu_stage01_audio_manifest.json.
"""

import argparse
import json
import os
import shutil
import subprocess
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

ELEVENLABS_SFX_URL = "https://api.elevenlabs.io/v1/sound-generation?output_format=mp3_44100_128"


def check_ffmpeg() -> None:
    if shutil.which("ffmpeg") is None:
        sys.exit("Error: 'ffmpeg' not found in PATH. Install FFmpeg before running this script.")


def call_elevenlabs_sfx(
    api_key: str,
    text: str,
    duration_seconds: float,
    prompt_influence: float,
    loop: bool,
    raw_mp3_path: Path,
    max_retries: int = 4,
) -> None:
    raw_mp3_path.parent.mkdir(parents=True, exist_ok=True)
    payload = json.dumps(
        {
            "text": text,
            "duration_seconds": duration_seconds,
            "prompt_influence": prompt_influence,
            "loop": loop,
        }
    ).encode("utf-8")

    headers = {
        "xi-api-key": api_key,
        "Content-Type": "application/json",
        "Accept": "audio/mpeg",
    }

    for attempt in range(1, max_retries + 1):
        req = urllib.request.Request(ELEVENLABS_SFX_URL, data=payload, headers=headers, method="POST")
        try:
            with urllib.request.urlopen(req, timeout=90) as resp:
                audio_bytes = resp.read()
                if not audio_bytes:
                    raise RuntimeError("Received empty audio response from ElevenLabs.")
                raw_mp3_path.write_bytes(audio_bytes)
                return
        except urllib.error.HTTPError as exc:
            err_body = exc.read().decode("utf-8", errors="ignore")
            if exc.code in (429, 500, 502, 503, 504) and attempt < max_retries:
                wait_sec = 2 ** attempt
                print(f"    [Retry {attempt}/{max_retries}] HTTP {exc.code}, waiting {wait_sec}s...")
                time.sleep(wait_sec)
                continue
            raise RuntimeError(f"ElevenLabs API HTTP {exc.code}: {err_body}") from exc
        except Exception as exc:
            if attempt < max_retries:
                wait_sec = 2 ** attempt
                print(f"    [Retry {attempt}/{max_retries}] {exc}, waiting {wait_sec}s...")
                time.sleep(wait_sec)
                continue
            raise


def process_with_ffmpeg(
    raw_mp3_path: Path,
    final_path: Path,
    sample_rate: int,
    channels: int,
    fmt: str,
    trim_silence: bool,
    target_tp: float,
) -> None:
    final_path.parent.mkdir(parents=True, exist_ok=True)
    filters = []

    if trim_silence:
        # Trim leading and trailing silence below -55 dB while preserving natural decay
        filters.append(
            "silenceremove=start_periods=1:start_threshold=-55dB:stop_periods=-1:stop_threshold=-55dB"
        )

    # Loudness normalization & true-peak ceiling for Godot bus headroom
    integrated_lufs = -16.0 if fmt == "wav" else -18.0
    filters.append(f"loudnorm=I={integrated_lufs}:TP={target_tp}:LRA=11")

    cmd = [
        "ffmpeg",
        "-y",
        "-hide_banner",
        "-loglevel",
        "error",
        "-i",
        str(raw_mp3_path),
        "-ac",
        str(channels),
        "-ar",
        str(sample_rate),
        "-af",
        ",".join(filters),
    ]

    if fmt == "wav":
        cmd.extend(["-c:a", "pcm_s16le", str(final_path)])
    elif fmt == "ogg":
        cmd.extend(["-c:a", "libvorbis", "-q:a", "6", str(final_path)])
    else:
        raise ValueError(f"Unsupported output format: {fmt}")

    subprocess.run(cmd, check=True)


def main() -> None:
    parser = argparse.ArgumentParser(description="Generate & post-process Chotu Stage 01 audio.")
    parser.add_argument(
        "--manifest",
        default="chotu_stage01_audio_manifest.json",
        help="Path to JSON manifest file.",
    )
    parser.add_argument(
        "--group",
        choices=["all", "global_character", "stage01"],
        default="all",
        help="Filter which asset group to build.",
    )
    parser.add_argument(
        "--process-only",
        action="store_true",
        help="Skip API generation and run FFmpeg on existing raw_audio/*.mp3 files.",
    )
    parser.add_argument(
        "--force",
        action="store_true",
        help="Regenerate and overwrite files even if they already exist.",
    )
    parser.add_argument(
        "--delay",
        type=float,
        default=0.6,
        help="Seconds to pause between ElevenLabs API calls to avoid rate limits.",
    )
    args = parser.parse_args()

    check_ffmpeg()

    manifest_path = Path(args.manifest)
    if not manifest_path.exists():
        sys.exit(f"Manifest not found: {manifest_path}")

    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    raw_dir = Path(manifest["raw_dir"])
    output_root = Path(manifest["output_root"])
    sample_rate = int(manifest.get("sample_rate", 48000))

    api_key = os.environ.get("ELEVENLABS_API_KEY", "").strip()
    if not args.process_only and not api_key:
        sys.exit("Error: Set ELEVENLABS_API_KEY environment variable (or pass --process-only).")

    assets = [
        item
        for item in manifest["assets"]
        if args.group == "all" or item["group"] == args.group
    ]

    total = len(assets)
    print(f"Processing {total} audio assets (group='{args.group}')...")

    for idx, asset in enumerate(assets, start=1):
        asset_id = asset["id"]
        raw_mp3 = raw_dir / f"{asset_id}.mp3"
        final_out = output_root / asset["output_rel_path"]

        print(f"[{idx:02d}/{total:02d}] {asset_id} -> {final_out}")

        if not args.process_only:
            if raw_mp3.exists() and not args.force:
                print("    Raw MP3 cached; skipping API call.")
            else:
                call_elevenlabs_sfx(
                    api_key=api_key,
                    text=asset["prompt"],
                    duration_seconds=float(asset["duration_seconds"]),
                    prompt_influence=float(asset["prompt_influence"]),
                    loop=bool(asset["loop"]),
                    raw_mp3_path=raw_mp3,
                )
                time.sleep(args.delay)

        if not raw_mp3.exists():
            print(f"    WARNING: Missing raw file {raw_mp3}; skipping FFmpeg step.")
            continue

        if final_out.exists() and not args.force:
            print("    Final Godot asset exists; skipping FFmpeg step.")
            continue

        process_with_ffmpeg(
            raw_mp3_path=raw_mp3,
            final_path=final_out,
            sample_rate=sample_rate,
            channels=int(asset["channels"]),
            fmt=asset["format"],
            trim_silence=bool(asset.get("trim_silence", False)),
            target_tp=float(asset.get("target_tp", -3.0)),
        )

    print("Done! All requested Godot audio assets are ready.")


if __name__ == "__main__":
    main()

```

---

### 3. Quick Run Commands

```bash
# 1. Generate all 60 files via ElevenLabs API + convert to Godot WAV/OGG
export ELEVENLABS_API_KEY="your_elevenlabs_api_key"
python3 build_chotu_stage01_audio.py

# 2. Or build only the 30 global Chotu character sounds first
python3 build_chotu_stage01_audio.py --group global_character

# 3. Or convert raw MP3s already generated via elevenlabs-mcp
python3 build_chotu_stage01_audio.py --process-only

```