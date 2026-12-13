# Chotu — Core Game Design Document (PC)

* **Document ID:** `GDD_pc.md`
* **Companion Level Document:** `LEVELS_pc.md` *(All stage layouts, puzzle blueprints, camera scripting, and campaign level breakdowns live separately in `LEVELS_pc.md`.)*
* **Companion Narration Document:** `game_narration.md` *(Full story bible, emotional beats, environmental storytelling cues, and chapter-by-chapter narration details live in `game_narration.md`.)*
* **Project Name:** *Chotu*
* **Repository Slug:** `chotu-game`
* **Primary Platform (This GDD):** PC — Windows, Linux, macOS, Steam Deck (Steam & itch.io)
* **Future Porting Target:** Android & iOS (to be documented separately in `GDD_mobile.md` post-PC validation)
* **Engine:** Godot 4.7+ (Mobile Renderer for unified PC-to-Mobile visual parity)
* **Genre:** Cinematic 2.5D Atmospheric Stealth-Horror Puzzle-Platformer
* **Target Playtime:** Act I Free PC Demo (15–20 minutes) | Full Release (1.5–2.5 hours across 4 Acts)
* **Document Status:** Living Production Blueprint (v2.0 — Standalone Revision)

---

## 1. Executive Summary & High Concept

### 1.1 Elevator Pitch
*Chotu* is a tense, atmospheric 2.5D stealth-horror platformer inspired by *Little Nightmares* and *Inside*, set in the rain-drenched, blackout-stricken back-alleys of Old Delhi at midnight. Playing as **Chotu**, a 3-inch-tall patchwork runaway with both hands free to climb, cling, and drag objects, players must master silence, shadow cover, and environmental distractions to outsmart towering street predators, scale gargantuan everyday street objects, and ascend from flooded storm drains toward a solitary glowing window high atop an ancient Haveli.

### 1.2 Core Design Pillars
1. **Miniature Scale Dread:** Chotu is $8\text{ cm}$ ($3\text{ inches}$) tall. Ordinary Indian street life becomes monumental gothic architecture—10-foot terracotta *kulhads*, roaring brass tea samovars, towering *raddi* (newspaper) mountains, tangled overhead power cables, and colossal auto-rickshaws.
2. **Silence, Shadow & Timing:** With no weapons or handheld tools, survival relies purely on movement discipline. Players read predator sightlines, time sprints with thunderclaps to mask noise, slip into narrow crawlspaces, and use environmental cover against lightning flashes and sweeping searchlights.
3. **Atmospheric Narration & Environmental Storytelling:** Zero HUD clutter and no intrusive dialogue boxes during gameplay. Every emotion, clue, and story revelation is delivered through visual framing, lighting contrast, audio cues, physical prop placement, and subtle narrative beats *(detailed in `game_narration.md`)*.
4. **Tactile, Weighty 2.5D Platforming:** Keeping Chotu completely hands-free ensures clean, expressive animations across every verb—slick footing on wet brick, two-handed strain while dragging heavy tin or ceramic props, responsive ledge hoists, cable climbing, and instant, frustration-free checkpoint restarts.
5. **PC-First Fidelity, Single-Repo Portability:** Built natively for $1920 \times 1080$ (16:9) widescreen PC monitors and controllers/keyboards using Godot's Mobile Renderer, ensuring atmospheric PC polish today and a clean, single-repository mobile port later.

### 1.3 Target Audience & Market Positioning
* **Primary Audience (Global PC — US, Canada, Europe, East Asia):** Fans of short, atmospheric indie horror and cinematic platformers (*Little Nightmares I–III*, *Inside*, *Limbo*, *Bramble: The Mountain King*, *REANIMAL*).
* **Secondary Audience (South Asia — India, Pakistan, Bangladesh):** Horror gaming enthusiasts and YouTube/Shorts gaming communities hungry for authentic, high-craft Indian settings without cheap jumpscare clichés.
* **Unique Selling Proposition (USP):** Fresh visual and cultural horror identity—monsoon-soaked Old Delhi alleys, dramatic storm-indigo moonlight and flickering street signage, and grounded South Asian urban predators rather than overused Western hospitals or forests.

---

## 2. World, Narration & Character Bible

