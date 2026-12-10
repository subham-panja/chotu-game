# Chotu Mobile — Godot 4.7+ 2.5D Atmospheric Stealth-Horror Platformer

Graybox foundation, core stealth/platforming engine, 8-bus SFX architecture, 7 VFX shaders, mobile touch controls, all 10 Act I stages, and single-view green-screen (`#00FF00`) concept PNGs ready for `.glb` generation.

## Engine & Architecture
- **Target Engine:** Godot 4.7+ (`Forward Mobile` renderer + `Jolt Physics` 3D)
- **Single-Repo PC + Mobile Parity:** 1920x1080 `canvas_items` / `expand`, unified InputMap (Keyboard/Mouse + Gamepad + auto-enabled `MobileTouchOverlay` on touch devices)
- **Canonical Hands-Free Chotu (GDD v2.0 / Level Design v4.1):** Empty-handed stitched saffron raincoat, barefoot, zero held lamps — stealth relies on crawlspaces, timing, storm-water drain flushes, steam valves, and audio decoys.

## Directory Layout
```text
chotu-mobile/
├── project.godot                       # Godot 4.7 Forward Mobile + Jolt + 6 Physics Layers + 6 Autoloads
├── default_bus_layout.tres             # 8-Bus Audio Hierarchy (Master, Ambience_Exterior LPF, Foley, Enemies, Music_Adaptive, UI)
├── addons/gully_core/
│   ├── core/                           # EventBus, ChaosDirector (Tension T), Checkpoint, StageProgress, AudioManager, CameraDirector, Thunderstorm
│   ├── actors/                         # ChotuController25D + 15 interactive props/hazards/zones
│   └── ai/                             # DogStalker (6-state FSM), CrowSentry, RatSwarm, GiantBrain, AlleyCat, RooftopBandar, PigeonFlock
├── game/
│   ├── entities/                       # Prefabs with GrayboxVisuals + ModelMount (GLB-ready)
│   ├── levels/                         # Prologue + Mechanics Gym + Stages 01–10 (.tscn)
│   ├── scripts/                        # StageRunner, GrayboxStageFactory, HudPostProcess, PrologueSequence
│   ├── ui/                             # MainMenuDiorama, PauseMenu, MobileTouchOverlay, StageSelect, DemoEndOverlay
│   └── assets/vfx/                     # 7 production .gdshader files (wet water, moonlight rim, rain, gutter, steam, tension lens, death)
├── assets_concept/                     # Stage-wise & folder-wise single-view #00FF00 PNGs + manifest.json (111 assets)
│   ├── characters/                     # chotu_front.png + prompts.md
│   ├── enemies/                        # dog_stalker, crow_sentry, rat_swarm, alley_cat, rooftop_bandar, chai_stall_giant, giant_colossus + prompts.md
│   └── stage01/ .. stage10/            # Stage-wise prop PNGs + per-stage prompts.md (10 props per stage)
├── docs/                               # All 13 attached design documents + GLB_ATTACHMENT_GUIDE.md
├── scripts/generate_all_concept_assets.mjs  # Optional resumable batch generator for remaining stage PNGs
└── tests/test_core_basics.gd           # Headless Godot validation script
```

## Opening in Godot 4.7+
1. Open Godot 4.7+ Project Manager → **Import** → select `chotu-mobile/project.godot`.
2. Press **F5** to launch `MainMenuDiorama` (supports Continue, New Game Prologue, Stage Select 01–10, and Mechanics Gym).
3. Optional headless validation:
   ```bash
   godot --headless --path . --script res://tests/test_core_basics.gd
   ```
