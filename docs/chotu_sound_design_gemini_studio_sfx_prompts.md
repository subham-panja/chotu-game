# *Chotu* — Master Sound Design & ElevenLabs SFX Production Blueprint

* **Document ID:** `sound_design.md` (v2.0 — ElevenLabs MCP & Act I, Stage 01 Production Spec)
* **Companion Documents:** `core_game_design_document_pc.md` (`GDD_pc.md`), `level_design_document_pc.md` (`LEVELS_pc_master_blueprint.md`)
* **Engine & Audio Backend:** Godot `4.7.2` (`WASAPI` / `PulseAudio` / `CoreAudio` | 48 kHz internal mix)
* **Generation Pipeline:** ElevenLabs Sound Effects API (`elevenlabs-mcp` via Antigravity Direct Integration) + FFmpeg Post-Processing
* **Scope:** Global Character Audio (Reusable Across Stages 01–10) + Act I, Stage 01 (*The Flooded Back-Alley*, $X = 0.0\text{ u} \rightarrow 110.0\text{ u}$)

---

## 1. Master Asset Checklist: Stage 01 & Global Character Sounds

Generate **60 total audio files** (**37 unique sound events** + variation takes) to complete Stage 01. **Part A** covers all character audio (built once and reused across every stage of the game), and **Part B** covers everything specific to Stage 01.

### Part A: Global Character Sounds (Chotu — Used Across All Stages)

*12 sound events | 30 files total*

| # | Asset ID | Variations | Type | Format | Status | Purpose |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `sfx_chotu_step_wet_cobble_walk` | `_01` to `_04` | One-Shot | Mono `.wav` | `[x] Generated (4/4)` | Standard movement on wet stone |
| 2 | `sfx_chotu_step_wet_cobble_crouch` | `_01` to `_03` | One-Shot | Mono `.wav` | `[x] Generated (3/3)` | Near-silent stealth creeping (`noise = 0.05`) |
| 3 | `sfx_chotu_step_wet_cobble_sprint` | `_01` to `_04` | One-Shot | Mono `.wav` | `[x] Generated (4/4)` | Urgent running (`noise = 0.85`) |
| 4 | `sfx_chotu_step_mossy_stone` | `_01` to `_03` | One-Shot | Mono `.wav` | `[x] Generated (3/3)` | Damp moss-covered stone steps |
| 5 | `sfx_puddle_splash_step_walk` | `_01` to `_03` | One-Shot | Mono `.wav` | `[x] Generated (3/3)` | Walking through shallow puddles (`noise = 0.35`) |
| 6 | `sfx_puddle_splash_step_sprint` | `_01` to `_03` | One-Shot | Mono `.wav` | `[x] Generated (3/3)` | Sprinting through puddles (`noise = 0.95`) |
| 7 | `sfx_chotu_jump_takeoff` | `_01` to `_02` | One-Shot | Mono `.wav` | `[x] Generated (2/2)` | Jump push-off + raincoat flick |
| 8 | `sfx_chotu_land_wet_stone` | `_01` to `_03` | One-Shot | Mono `.wav` | `[x] Generated (3/3)` | Airborne landing impact on stone |
| 9 | `sfx_chotu_ledge_grab_hoist` | `_01` | One-Shot | Mono `.wav` | `[x] Generated (1/1)` | Two-handed wet ledge grab and pull-up |
| 10 | `sfx_chotu_raincoat_rustle` | `_01` to `_02` | One-Shot | Mono `.wav` | `[x] Generated (2/2)` | Entering/exiting crouch or sharp turns |
| 11 | `sfx_chotu_breath_tense_loop` | `_01` | Loop (`6.0s`) | Mono `.ogg` | `[x] Generated (1/1)` | Dynamic fear breathing scaled by tension ($T$) |
| 12 | `sfx_player_caught_hurt_oneshot` | `_01` | One-Shot | Mono `.wav` | `[x] Generated (1/1)` | Fail-state impact/gasp before respawn |

### Part B: Stage 01 World, Ambience, Enemies, Adaptive Score & UI

*25 sound events | 30 files total*

