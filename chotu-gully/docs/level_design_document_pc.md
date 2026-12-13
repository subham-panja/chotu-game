# *Chotu* — Master Technical Level Design Document (Act I: Stages 01–02 Production Blueprint)

* **Document ID:** `LEVELS_pc_v4.1_handsfree_stage1_stage2.md`
* **Companion Documents:** `core_game_design_document_pc.md` (`GDD_pc.md` v2.0), `assets_stage1_stage2_inventory.md`, `chotu_sound_design_gemini_studio_sfx_prompts.md`
* **Engine & Renderer:** Godot `4.7.2+` | `Forward Mobile` | `1920x1080` (`canvas_items`, `expand`)
* **Physics Engine:** `Jolt Physics 3D` | 6 Named Layers (`1: World`, `2: Player`, `3: Enemy`, `4: Interactable`, `5: TriggerZone`, `6: LightOcclusion`)
* **2.5D Track Standard:** Strict gameplay plane at $Z = 0.0$ ($\pm 0.001\text{ u}$ tolerance; Chotu Z-axis bounded $Z \in [-0.6\text{ u}, +0.6\text{ u}]$ in narrow alleys, up to $Z \in [-1.8\text{ u}, +1.8\text{ u}]$ in open yards)
* **Miniature-Normalized Scale:** $1.0\text{ u} = 1.0\text{ m}$ in Godot (Chotu standing height = $1.0\text{ u}$, crouch height = $0.55\text{ u}$, representing $8\text{ cm}$ / $3\text{ inches}$ in-universe)
* **Scope of This Revision:**
  * **Zero Handheld Tools / Zero Handheld Diya:** Strictly aligned with `GDD_pc.md` v2.0. Chotu has **both hands completely free** at all times to climb, cling, ledge-hoist, crouch-crawl, and push/pull environmental props. Environmental clay *diyas* (`clay_diya.glb`) exist solely as static environmental storytelling props or unlit/extinguished world landmarks.
  * **Stage 01 (*The Flooded Back-Alley*):** Complete Frame-by-Frame & Meter-by-Meter Blueprint ($X = 0.0\text{ u} \rightarrow 110.0\text{ u}$)
  * **Stage 02 (*The Auto-Rickshaw Yard & Chai Outskirts*):** Complete Frame-by-Frame & Meter-by-Meter Blueprint ($X = 110.0\text{ u} \rightarrow 230.0\text{ u}$)
  * **Stage 03 & Stage 04:** Marked `TODO` (pending Stage 03–04 asset & audio lock)

---

## 0. Global Technical, Visual, Audio & VFX Standards

### 0.1 Core Mechanics Reconciliation (100% Hands-Free Stealth & Environmental Mastery)

Per `core_game_design_document_pc.md` (v2.0):

* **Hands-Free Protagonist (`assets/models/act1/characters/chotu.glb`):**
  * Chotu carries **no lantern, no diya, and no handheld tool**. Both hands remain free for expressive, weighty 2.5D physicality: wet-brick balance, two-handed strain while dragging heavy wooden crates (`push_crate.glb`), ledge grabs up to $1.8\text{ u}$, and hand-over-hand climbing.
  * **Movement Speeds & Noise Footprint ($N$):**
    * `Walk`: $3.2\text{ u/s}$ | Noise $N = 0.20$
    * `Crouch / Creep`: $1.6\text{ u/s}$ | Capsule height $-45\%$ ($0.55\text{ u}$) | Noise $N = 0.05$
    * `Sprint`: $5.4\text{ u/s}$ | Forward lean posture | Noise $N = 0.85$–$1.00$
    * `Jump`: Apex $1.35\text{ u}$, Coyote Time $0.12\text{ s}$, Jump Buffer $0.14\text{ s}$, Variable Jump release multiplier $0.55$.
    * `Grab / Push / Pull`: Speed $1.2\text{ u/s}$–$2.0\text{ u/s}$ based on prop mass; emits scraping foley noise ($N = 0.45$–$0.60$).
* **Visual Readability Without a Handheld Light:**
  * Chotu wears a stitched jute/cotton hooded raincoat (`assets/models/act1/characters/chotu_shaded.png`) with warm saffron-ochre accents paired with a subtle non-diegetic cool moonlight rim shader (`rim = 0.35`, `rim_tint = 0.65`) so his silhouette stands out sharply against cold indigo monsoon rain (`#0D1726` to `#1B2C42`) without requiring any light prop in hand.
* **Stealth, Exposure ($E$) & Weather Interaction:**
  * **Shadow & Overhead Cover:** Ducking under rickshaw chassis (`rickshaw.glb`, `rickshaw_crawlspace.glb`, `rickshaw_scrapped.glb`), fallen wooden shutters (`collapse_pan_gate.glb`), overturned crates (`overturned_crate.glb`), or chai benches (`tea_shop_bench.glb`) drops Visual Exposure $E \rightarrow 0.0$.
  * **Lightning Flashes:** Periodic sheet lightning illuminates the alley for $0.8\text{ s}$–$1.2\text{ s}$, spiking $E \rightarrow 1.0$ if Chotu is standing in the open.
  * **Thunderclaps:** Rolling thunder ($0.5\text{ s}$–$2.5\text{ s}$ after lightning) masks Chotu's sprint, puddle splash, and crate-dragging noise ($N$ damped by $70\%$).
  * **Rat Swarm Counterplay (No Handheld Fire):** Because Chotu carries no light, players bypass `RatSwarm` hazards through **pure environmental manipulation and timing**—timing crossings between periodic storm-drain water surges that wash rats back into culverts, triggering steam-valve bursts (`steam_valve.glb` / `s2_steam_valve.glb`), knocking over tin cans (`tin_cans.glb`), or climbing above them via crates and ledges.
* **Real-Time Tension Index ($T \in [0.0, 1.0]$) via `GullyChaosDirector`:**
  $$T_{\text{target}} = \operatorname{clamp}\left(0.35 N + 0.25 E + 0.15 H + 0.25 P,\; 0.0,\; 1.0\right)$$
  * Interpolates smoothly ($k_{\text{up}} = 1.8\text{ s}^{-1}$, $k_{\text{down}} = 0.35\text{ s}^{-1}$).
  * Drives adaptive 4-stem Indian horror music, heartbeat audio, camera FOV tighten ($-3^\circ$), lens grime/chromatic aberration, and enemy alertness.

### 0.2 Camera Rig, Lighting & 4-Layer Depth Architecture (`GullyCameraDirector`)

* **Default Camera Rig:**
  * `base_offset`: `Vector3(0.8, 1.85, 7.8)` (widening dynamically to $Z \approx +14\text{ u}$–$+18\text{ u}$ in `CameraZone3D` vista volumes)
  * `base_fov`: `40.0°` | `pitch`: `-6.0°` | `lead_ahead_x`: `+1.6 u` to `+2.5 u` (`lerp` speed `3.2`)
  * `vertical_clamp`: Never exposes $Y < -0.4\text{ u}$ below active floor slab.
* **Depth of Field (`CameraAttributesPractical`):**
  * `dof_blur_far_enabled = true`, `dof_blur_far_distance = 11.5`, `dof_blur_far_transition = 8.0`, `dof_blur_amount = 0.12`
  * `dof_blur_near_enabled = true`, `dof_blur_near_distance = 3.2`, `dof_blur_near_transition = 1.5`
* **Lighting Budget ($\le 4$ Shadow-Casting Lights per Camera View):**
  * `Moonlight` (`DirectionalLight3D`, `#4A6594`, `energy = 0.65`, `shadow_enabled = true`) + dynamic lightning flash pulse (`energy = 2.4` for `0.18s`).
  * `WorldEnvironment`: `ACES` tonemap, `exposure = 1.12`, `ambient_light_color = #1E2B42`, `ambient_light_energy = 0.85`, exponential fog (`#0E1624`, `fog_density = 0.014`), subtle glow (`intensity = 0.65`, `bloom = 0.18`).
* **4-Layer 2.5D Old Delhi Depth Architecture:**
  1. **Layer 1 — Foreground Silhouette ($Z = +2.2\text{ u} \rightarrow +4.5\text{ u}$):** Out-of-focus iron drainpipes, tin eaves, hanging cables, stacked tires. Zero collision.
  2. **Layer 2 — Playable Gully Track ($Z = -1.2\text{ u} \rightarrow +1.5\text{ u}$):** Razor-sharp focus. Wet cobbles, puddles, crawlspaces, pushable crates, AI threats. Collision Layers `1, 2, 3, 4, 5`.
  3. **Layer 3 — Hero Old Delhi Facade ($Z = -1.6\text{ u} \rightarrow -4.8\text{ u}$):** Lakhori red brick walls, shuttered paan stalls, corrugated tin awnings, electric meter boxes.
  4. **Layer 4 — Deep Blurry Backdrop ($Z = -6.0\text{ u} \rightarrow -45.0\text{ u}$):** Ornate sandstone *jharokhas*, glowing golden Haveli clocktower window (`haveli_beacon.glb`), misty domes.