### 2.1 Setting: Midnight Monsoon Blackout (Old Delhi)
A fierce midnight monsoon has knocked out the city's power grid across Chandni Chowk and Chawri Bazar. Rain batters corrugated tin overhangs, drains overflow into raging miniature rivers, and neon storefronts sputter dead—leaving the streets illuminated only by cool moonlight, sudden sheet lightning, distant blue television static flickering behind shuttered windows, and the occasional warm amber glow from sheltered stalls or distant lanterns.

### 2.2 Narration & Story Overview *(Summary — See `game_narration.md` for Full Narration)*
*For the complete narrative script, pacing beats, and chapter-by-chapter storytelling details, please refer to `game_narration.md`.*

* **Opening Hook:** Inside a rain-soaked alley behind a shuttered chai stall, a discarded burlap sack twitches. Chotu crawls free into the downpour—small, vulnerable, and alone—with nothing but his stitched raincoat and instinct to survive.
* **The Visual North Star:** Whenever the camera pulls wide or lightning flashes, a **single warm golden window** shines high above the rooftops on an ancient carved Haveli clocktower. Every Act moves Chotu vertically upward—from gutter drains, to street stalls, to sagging telephone cables, and finally inside the Haveli itself.
* **The Underlying Mystery:** The colossal human residents (**The Giants**) are not merely ignoring Chotu; they are slumped in hypnotic stupors around flickering blue CRT television sets and crackling radios, while sweeping small dolls, cloth figures, and broken toys into the flood drains. As Chotu climbs, he discovers torn scraps of cloth, abandoned trinkets, and miniature chalk marks left by earlier runaways who failed to escape.
* **The Ending Theme:** Reaching the golden terrace window reveals who kept the last warm light burning in the blackout—a poignant, bittersweet climax that resolves Chotu's journey while leaving haunting lore for potential sequels or DLC chapters.

### 2.3 Character & Creature Roster

| Entity | Physical Scale (Relative to Chotu) | Role | Visual Silhouette & Signature Detail |
| :--- | :--- | :--- | :--- |
| **Chotu** | $1\times$ ($8\text{ cm}$ tall) | Playable Protagonist | Stitched jute/cotton hooded raincoat (warm ochre/saffron accents for high visual readability), oversized hood hiding upper face, tiny bare feet, hands-free agile silhouette. |
| **Feral Street Dog** | $\sim 12\times$ Chotu's height | Primary Ground Stalker | Gaunt, wet-furred Indian pariah hound; reflective pale-amber eyes in the dark; heavy panting vapor in cold rain; ragged silhouette. |
| **Crow Sentries** | $\sim 4\times$ Chotu's height | Aerial Alarm Sentinels | Perched on sagging electrical wires and tin eaves; glossy wet black feathers; sharp head twitches; glowing directional awareness glint when spotting movement in the open. |
| **Shadow Rat Swarms** | $\sim 0.8\times$ per rat (swarm mass) | Darkness / Crawlspace Hazard | Tightly packed, chittering dark mass with dozens of tiny pinprick reflections; reacts to sound distractions, steam bursts, and moving water currents. |
| **The Giants** | $\sim 22\times$ Chotu's height | Environmental Boss / Existential Threat | Seen primarily from the waist/knees down or through distorted background silhouettes—heavy rubber *chappals*/boots, sweeping brooms, reaching hands, and blinding halogen flashlights. |

---

## 3. Core Gameplay Loop & Player Mechanics

### 3.1 The Minute-to-Minute Loop
1. **Observe:** Enter a wet, dimly lit 2.5D diorama space; read environmental threats (sleeping hound, puddles, wire crows, giant searchlights, unreachable ledges).
2. **Modulate Movement & Noise:** Choose between silent crouching, measured walking, or risky sprinting. Use shadows, overhangs, and timing (such as moving during thunderclaps) to slip past sight- and sound-based sentries.
3. **Manipulate the Environment:** Hide inside crawlspaces (under auto-rickshaws, wooden crates, chai benches), push/pull heavy street props (*raddi* bundles, brass kettles, tin canisters) to build climbing bridges, or trigger environmental distractions (venting steam, kicking/rolling tin cans to lure dogs or scatter rats).
4. **Execute & Escape:** Navigate tense stealth clearances or high-adrenaline scripted chases to reach the next elevated safe zone / checkpoint.