| # | Asset ID | Variations | Type | Format | Status | Stage 01 Location / Role |
| --- | --- | --- | --- | --- | --- | --- |
| 13 | `amb_monsoon_alley_base_loop` | `_01` | Loop (`30.0s`) | Stereo `.ogg` | `[x] Generated (1/1)` | Global rain bed (LPF `1400 Hz` in crawlspaces) |
| 14 | `amb_distant_thunder_roll_oneshot` | `_01` to `_03` | One-Shot | Stereo `.wav` | `[x] Generated (3/3)` | Post-lightning rumble & periodic weather |
| 15 | `sfx_lightning_flash_crack_oneshot` | `_01` | One-Shot | Stereo `.wav` | `[x] Generated (1/1)` | Synced with lightning flash at `X = 8.0` |
| 16 | `sfx_s1_jute_sack_rustle_oneshot` | `_01` | One-Shot | Mono `.wav` | `[x] Generated (1/1)` | Beat 1.1 spawn movement (`X = 0.0`) |
| 17 | `sfx_s1_storm_grate_rattle_oneshot` | `_01` | One-Shot | Mono `.wav` | `[x] Generated (1/1)` | Beat 1.1 blocked left drain grate (`X = -2.0`) |
| 18 | `amb_s1_gutter_water_rush_loop` | `_01` | Loop (`10.0s`) | Mono `.ogg` | `[x] Generated (1/1)` | Beat 1.1 lethal water gap warning (`X = 15.6`) |
| 19 | `amb_s1_haveli_beacon_hum_loop` | `_01` | Loop (`12.0s`) | Mono `.ogg` | `[x] Generated (1/1)` | Distant Haveli window landmark (`X = 95.0`) |
| 20 | `sfx_s1_shutter_creak_oneshot` | `_01` to `_02` | One-Shot | Mono `.wav` | `[x] Generated (2/2)` | Beat 1.2 fallen teal shutter (`X = 32.0`) |
| 21 | `amb_s1_crawlspace_drip_loop` | `_01` | Loop (`8.0s`) | Mono `.ogg` | `[x] Generated (1/1)` | Beat 1.2 sheltered crawlspace interior (`X = 32.0`) |
| 22 | `sfx_s1_story_diya_clue_chime` | `_01` | One-Shot | Mono `.wav` | `[x] Generated (1/1)` | Beat 1.2 extinguished clay diya prop (`X = 33.5`) |
| 23 | `amb_s1_tin_awning_patter_loop` | `_01` | Loop (`10.0s`) | Mono `.ogg` | `[x] Generated (1/1)` | Beat 1.2 paan stall corrugated tin roof (`X = 43.0`) |
| 24 | `amb_s1_archway_echo_loop` | `_01` | Loop (`10.0s`) | Mono `.ogg` | `[x] Generated (1/1)` | Beat 1.3 Mughal drainage archway (`X = 68.0`) |
| 25 | `sfx_rat_swarm_scurry_loop` | `_01` | Loop (`6.0s`) | Mono `.ogg` | `[x] Generated (1/1)` | Beat 1.3 `RatSwarm_01` idle swarm (`X = 68.0`) |
| 26 | `sfx_rat_swarm_hiss_surge_oneshot` | `_01` | One-Shot | Mono `.wav` | `[x] Generated (1/1)` | Beat 1.3 `RatSwarm_01` lunge warning |
| 27 | `sfx_rat_swarm_scatter_oneshot` | `_01` | One-Shot | Mono `.wav` | `[x] Generated (1/1)` | Beat 1.3 `RatSwarm_01` light-repel flee |
| 28 | `sfx_s1_drainpipe_drip_ping` | `_01` to `_03` | One-Shot | Mono `.wav` | `[x] Generated (3/3)` | Beat 1.4 foreground iron pipe (`X = 88.0`) |
| 29 | `sfx_s1_distant_dog_bark_foreshadow` | `_01` | One-Shot | Mono `.wav` | `[x] Generated (1/1)` | Beat 1.4 Stage 02 `DogStalker` tease (`X = 96.0`) |
| 30 | `mus_act1_stem01_tanpura_drone_loop` | `_01` | Loop (`30.0s`) | Stereo `.ogg` | `[x] Generated (1/1)` | Adaptive Score: Baseline drone ($T: 0.0 \rightarrow 1.0$) |
| 31 | `mus_act1_stem02_bansuri_motif_loop` | `_01` | Loop (`30.0s`) | Stereo `.ogg` | `[x] Generated (1/1)` | Adaptive Score: Safe/wonder flute ($T: 0.0 \rightarrow 0.35$) |
| 32 | `mus_act1_stem03_sarangi_dissonance_loop` | `_01` | Loop (`30.0s`) | Stereo `.ogg` | `[x] Generated (1/1)` | Adaptive Score: Threat tension ($T: 0.35 \rightarrow 1.0$) |
| 33 | `mus_act1_stem04_dholak_heartbeat_loop` | `_01` | Loop (`30.0s`) | Stereo `.ogg` | `[x] Generated (1/1)` | Adaptive Score: Pursuit panic ($T: 0.65 \rightarrow 1.0$) |
| 34 | `sfx_ui_checkpoint_ember_oneshot` | `_01` | One-Shot | Stereo `.wav` | `[x] Generated (1/1)` | Diegetic checkpoint activation (`CP_01A`/`01B`) |
| 35 | `sfx_ui_menu_hover_oneshot` | `_01` | One-Shot | Stereo `.wav` | `[x] Generated (1/1)` | Minimalist UI hover tick |
| 36 | `sfx_ui_menu_select_oneshot` | `_01` | One-Shot | Stereo `.wav` | `[x] Generated (1/1)` | Minimalist UI confirm strike |
| 37 | `sfx_ui_pause_open_close_oneshot` | `_01` | One-Shot | Stereo `.wav` | `[x] Generated (1/1)` | Pause curtain air-whoosh transition |

---

## 2. Audio Direction & Godot 4.7+ Bus Architecture

### 2.1 The Miniature Scale Acoustic Rule

Chotu is **$8\text{ cm}$ ($3\text{ inches}$) tall** in a monsoon-drenched Old Delhi back-alley:

* **Chotu's Foley is Intimate & Delicate:** Close-mic'd, dry-to-lightly-wet foley (tiny bare feet slapping wet stone, crisp jute/cotton raincoat rustle, delicate breath). Zero heavy "hero boot" thuds.
* **World & Weather are Monumental:** Raindrops hitting corrugated tin roofs sound like distant artillery; overflowing gutter drains sound like roaring rivers; a creaking wooden shutter sounds like a ship's hull groaning.
* **Zero-HUD Audio Readability:**
* **Noise Footprint ($N$):** Puddle splashes and sprinting steps sound noticeably sharper and louder than crouch-creeping.
* **Crawlspace Safety:** Entering `CrawlspaceZone_Shutter` applies a `1400 Hz` Low-Pass Filter to `Ambience_Exterior`, giving immediate auditory relief.
* **Tension Index ($T$):** Driven by `GullyChaosDirector`, the 4-stem Indian horror score crossfades smoothly with zero abrupt cuts.



### 2.2 Godot 8-Bus Layout (`default_bus_layout.tres`)