### 0.3 Global 8-Bus Audio Architecture & Adaptive Score Stems

| Bus # | Bus Name | Effects Chain | Role & Dynamic Behavior |
| :--- | :--- | :--- | :--- |
| `0` | `Master` | `AudioEffectLimiter` (Ceiling `-0.5 dB`) | Final broadcast safety |
| `1` | `Ambience_Exterior` | `AudioEffectLowPassFilter` (Bypassed; `1400 Hz` inside crawlspaces), `Reverb` (`Room 0.45, Wet 0.18`) | Open-alley rain, thunder, gutter rush, Haveli beacon hum |
| `2` | `Ambience_Interior` | `Reverb` (`Room 0.25, Damp 0.7, Wet 0.30`) | Crawlspace drips, archway echoes, under-chassis shelter |
| `3` | `Foley_Player` | `Compressor` (`2.5:1`, Threshold `-14 dB`) | Chotu footsteps, splashes, jumps, landings, cloth, breath |
| `4` | `Foley_World` | `Reverb` (`Room 0.50, Wet 0.22`) | Shutters, jute sacks, grates, tin cans, crate drags, valves |
| `5` | `Enemies` | `EQ6` (`+2 dB @ 2.5 kHz`) | Rat swarms, feral dog breathing/growls/barks |
| `6` | `Music_Adaptive` | `LowPassFilter` (`8000 Hz`) | 4-stem Indian horror score in D Phrygian (60 BPM) |
| `7` | `UI_Diegetic` | None (Dry) | Checkpoints, menu hover/select, pause sweep, death sting |

**Phase-Locked Adaptive Score Stems (Bus `6: Music_Adaptive`):**
1. `assets/audio/music/adaptive_act1/mus_act1_stem01_tanpura_drone_loop.ogg` — $T \in [0.00, 1.00]$ (Always active, Peak `-14 dB`)
2. `assets/audio/music/adaptive_act1/mus_act1_stem02_bansuri_motif_loop.ogg` — $T \in [0.00, 0.35]$ (Calm/Vista moments, Peak `-12 dB`)
3. `assets/audio/music/adaptive_act1/mus_act1_stem03_sarangi_dissonance_loop.ogg` — $T \in [0.35, 1.00]$ (Suspicion/Threat, Peak `-8 dB`)
4. `assets/audio/music/adaptive_act1/mus_act1_stem04_dholak_heartbeat_loop.ogg` — $T \in [0.65, 1.00]$ (Pursuit/Panic, Peak `-6 dB`)

### 0.4 Global Chotu Movement VFX & Foley Matrix (Triggered Every Frame)

Every animation frame and physics transition on `chotu.glb` triggers paired **Foley Audio** (`assets/audio/foley/chotu/`) and **Particle/Shader VFX**:

| Player Action / State | Audio Asset(s) (Bus `Foley_Player`) | Noise ($N$) | Required VFX (`GPUParticles3D` / Shader) |
| :--- | :--- | :--- | :--- |
| **Walk (Wet Cobble)** | `sfx_chotu_step_wet_cobble_walk_01..04.wav` (`-10 dB`, pitch `0.92–1.08`) | `0.20` | `VFX_FootstepMicroSplash`: 4–6 tiny water droplets (`scale 0.015–0.025`, lifetime `0.25s`, upward vel `0.4–0.8 u/s`, color `#7EA3C4`) + faint 1-ring surface ripple (`radius 0.12 u`) on `wet_walkway_water.gdshader`. |
| **Crouch Creep (Wet Cobble)** | `sfx_chotu_step_wet_cobble_crouch_01..03.wav` (`-18 dB`, pitch `0.95–1.05`) | `0.05` | `VFX_CrouchFootFilm`: 2 microscopic water-film beads (`scale 0.008`, lifetime `0.15s`), zero airborne spray. |
| **Sprint (Wet Cobble)** | `sfx_chotu_step_wet_cobble_sprint_01..04.wav` (`-5 dB`, pitch `0.90–1.12`) | `0.85` | `VFX_SprintSpray`: 12–16 rear-kicking droplets (`vel 1.4–2.2 u/s` opposite facing, `gravity -9.8`, lifetime `0.38s`) + elongated wet foot-trail sheen. |
| **Walk (Mossy Stone)** | `sfx_chotu_step_mossy_stone_01..03.wav` (`-11 dB`) | `0.18` | `VFX_MossGritBurst`: 5–8 tiny damp moss & sand specks (`scale 0.012`, lifetime `0.30s`) + fine moisture puff. |
| **Walk in Puddle** | `sfx_puddle_splash_step_walk_01..03.wav` (`-6 dB`) | `0.35` | `VFX_PuddleRingWalk`: Expanding concentric shader ripple (`radius 0.05 -> 0.45 u` over `0.6s`) + 10 upward crown droplets (`vel 1.1 u/s`). |
| **Sprint in Puddle** | `sfx_puddle_splash_step_sprint_01..03.wav` (`-2 dB`) | `0.95` | `VFX_PuddleCrownSprint`: Wide high-visibility ripple (`radius 0.05 -> 1.10 u` over `0.85s`) + 24–30 energetic spray droplets + white-blue foam mist (`lifetime 0.45s`). |
| **Jump Takeoff** | `sfx_chotu_jump_takeoff_01..02.wav` (`-9 dB`) | `0.30` | `VFX_JumpPushBurst`: Radial ring of 10–14 fine droplets kicked outward from bare feet (`vel 1.2 u/s`) + 3–4 water beads trailing off saffron raincoat hem for `0.25s`. |
| **Landing (Wet Stone)** | `sfx_chotu_land_wet_stone_01..03.wav` (`-6 dB`) | `0.45` | `VFX_LandImpactSpray`: Low-angle radial burst of 18–22 water droplets (`vel 1.6 u/s`, `angle 15°–35°`) + subtle ground mist ring (`scale 0.35 u`, `alpha 0.25 -> 0.0` in `0.3s`). |
| **Ledge Grab & Hoist** | `sfx_chotu_ledge_grab_hoist.wav` (`-8 dB`) | `0.25` | `VFX_LedgeDripScrape`: 6–8 tiny wet grit/brick flakes + water droplets falling straight down from two-hand contact point (`Y - 0.1 u`) during the `0.45s` hoist. |
| **Crouch Enter / Exit** | `sfx_chotu_raincoat_rustle_01..02.wav` (`-14 dB`) | `0.08` | `VFX_RaincoatShake`: 4–6 glistening water droplets flicking off Chotu's stitched hood (`lifetime 0.3s`). |
| **Push / Pull Prop** | *(Stage 02 Crate Slide Loop — see Section 2.3)* | `0.55` | `VFX_PropDragWake`: Twin wet-stone friction mist trails at crate base corners + tiny displaced puddle wavelets ahead of moving prop. |
| **High Tension ($T > 0.4$)** | `sfx_chotu_breath_tense_loop.ogg` (`-30 dB` to `-10 dB`) | `0.00` | `VFX_ColdBreathVapor`: Soft cold-air vapor puff emitted from hood every `1.1s` (`scale 0.08 -> 0.22 u`, `alpha 0.18 -> 0.0`) + `assets/vfx/tension_lens.gdshader` edge vignette & chromatic aberration scaling with $T$. |
| **Fail State / Death** | `sfx_player_caught_hurt_oneshot.wav` (`-1 dB`, Bus `UI_Diegetic`) | `1.00` | `assets/vfx/death_desaturate.gdshader` desaturates screen `1.0 -> 0.0` over `0.4s`, camera trauma `0.65`, hard cut to black at `1.2s`, instant respawn at nearest checkpoint in `0.45s–0.8s`. |

---

## 1. Stage 01: The Flooded Back-Alley ($X = 0.0\text{ u} \rightarrow 110.0\text{ u}$)