### 3.2 Movement & Physics Specifications (2.5D Character Controller)
Chotu operates as a `CharacterBody3D` moving along the primary horizontal axis ($X$) and vertical axis ($Y$), with bounded depth movement along the $Z$-axis ($Z \in [-1.8\text{ m}, +1.8\text{ m}]$ in scaled game units, where $1.0\text{ unit} \approx 1\text{ Chotu height}$ for clean physics stability in Godot).

> **Engineering Note on World Scale:** Running physics at real-world $0.08\text{ m}$ causes floating-point jitter and collision tunneling in 3D physics engines. All Godot scenes shall use **Miniature-Normalized Scale**: Chotu's capsule height is $1.0\text{ m}$ in Godot units, and all "human-scale" props are authored at $\sim 20\times$ scale (e.g., a clay *kulhad* stands $2.5\text{ m}$–$3.0\text{ m}$ tall in Godot units; a street dog stands $\sim 8\text{ m}$–$10\text{ m}$ tall).

#### Movement Parameters & Feel Rules
* **Walk Speed:** $3.2\text{ u/s}$ | Low noise emission ($0.20$).
* **Crouch / Creep Speed:** $1.6\text{ u/s}$ | Reduces collision capsule height by $45\%$ to fit crawlspaces; near-silent noise emission ($0.05$).
* **Sprint Speed:** $5.4\text{ u/s}$ | Leaning forward posture; emits loud footstep/puddle splash noise ($0.85$–$1.00$).
* **Jump Physics:**
  * Apex height: $1.35\text{ u}$ (deliberately modest so players rely on props and ledges).
  * **Coyote Time:** $0.12\text{ s}$ after walking off an edge.
  * **Jump Buffering:** $0.14\text{ s}$ prior to landing.
  * **Variable Jump Height:** Releasing Jump early multiplies upward velocity by $0.55$.
  * **No Auto-Bunnyhop:** Jump triggers strictly via `Input.is_action_just_pressed("jump")`.
* **Ledge Grab & Hoist:** Automatic forward raycast pair (chest height blocked + head clearance open) allows Chotu to catch ledges up to $1.8\text{ u}$ high and pull himself up smoothly with a $0.45\text{ s}$ two-handed climb animation.
* **Grab / Push / Pull Interaction:**
  * Triggered via proximity `Area3D` detector + holding `interact` (`E` / `LMB` / Gamepad `X`/`RT`).
  * Locks facing toward the prop, reduces movement speed proportionally to object mass ($1.2\text{ u/s}$–$2.0\text{ u/s}$), and emits scraping foley noise (wood on wet stone, metal dragging) that feeds into the AI Director.
* **Cable, Chain & Spoke Climbing:**
  * Interacting with climbable tags (`ClimbableSurface` / `ElectricalCable`) transitions Chotu into a 1D/2D climb state with stamina-free, deliberate hand-over-hand movement and sway physics.

### 3.3 Stealth, Cover & Weather Interaction
Chotu's survival centers on **Exposure** and **Environmental Timing**:

* **Shadow & Overhead Cover:** Ducking under rickshaw chassis, wooden crates, corrugated overhangs, or deep alley alcoves drops Chotu's visual exposure to near-zero, hiding him from Crow Sentries and Giant searchlights.
* **Lightning Flashes:** Periodic sheet lightning briefly illuminates the entire alley for $0.8\text{ s}$–$1.2\text{ s}$. Being caught upright in the open during a flash spikes visual visibility to nearby predators, rewarding players who freeze or crouch in cover.
* **Thunderclaps:** Rolling thunder ($0.5\text{ s}$–$2.5\text{ s}$ after lightning) temporarily masks Chotu's sprint, puddle-splash, and prop-dragging noise, creating brief high-tension windows to move fast.
* **Deep Puddles:** Stepping into ankle-deep water emits a high-radius splash ring and loud audio cue unless Chotu crouches through slowly.

### 3.4 Death, Checkpoints & Pacing Philosophy
* **Zero Health Bars:** Chotu is fragile. Being caught by a Feral Dog, overrun by Rats, grabbed by a Giant, scalded by boiling steam, or falling into a storm drain results in an immediate, visceral $1.2\text{ s}$ fail state (camera snap, audio sting, hard cut to black).
* **Instant Respawn:** Maximum $0.8\text{ s}$ reload to the nearest invisible checkpoint (placed every 30–60 seconds of progression, always immediately prior to a puzzle or stealth encounter).
* **Zero Manual Saving Required:** Auto-saves progress to local user profile on every checkpoint trigger, plus Steam Cloud sync support.