| Bus Index | Bus Name | Parent Bus | Effects Chain | Purpose & Dynamic Control |
| --- | --- | --- | --- | --- |
| `0` | `Master` | — | `AudioEffectLimiter` (Ceiling `-0.5 dB`) | Final broadcast safety; prevents clipping during thunder + rat scatter. |
| `1` | `Ambience_Exterior` | `Master` | `AudioEffectLowPassFilter` (Bypassed by default; `1400 Hz` in Crawlspace), `AudioEffectReverb` (Room `0.45`, Wet `0.18`) | Open-alley rain, distant thunder, gutter rush, Haveli beacon hum. |
| `2` | `Ambience_Interior` | `Master` | `AudioEffectReverb` (Room `0.25`, Damp `0.7`, Wet `0.30`) | Crawlspace drips, archway echoes, muffled enclosed resonance. |
| `3` | `Foley_Player` | `Master` | `AudioEffectCompressor` (Ratio `2.5:1`, Threshold `-14 dB`) | Chotu footsteps, splashes, jumps, landings, raincoat, breathing. |
| `4` | `Foley_World` | `Master` | `AudioEffectReverb` (Room `0.50`, Wet `0.22`) | Creaking shutters, jute sacks, drainpipes, tin awnings, debris. |
| `5` | `Enemies` | `Master` | `AudioEffectEQ6` (`+2 dB` boost at `2.5 kHz` for presence) | Rat swarms, distant dogs, future crows/giants. Always cuts through rain. |
| `6` | `Music_Adaptive` | `Master` | `AudioEffectLowPassFilter` (`8000 Hz` warmth) | 4-stem adaptive Indian horror score synced to `GullyChaosDirector.tension_index`. |
| `7` | `UI_Diegetic` | `Master` | None (Dry) | Menu hover/click, checkpoint ember chime, pause sweep, death sting. |

---

## 3. ElevenLabs MCP & Antigravity Generation Standards

### 3.1 ElevenLabs API Rules & Constraints

1. **Duration Bounds (`0.5s` – `30.0s`):** ElevenLabs Sound Effects (`eleven_text_to_sound_v2`) requires `duration_seconds` between **`0.5` and `30.0` seconds**. For crisp sub-half-second transients (footsteps, UI clicks), request `duration_seconds: 0.5` and strip trailing silence in FFmpeg. All seamless music stems are capped at **`30.0` seconds** with `"loop": true`.
2. **No Separate Negative Prompt Field:** ElevenLabs Sound Effects does not accept a `negative_prompt` parameter. All exclusions (*"isolated dry studio foley, no background rain, no reverb, no music"*) are embedded directly inside the `text` prompt.
3. **Tuning `prompt_influence` (`0.0` – `1.0`):**
* **`0.60 – 0.75` (Strict Isolation):** Used for Chotu's footsteps, cloth, and UI sounds so ElevenLabs stays strictly dry without adding unwanted rain or room reverb.
* **`0.35 – 0.50` (Organic Richness):** Used for rain beds, thunder, animal foley, and Indian musical stems for natural acoustic texture.


4. **Native Seamless Looping (`loop: true`):** Enabled on all `_loop` assets so ElevenLabs aligns start and end transients cleanly.

### 3.2 Antigravity `elevenlabs-mcp` Tool Payload Template

When Antigravity invokes `elevenlabs-mcp` (`text_to_sound_effects`), pass parameters in this structure:

```json
{
  "tool": "text_to_sound_effects",
  "arguments": {
    "text": "<EXACT_ELEVENLABS_PROMPT_FROM_CATALOG>",
    "duration_seconds": 0.5,
    "prompt_influence": 0.65,
    "loop": false,
    "output_directory": "/absolute/path/to/project/raw_audio/foley/chotu"
  }
}

```

### 3.3 Post-Processing Pipeline (Raw `.mp3` $\rightarrow$ Godot 48 kHz `.wav` / `.ogg`)

`elevenlabs-mcp` outputs 44.1 kHz `.mp3` files. Run this FFmpeg batch step after generation to convert, trim leading/trailing silence, and set exact channel counts for Godot:

```bash
# 1. One-Shot Mono Foley (.wav, 48 kHz, 16-bit, trim leading/trailing silence, normalize to -3 dBFS)
ffmpeg -y -i raw_input.mp3 -ac 1 -ar 48000 \
  -af "silenceremove=start_periods=1:start_threshold=-55dB:stop_periods=-1:stop_threshold=-55dB,loudnorm=I=-16:TP=-3.0" \
  res/game/assets/audio/foley/chotu/output_mono.wav

# 2. 3D Spatial Mono Loops (.ogg, 48 kHz, Quality 6)
ffmpeg -y -i raw_loop.mp3 -ac 1 -ar 48000 -c:a libvorbis -q:a 6 \
  res/game/assets/audio/ambience/stage01/output_loop_mono.ogg

# 3. 2D Stereo Ambience & Music Loops (.ogg, 48 kHz, Quality 6)
ffmpeg -y -i raw_stem.mp3 -ac 2 -ar 48000 -c:a libvorbis -q:a 6 \
  res/game/assets/audio/music/adaptive_act1/output_stem_stereo.ogg

```

---

## 4. Part A Catalog: Global Chotu Character Sounds (All Stages)

Generate **3–4 variations** for repetitive foley (footsteps, splashes) so Godot's `AudioStreamRandomizer` prevents repetition.

### 4.1 Footsteps — Wet Cobblestone (`WalkFloor_01A` / `WalkFloor_01B`)

#### 1. `sfx_chotu_step_wet_cobble_walk_01` to `_04`

* **Output Path:** `res://game/assets/audio/foley/chotu/sfx_chotu_step_wet_cobble_walk_0[1-4].wav`
* **Godot Setup:** One-Shot | Mono | Bus: `Foley_Player` | Volume: `-10 dB` | Pitch Random: `0.92–1.08`
* **ElevenLabs Params:** `duration_seconds: 0.5` | `prompt_influence: 0.70` | `loop: false`
* **ElevenLabs Prompt:**
> `Single delicate bare footstep of a tiny miniature child stepping softly on wet cobblestone. Light damp skin tap with microscopic water film squish, ultra-small scale, quiet crisp transient, isolated dry studio foley, no heavy boot thud, no rain, no reverb, no music.`



#### 2. `sfx_chotu_step_wet_cobble_crouch_01` to `_03`