* **Scene File:** `res://scenes/act1/stage01_flooded_alley.tscn`
* **Elevation Profile:** $Y = 0.0\text{ u}$ (rising via `stairs.glb` to $Y = 1.2\text{ u}$ at `X = 92.0`, stepping down to $Y = 0.0\text{ u}$ at `X = 108.0` into Stage 02)
* **Checkpoints:**
  * `CP_01A`: `(2.0, 0.2, 0.0)` — Initial spawn checkpoint (`sfx_ui_checkpoint_ember_oneshot.wav`)
  * `CP_01B`: `(56.0, 0.2, 0.0)` — Pre-Rat Archway checkpoint (`sfx_ui_checkpoint_ember_oneshot.wav`)
* **Active Threats:** `GutterGap_01` (rushing floodwater pit at `X = 14.5 -> 16.7`), `RatSwarm_01` (`rat_single.glb` MultiMesh swarm at `X = 68.0`, countered via timed storm-drain water surge)
* **Target Playtime:** 2.5–3.0 minutes

### 1.1 Stage 01 Complete Asset Placement Matrix (All 12 Stage 1 `.glb` Models + Textures)

| # | Asset Path (Verified in Inventory) | Scene Node Name(s) | Depth Layer | Exact World Position `(X, Y, Z)` | Rotation & Scale | Collision, Shader & Gameplay Role |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | `assets/models/act1/stage1/arched_drainage.glb` (+ `_basecolor.jpg`, `_normal.png`, `_rm.jpg`) | `LeftStormGrate` | Layer 2 | `(-2.0, 0.0, 0.0)` | `rot=(0, 90°, 0)`, `scale=(1.0, 1.0, 1.0)` | `StaticBody3D` (Layer `1`). Left boundary blocker with rusted iron bars; rattles on bump (`sfx_s1_storm_grate_rattle_oneshot.wav`). |
| 2 | `assets/models/act1/stage1/wet_cob.glb` (+ `_basecolor.jpg`, `_normal.png`, `_rm.jpg`, `assets/textures/wet_cobble.png`) | `WalkFloor_01A` (`X=-2.0..14.5`), `WalkFloor_01B` (`X=16.7..108.0`) | Layer 2 | `Y = 0.0, Z = 0.0` (tiled every `6.0 u`) | `rot=(-90°, 0, 0)` (cobble face `+Y` up), `scale=(1.0, 1.0, 1.0)` | `StaticBody3D` (Layer `1`). Primary walkable cobble track with downward skirt to `Y = -3.0` (prevents void gaps). Uses `wet_walkway_water.gdshader`. |
| 3 | `assets/models/act1/stage1/alley_ground_and_wall.glb` | `AlleyModule_Spawn`, `AlleyModule_Mid` | Layer 2/3 | `(4.0, 0.0, -0.8)` & `(52.0, 0.0, -0.8)` | `rot=(0, 0, 0)`, `scale=(1.0, 1.0, 1.0)` | Structural brick wall corner, vertical drainpipe, wet step curb, and base framing. |
| 4 | `assets/models/act1/stage1/jute_sacks.glb` | `JuteSacks_Spawn` | Layer 2 | `(0.0, 0.0, -0.65)` | `rot=(0, 18°, 0)`, `scale=(1.0, 1.0, 1.0)` | Opening spawn landmark where Chotu crawls free (`sfx_s1_jute_sack_rustle_oneshot.wav`). |
| 5 | `assets/models/act1/stage1/lakhori_wall_brick.glb` (+ `_basecolor.jpg`, `_normal.png`, `_rm.jpg`) | `LakhoriWall_01` through `LakhoriWall_06` | Layer 3 | `X = 10, 22, 36, 48, 60, 82`, `Y = 0.0, Z = -2.2` | `rot=(0, 0, 0)`, `scale=(1.1, 1.1, 1.0)` | Continuous modular Old Delhi peeling-plaster Lakhori brick canyon backdrop. |
| 6 | `assets/models/act1/stage1/haveli_window_arched.glb` (+ `_basecolor.jpg`, `_normal.png`, `_rm.jpg`) | `JharokhaWindow_01..03` | Layer 3/4 | `(18.0, 4.8, -2.6)`, `(46.0, 4.8, -2.6)`, `(82.0, 4.8, -2.6)` | `rot=(0, 0, 0)`, `scale=(1.0, 1.0, 1.0)` | Ornate Mughal sandstone *jharokha* upper-story windows establishing vertical scale. |
| 7 | `assets/models/act1/stage1/collapse_pan_gate.glb` (+ `_basecolor.jpg`, `_normal.png`, `_rm.jpg`) | `FallenShutter_Gate` | Layer 2 | `(32.0, 0.72, 0.0)` | `rot=(0, 0, -14°)`, `scale=(1.0, 1.0, 1.0)` | `StaticBody3D` (Layer `1`) tilted teal wooden shutter creating a `0.72 u` high crawlspace tunnel (`X = 29.4 -> 34.6`). |
| 8 | `assets/models/act1/stage1/clay_diya.glb` (+ `_basecolor.jpg`, `_normal.png`, `_rm.jpg`) | `StoryClue_ClayDiya` | Layer 2 | `(33.5, 0.0, -0.5)` | `rot=(0, 35°, 0)`, `scale=(0.85, 0.85, 0.85)` | **Static Environmental Lore Prop (Not Picked Up):** Extinguished terracotta *diya* left by a previous runaway, paired with a torn saffron cloth scrap. |
| 9 | `assets/models/act1/stage1/shuttered_stall.glb` | `ShutteredPaanStall` | Layer 3 | `(43.0, 0.0, -2.0)` | `rot=(0, 0, 0)`, `scale=(1.0, 1.0, 1.0)` | Closed roadside *paan/kirana* shopfront with corrugated tin awning (`amb_s1_tin_awning_patter_loop.ogg`). |
| 10 | `assets/models/act1/stage1/arched_passage.glb` (+ `_basecolor.jpg`, `_normal.png`, `_rm.jpg`) | `RatDrainArchway` | Layer 2/3 | `(68.0, 0.0, -0.8)` | `rot=(0, 0, 0)`, `scale=(1.15, 1.15, 1.2)` | Cusped Mughal-colonial sandstone arch tunnel (`X = 62.0 -> 74.0`) housing `RatSwarm_01` and periodic storm-water flush sluice. |
| 11 | `assets/models/act1/stage1/stairs.glb` (+ `_basecolor.jpg`, `_normal.png`, `_rm.jpg`) | `MossyStoneSteps` | Layer 2 | `(92.0, 0.0, 0.0)` | `rot=(0, 0, 0)`, `scale=(1.0, 1.0, 1.0)` | `StaticBody3D` (Layer `1`). 4-tier mossy sandstone steps ascending `Y = 0.0 -> 1.2 u` (`sfx_chotu_step_mossy_stone_01..03.wav`). |
| 12 | `assets/models/act1/stage1/haveli_beacon.glb` | `HaveliBeaconWindow` | Layer 4 | `(95.0, 26.0, -45.0)` | `rot=(0, -12°, 0)`, `scale=(2.4, 2.4, 2.4)` | Distant warm golden Haveli clocktower window (`#FF9B3D` emissive + `amb_s1_haveli_beacon_hum_loop.ogg`), the player's visual North Star. |
| 13 | `assets/models/act1/ai/rat_single.glb` | `RatSwarm_01` (`MultiMeshInstance3D`) | Layer 2 | `(68.0, 0.0, 0.0)` | 48 instanced rats (`scale 0.85–1.15`) | `Area3D` (Layer `3`, Mask `2`). Surges at Chotu unless washed back into the side culvert by the timed drain water surge. |

---

### 1.2 Stage 01 Frame-by-Frame & Meter-by-Meter Walkthrough ($X = 0.0 \rightarrow 110.0$)

#### Frame Block 1A: Awakening Behind the Jute Sacks ($X = -2.0\text{ u} \rightarrow 10.0\text{ u}$)
* **Visual Composition & Assets in Frame:**
  * Left edge framed by `LeftStormGrate` (`arched_drainage.glb` at `X = -2.0`), blocking leftward retreat with wet rusted iron bars.
  * Chotu (`chotu.glb`) spawns at `(0.5, 0.0, 0.0)` beside `JuteSacks_Spawn` (`jute_sacks.glb` at `X = 0.0, Z = -0.65`) and `AlleyModule_Spawn` (`alley_ground_and_wall.glb` at `X = 4.0, Z = -0.8`).
  * Foreground Layer 1 out-of-focus silhouette: dark hanging electrical cable loop at `(3.5, 3.6, 2.8)`.
  * Background Layer 3: `LakhoriWall_01` (`X = 10.0, Z = -2.2`).
* **Camera Scripting (`CameraZone_01_Intro`, $X = 0.0 \rightarrow 18.0$):**
  * `offset = (0.8, 1.65, 7.0)`, `fov = 38.0°`, `pitch = -5.5°`, `dof_far_distance = 10.5`.
  * Smoothly tracks Chotu's first steps rightward with `+1.5 u` look-ahead.