---

## 4. Behavioral AI & Tension Architecture

### 4.1 `GullyChaosDirector` (Zero-Latency Heuristic AI)
Rather than relying on heavy ML models or unpredictable RNG, *Chotu* uses a lightweight, deterministic Autoload director (`GullyChaosDirector`, $<2\text{ MB}$ memory footprint, $<0.2\text{ ms}$ frame budget) that computes a real-time **Tension Index** $T \in [0.0, 1.0]$ every physics tick.

#### Mathematical Tension Formula
At each update interval $\Delta t$, the target tension $T_{\text{target}}$ is calculated from four weighted player telemetry signals:

$$T_{\text{target}} = \operatorname{clamp}\left(w_n N + w_e E + w_h H + w_p P,\; 0.0,\; 1.0\right)$$

Where:
* $N \in [0, 1]$ is the **Noise Footprint** (decays exponentially over time; spikes on sprints, puddle splashes, knocked tin cans, or dragged heavy props; damped during thunderclaps). Default weight $w_n = 0.35$.
* $E \in [0, 1]$ is the **Visual Exposure** ($0.0$ hidden in crawlspace/shadow cover, $0.35$ crouched in open, $0.75$ standing/sprinting in open, $1.0$ illuminated by lightning or a Giant's searchlight). Default weight $w_e = 0.25$.
* $H \in [0, 1]$ is the **Hesitation / Camping Factor** (gradually rises if Chotu hides motionless inside the same crawlspace for $>12\text{ s}$ while a predator is nearby, preventing infinite passive stalemates). Default weight $w_h = 0.15$.
* $P \in [0, 1]$ is **Predator Proximity & Aggro Pressure** (inversely proportional to distance from active enemies). Default weight $w_p = 0.25$.

The live Tension Index $T$ interpolates smoothly toward $T_{\text{target}}$ (rising rapidly at rate $k_{\text{up}} = 1.8\text{ s}^{-1}$ and decaying slowly at $k_{\text{down}} = 0.35\text{ s}^{-1}$ to preserve lingering dread).

#### Systemic Outputs Driven by $T$
* **$T \in [0.0, 0.30)$ (Calm Dread):** Steady rain ambience, distant thunder, low tanpura drone; Dogs sleep or pace lazily.
* **$T \in [0.30, 0.65)$ (Suspicion):** Subtle heartbeat pulse enters mix; Dogs prick ears and sniff toward last noise vector; Crow Sentries ruffle feathers and widen scan speed; camera subtle FOV tighten ($-3^\circ$).
* **$T \in [0.65, 0.85)$ (Imminent Threat):** Bowed sarangi dissonance swells; heavy monsoon wind gusts lash the alley; Dogs enter active Stalking; Crows shriek warning calls.
* **$T \in [0.85, 1.00]$ (Pursuit / Panic):** Full rhythmic percussion/heartbeat; lens rain grime intensifies; camera micro-trauma shake engages; predators lunge or chase relentlessly until Chotu breaks sight into a safe crawlspace or sealed drainpipe.

### 4.2 Enemy State Machines

#### A. Feral Street Dog (`DogStalker`)
* **Sensors:** Acoustic hearing sphere (detects $N > 0.35$ scaled by distance) + forward Vision Cone (detects movement and high Visual Exposure $E$).
* **States:**
  1. `SLEEPING`: Curled under awning; audible rhythmic snore. Wakes immediately if $N > 0.60$ within $12\text{ u}$ or touched.
  2. `CURIOUS`: Stands, tilts head, walks slowly to the `last_heard_position`, sniffs ground for $3.5\text{ s}$.
  3. `ALERTED`: Low growl telegraph ($0.6\text{ s}$ reaction window for player), locks onto target.
  4. `STALKING`: Crouched rapid approach; inspects nearby crawlspace edges if Hesitation $H$ spikes (barks and snaps at the opening without entering narrow safe zones).
  5. `HUNTING / LUNGING`: High-speed pursuit along $X$-axis; fatal grab/bite on contact.
  6. `RECOVERING`: After losing sight for $5.0\text{ s}$ behind an impenetrable barrier, snarls and retreats to patrol/sleep anchor.

#### B. Crow Sentries (`CrowSentry`)
* **Role:** Area-denial visual alarms perched on overhead power cables and shop signboards.
* **Behavior:** Sweeps a visible, faint volumetric rain-glint gaze cone downward. Completely ignores Chotu inside cover or crouched motionless in deep shadow; spots walking/sprinting movement or lightning-lit silhouettes immediately across wide spans.
* **Reaction:** Emits a $0.8\text{ s}$ pre-alarm wing flare (telegraphing the player to freeze or dive into cover). If Chotu remains exposed, unleashes a piercing caw that spikes $T \to 0.90$, wakes all Dogs in the sector, and summons a Giant searchlight sweep.

#### C. Shadow Rat Swarms (`RatSwarm`)
* **Role:** Living hazards blocking storm drains, under-truck spaces, and alley alcoves.
* **Behavior:** Swarm particles/MultiMesh instances surge toward Chotu whenever he enters their territory directly.
* **Counterplay:** Players bypass swarms through **environmental manipulation**—triggering steam-valve bursts, knocking down overhead tin cans/debris to scatter them, routing around them via high cables/ledges, or timing crossings when drain water surges wash them back.

#### D. The Giants (`GiantBrain`)
* **Role:** Set-piece dread and environmental scale anchors moving in deep background ($Z < -5\text{ u}$) or looming foreground silhouettes.
* **Behavior:** Synchronized footstep cycles emit directional camera trauma shake + puddle ripple shaders. Searchlight/flashlight sweeps cut across the 2.5D play plane; standing inside a beam for $>0.7\text{ s}$ triggers a colossal hand/broom sweep fail-state unless sheltered under solid cover (rickshaw chassis, overturned metal tub, brick overhang).

---

## 5. PC Controls, Camera & Diegetic UI

### 5.1 PC Input Architecture (Unified `InputMap`)
All gameplay code reads strictly from named Godot `InputMap` actions (never raw keycodes). Both **Keyboard + Mouse** and **Gamepad (Xbox / PlayStation / Steam Deck)** are supported seamlessly out of the box, with automatic button prompt glyph swapping in menus.

| Action Name | Primary Keyboard / Mouse | Alternate Keyboard | Gamepad (Xbox / Steam Deck) | Behavior |
| :--- | :--- | :--- | :--- | :--- |
| `move_left` / `move_right` | `A` / `D` | `Left` / `Right` Arrows | Left Stick X / D-Pad | Horizontal movement |
| `move_in` / `move_out` | `W` / `S` | `Up` / `Down` Arrows | Left Stick Y / D-Pad | Subtle Z-depth navigation & cable climbing |
| `jump` | `Space` | `W` *(optional toggle)* | `A` (South Button) | Jump / Ledge climb / Cable hop |
| `crouch` | `Ctrl` or `C` | `S` *(when on ground, optional)* | `B` (East) or `RS` | Hold/Toggle crouch & crawlspace entry |
| `sprint` | `Shift` | — | `RB` (Right Bumper) | Fast run (high noise) |
| `interact` | `E` or `LMB` | `Enter` | `X` (West) or `RT` | Hold to grab/drag props, pull levers, latch cables |
| `pause` | `Esc` | `P` | `Start` / `Menu` | Open minimal pause overlay |

### 5.2 Camera Direction (`GullyCameraDirector`)
* **Framing:** Classic 2.5D side-scrolling diorama camera positioned at $Z \approx +14\text{ u}$ to $+22\text{ u}$ with a $38^\circ$–$45^\circ$ FOV to preserve dramatic miniature perspective without fisheye distortion.
* **Look-Ahead & Composition:** Softly leads Chotu in his movement direction ($+2.5\text{ u}$ along $X$) while obeying designer-placed `CameraZone3D` volumes that override distance, angle, pitch, and Depth-of-Field (DoF) focus distance for cinematic reveals (e.g., pulling wide to show the towering Haveli clocktower).
* **Micro-Trauma Shake:** Driven by Giant footsteps, thunderclaps, dog lunges, and steam bursts using damped Perlin noise rather than jarring random jitter.

### 5.3 Zero-HUD & Diegetic Interface
* **In-Game HUD:** **None.** No minimap, no noise meter, no visibility icon, no health bar.
  * *Noise feedback:* Expanding physical rain-puddle ripples + crisp spatial splash audio.
  * *Stealth / Tension feedback:* Subtle dark screen vignette, audio heartbeat, and enemy physical telegraphs (pricked dog ears, crow wing flare).
  * *Interaction hints:* Minimalist floating soft-white dot on grabbable handles/ledges only when within reach (can be disabled in Settings for purists); one-time subtle key glyph fade-in during the first 60 seconds of Act I.
* **Title Screen:** Seamless live-rendered 3D diorama of the rainy alley with Chotu huddled beneath a corrugated overhang watching the storm. Pressing *Play* smoothly glides the camera directly into live gameplay with zero loading cut.
* **Pause & Settings Menu (PC Standard):**
  * Resume / Restart Last Checkpoint / Chapter Select / Settings / Quit to Desktop.
  * **PC Graphics Settings:** Window Mode (Borderless Fullscreen, Exclusive Fullscreen, Windowed), Resolution + Ultrawide support, V-Sync, Frame Cap (60 / 120 / Unlimited), Shadow Quality, Volumetric Fog Quality, Screen-Space Rain Reflections, Depth of Field toggle, Film Grain / Chromatic Aberration toggle.
  * **Accessibility Options:** Toggle vs. Hold for Crouch and Grab; Gamma / Brightness calibration slider (critical for dark horror games); Subtitles / Visual Sound Cues toggle (optional subtle directional edge ripples for deaf/HoH players).

---

## 6. Art, Lighting & Audio Direction

### 6.1 Visual Identity & Color Script
* **Color Palette:** Cold, desaturated midnight monsoon blue-slate (`#0D1726` to `#1B2C42`) paired with oxidized rust, wet terracotta clay, moss-stained brick, and selective environmental accents—distant amber Haveli windows (`#FF9B3D`), flickering cool-blue CRT glow, and crisp silver-blue moonlight rim lighting.
* **Contrast Rule:** The player's eye must **always** find Chotu instantly in any frame. His saffron-ochre hooded raincoat and a subtle, non-diegetic moonlight rim highlight ensure crisp silhouette readability against cool indigo rain.
* **Asset Cohesion Mandate (Fixing Prototype Debt):**
  * Retire mismatched placeholder meshes (no generic sample trucks or raw un-textured procedural primitives).
  * Every mesh must share a unified **handcrafted dark stylized low-to-mid poly aesthetic**: slightly exaggerated bevels, warped wooden arches, painterly grunge roughness maps, and readable chunky silhouettes from $15\text{ u}$ camera distance.
* **Signature Shaders:**
  * `monsoon_rain_spatial.gdshader`: Dynamic wet-surface darkening, low roughness ($0.08$–$0.22$) on exposed upward-facing normals, animated raindrop streak normal perturbation on vertical walls, and expanding puddle ripple rings on horizontal ground planes.
  * `lens_grime_post.gdshader`: Subtle camera edge vignette, faint raindrop condensation near screen corners during heavy downpours, and gentle chromatic aberration scaling with Tension Index $T$.

### 6.2 Adaptive Audio & Soundscape (`GullyAudioManager`)
Audio carries half the fear in a stealth-horror game. All audio assets are authored in stereo/spatial `.ogg` (music/ambience) and uncompressed `.wav` (snappy foley).

1. **Ambient Rain Layers (3-Tier Spatial Mixing):**
   * *Exterior Open Alley:* Heavy sheets of monsoon rain + distant city gutter roar + intermittent rolling thunder (synced $0.5\text{ s}$–$2.5\text{ s}$ after lightning flash triggers).
   * *Under Tin Roofs / Chai Stalls:* Sharp metallic tin-drum patter.
   * *Inside Crawlspaces / Pipes:* Muffled low-pass filtered rain + echoing water drips (creates instant audio relief when safely hidden).
2. **Tactile Foley:** Wet bare-foot slaps vs. puddle splashes, raincoat fabric rustle, heavy ceramic *kulhad* scraping, rolling tin cans, dog panting and wet paw steps, creaking rusted iron levers.
3. **Minimalist Indian Horror Score:** Never melodic background wallpaper. Uses sparse, tension-driven stems synced to `GullyChaosDirector`:
   * Low resonant *tanpura* / sub-bass hum at baseline.
   * Eerie breathy *bansuri* motifs during safe atmospheric reveals (glimpses of the golden Haveli window).
   * Scraping, dissonant bowed *sarangi* and muffled *dholak*/heartbeat pulses during stalking and chase sequences.

---

## 7. Technical Architecture & Standalone Repository Plan

### 7.1 Decoupled Standalone Repository Structure
This project lives in its **own dedicated Git repository** (`chotu-game`), completely separated from multi-app monorepos and mobile-only UI wrappers (`addons/game_framework` is excluded).

```text
chotu-game/
├── project.godot                       # 1920x1080 16:9 PC default, Mobile Renderer, clean InputMap
├── export_presets.cfg                  # Windows, Linux, macOS (and later Android/iOS)
├── docs/
│   ├── GDD_pc.md                       # Core GDD (this document)
│   ├── LEVELS_pc.md                    # Dedicated level-by-level design blueprint
│   ├── game_narration.md               # Full story bible & narration blueprint
│   └── GDD_mobile.md                   # (Future) Mobile touch & monetization port spec
├── addons/
│   └── gully_core/                     # Reusable 2.5D stealth-platformer core
│       ├── core/
│       │   ├── event_bus.gd            # Typed GullyEventBus signal broker
│       │   ├── checkpoint_manager.gd   # Instant respawn & scene state reset
│       │   ├── platform_bridge.gd      # Steamworks / Input / Save abstraction
│       │   ├── camera_director_25d.gd  # Smooth 2.5D camera, CameraZones, DoF, shake
│       │   └── audio_manager.gd        # Adaptive stems, muffled crawlspace bus filters
│       ├── actors/
│       │   ├── chotu_controller_25d.gd # Hands-free physics, coyote/buffer, grab, climb, crouch
│       │   └── interactable_prop.gd    # Base class for push/pull crates, kettles, levers
│       ├── ai/
│       │   ├── gully_chaos_director.gd # Real-time Tension Index engine
│       │   ├── dog_stalker.gd          # Feral dog state machine
│       │   ├── crow_sentry.gd          # Wire crow vision cone & alarm
│       │   ├── rat_swarm.gd            # Environmental-counterplay swarm hazard
│       │   └── giant_brain.gd          # Colossal background/searchlight AI
│       └── shaders/
│           ├── monsoon_rain_spatial.gdshader
│           └── lens_grime_post.gdshader
├── game/
│   ├── assets/
│   │   ├── models/                     # Cohesive .glb characters & Delhi modular kit
│   │   ├── textures/                   # Packed ORM + Albedo + Normal PBR atlases
│   │   └── audio/                      # Categorized foley, rain loops, adaptive stems
│   ├── entities/                       # Prefab scenes: chotu.tscn, dog.tscn, crow.tscn, props/
│   ├── levels/
│   │   ├── gym_mechanics_test.tscn     # Greybox movement/AI testing sandbox
│   │   ├── act1_chawri_bazar.tscn      # Flagship playable PC Demo
│   │   ├── act2_raddi_gutters.tscn     # Full game Act II
│   │   ├── act3_static_haveli.tscn     # Full game Act III
│   │   └── act4_golden_window.tscn     # Full game Act IV Finale
│   ├── ui/
│   │   ├── main_menu_diorama.tscn      # Live 3D title screen
│   │   ├── pause_menu.tscn             # Minimal PC pause + graphics/audio settings
│   │   └── mobile_touch_overlay.tscn   # Hidden on PC (visible only on OS.has_feature("mobile"))
│   └── scripts/                        # Act-specific puzzle & chase directors
└── tests/                              # Headless GDScript verification & physics sanity checks
```

### 7.2 Cross-Platform Technical Standards (PC First, Ready for Mobile)
* **Renderer:** Godot `mobile` renderer (`rendering/renderer/rendering_method = "mobile"`). Supports real-time shadows, volumetric fog/glow, wet PBR reflections, and runs effortlessly at $60$–$144\text{ FPS}$ on mid-range PCs and Steam Deck while guaranteeing zero shader rewrites when exporting to Android/iOS later.
* **Viewport & Scaling:** Base $1920 \times 1080$, `stretch/mode = "canvas_items"`, `stretch/aspect = "expand"` (supports 16:9, 16:10 Steam Deck, and 21:9 ultrawide natively).
* **PC Performance Targets:**
  * Minimum Spec (GTX 1050 Ti / Integrated Vega 8 / Steam Deck): Solid $60\text{ FPS}$ at $1080\text{p}$ Medium.
  * Recommended Spec (RTX 2060 / RX 6600 or better): $60$–$120\text{ FPS}$ at $1080\text{p}$–$1440\text{p}$ High.
  * Active real-time shadow-casting lights per camera view: Strict budget $\le 4$ (1 moonlight/lightning directional light + up to 3 local street/Giant spotlights).
* **Platform Abstraction (`PlatformBridge`):** Wraps Steamworks achievements, Steam Cloud saves, Rich Presence, and future mobile billing behind a single interface so gameplay scripts remain 100% platform-agnostic.

---

## 8. Production Roadmap & PC Go-To-Market Strategy

### 8.1 Phased Development Milestones

| Phase | Milestone | Exit Criteria (Definition of Done) |
| :--- | :--- | :--- |
| **Phase 1** | **Repo Setup & Mechanics Gym** | Standalone `chotu-game` repo running at $1920 \times 1080$; Chotu moves, jumps (coyote/buffer), crouches, climbs ledges/cables, grabs/pushes crates, uses shadow cover, and respawns cleanly at checkpoints in `gym_mechanics_test.tscn`. |
| **Phase 2** | **Act I Greybox Playable** | Entire 4-stage Act I (detailed in `LEVELS_pc.md`) playable from start to drainpipe escape using clean greybox blocks, working Dog/Crow/Rat/Giant AI, and full fail/win states. Playtested for fun before polishing art. |
| **Phase 3** | **Vertical Slice Polish (Stage 1)** | First 3 minutes look and sound Steam-trailer-ready: final cohesive 3D models for Chotu, Dog, Rickshaw, and Chai Stall, wet PBR monsoon shaders, volumetric lighting, and spatial rain/sarangi audio. |
| **Phase 4** | **Act I Public PC Demo** | Complete 15–20 minute Act I polished, bug-free, with PC settings menu and controller support. Published free on **itch.io** and **Steam** (paired with Steam Next Fest). |
| **Phase 5** | **Full Campaign (Acts II–IV) & Steam Launch** | Contingent on Demo traction (target: $\ge 5,000$ Steam wishlists & strong streamer feedback). Build Acts II–IV, add Steam Achievements/Cloud, launch paid PC build. |
| **Phase 6** | **Mobile Port (`GDD_mobile.md`)** | Enable `mobile_touch_overlay.tscn`, apply Android/iOS texture/shadow presets in the same repo, and launch as Free Chapter 1 + Single Paid Full Unlock on Google Play & App Store. |

### 8.2 PC Pricing, Validation & Marketing Plan
* **Validation First ($0 Ad Spend):** Release the free Act I Demo on itch.io and Steam first. Cut 15–30 second atmospheric gameplay clips (Chotu crouching under a towering rickshaw during a lightning flash while a giant dog sniffs inches away) for YouTube Shorts, Instagram Reels, TikTok, and r/IndieGaming.
* **Creator Outreach:** Pitch free Steam Demo keys to small-to-mid horror YouTubers and Twitch streamers in both the US/Canada/UK (who actively cover 15-minute *Little Nightmares*-like indie horror demos) and India.
* **Target PC Retail Price (Full 4-Act Game):**
  * **US / Global Base:** $\$7.99$ USD (with a $15\%$ launch-week discount to $\$6.79$).
  * **Regional Pricing (India):** ₹299 – ₹349 INR.
* **Key Risk Mitigations:**
  * *Risk: Scope Creep.* Strictly forbid building Acts II–IV until the Act I Demo is playable, polished, and validated by real external players.
  * *Risk: Janky 3D Controls.* Lock Phase 1 Mechanics Gym until jumping, ledge-grabbing, and crate-dragging feel crisp at $60\text{ FPS}$ on both keyboard and gamepad.
  * *Risk: Too Dark to Play.* Always include a subtle cool moonlight rim-light on Chotu and interactive silhouettes, plus a mandatory Gamma calibration screen on first launch.