* **Output Path:** `res://game/assets/audio/foley/chotu/sfx_chotu_step_wet_cobble_crouch_0[1-3].wav`
* **Godot Setup:** One-Shot | Mono | Bus: `Foley_Player` | Volume: `-18 dB` | Pitch Random: `0.95–1.05`
* **ElevenLabs Params:** `duration_seconds: 0.5` | `prompt_influence: 0.75` | `loop: false`
* **ElevenLabs Prompt:**
> `Whisper-quiet close-mic foley of a tiny bare foot creeping stealthily onto damp stone. Barely audible soft skin brush and tiny water tension sound, miniature scale, zero impact thud, completely dry isolated foley, no background noise, no reverb.`



#### 3. `sfx_chotu_step_wet_cobble_sprint_01` to `_04`

* **Output Path:** `res://game/assets/audio/foley/chotu/sfx_chotu_step_wet_cobble_sprint_0[1-4].wav`
* **Godot Setup:** One-Shot | Mono | Bus: `Foley_Player` | Volume: `-5 dB` | Pitch Random: `0.90–1.12`
* **ElevenLabs Params:** `duration_seconds: 0.5` | `prompt_influence: 0.65` | `loop: false`
* **ElevenLabs Prompt:**
> `Quick, sharp close-mic foley of a tiny barefoot figure running on wet cobblestone. Crisp wet foot slap with a small energetic splash of surface water droplets, light miniature weight, urgent and snappy, isolated studio foley, no rain, no reverb.`



---

### 4.2 Footsteps — Mossy Sandstone Steps (`MossyStoneSteps`)

#### 4. `sfx_chotu_step_mossy_stone_01` to `_03`

* **Output Path:** `res://game/assets/audio/foley/chotu/sfx_chotu_step_mossy_stone_0[1-3].wav`
* **Godot Setup:** One-Shot | Mono | Bus: `Foley_Player` | Volume: `-11 dB`
* **ElevenLabs Params:** `duration_seconds: 0.5` | `prompt_influence: 0.68` | `loop: false`
* **ElevenLabs Prompt:**
> `Soft close-mic foley of a tiny bare foot stepping onto damp moss-covered sandstone. Muted earthy squish blended with fine wet sand grit, small miniature scale, quiet tactile texture, isolated dry studio recording, no background ambience.`



---

### 4.3 Puddle Splashes (`PuddleZone_01`)

#### 5. `sfx_puddle_splash_step_walk_01` to `_03`

* **Output Path:** `res://game/assets/audio/foley/chotu/sfx_puddle_splash_step_walk_0[1-3].wav`
* **Godot Setup:** One-Shot | Mono | Bus: `Foley_Player` | Volume: `-6 dB`
* **ElevenLabs Params:** `duration_seconds: 0.6` | `prompt_influence: 0.62` | `loop: false`
* **ElevenLabs Prompt:**
> `Crisp close-mic water foley of a tiny foot stepping into a shallow rainwater puddle on stone. Distinct liquid plop and gentle rippling splash, miniature scale, clear water droplets settling, isolated studio foley, no rain, no reverb.`



#### 6. `sfx_puddle_splash_step_sprint_01` to `_03`

* **Output Path:** `res://game/assets/audio/foley/chotu/sfx_puddle_splash_step_sprint_0[1-3].wav`
* **Godot Setup:** One-Shot | Mono | Bus: `Foley_Player` | Volume: `-2 dB`
* **ElevenLabs Params:** `duration_seconds: 0.7` | `prompt_influence: 0.60` | `loop: false`
* **ElevenLabs Prompt:**
> `Sharp close-mic foley of a small figure splashing rapidly through a shallow rainwater puddle. Energetic spray of water droplets hitting wet stone, high-frequency liquid burst, urgent stealth-breaking splash, isolated studio foley, no background ambience.`



---

### 4.4 Jumping, Landing, Ledge Hoist & Raincoat Cloth

#### 7. `sfx_chotu_jump_takeoff_01` to `_02`

* **Output Path:** `res://game/assets/audio/foley/chotu/sfx_chotu_jump_takeoff_0[1-2].wav`
* **Godot Setup:** One-Shot | Mono | Bus: `Foley_Player` | Volume: `-9 dB`
* **ElevenLabs Params:** `duration_seconds: 0.5` | `prompt_influence: 0.65` | `loop: false`
* **ElevenLabs Prompt:**
> `Quick subtle foley of a tiny figure springing upward from wet stone: a light bare-foot push-off combined with a brief rustle of a damp cotton jute hood and a soft muffled exhale of effort. Miniature scale, snappy and clean, isolated dry foley.`



#### 8. `sfx_chotu_land_wet_stone_01` to `_03`

* **Output Path:** `res://game/assets/audio/foley/chotu/sfx_chotu_land_wet_stone_0[1-3].wav`
* **Godot Setup:** One-Shot | Mono | Bus: `Foley_Player` | Volume: `-6 dB`
* **ElevenLabs Params:** `duration_seconds: 0.5` | `prompt_influence: 0.65` | `loop: false`
* **ElevenLabs Prompt:**
> `Tactile close-mic foley of a tiny barefoot figure landing from a short jump onto wet cobblestone. Double wet foot slap with a brief damp cloth settle and tiny water spray, light miniature weight, crisp transient, no heavy bass thud, isolated foley.`



#### 9. `sfx_chotu_ledge_grab_hoist`

* **Output Path:** `res://game/assets/audio/foley/chotu/sfx_chotu_ledge_grab_hoist.wav`
* **Godot Setup:** One-Shot | Mono | Bus: `Foley_Player` | Volume: `-8 dB`
* **ElevenLabs Params:** `duration_seconds: 0.6` | `prompt_influence: 0.65` | `loop: false`
* **ElevenLabs Prompt:**
> `Close-mic foley of tiny hands slapping and gripping a wet stone ledge, followed by a brief damp fabric scrape as a small hooded figure pulls themselves up onto the stone. Subtle physical effort, tactile wet brick friction, isolated studio foley.`



#### 10. `sfx_chotu_raincoat_rustle_01` to `_02`