* **Frame-by-Frame Action & Triggers:**
  1. **Frame 0–45 (Spawn Idle):** Chotu kneels beside `JuteSacks_Spawn`, shivering in the downpour (`VFX_RaincoatShake` every `4.0s`). `amb_monsoon_alley_base_loop.ogg` (`-6 dB`) and `mus_act1_stem01_tanpura_drone_loop.ogg` (`-14 dB`) fade in over `1.5s`.
  2. **First Movement Input (`move_right` or `move_left`):** Triggers `sfx_s1_jute_sack_rustle_oneshot.wav` (`-7 dB`, 3D at `X = 0.0`) and activates `CP_01A` (`(2.0, 0.2, 0.0)`, `sfx_ui_checkpoint_ember_oneshot.wav`).
  3. **Optional Leftward Exploration (`X = -1.2`):** Touching `LeftStormGrate` triggers `sfx_s1_storm_grate_rattle_oneshot.wav` (`-8 dB`) + 6 water droplets shaking off the bars (`VFX_MetalGrateDrip`), teaching physical world boundaries without text.
  4. **At `X = 8.0` (`LightningTrigger_01`, `Area3D` one-shot):**
     * **Visual:** `Moonlight` (`DirectionalLight3D`) pulses `energy = 0.65 -> 2.4` for `0.18s`, briefly illuminating the entire alley and revealing `HaveliBeaconWindow` (`haveli_beacon.glb` at `(95.0, 26.0, -45.0)`) glowing warm gold high above the rooftops.
     * **Audio:** Plays `sfx_lightning_flash_crack_oneshot.wav` (`-5 dB`, Stereo) immediately, followed `+1.2s` later by `amb_distant_thunder_roll_oneshot_01.wav` (`-3 dB`) and `mus_act1_stem02_bansuri_motif_loop.ogg` fade-in (`-12 dB`).
     * **VFX:** `VFX_LightningRainSheet` intensifies falling rain streak particles (`amount = 1800`, slanted `-8°`) for `1.0s`.

#### Frame Block 1B: The Shallow Puddle & Rushing Gutter Gap ($X = 10.0\text{ u} \rightarrow 24.0\text{ u}$)
* **Visual Composition & Assets in Frame:**
  * `WalkFloor_01A` (`wet_cob.glb`) ends abruptly at `X = 14.5` at a broken stone curb, resuming on `WalkFloor_01B` (`wet_cob.glb`) at `X = 16.7` ($2.2\text{ u}$ jump gap).
  * Beneath `X = 14.5 -> 16.7` (`Y = -0.8`), dark turbulent storm runoff surges through `GutterGap_01`.
  * `JharokhaWindow_01` (`haveli_window_arched.glb`) looms above on Layer 3 at `(18.0, 4.8, -2.6)`.
* **Frame-by-Frame Action & Triggers:**
  1. **`X = 10.0 -> 13.2` (`PuddleZone_01`, `Area3D` Layer 5):**
     * Walking through emits `sfx_puddle_splash_step_walk_01..03.wav` (`-6 dB`, $N = 0.35$) + `VFX_PuddleRingWalk`.
     * Sprinting through emits `sfx_puddle_splash_step_sprint_01..03.wav` (`-2 dB`, $N = 0.95$) + `VFX_PuddleCrownSprint`, subtly teaching players how puddles amplify noise before any predator appears.
  2. **`X = 14.5 -> 16.7` (`GutterGap_01`):**
     * **Audio:** Spatial `amb_s1_gutter_water_rush_loop.ogg` (`-4 dB`, `max_distance = 10.0 u`) warns of lethal current.
     * **VFX:** `VFX_GutterFoamTorrent` — fast-scrolling white-blue foam streaks (`vel Z = +3.5 u/s`) and rising mist spray (`scale 0.25 u`) inside the gap.
     * **Action:** Player presses `jump` (`Space` / Gamepad `A`) $\rightarrow$ `sfx_chotu_jump_takeoff_01..02.wav` + `VFX_JumpPushBurst`, clears the $2.2\text{ u}$ gap cleanly, and lands at `X = 17.2` (`sfx_chotu_land_wet_stone_01..03.wav` + `VFX_LandImpactSpray`).
     * **Fail State:** Falling into `Y < -0.5` plays `sfx_player_caught_hurt_oneshot.wav`, triggers `death_desaturate.gdshader`, and respawns at `CP_01A` in `0.5s`.