* **Output Path:** `res://game/assets/audio/foley/chotu/sfx_chotu_raincoat_rustle_0[1-2].wav`
* **Godot Setup:** One-Shot | Mono | Bus: `Foley_Player` | Volume: `-14 dB`
* **ElevenLabs Params:** `duration_seconds: 0.5` | `prompt_influence: 0.70` | `loop: false`
* **ElevenLabs Prompt:**
> `Delicate close-mic foley of a tiny damp stitched jute and heavy cotton hooded raincoat rustling softly while crouching down. Organic woven cloth friction, quiet and subtle, no plastic vinyl crinkle, isolated dry foley.`



---

### 4.5 Chotu Breathing & Fail-State Sting

#### 11. `sfx_chotu_breath_tense_loop`

* **Output Path:** `res://game/assets/audio/foley/chotu/sfx_chotu_breath_tense_loop.ogg`
* **Godot Setup:** Seamless Loop | Mono | Bus: `Foley_Player` | Volume: Dynamic (`-30 dB` at $T=0.4$ to `-10 dB` at $T=1.0$)
* **ElevenLabs Params:** `duration_seconds: 6.0` | `prompt_influence: 0.55` | `loop: true`
* **ElevenLabs Prompt:**
> `Intimate, quiet, anxious breathing of a small frightened child hiding in the dark. Soft, slightly rapid muffled inhales and exhales through the nose, vulnerable and tense, no crying or screaming, clean dry vocal foley, no background noise.`



#### 12. `sfx_player_caught_hurt_oneshot`

* **Output Path:** `res://game/assets/audio/foley/chotu/sfx_player_caught_hurt_oneshot.wav`
* **Godot Setup:** One-Shot | Mono | Bus: `UI_Diegetic` | Volume: `-1 dB`
* **ElevenLabs Params:** `duration_seconds: 1.2` | `prompt_influence: 0.50` | `loop: false`
* **ElevenLabs Prompt:**
> `Visceral dark indie horror fail-state sting: a sudden sharp low-frequency sub-bass impact combined with a brief dissonant bowed metallic screech and a quick muffled gasp cutting abruptly to silence. Punchy 1.2-second horror cue.`



---

## 5. Part B Catalog: Stage 01 (*The Flooded Back-Alley*)

**Scene:** `res://scenes/act1/stage01_flooded_alley.tscn` ($X = 0.0\text{ u} \rightarrow 110.0\text{ u}$)

### 5.1 Global Stage 01 Ambience & Weather Beds

#### 13. `amb_monsoon_alley_base_loop`

* **Output Path:** `res://game/assets/audio/ambience/global/amb_monsoon_alley_base_loop.ogg`
* **Godot Setup:** Seamless Loop | Stereo | Bus: `Ambience_Exterior` | Volume: `-6 dB`
* **ElevenLabs Params:** `duration_seconds: 30.0` | `prompt_influence: 0.40` | `loop: true`
* **ElevenLabs Prompt:**
> `Continuous midnight monsoon rain pouring steadily into a narrow echoing stone back-alley. Sheets of heavy rain hitting wet cobblestones, distant corrugated tin roofs, and overflowing gutters. Dark moody atmospheric soundscape, no thunderclaps, no traffic, no voices.`



#### 14. `amb_distant_thunder_roll_oneshot_01` to `_03`

* **Output Path:** `res://game/assets/audio/ambience/global/amb_distant_thunder_roll_oneshot_0[1-3].wav`
* **Godot Setup:** One-Shot | Stereo | Bus: `Ambience_Exterior` | Volume: `-3 dB`
* **ElevenLabs Params:** `duration_seconds: 6.5` | `prompt_influence: 0.45` | `loop: false`
* **ElevenLabs Prompt:**
> `Deep, ominous rolling monsoon thunder echoing across dense stone rooftops at midnight. Begins with a distant atmospheric crack and decays into a long cavernous sub-bass rumble. Cinematic dark horror atmosphere, clean decay.`



#### 15. `sfx_lightning_flash_crack_oneshot`

* **Output Path:** `res://game/assets/audio/ambience/global/sfx_lightning_flash_crack_oneshot.wav`
* **Godot Setup:** One-Shot | Stereo | Bus: `Ambience_Exterior` | Volume: `-5 dB`
* **ElevenLabs Params:** `duration_seconds: 1.8` | `prompt_influence: 0.55` | `loop: false`
* **ElevenLabs Prompt:**
> `Sharp electric high-voltage sky crack of sheet lightning splitting the night sky during a storm, brief static snap followed by a quick atmospheric air whoosh. Crisp and dramatic.`



---

### 5.2 Beat 1.1: Awakening in the Jute Sacks ($X = 0.0 \rightarrow 24.0$)

#### 16. `sfx_s1_jute_sack_rustle_oneshot`

* **Output Path:** `res://game/assets/audio/foley/stage01/sfx_s1_jute_sack_rustle_oneshot.wav`
* **Godot Setup:** One-Shot | Mono (`AudioStreamPlayer3D`, `max_distance = 6.0 u`) | Bus: `Foley_World` | Volume: `-7 dB`
* **ElevenLabs Params:** `duration_seconds: 1.1` | `prompt_influence: 0.65` | `loop: false`
* **ElevenLabs Prompt:**
> `Coarse tactile close-mic foley of a tiny figure crawling out of a heavy damp burlap jute grain sack. Rough fibrous fabric scraping, shifting weight, and a soft damp thump as the sack settles. Isolated studio foley, no background rain.`



#### 17. `sfx_s1_storm_grate_rattle_oneshot`

* **Output Path:** `res://game/assets/audio/foley/stage01/sfx_s1_storm_grate_rattle_oneshot.wav`
* **Godot Setup:** One-Shot | Mono (`AudioStreamPlayer3D`, `max_distance = 6.0 u`) | Bus: `Foley_World` | Volume: `-8 dB`
* **ElevenLabs Params:** `duration_seconds: 0.85` | `prompt_influence: 0.65` | `loop: false`
* **ElevenLabs Prompt:**
> `Heavy rusted iron storm-drain grate rattling slightly when nudged. Hollow metallic clank with damp stone resonance, old and immovable, dark underground atmosphere, isolated foley, no rain.`