#### Frame Block 1C: The Fallen Teal Shutter Crawlspace & Lore Diya ($X = 24.0\text{ u} \rightarrow 50.0\text{ u}$)
* **Visual Composition & Assets in Frame:**
  * `FallenShutter_Gate` (`collapse_pan_gate.glb`) leans across the alley at `(32.0, 0.72, 0.0)` (`X = 29.4 -> 34.6`), leaving a `0.72 u` high gap underneath (blocks Chotu's `1.0 u` standing capsule, admits his `0.55 u` crouched capsule).
  * Inside the sheltered tunnel at `(33.5, 0.0, -0.5)` rests `StoryClue_ClayDiya` (`clay_diya.glb`) beside a torn scrap of saffron cloth—an extinguished *diya* left behind by an earlier runaway.
  * Beyond the shutter at `(43.0, 0.0, -2.0)` stands `ShutteredPaanStall` (`shuttered_stall.glb`) beneath `JharokhaWindow_02` (`(46.0, 4.8, -2.6)`) and `LakhoriWall_03..04`.
* **Camera Scripting (`CameraZone_01_Crawl`, $X = 28.0 \rightarrow 37.0$):**
  * Tightens smoothly to `offset = (0.4, 1.15, 6.2)`, `fov = 36.0°`, framing the claustrophobic tunnel interior and the extinguished `clay_diya.glb`.
* **Frame-by-Frame Action & Triggers:**
  1. **Approaching `X = 28.5`:** Every `10.0s`, `FallenShutter_Gate` groans in the wind (`sfx_s1_shutter_creak_oneshot_01..02.wav`, `-8 dB`, `max_distance = 10.0 u`) and shakes loose 5 water drops (`VFX_ShutterDrip`).
  2. **Entering `CrawlspaceZone_Shutter` (`X = 29.4 -> 34.6`, `Area3D` Layer 5):**
     * Player holds `crouch` (`Ctrl` / `C` / Gamepad `B`) $\rightarrow$ `sfx_chotu_raincoat_rustle_01..02.wav` + `VFX_RaincoatShake`.
     * Visual Exposure drops to $E = 0.0$.
     * **Audio Bus Shift:** `Ambience_Exterior` engages `AudioEffectLowPassFilter` (`cutoff_hz = 1400 Hz`), muting heavy outdoor rain while `amb_s1_crawlspace_drip_loop.ogg` (`-9 dB`, Bus `Ambience_Interior`) fades in—giving the player immediate tactile feedback that crawlspaces are safe, muffled sanctuaries.
  3. **Passing `StoryClue_ClayDiya` (`X = 33.5`, proximity `< 1.5 u`, one-shot):**
     * Plays `sfx_s1_story_diya_clue_chime.wav` (`-12 dB`, Bus `UI_Diegetic`) and softly pulses a tiny dust-mote shimmer (`VFX_StoryMoteHint`, 6 warm amber motes rising `0.4 u` and fading) over the unlit clay *diya*—reinforcing environmental storytelling with zero text and zero pickup.
  4. **Exiting Crawlspace at `X = 34.6` & Passing `ShutteredPaanStall` (`X = 43.0`):**
     * `Ambience_Exterior` LPF bypasses back to full brightness.
     * Passing `ShutteredPaanStall` features spatial `amb_s1_tin_awning_patter_loop.ogg` (`-8 dB`, `max_distance = 12.0 u`) and `VFX_TinAwningRunoff` (a steady curtain of water droplets dripping off the corrugated awning edge at `Z = -0.8`).

#### Frame Block 1D: The Rat Drain Archway & Timed Storm-Water Flush (`CP_01B`, $X = 50.0\text{ u} \rightarrow 84.0\text{ u}$)
* **Visual Composition & Assets in Frame:**
  * `AlleyModule_Mid` (`alley_ground_and_wall.glb`) at `(52.0, 0.0, -0.8)` leads to `CP_01B` at `(56.0, 0.2, 0.0)`.
  * Ahead spans `RatDrainArchway` (`arched_passage.glb` at `(68.0, 0.0, -0.8)`), forming a shadowed Mughal-colonial stone arch tunnel (`X = 62.0 -> 74.0`) flanked by `LakhoriWall_05`.
  * Inside the arch center (`X = 68.0, Y = 0.0, Z = 0.0`), `RatSwarm_01` (48 animated instances of `rat_single.glb`) blocks the ground path.
  * Embedded in the arch's left stone wall at `(65.5, 0.35, -0.75)` is a broken storm-drain outfall sluice (`VFX_CulvertWaterCycle`).
* **Camera Scripting (`CameraZone_01_Arch`, $X = 58.0 \rightarrow 78.0$):**
  * `offset = (1.0, 1.75, 7.6)`, `fov = 40.0°`.
* **Frame-by-Frame Encounter Mechanics (Hands-Free Environmental Timing):**
  1. **Checkpoint `CP_01B` (`X = 56.0`):** Saves progress silently (`sfx_ui_checkpoint_ember_oneshot.wav`).
  2. **Entering Archway (`X = 62.0`):** `amb_s1_archway_echo_loop.ogg` (`-10 dB`, Bus `Ambience_Interior`) and `sfx_rat_swarm_scurry_loop.ogg` (`-4 dB`, Bus `Enemies`, `max_distance = 14.0 u`) fade in.
  3. **The 7.0-Second Storm-Water Flush Cycle (Replaces Handheld Light Mechanic):**
     * **Phase A — Swarm Blocking (`0.0s -> 4.0s`):** `RatSwarm_01` occupies `X = 66.5 -> 69.5`, chittering over wet cobbles (`VFX_RatEyeGlints`: tiny pinprick red-amber reflections in the dark). If Chotu approaches within `2.2 u` during Phase A, the swarm triggers `sfx_rat_swarm_hiss_surge_oneshot.wav` (`-2 dB`) and surges forward (`hiss_surge` animation).
     * **Phase B — Culvert Rumble Telegraph (`4.0s -> 5.0s`):** Deep water gurgle builds inside the side culvert (`amb_s1_gutter_water_rush_loop.ogg` swells `+4 dB`), and frothy water trickles out across the cobbles (`VFX_SurgeWarningTrickle`).
     * **Phase C — Storm-Water Surge Flush (`5.0s -> 7.0s`):** A shallow, non-lethal `0.18 u`-deep sheet of rushing rainwater gushes out of the side culvert across `X = 66.0 -> 70.0` (`VFX_DrainFlushSheet` + white-foam particles), temporarily washing `RatSwarm_01` up onto the high stone arch ledges (`Y = 2.4 u`) with `sfx_rat_swarm_scatter_oneshot.wav` (`-3 dB`)!
     * **Player Execution:** Chotu sprints (`Shift` / `RB`) through the shallow runoff (`sfx_puddle_splash_step_sprint_01..03.wav` + `VFX_PuddleCrownSprint`) during the `2.0s` clear window before the water recedes and the rats drop back down at `X = 74.0`.
     * **Fail State:** Running into `RatSwarm_01` during Phase A kills Chotu (`sfx_player_caught_hurt_oneshot.wav`), respawning cleanly at `CP_01B` in `0.45s`.

#### Frame Block 1E: Mossy Sandstone Steps & Stage 02 Foreshadowing ($X = 84.0\text{ u} \rightarrow 110.0\text{ u}$)
* **Visual Composition & Assets in Frame:**
  * Foreground Layer 1 out-of-focus silhouette: `FG_Drainpipe_01` at `(88.0, 1.5, 2.8)` and dripping tin eave at `(102.0, 3.2, 3.0)`.
  * Layer 2: `MossyStoneSteps` (`stairs.glb` at `(92.0, 0.0, 0.0)`) steps upward from `Y = 0.0` to `Y = 1.2 u` across 4 worn risers (`X = 92.0 -> 96.0`), continues along an elevated cobble landing (`X = 96.0 -> 108.0`), and steps back down to `Y = 0.0` at `X = 108.0`.
  * Layer 3/4: `LakhoriWall_06` (`(82.0, 0.0, -2.2)`), `JharokhaWindow_03` (`(82.0, 4.8, -2.6)`), and `HaveliBeaconWindow` (`(95.0, 26.0, -45.0)`).
* **Frame-by-Frame Action & Triggers:**
  1. **`X = 88.0` (`FG_Drainpipe_01`):** Random timer (`2.5s–5.0s`) plays `sfx_s1_drainpipe_drip_ping_01..03.wav` (`-11 dB`, `max_distance = 8.0 u`) synced with a single large out-of-focus foreground water drop (`VFX_ForegroundDrop`).
  2. **`X = 92.0 -> 96.0` (`MossyStoneSteps`):** Each step triggers `sfx_chotu_step_mossy_stone_01..03.wav` (`-11 dB`) and `VFX_MossGritBurst`.
  3. **`X = 96.0` (`Stage02ForeshadowTrigger`, `Area3D` one-shot):**
     * Plays `sfx_s1_distant_dog_bark_foreshadow.wav` (`-10 dB`, Bus `Enemies`, `max_distance = 45.0 u`) echoing from the yard ahead (`X = 154.0`).
     * `GullyChaosDirector` briefly bumps Tension Index $T \rightarrow 0.38$ for `3.0s`, introducing a subtle preview swell of `mus_act1_stem03_sarangi_dissonance_loop.ogg` before settling back as Chotu descends into Stage 02 at `X = 110.0`.

---

## 2. Stage 02: The Auto-Rickshaw Yard & Chai Outskirts ($X = 110.0\text{ u} \rightarrow 230.0\text{ u}$)

* **Scene File:** `res://scenes/act1/stage02_rickshaw_yard.tscn`
* **Elevation Profile:** $Y = 0.0\text{ u}$ across the flooded auto-rickshaw repair yard, climbing onto `kulhad_step.glb` / `kulhad_platforms.glb` (`Y = 0.75 u -> 1.45 u`) and ascending a `Y = 2.90 u` chai-bazaar retaining parapet at `X = 224.0` via `push_crate.glb`.
* **Checkpoints:**
  * `CP_02A`: `(118.0, 0.2, 0.0)` — Sheltered beneath the first auto-rickshaw chassis
  * `CP_02B`: `(178.0, 0.2, 0.0)` — Sheltered beneath the scrapped auto-rickshaw shell past the sleeping dog
* **Active Threats:**
  * `TinCanTrap_02` (`tin_cans.glb` acoustic tripwire at `X = 138.0`)
  * `DogStalker_02` (`dog_stalker.glb` at `X = 154.0` — primary ground stalker)
  * `SteamVent_02` (`s2_steam_valve.glb` + `steam_valve.glb` rhythmic steam hazard at `X = 212.0` on the chai outskirts)
* **Target Playtime:** 3.0–3.5 minutes

### 2.1 Stage 02 Complete Asset Placement Matrix (All 14 Stage 2 `.glb` Models + Shared/AI Models)

| # | Asset Path (Verified in Inventory) | Scene Node Name(s) | Depth Layer | Exact World Position `(X, Y, Z)` | Rotation & Scale | Collision, Shader & Gameplay Role |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | `assets/models/act1/stage1/wet_cob.glb` *(shared ground)* | `WalkFloor_02A` (`X=108..224`) | Layer 2 | `Y = 0.0, Z = 0.0` (tiled every `6.0 u`) | `rot=(-90°, 0, 0)` | `StaticBody3D` (Layer `1`). Continuous wet yard pavement with downward skirt to `Y = -3.0`. |
| 2 | `assets/models/act1/stage2/rickshaw.glb` (+ `rickshaw_shaded.png`) | `DelhiAutoRickshaw_01` | Layer 2 | `(118.0, 0.0, 0.0)` | `rot=(0, 8°, 0)`, `scale=(1.0, 1.0, 1.0)` | `StaticBody3D` (Layer `1`) on upper cabin (`Y = 0.76 -> 2.65 u`). Undercarriage forms a `0.76 u` high `CrawlspaceZone` (`CP_02A`). |
| 3 | `assets/models/act1/stage2/rickshaw_crawlspace.glb` | `RickshawUndercarriage_01` | Layer 2 | `(118.0, 0.0, 0.0)` | `rot=(0, 8°, 0)`, `scale=(1.0, 1.0, 1.0)` | Detailed axle, leaf-spring, and oil-pan underside mesh framing Chotu's crawlspace view. |
| 4 | `assets/models/act1/stage2/rickshaw_tires.glb` (+ `rickshaw_tires_shaded.png`) | `StackedTires_FG`, `StackedTires_BG` | Layer 1 & Layer 3 | `(126.5, 0.0, 2.7)` (L1 FG) & `(148.0, 0.0, -2.1)` (L3 BG) | `rot=(0, 22°, 0)`, `scale=(1.1, 1.1, 1.1)` | Layer 1 blurred foreground silhouette & Layer 3 yard clutter. Zero collision. |
| 5 | `assets/models/act1/stage2/tin_cans.glb` (+ `tin_cans_shaded.png`) | `TinCanTrap_02` | Layer 2 | `(138.0, 0.0, 0.0)` | `rot=(0, 15°, 0)`, `scale=(1.0, 1.0, 1.0)` | `Area3D` (Layer `5`, Mask `2`) + `RigidBody3D` cans. Kicking/walking into cans clatters loudly ($N = 0.85$), waking `DogStalker_02`. Crouching slips past safely. |
| 6 | `assets/models/act1/stage2/corrogated_tin.glb` (+ `corrogated_tin_shaded.png`) | `DogShelterAwning` | Layer 2/3 | `(154.0, 2.8, -0.6)` | `rot=(12°, 0, 0)`, `scale=(1.2, 1.0, 1.1)` | Corrugated tin lean-to sheltering `DogStalker_02` from direct rain. |
| 7 | `assets/models/act1/ai/dog_stalker.glb` | `DogStalker_02` | Layer 2 | `(154.0, 0.0, 0.0)` | `rot=(0, -90°, 0)` (facing left), `scale=(1.0, 1.0, 1.0)` | Primary ground predator (`CharacterBody3D`, Layer `3`). Starts `SLEEPING` under awning; transitions `CURIOUS -> ALERTED -> STALKING -> HUNTING`. |
| 8 | `assets/models/act1/stage2/overturned_crate.glb` (+ `overturned_crate_shaded.png`) | `OverturnedVegCrate` | Layer 2 | `(165.0, 0.0, 0.0)` | `rot=(0, -6°, 0)`, `scale=(1.0, 1.0, 1.0)` | Hollow wooden vegetable crate (`size=(2.2, 0.72, 2.0)`) providing mid-gauntlet `CrawlspaceZone` (`E = 0.0`). |
| 9 | `assets/models/act1/stage2/rickshaw_scrapped.glb` (+ `rickshaw_scrapped_shaded.png`) | `ScrappedRickshaw_02` | Layer 2 | `(178.0, 0.0, 0.0)` | `rot=(0, 174°, -8°)`, `scale=(1.0, 1.0, 1.0)` | Rusted, tilted auto-rickshaw frame with `0.75 u` undercarriage `CrawlspaceZone` housing checkpoint `CP_02B`. |
| 10 | `assets/models/act1/stage2/electric_meter_box.glb` (+ `electric_meter_box_shaded.png`) | `AlleyMeterBox_01`, `AlleyMeterBox_02` | Layer 3 | `(130.0, 2.2, -2.15)` & `(186.0, 2.4, -2.15)` | `rot=(0, 0, 0)`, `scale=(1.0, 1.0, 1.0)` | Mounted on `LakhoriWall` Layer 3; emits periodic faint blue electrical spark flicker (`VFX_MeterSpark`). |
| 11 | `assets/models/act1/stage2/tea_shop_bench.glb` (+ `tea_shop_bench_shaded.png`) | `WoodenChaiBench` | Layer 2 | `(194.0, 0.0, 0.0)` | `rot=(0, 0, 0)`, `scale=(1.0, 1.0, 1.0)` | Long wooden tea-stall bench (`clearance = 0.74 u`) providing emergency crouch cover during the crate-drag puzzle. |
| 12 | `assets/models/act1/stage2/push_crate.glb` (+ `push_crate_shaded.png`) | `RaddiCrate_02` | Layer 2 | `(204.0, 0.55, 0.0)` | `rot=(0, 0, 0)`, `scale=(1.0, 1.0, 1.0)` | `RigidBody3D` (Layer `4`, `axis_lock_linear_z = true`, `size=(1.1, 1.1, 1.1)`). Grabbable/pushable crate dragged to `X = 216.0` to reach `kulhad_platforms.glb`. |
| 13 | `assets/models/act1/stage2/s2_steam_valve.glb` & `assets/models/act1/stage2/steam_valve.glb` | `ShutoffValve_02` (`s2_steam_valve.glb`) & `BoilingPipeValve` (`steam_valve.glb`) | Layer 2/3 | `(209.5, 1.15, -0.85)` & `(212.0, 1.8, -0.95)` | `rot=(0, 0, 0)`, `scale=(1.0, 1.0, 1.0)` | `ShutoffValve_02` (`Area3D` Layer `4`) is turned by Chotu (`interact`) to shut off the scalding steam jet (`VFX_SteamJetHazard`) venting from `BoilingPipeValve` across `X = 212.0`. |
| 14 | `assets/models/act1/stage2/chai_counter.glb` & `assets/models/act1/stage2/samovar_kettle.glb` | `OutskirtsChaiCounter` & `BrassSamovar_02` | Layer 3 | `(214.0, 0.0, -1.9)` & `(215.5, 1.75, -1.6)` | `rot=(0, 0, 0)`, `scale=(1.0, 1.0, 1.0)` | Shuttered roadside chai counter with steaming brass samovar (`VFX_SamovarWisps`) feeding the steam pipe at `X = 212.0`. |
| 15 | `assets/models/act1/stage2/kulhad_step.glb` (+ `kulhad_step_shaded.png`) & `assets/models/act1/stage2/kulhad_platforms.glb` | `KulhadStep_Low` & `KulhadPlatform_Exit` | Layer 2 | `(219.5, 0.0, 0.0)` (`top Y = 1.85 u`) & `(223.5, 0.0, 0.0)` (`top Y = 2.90 u`) | `rot=(0, 12°, 0)`, `scale=(1.0, 1.0, 1.0)` | `StaticBody3D` (Layer `1`). Colossal stacked terracotta *kulhad* platforms ascending from `RaddiCrate_02` (`Y = 1.10 u`) $\rightarrow$ `KulhadStep_Low` (`Y = 1.85 u`) $\rightarrow$ `KulhadPlatform_Exit` (`Y = 2.90 u`) into Stage 03. |

---

### 2.2 Stage 02 Frame-by-Frame & Meter-by-Meter Walkthrough ($X = 110.0 \rightarrow 230.0$)

#### Frame Block 2A: Under the First Auto-Rickshaw & Tin-Can Acoustic Trap ($X = 110.0\text{ u} \rightarrow 144.0\text{ u}$)
* **Visual Composition & Assets in Frame:**
  * Stepping off Stage 01's cobbles at `X = 110.0`, the narrow alley opens into a wider monsoon-soaked repair yard (`WalkFloor_02A`, `wet_cob.glb`).
  * Directly ahead at `(118.0, 0.0, 0.0)` sits `DelhiAutoRickshaw_01` (`rickshaw.glb` + `rickshaw_crawlspace.glb`), its black-and-yellow canopy dripping in the rain (`VFX_RickshawCanopyDrip`), leaving a `0.76 u` clearance underneath.
  * Foreground Layer 1 out-of-focus silhouette: `StackedTires_FG` (`rickshaw_tires.glb` at `(126.5, 0.0, 2.7)`).
  * Layer 3 background: `AlleyMeterBox_01` (`electric_meter_box.glb` at `(130.0, 2.2, -2.15)`) mounted on `LakhoriWall_07`.
  * Layer 2 hazards: `PuddleZone_02A` (`X = 132.0`, width `2.8 u`), `TinCanTrap_02` (`tin_cans.glb` at `X = 138.0`), and `PuddleZone_02B` (`X = 143.0`, width `2.6 u`).
* **Camera Scripting (`CameraZone_02_Entry`, $X = 110.0 \rightarrow 125.0$):**
  * Transitions smoothly from Stage 01's tight alley framing to `offset = (1.2, 2.0, 8.6)`, `fov = 42.0°`, `dof_far_distance = 13.0`, establishing the monumental scale of the auto-rickshaw (`~3.3×` Chotu's standing height).
* **Frame-by-Frame Action & Triggers:**
  1. **`X = 115.8 -> 120.2` (`Crawlspace_Rickshaw01` & `CP_02A`):**
     * Player crouches (`Ctrl` / `C` / Gamepad `B`) to slip beneath `rickshaw_crawlspace.glb` (`E = 0.0`, `Ambience_Exterior` LPF `1400 Hz`).
     * Passing `(118.0, 0.2, 0.0)` triggers checkpoint `CP_02A` (`sfx_ui_checkpoint_ember_oneshot.wav`).
     * Undercarriage axle creaks softly (`sfx_s2_rickshaw_frame_creak_oneshot.wav` — *see Section 2.3 Audio Delta*).
  2. **`X = 130.0` (`AlleyMeterBox_01`):**
     * Every `5.5s`, emits a brief blue electrical arc flicker (`VFX_MeterSpark`: 6 blue-white sparks falling `0.6 u` + `OmniLight3D` `#66B2FF` flash for `0.12s`), casting long shadows across `PuddleZone_02A`.
  3. **`X = 132.0` (`PuddleZone_02A`) & `X = 138.0` (`TinCanTrap_02`):**
     * **Stealth Lesson:** Walking/sprinting across `PuddleZone_02A` ($N = 0.35$–$0.95$) or kicking `TinCanTrap_02` (`tin_cans.glb`) while upright scatters the cans (`RigidBody3D` impulse) with a loud metallic clatter (`sfx_s2_tin_can_clatter_oneshot.wav`, $N = 0.85$, hearing radius `14.0 u`), immediately waking `DogStalker_02` ahead at `X = 154.0`!
     * **Clean Execution:** Crouch-creeping ($N = 0.05$) through the shallow edge of `PuddleZone_02A` and carefully routing around or crouch-nudging past `TinCanTrap_02` keeps $N \le 0.10$, leaving `DogStalker_02` fast asleep.