#### 18. `amb_s1_gutter_water_rush_loop`

* **Output Path:** `res://game/assets/audio/ambience/stage01/amb_s1_gutter_water_rush_loop.ogg`
* **Godot Setup:** Seamless Loop | Mono (`AudioStreamPlayer3D`, `max_distance = 10.0 u`) | Bus: `Ambience_Exterior` | Volume: `-4 dB`
* **ElevenLabs Params:** `duration_seconds: 10.0` | `prompt_influence: 0.45` | `loop: true`
* **ElevenLabs Prompt:**
> `Turbulent fast-flowing rainwater rushing through a narrow stone storm gutter drain at night. Swirling gurgling dark water current echoing against wet brick walls, ominous and dangerous from a miniature perspective.`



#### 19. `amb_s1_haveli_beacon_hum_loop`

* **Output Path:** `res://game/assets/audio/ambience/stage01/amb_s1_haveli_beacon_hum_loop.ogg`
* **Godot Setup:** Seamless Loop | Mono (`AudioStreamPlayer3D`, `max_distance = 60.0 u`) | Bus: `Ambience_Exterior` | Volume: `-14 dB`
* **ElevenLabs Params:** `duration_seconds: 12.0` | `prompt_influence: 0.40` | `loop: true`
* **ElevenLabs Prompt:**
> `Ethereal, hauntingly warm distant harmonic resonance glowing from a high ancient window in the night. Subtle glassy singing-bowl shimmer blended with a faint warm low-mid drone, mysterious and inviting.`



---

### 5.3 Beat 1.2: The Fallen Teal Shutter Crawl ($X = 24.0 \rightarrow 50.0$)

#### 20. `sfx_s1_shutter_creak_oneshot_01` to `_02`

* **Output Path:** `res://game/assets/audio/foley/stage01/sfx_s1_shutter_creak_oneshot_0[1-2].wav`
* **Godot Setup:** One-Shot | Mono (`AudioStreamPlayer3D`, `max_distance = 10.0 u`) | Bus: `Foley_World` | Volume: `-8 dB`
* **ElevenLabs Params:** `duration_seconds: 1.8` | `prompt_influence: 0.60` | `loop: false`
* **ElevenLabs Prompt:**
> `Eerie slow creaking of old rain-swollen wooden shop shutters groaning on rusted iron hinges in a midnight wind gust. Deep woody strain with a tiny metallic hinge squeak, horror atmosphere, isolated foley.`



#### 21. `amb_s1_crawlspace_drip_loop`

* **Output Path:** `res://game/assets/audio/ambience/stage01/amb_s1_crawlspace_drip_loop.ogg`
* **Godot Setup:** Seamless Loop | Mono (`AudioStreamPlayer3D`, `max_distance = 5.5 u`) | Bus: `Ambience_Interior` | Volume: `-9 dB`
* **ElevenLabs Params:** `duration_seconds: 8.0` | `prompt_influence: 0.45` | `loop: true`
* **ElevenLabs Prompt:**
> `Claustrophobic intimate close-mic ambience inside a narrow sheltered wooden crawlspace during a rainstorm. Soft muffled drumming above with slow distinct echoing water droplets dripping onto wet stone nearby. Safe yet eerie.`



#### 22. `sfx_s1_story_diya_clue_chime`

* **Output Path:** `res://game/assets/audio/foley/stage01/sfx_s1_story_diya_clue_chime.wav`
* **Godot Setup:** One-Shot | Mono (`AudioStreamPlayer3D`, `max_distance = 5.0 u`) | Bus: `UI_Diegetic` | Volume: `-12 dB`
* **ElevenLabs Params:** `duration_seconds: 2.4` | `prompt_influence: 0.45` | `loop: false`
* **ElevenLabs Prompt:**
> `Melancholic ghostly environmental storytelling audio cue: a single soft hollow terracotta clay tap dissolving into a faint sorrowful breathy bamboo flute harmonic that fades away. Subtle and emotional, not a bright video-game pickup chime.`



#### 23. `amb_s1_tin_awning_patter_loop`

* **Output Path:** `res://game/assets/audio/ambience/stage01/amb_s1_tin_awning_patter_loop.ogg`
* **Godot Setup:** Seamless Loop | Mono (`AudioStreamPlayer3D`, `max_distance = 12.0 u`) | Bus: `Ambience_Exterior` | Volume: `-8 dB`
* **ElevenLabs Params:** `duration_seconds: 10.0` | `prompt_influence: 0.50` | `loop: true`
* **ElevenLabs Prompt:**
> `Heavy monsoon raindrops drumming sharply on a rusted corrugated tin shop awning. Crisp metallic rhythmic patter with hollow resonant vibration, authentic street monsoon rain.`



---

### 5.4 Beat 1.3: The Rat Drain Archway (`CP_01B`, $X = 50.0 \rightarrow 84.0$)

#### 24. `amb_s1_archway_echo_loop`

* **Output Path:** `res://game/assets/audio/ambience/stage01/amb_s1_archway_echo_loop.ogg`
* **Godot Setup:** Seamless Loop | Mono (`AudioStreamPlayer3D`, `max_distance = 10.0 u`) | Bus: `Ambience_Interior` | Volume: `-10 dB`
* **ElevenLabs Params:** `duration_seconds: 10.0` | `prompt_influence: 0.45` | `loop: true`
* **ElevenLabs Prompt:**
> `Hollow damp acoustic resonance inside a dark stone drainage archway at night. Slow echoing water drips and a faint low subterranean air draft, eerie and cavernous.`



#### 25. `sfx_rat_swarm_scurry_loop`

* **Output Path:** `res://game/assets/audio/enemies/rats/sfx_rat_swarm_scurry_loop.ogg`
* **Godot Setup:** Seamless Loop | Mono (`AudioStreamPlayer3D`, `max_distance = 14.0 u`) | Bus: `Enemies` | Volume: `-4 dB`
* **ElevenLabs Params:** `duration_seconds: 6.0` | `prompt_influence: 0.55` | `loop: true`
* **ElevenLabs Prompt:**
> `Unsettling dense swarm of wet alley rats skittering and chittering in a dark stone drain. Dozens of tiny claws scratching rapidly on wet stone, overlapping agitated squeaks and wet fur rustling. Creepy stealth-horror threat.`



#### 26. `sfx_rat_swarm_hiss_surge_oneshot`

* **Output Path:** `res://game/assets/audio/enemies/rats/sfx_rat_swarm_hiss_surge_oneshot.wav`
* **Godot Setup:** One-Shot | Mono (`AudioStreamPlayer3D`, `max_distance = 14.0 u`) | Bus: `Enemies` | Volume: `-2 dB`
* **ElevenLabs Params:** `duration_seconds: 1.1` | `prompt_influence: 0.60` | `loop: false`
* **ElevenLabs Prompt:**
> `Aggressive collective hiss and frantic surging screech of a rat swarm lunging forward in the dark. Sharp wet chittering warning burst with rapid claw scrabbling, terrifying and immediate.`



#### 27. `sfx_rat_swarm_scatter_oneshot`

* **Output Path:** `res://game/assets/audio/enemies/rats/sfx_rat_swarm_scatter_oneshot.wav`
* **Godot Setup:** One-Shot | Mono (`AudioStreamPlayer3D`, `max_distance = 14.0 u`) | Bus: `Enemies` | Volume: `-3 dB`
* **ElevenLabs Params:** `duration_seconds: 1.8` | `prompt_influence: 0.55` | `loop: false`
* **ElevenLabs Prompt:**
> `Panicked high-pitched squealing and chaotic scattering of dozens of rats fleeing rapidly away into a stone drainpipe. Rapid wet paw patter fading quickly into echoing distance, satisfying relief.`



---

### 5.5 Beat 1.4: Broken Steps & Stage 02 Foreshadowing ($X = 84.0 \rightarrow 110.0$)

#### 28. `sfx_s1_drainpipe_drip_ping_01` to `_03`

* **Output Path:** `res://game/assets/audio/foley/stage01/sfx_s1_drainpipe_drip_ping_0[1-3].wav`
* **Godot Setup:** One-Shot | Mono (`AudioStreamPlayer3D`, `max_distance = 8.0 u`) | Bus: `Foley_World` | Volume: `-11 dB`
* **ElevenLabs Params:** `duration_seconds: 0.6` | `prompt_influence: 0.65` | `loop: false`
* **ElevenLabs Prompt:**
> `Single heavy rainwater drop falling from a roof and striking a hollow rusted cast-iron drainpipe with a resonant metallic water ping. Clear atmospheric night detail, isolated foley, no background rain.`



#### 29. `sfx_s1_distant_dog_bark_foreshadow`

* **Output Path:** `res://game/assets/audio/enemies/foreshadow/sfx_s1_distant_dog_bark_foreshadow.wav`
* **Godot Setup:** One-Shot | Mono (`AudioStreamPlayer3D`, `max_distance = 45.0 u`) | Bus: `Enemies` | Volume: `-10 dB`
* **ElevenLabs Params:** `duration_seconds: 2.2` | `prompt_influence: 0.55` | `loop: false`
* **ElevenLabs Prompt:**
> `Distant, hollow, menacing double bark and low growl of a large feral street dog echoing down a rain-soaked brick alleyway at midnight. Muffled by distance and wet stone walls, ominous horror foreshadowing.`



---

### 5.6 Adaptive Indian Horror Score Stems (`GullyChaosDirector`)

All 4 stems are generated as **30.0-second seamless loops** (`loop: true`, `prompt_influence: 0.35`) in **D Phrygian / Bhairav** at **60 BPM**, played simultaneously in phase-sync on bus `Music_Adaptive`.

#### 30. `mus_act1_stem01_tanpura_drone_loop`

* **Output Path:** `res://game/assets/audio/music/adaptive_act1/mus_act1_stem01_tanpura_drone_loop.ogg`
* **Active Tension ($T$):** $0.00 \rightarrow 1.00$ (Always on) | **Peak Volume:** `-14 dB`
* **ElevenLabs Prompt:**
> `Dark minimalist Indian horror ambient drone at 60 BPM in D Phrygian. Deep resonant low-pitched acoustic tanpura drone blended with a warm dark sub-bass hum, very sparse, haunting, cavernous night atmosphere, no percussion, no melody.`



#### 31. `mus_act1_stem02_bansuri_motif_loop`

* **Output Path:** `res://game/assets/audio/music/adaptive_act1/mus_act1_stem02_bansuri_motif_loop.ogg`
* **Active Tension ($T$):** $0.00 \rightarrow 0.35$ (Safe / Vista) | **Peak Volume:** `-12 dB`
* **ElevenLabs Prompt:**
> `Eerie solitary breathy Indian bamboo bansuri flute playing a very sparse slow melancholic 3-note motif in D Phrygian at 60 BPM with long pauses of silence and dark hall reverb. Bittersweet, fragile cinematic horror, no drums.`



#### 32. `mus_act1_stem03_sarangi_dissonance_loop`

* **Output Path:** `res://game/assets/audio/music/adaptive_act1/mus_act1_stem03_sarangi_dissonance_loop.ogg`
* **Active Tension ($T$):** $0.35 \rightarrow 1.00$ (Suspicion / Threat) | **Peak Volume:** `-8 dB`
* **ElevenLabs Prompt:**
> `Tense unsettling bowed Indian sarangi strings playing slow scraping microtonal dissonant swells and eerie glissandos in D Phrygian at 60 BPM. Dark psychological horror score, creeping dread, raw horsehair bow texture, no percussion.`



#### 33. `mus_act1_stem04_dholak_heartbeat_loop`