#### Frame Block 2B: The Sleeping Feral Hound Gauntlet (`CP_02B`, $X = 144.0\text{ u} \rightarrow 186.0\text{ u}$)
* **Visual Composition & Assets in Frame:**
  * Under `DogShelterAwning` (`corrogated_tin.glb` at `(154.0, 2.8, -0.6)`), `DogStalker_02` (`dog_stalker.glb`, `~12×` Chotu's height) lies curled in `SLEEPING` state, chest rising and falling with visible cold breath vapor (`VFX_DogBreathVapor`).
  * Beyond the hound stand two vital crouch-cover sanctuaries:
    * `OverturnedVegCrate` (`overturned_crate.glb` at `(165.0, 0.0, 0.0)`, hollow interior `0.72 u` high).
    * `ScrappedRickshaw_02` (`rickshaw_scrapped.glb` at `(178.0, 0.0, 0.0)`, tilted chassis with `0.75 u` clearance housing `CP_02B`).
* **Camera Scripting (`CameraZone_02_Yard`, $X = 125.0 \rightarrow 185.0$):**
  * Holds wide diorama composition (`offset = (1.4, 2.1, 9.0)`, `fov = 42.0°`) so both Chotu and `DogStalker_02` remain simultaneously readable on screen.
* **Frame-by-Frame AI & Stealth Execution (`DogStalker_02`):**
  1. **State `SLEEPING` (`X = 154.0`):**
     * Plays spatial `sfx_dog_stalker_sleep_breath_loop.ogg` (`max_distance = 12.0 u`).
     * **Crouch Bypass:** If Chotu crouch-walks ($1.6\text{ u/s}$, $N = 0.05$, $E = 0.35$) behind/past the sleeping hound without touching its collision capsule, `DogStalker_02`'s ears twitch once (`T` rises gently to `0.42`, bringing in `mus_act1_stem03_sarangi_dissonance_loop.ogg`), but it stays asleep.
  2. **State `CURIOUS` $\rightarrow$ `ALERTED` (If $N > 0.35$ within `12.0 u` or spotted upright within `9.0 u`):**
     * Dog stands, shakes wet fur (`VFX_DogWetShake`: 25 droplets sprayed radially), emits a `0.6s` low warning growl (`sfx_dog_stalker_growl_alert_oneshot.wav`), and investigates `last_heard_position` for `3.5s`.
     * **Recovery Loop:** Chotu dives inside `OverturnedVegCrate` (`X = 165.0`) or `ScrappedRickshaw_02` (`X = 178.0`), dropping $E = 0.0$. `DogStalker_02` sniffs at the crate entrance (`Killbox` height `0.55 u` cannot enter the `0.72 u` safe crawlspace), snaps once (`sfx_dog_stalker_bark_aggro_oneshot.wav`), and after `5.0s` of lost sight returns to `RESTING` under `DogShelterAwning`.
  3. **State `HUNTING / LUNGING` (If caught in the open):**
     * High-speed pursuit (`7.2 u/s`, $T \rightarrow 1.00$, `mus_act1_stem04_dholak_heartbeat_loop.ogg` at `-6 dB`). Fatal bite triggers `sfx_player_caught_hurt_oneshot.wav` and instant respawn at `CP_02A` (or `CP_02B` if already reached).
  4. **Checkpoint `CP_02B` (`X = 178.0`):** Triggered inside `ScrappedRickshaw_02` (`sfx_ui_checkpoint_ember_oneshot.wav`).

#### Frame Block 2C: The Raddi Crate Drag, Steam Shutoff & Kulhad Climb ($X = 186.0\text{ u} \rightarrow 230.0\text{ u}$)
* **Visual Composition & Assets in Frame:**
  * Entering the Chai Outskirts (`X = 186.0`), `WoodenChaiBench` (`tea_shop_bench.glb` at `(194.0, 0.0, 0.0)`) offers a `0.74 u` crouch hideout.
  * At `(204.0, 0.55, 0.0)` sits `RaddiCrate_02` (`push_crate.glb`, `1.1 u` cube).
  * Ahead at `(214.0, 0.0, -1.9)` stands `OutskirtsChaiCounter` (`chai_counter.glb`) topped with `BrassSamovar_02` (`samovar_kettle.glb` at `(215.5, 1.75, -1.6)`). A pressurized pipe leads to `BoilingPipeValve` (`steam_valve.glb` at `(212.0, 1.8, -0.95)`), blasting a lethal continuous wall of scalding white steam (`SteamHazard_02`, `X = 211.2 -> 213.2`, `Y = 0.0 -> 2.6 u`) across the path!
  * Just left of the steam jet at `(209.5, 1.15, -0.85)` sits `ShutoffValve_02` (`s2_steam_valve.glb`), reachable only by standing atop `RaddiCrate_02` (`Y = 1.10 u`)!
  * Beyond the steam pipe (`X = 219.5` and `X = 223.5`) rise two colossal terracotta *kulhad* platforms (`kulhad_step.glb` at `Y = 1.85 u` and `kulhad_platforms.glb` at `Y = 2.90 u`), forming the exit ramp into Stage 03.
* **Camera Scripting (`CameraZone_02_Puzzle`, $X = 190.0 \rightarrow 230.0$):**
  * `offset = (1.6, 2.25, 8.8)`, `fov = 41.0°`, framing `WoodenChaiBench`, `RaddiCrate_02`, the roaring steam barrier, and the towering *kulhad* steps in one clear puzzle tableau.
* **Frame-by-Frame Puzzle & Tension Sequence (100% Hands-Free):**
  1. **Step 1 — Dragging `RaddiCrate_02` to the Valve (`X = 204.0 -> 209.5`):**
     * Player holds `interact` (`E` / `LMB` / Gamepad `X` / `RT`). Chotu braces **both hands** firmly against `push_crate.glb` and drags/pushes it at `1.6 u/s`.
     * **Audio & VFX:** Emits `sfx_s2_crate_drag_wet_stone_loop.ogg` (`-7 dB`, Bus `Foley_World`, $N = 0.55$) + `VFX_PropDragWake` (wet friction mist trails and puddle ripples).
     * **Dynamic AI Pressure:** The scraping noise wakes `DogStalker_02` back at `X = 154.0` into `CURIOUS -> STALKING`, trotting eastward toward `X = 194.0`! If the player hears the dog's approaching wet pawsteps/growl (`T > 0.65`), they can release `interact` and slip under `WoodenChaiBench` (`X = 194.0`) for `4.0s` until the dog loses interest and retreats.
  2. **Step 2 — Climbing `RaddiCrate_02` & Turning `ShutoffValve_02` (`X = 209.5`):**
     * Player jumps onto `RaddiCrate_02` (`Y = 1.10 u`), faces `ShutoffValve_02` (`s2_steam_valve.glb` at `(209.5, 1.15, -0.85)`), and holds `interact` for `1.2s`.
     * **Animation & Audio:** Chotu uses **both hands** to crank the rusted red wheel (`sfx_s2_valve_wheel_turn_oneshot.wav`, `-5 dB`).
     * **VFX:** `VFX_SteamJetHazard` (`GPUParticles3D` dense white steam cone, `vel Y = -6.5 u/s`, `sfx_s2_steam_vent_hiss_loop.ogg`) sputters, shrinks over `0.6s`, and shuts off completely (`SteamHazard_02.disabled = true`).
  3. **Step 3 — Repositioning `RaddiCrate_02` & Ascending the Kulhads (`X = 209.5 -> 230.0`):**
     * Player drops down, drags `RaddiCrate_02` past the now-safe pipe to `X = 216.2` beside `KulhadStep_Low` (`kulhad_step.glb`, `Y = 1.85 u`).
     * **Climb Chain:**
       * Jump onto `RaddiCrate_02` (`Y = 1.10 u`)
       * Jump + two-handed ledge-hoist onto `KulhadStep_Low` (`Y = 1.85 u`, triggers `sfx_s2_kulhad_clink_oneshot.wav` + `VFX_TerracottaDustMotes`)
       * Jump + two-handed ledge-hoist onto `KulhadPlatform_Exit` (`kulhad_platforms.glb`, `Y = 2.90 u`, triggers `sfx_chotu_ledge_grab_hoist.wav` + `VFX_LedgeDripScrape`)
     * Chotu walks eastward across the `Y = 2.90 u` chai-bazaar parapet past `X = 230.0`, seamlessly transitioning into **Stage 03**.

---

### 2.3 Stage 02 Audio Delta Checklist (New Sound Events Needed Beyond Stage 01)

While all **12 global Chotu character sounds** and **4 adaptive music stems** from `chotu_sound_design_gemini_studio_sfx_prompts.md` carry directly into Stage 02, the following **11 Stage 02-specific sound assets** are required to complete Stage 02's soundscape:

| # | Asset ID | Output Path | Type & Bus | Trigger Location & Behavior |
| :--- | :--- | :--- | :--- | :--- |
| 1 | `sfx_s2_rickshaw_frame_creak_oneshot` | `assets/audio/foley/stage02/sfx_s2_rickshaw_frame_creak_oneshot.wav` | Mono `.wav` (`Foley_World`) | Triggered when Chotu crawls beneath `rickshaw_crawlspace.glb` (`X = 118.0`) or `rickshaw_scrapped.glb` (`X = 178.0`). |
| 2 | `sfx_s2_tin_can_clatter_oneshot` | `assets/audio/foley/stage02/sfx_s2_tin_can_clatter_oneshot.wav` | Mono `.wav` (`Foley_World`) | Triggered if Chotu collides upright with `TinCanTrap_02` (`X = 138.0`); broadcasts $N = 0.85$ (`radius = 14.0 u`). |
| 3 | `sfx_s2_meter_box_spark_oneshot` | `assets/audio/foley/stage02/sfx_s2_meter_box_spark_oneshot.wav` | Mono `.wav` (`Foley_World`) | Synced every `5.5s` with `VFX_MeterSpark` on `electric_meter_box.glb` (`X = 130.0`, `186.0`). |
| 4 | `sfx_dog_stalker_sleep_breath_loop` | `assets/audio/enemies/dog/sfx_dog_stalker_sleep_breath_loop.ogg` | Mono `.ogg` (`Enemies`) | Spatial 3D loop (`max_distance = 12.0 u`) on `DogStalker_02` while `SLEEPING` (`X = 154.0`). |
| 5 | `sfx_dog_stalker_growl_alert_oneshot` | `assets/audio/enemies/dog/sfx_dog_stalker_growl_alert_oneshot.wav` | Mono `.wav` (`Enemies`) | `0.6s` telegraph growl when `DogStalker_02` enters `ALERTED` / `STALKING`. |
| 6 | `sfx_dog_stalker_bark_aggro_oneshot` | `assets/audio/enemies/dog/sfx_dog_stalker_bark_aggro_oneshot.wav` | Mono `.wav` (`Enemies`) | Aggressive lunge/snap bark when `DogStalker_02` enters `HUNTING` or snaps at a crawlspace edge. |
| 7 | `sfx_dog_stalker_paw_steps_01..03` | `assets/audio/enemies/dog/sfx_dog_stalker_paw_steps_0[1-3].wav` | Mono `.wav` (`Enemies`) | Heavy wet paw thuds synced to `dog_stalker.glb` walk/run cycle. |
| 8 | `sfx_s2_crate_drag_wet_stone_loop` | `assets/audio/foley/stage02/sfx_s2_crate_drag_wet_stone_loop.ogg` | Mono `.ogg` (`Foley_World`) | Plays while pushing/pulling `RaddiCrate_02` (`X = 204.0 -> 216.2`); emits $N = 0.55$. |
| 9 | `sfx_s2_steam_vent_hiss_loop` | `assets/audio/ambience/stage02/sfx_s2_steam_vent_hiss_loop.ogg` | Mono `.ogg` (`Ambience_Exterior`) | High-pressure scalding steam hiss at `BoilingPipeValve` (`X = 212.0`) until `ShutoffValve_02` is closed. |
| 10 | `sfx_s2_valve_wheel_turn_oneshot` | `assets/audio/foley/stage02/sfx_s2_valve_wheel_turn_oneshot.wav` | Mono `.wav` (`Foley_World`) | Rusted iron valve squeak and pressurized pipe clunk when turning `s2_steam_valve.glb` (`X = 209.5`). |
| 11 | `sfx_s2_kulhad_clink_oneshot` | `assets/audio/foley/stage02/sfx_s2_kulhad_clink_oneshot.wav` | Mono `.wav` (`Foley_World`) | Hollow resonant terracotta clay knock when Chotu lands on `kulhad_step.glb` (`X = 219.5`) and `kulhad_platforms.glb` (`X = 223.5`). |

---

## 3. Stage 03: The Boiling Chai Bazaar ($X = 230.0\text{ u} \rightarrow 350.0\text{ u}$) — `TODO`

> **`TODO — Stage 03 Pending Asset & Audio Lock:**
> * **Status:** `TODO` (Model inventory for `assets/models/act1/stage3/` and Stage 03 ElevenLabs SFX prompts are intentionally skipped in the current milestone per production instructions).
> * **Planned Elevation & Track:** Continues seamlessly from Stage 02's `KulhadPlatform_Exit` at $Y = 2.90\text{ u}$, spanning $X = 230.0\text{ u} \rightarrow 350.0\text{ u}$ across elevated chai-stall counters (`Y = 2.90 u -> 4.85 u`).
> * **Planned Checkpoints (`TODO`):** `CP_03A` `(234.0, 3.1, 0.0)`, `CP_03B` `(290.0, 3.1, 0.0)`.
> * **Planned Hands-Free Mechanics (`TODO`):**
>   1. Rhythmic samovar steam vents (`SteamVent_03`) timed using cracked giant *kulhad* crouch alcoves (zero handheld tools).
>   2. Background Giant Chaiwala (`giant_chaiwala.glb` at $Z = -8.0$) sweeping a halogen flashlight beam across $Z = 0.0$, countered strictly via solid shadow cover behind stacked steel tumblers (`E = 0.0`).
>   3. Pushing a heavy aluminum chai kettle off an upper shelf (`Y = 4.85 u`) onto a seesaw crate to reach an overhead steam shutoff valve.

---

## 4. Stage 04: The Halwai & Spice Lane ($X = 350.0\text{ u} \rightarrow 470.0\text{ u}$) — `TODO`

> **`TODO — Stage 04 Pending Asset & Audio Lock:**
> * **Status:** `TODO` (Model inventory for `assets/models/act1/stage4/` and Stage 04 ElevenLabs SFX prompts are intentionally skipped in the current milestone per production instructions).
> * **Planned Elevation & Track:** Begins at $Y = 2.90\text{ u}$ (`X = 350.0`), traversing swaying hanging spice sacks over a flooded gutter pit (`Y = 1.0 u`), and descending via a tipped brass *thali* ramp to $Y = 1.50\text{ u}$ at `X = 470.0`.
> * **Planned Checkpoints (`TODO`):** `CP_04A` `(354.0, 3.1, 0.0)`, `CP_04B` `(412.0, 3.1, 0.0)`.
> * **Planned Hands-Free Mechanics (`TODO`):**
>   1. Momentum jumps across swaying suspended spice sacks (`±0.35 u` X-oscillation) through golden floating turmeric dust motes (`GPUParticles3D`).
>   2. Elevated Feral Alley Cat (`cat.glb` patrolling `Y = 5.4 u` spice shelves), countered by crouch-creeping silently ($N = 0.05$) through shadow pockets behind glass candy jars and open turmeric sacks (zero handheld light).
>   3. Two-handed push of a stacked brass *thali* platter to bridge a steaming iron *kadhai* oil pit (`X = 446.0 -> 451.0`).