* **Output Path:** `res://game/assets/audio/music/adaptive_act1/mus_act1_stem04_dholak_heartbeat_loop.ogg`
* **Active Tension ($T$):** $0.65 \rightarrow 1.00$ (Imminent / Pursuit) | **Peak Volume:** `-6 dB`
* **ElevenLabs Prompt:**
> `Low muffled visceral heartbeat-like percussion played on a heavily damped bass dholak drum at 60 BPM. Deep double-thump pulse with subtle dark tension tremolo, ominous stealth-horror pursuit energy, dry low-end focus.`



---

### 5.7 Diegetic UI, Checkpoint & Menu Audio

#### 34. `sfx_ui_checkpoint_ember_oneshot`

* **Output Path:** `res://game/assets/audio/ui/sfx_ui_checkpoint_ember_oneshot.wav`
* **Godot Setup:** One-Shot | Stereo | Bus: `UI_Diegetic` | Volume: `-10 dB`
* **ElevenLabs Params:** `duration_seconds: 1.5` | `prompt_influence: 0.55` | `loop: false`
* **ElevenLabs Prompt:**
> `Subtle warm barely-there diegetic checkpoint sound: a soft ember crackle paired with a single quiet muted brass bell harmonic that decays warmly. Non-intrusive, atmospheric dark fantasy.`



#### 35. `sfx_ui_menu_hover_oneshot`

* **Output Path:** `res://game/assets/audio/ui/sfx_ui_menu_hover_oneshot.wav`
* **Godot Setup:** One-Shot | Stereo | Bus: `UI_Diegetic` | Volume: `-14 dB`
* **ElevenLabs Params:** `duration_seconds: 0.5` | `prompt_influence: 0.75` | `loop: false`
* **ElevenLabs Prompt:**
> `Ultra-subtle tactile UI hover sound: a tiny single soft dry wooden tap, dark and minimalist, completely dry studio foley, no reverb.`



#### 36. `sfx_ui_menu_select_oneshot`

* **Output Path:** `res://game/assets/audio/ui/sfx_ui_menu_select_oneshot.wav`
* **Godot Setup:** One-Shot | Stereo | Bus: `UI_Diegetic` | Volume: `-9 dB`
* **ElevenLabs Params:** `duration_seconds: 0.65` | `prompt_influence: 0.60` | `loop: false`
* **ElevenLabs Prompt:**
> `Minimalist atmospheric UI confirm sound: a gentle low resonant terracotta clay and muted brass strike with a short warm decay, somber and handcrafted.`



#### 37. `sfx_ui_pause_open_close_oneshot`

* **Output Path:** `res://game/assets/audio/ui/sfx_ui_pause_open_close_oneshot.wav`
* **Godot Setup:** One-Shot | Stereo | Bus: `UI_Diegetic` | Volume: `-12 dB`
* **ElevenLabs Params:** `duration_seconds: 0.5` | `prompt_influence: 0.65` | `loop: false`
* **ElevenLabs Prompt:**
> `Soft low-passed air whoosh like stepping behind a heavy cloth curtain, subtle, smooth, and warm, isolated foley.`



---

## 6. Stage 01 Spatial Placement & Integration Reference

| World X Range | Node Name in Scene | Sound ID(s) Attached | Trigger Type | `max_distance` |
| --- | --- | --- | --- | --- |
| Global | `GullyAudioManager` | `amb_monsoon_alley_base_loop`, `mus_act1_stem01..04` | Auto-start on scene load | 2D Stereo |
| `X = -2.0` | `LeftStormGrate` | `sfx_s1_storm_grate_rattle_oneshot` | Player body bump | `6.0 u` |
| `X = 0.0` | `JuteSacks_Spawn` | `sfx_s1_jute_sack_rustle_oneshot` | First movement input | `6.0 u` |
| `X = 8.0` | `LightningTrigger_01` | `sfx_lightning_flash_crack_oneshot` + `amb_distant_thunder_roll_oneshot` (`+1.2s`) | `Area3D` (`one_shot`) | 2D Stereo |
| `X = 11.0` | `PuddleZone_01` | `sfx_puddle_splash_step_walk` / `_sprint` | Footstep inside `Area3D` | `10.0 u` |
| `X = 15.6` | `GutterGap_01` | `amb_s1_gutter_water_rush_loop` | Continuous 3D loop | `10.0 u` |
| `X = 32.0` | `FallenShutter_Gate` | `sfx_s1_shutter_creak_oneshot` | Timer (`10s`) + enter | `10.0 u` |
| `X = 32.0` | `CrawlspaceZone_Shutter` | `amb_s1_crawlspace_drip_loop` + Bus 1 LPF `1400 Hz` | `body_entered` / `body_exited` | `5.5 u` |
| `X = 33.5` | `StoryClue_ClayDiya` | `sfx_s1_story_diya_clue_chime` | Proximity `< 1.5 u` (`one_shot`) | `5.0 u` |
| `X = 43.0` | `ShutteredPaanStall` | `amb_s1_tin_awning_patter_loop`, `sfx_s1_shutter_creak_oneshot` | Continuous + Timer | `12.0 u` |
| `X = 56.0` | `CP_01B` | `sfx_ui_checkpoint_ember_oneshot` | Checkpoint trigger | 2D Stereo |
| `X = 68.0` | `RatDrainArchway` | `amb_s1_archway_echo_loop` | Continuous 3D loop | `10.0 u` |
| `X = 68.0` | `RatSwarm_01` | `sfx_rat_swarm_scurry_loop`, `_hiss_surge`, `_scatter` | AI state machine | `14.0 u` |
| `X = 88.0` | `FG_Drainpipe_01` | `sfx_s1_drainpipe_drip_ping_01..03` | Random timer (`2.5–5s`) | `8.0 u` |
| `X = 95.0` | `HaveliBeaconWindow` | `amb_s1_haveli_beacon_hum_loop` | Continuous distant hum | `60.0 u` |
| `X = 96.0` | `Stage02ForeshadowTrigger` | `sfx_s1_distant_dog_bark_foreshadow` | `Area3D` (`one_shot`) | `45.0 u` |