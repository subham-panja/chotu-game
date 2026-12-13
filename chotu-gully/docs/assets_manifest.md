# Asset Manifest — *Chotu: A Diya in the Dark* (Act I Demo)

## 1. Asset Pipeline & Approval Rules
- **Project & Engine:** *Chotu: A Diya in the Dark* | Godot `4.7.x` | Forward Mobile renderer | `1920x1080` (`canvas_items` / `expand`) | 2.5D gameplay plane locked to `Z = 0.0` (`1 unit = 1 meter`).
- **Source of Truth:** Align every asset with `docs/core_game_design_document_pc.md`, `docs/level_design_document_pc.md`, and `PROJECT_MAP.md`.
- **Stage 0 — Concept Image Approval:** Generate and approve a 2D visual reference/concept image per asset or stage mood **before** creating 3D meshes or textures.
- **Stage 1 — Greybox & Rig/Pivot Prep:** Model/clean at `1.0` meter scale, set base origin at `(0, 0, 0)` on floor/ground contact (unless mounted/elevated), apply transforms (`Ctrl+A` in Blender), and verify non-overlapping UVs.
- **Stage 2 — Export & Manifest Tracking:** Save Blender source files under `assets_src/blender/act1/...` (packed textures), export clean `.glb` (`glTF 2.0` binary) to `assets/models/act1/...` and update `Status` (`DRAFT_PROMPT` -> `IMG_APPROVED` -> `MESH_WIP` -> `GLB_READY` -> `STITCHED`).
- **Stage 3 — Headless & Visual Check:** Run `godot --headless --path . --quit` and test scripts (`test_core_basics.gd`, `test_act1_comprehensive.gd`) after stitching each asset.

---

## 2. Visual Style & Lighting Reference Spec (For Concept Image Prompts)
- **Atmosphere & Palette:** Rain-soaked monsoon night alleyways and courtyards; deep slate/charcoal shadows, wet stone/brick/tin specular reflections, warm amber/gold *diya* flame and distant Haveli window beacon (`#FFB347` / `#FF8C1A`), cool monsoon rain streaks and overcast sky fill.
- **Silhouette & Readability:** High-contrast 2.5D side/angled readability so Chotu, crawlspaces, climbable cables, pushables, steam jets, and threats separate clearly from background architecture.
- **Reference Image Prompt Prefix (Use Before Generating Any Asset Image):**
  > `2.5D atmospheric horror platformer concept art for "Chotu: A Diya in the Dark", moody monsoon night lighting, wet surfaces, warm amber brass diya glow against dark slate and earthy alley tones, clean readable silhouette, game asset reference sheet, no text or watermarks.`

---

## 3. Characters & Threats (`.glb` + Concept Image Spec)

| Asset ID | Entity / Node Ref | Act I Stages | Concept Image Path | Target `.glb` Path | Origin & Scale Notes | Status | Concept Image Prompt & Visual Requirements |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `CHR_CHOTU_DIYA` | `Chotu` (`chotu.tscn`) | Stages 1–4 | `assets_src/concept_art/act1/characters_threats/chr_chotu_diya.png` | `assets/models/act1/characters/chotu_diya.glb` | Rigged `(0,0,0)` ~`0.98m`, 20 bones + `DiyaFlameAnchor`, 24 animations: `idle`, `walk`, `walk_raised`, `run`, `run_raised`, `crouch`, `crouch_walk`, `crouch_doused`, `crawl`, `diya_default`, `diya_raise`, `diya_douse`, `diya_doused`, `jump`, `fall`, `land`, `ledge_hoist`, `push_pull`, `climb`, `climb_idle`, `head_scan`, `shiver_idle`, `look_back`, `death` | `READY` (Stitched) | Packed UV textures (`ChotuSkinTex`, `ChotuKurtaTex`, `ChotuDiyaTex`) matched to `chr_chotu_diya.png`: weathered slate-blue kurta (`#374454`), charcoal shorts (`#342C27`), warm matte skin (`#B8764C`), tousled hair (`#18181D`), carved brass diya (`#B87E3C`), wick-anchored `DiyaFlame` (`#FFD06E`). |
| `AI_DOG_STALKER` | `DogStalker` (`dog_stalker.tscn`) | Stage 1, Stage 4 | `assets_src/concept_art/act1/characters_threats/ai_dog_stalker.png` | `assets/models/act1/ai/dog_stalker.glb` | Rigged `(0,0,0)` ~`0.88m`, 17 animations: `idle`, `idle_sleep`, `sleep_breathe`, `wake_startle`, `curious_sniff`, `alert`, `alert_growl`, `bark_howl`, `walk`, `stalk_walk`, `stalk_prowl`, `hunt`, `chase_run`, `bite_lunge`, `head_scan`, `reset_stun`, `crash_recoil` | `READY` (Stitched) | Subsurf-polished silhouette (tucked sighthound waist, scimitar J-tail, asymmetrical notched left ear), 512x512 organic brindle coat (`Dog_BrindleFur`), dark-rimmed amber eyes, `.blend`: `assets_src/blender/act1/ai/dog_stalker.blend`. |
| `AI_CROW_SENTRY` | `CrowSentry` (`crow_sentry.tscn`) | Stage 3 | `assets_src/concept_art/act1/characters_threats/ai_crow_sentry.png` | `assets/models/act1/ai/crow_sentry.glb` | Rigged `(0,0,0)` ~`0.54m`, 12 animations: `perch_idle`, `scan_head`, `look_down`, `alert_flare`, `alert_flap`, `takeoff_hover`, `caw_scream`, `peck_preen`, `roost_tuck`, `wing_stretch`, `ruffle_shake`, `hop_shift` | `READY` (Stitched) | House Crow (`Corvus splendens`) ash-grey nape/chest collar (`Crow_BodyPlumage_Img`), feathered dark thighs & slender tarsus claws (`Z=0.0`), teal-tinted wings, `.blend`: `assets_src/blender/act1/ai/crow_sentry.blend`. |
| `AI_RAT_SWARM` | `RatSwarm` (`rat_swarm.tscn`) | Stage 3 (and gym) | `assets_src/concept_art/act1/characters_threats/ai_mouse_sentry.png` | `assets/models/act1/ai/rat_swarm.glb` | Rigged 7-rat cluster `(0,0,0)`, 10 animations: `scurry_idle`, `swarm_move`, `hiss_surge`, `scatter`, `regroup`, `sniff_rearing`, `frenzy_bite`, `cower_flicker`, `cower_light`, `circle_mill` | `READY` (Stitched) | Smooth wet charcoal-umber fur (`Rat_WetFur_Img`), dusty mauve-grey tails & ears (`Rat_TailSkin_Img`), glossy obsidian eyes, `.blend`: `assets_src/blender/act1/ai/rat_swarm.blend`. |
| `AI_GIANT_COLOSSUS` | `GiantColossus` (`giant_colossus.tscn`) | Stage 4 | `assets_src/concept_art/act1/characters_threats/ai_giant_colossal.png` | `assets/models/act1/ai/giant_colossus.glb` | Rigged `(0,0,0)` ~`14.15m`, 9 animations: `patrol_stride`, `search_sweep`, `stomp_alert`, `mutter_idle`, `reach_slam`, `lantern_swing`, `hunch_peer`, `heavy_turn`, `cough_groan` | `READY` (Stitched) | Weathered olive-charcoal oilskin trench/cape (`Giant_OilskinCoat`), wide rain hat, belt/keys, lantern glow, `.blend`: `assets_src/blender/act1/ai/giant_colossus.blend`. |

---

## 4. Stage 1 — *The Rains & The Sleeping Beast* Assets

| Asset ID | Role in Stage 1 | Concept Image Path | Target `.glb` Path | Origin & Scale Notes | Status | Concept Image Prompt & Visual Requirements |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `S1_JUTE_SACKS` | Spawn landmark & cover | `assets_src/concept_art/act1/stage1/s1_jute_sacks.png` | `assets/models/act1/stage1/jute_sacks.glb` | Base at bottom `(0,0,0)`, stacked 6 tied burlap sacks; 2 anims: `wind_settle`, `spawn_twitch` | `STITCHED_STAGE1` | Packed wet-gutter burlap texture `JuteSacks_WetBurlap_Img`, `.blend`: `assets_src/blender/act1/stage1/jute_sacks.blend`. |
| `S1_SHUTTER_STALL` | Shuttered alley stall backdrop/wall | `assets_src/concept_art/act1/stage1/s1_shutter_stall.png` | `assets/models/act1/stage1/shuttered_stall.glb` | Base at floor `(0,0,0)`, peeling teal shutters + padlock; 2 anims: `shutter_creak`, `awning_flutter` | `STITCHED_STAGE1` | Corrugated rusted tin roof, mossy concrete plinth, `.blend`: `assets_src/blender/act1/stage1/shuttered_stall.blend`. |
| `S1_HAVELI_BEACON` | Distant warm Haveli window goal | `assets_src/concept_art/act1/stage1/s1_haveli_beacon.png` | `assets/models/act1/stage1/haveli_beacon.glb` | Base `(0,0,0)`, emissive amber fanlight & wrought-iron grill; 2 anims: `beacon_shimmer`, `shutter_sway` | `STITCHED_STAGE1` | Ruined mossy surround, open louvered shutters, `.blend`: `assets_src/blender/act1/stage1/haveli_beacon.blend`. |
| `S1_RICKSHAW_SHELL` | Crawlspace frame + `CrawlspaceZone` | `assets_src/concept_art/act1/stage1/s1_rickshaw.png` | `assets/models/act1/stage1/rickshaw_crawlspace.glb` | Wheels `(0,0,0)`, `0.86m` open chassis crawl clearance; 2 anims: `rain_shudder`, `suspension_settle` | `STITCHED_STAGE1` | Rusted emerald/yellow Kolkata auto-rickshaw, black tarp canopy, `.blend`: `assets_src/blender/act1/stage1/rickshaw_crawlspace.blend`. |
| `S1_PUSH_CRATE` | `PushableProp` crate for ledge climb | `assets_src/concept_art/act1/stage1/s1_box.png` | `assets/models/act1/stage1/push_crate.glb` | Exact `1.1x1.1x1.1m` centered `(0,0,0)`; 2 anims: `drag_rock`, `impact_settle` | `STITCHED_STAGE1` | Slatted crate with diagonal braces, skids & iron corner brackets, `.blend`: `assets_src/blender/act1/stage1/push_crate.blend`. |
| `S1_ALLEY_WALL_GROUND` | Modular wet cobblestone street & brick wall | `assets_src/concept_art/act1/stage1/s1_allow_ground_and_wall.png` | `assets/models/act1/stage1/alley_ground_and_wall.glb` | Walk surface top at `Y=0.0`, `-3.6m` stone plinth skirt, `4.0m` width; 1 anim: `rain_ripple_idle` | `STITCHED_STAGE1` | Exposed terracotta brick wall, dark damp dado, cast-iron drainpipe, glossy wet puddle cobblestones, `.blend`: `assets_src/blender/act1/stage1/alley_ground_and_wall.blend`. |
| `S1_ALLEY_WALL_COLONIAL` | Non-repeating 2-story colonial plaster wall kit | `assets_src/concept_art/act1/stage1/s1_allow_ground_and_wall.png` *(architectural kit extension)* | `assets/models/act1/stage1/alley_wall_colonial.glb` | Walk surface top at `Y=0.0`, `8.4m` upper story + `-3.6m` stone plinth | `STITCHED_STAGE1` | Plastered Kolkata pilaster bay with cornice trim and teal louvered shutters to eliminate repetitive backdrop tiling, `.blend`: `assets_src/blender/act1/stage1/alley_wall_colonial.blend`. |
| `S1_ALLEY_LEDGE` | Elevated wall/ledge & checkpoint zone | `assets_src/concept_art/act1/stage1/s1_allow_ground_and_wall.png` *(architectural kit extension)* | `assets/models/act1/stage1/alley_ledge.glb` | Base at `(0,0,0)`, clean top walk surface `2.91m` | `STITCHED_STAGE1` | Textured ashlar cut-stone & moss coping retaining ledge matching `alley_ground_and_wall`, `.blend`: `assets_src/blender/act1/stage1/alley_ledge.blend`. |
| `S1_ALLEY_ARCH_BG` | Background arched alleyway framing facade | `assets_src/concept_art/act1/stage1/s1_allow_ground_and_wall.png` *(architectural kit extension)* | `assets/models/act1/stage1/alley_arch_bg.glb` | Base at `(0,0,0)`, `10.8m` 2-story colonnade + `-3.6m` plinth across Stages 1–4 | `STITCHED_STAGE1` | Deeply recessed colonial colonnade arches, iron verandah railing, louvered shutters & glowing amber transom window, `.blend`: `assets_src/blender/act1/stage1/alley_arch_bg.blend`. |

---

## 5. Stage 2 — *The Boiling Chai Stall Barrier* Assets

| Asset ID | Role in Stage 2 | Concept Image Path | Target `.glb` Path | Origin & Scale Notes | Status | Concept Image Prompt & Visual Requirements |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `S2_KULHAD_STEPS` | Staggered clay *kulhad* platforms | `assets_src/concept_art/act1/stage2/s2_kulhad_steps.png` | `assets/models/act1/stage2/kulhad_platforms.glb` | Base `(0,0,0)`, stepped crates + baskets + kulhads; 2 anims: `weight_settle`, `kulhad_clink` | `STITCHED_STAGE2` | Packed procedural PBR textures, `.blend`: `assets_src/blender/act1/stage2/kulhad_platforms.blend`. |
| `S2_CHAI_COUNTER` | Chai stall counter & overhang structure | `assets_src/concept_art/act1/stage2/s2_chai_counter.png` | `assets/models/act1/stage2/chai_counter.glb` | Base `(0,0,0)`, clear countertop & hanging glass cage; 2 anims: `glass_basket_sway`, `awning_flutter` | `STITCHED_STAGE2` | Peeling sage-teal wood, labeled tins, stacked trays, `.blend`: `assets_src/blender/act1/stage2/chai_counter.blend`. |
| `S2_SAMOVAR_HAZARD` | Brass samovar/kettle + `SteamHazard` | `assets_src/concept_art/act1/stage2/s2_samovar_hazard.png` | `assets/models/act1/stage2/samovar_kettle.glb` | Base `(0,0,0)`, nozzle & chimney steam plume; 2 anims: `boil_vibrate`, `steam_pressure_pulse` | `STITCHED_STAGE2` | Hammered copper + verdigris, brushed brass, cast-iron base, `.blend`: `assets_src/blender/act1/stage2/samovar_kettle.blend`. |
| `S2_STEAM_VALVE` | Interactable `SteamValve` shutoff wheel | `assets_src/concept_art/act1/stage2/s2_steam_valve.png` | `assets/models/act1/stage2/steam_valve.glb` | `ValveWheel` pivot 360° turn; 3 anims: `wheel_open_spin`, `wheel_close_spin`, `pressure_tremor` | `STITCHED_STAGE2` | Rusted cast-iron T-pipe, bolted flanges, red 5-spoke handwheel, `.blend`: `assets_src/blender/act1/stage2/steam_valve.blend`. |

---

## 6. Stage 3 — *The Tangled Wire Ascent* Assets

| Asset ID | Role in Stage 3 | Concept Image Path | Target `.glb` Path | Origin & Scale Notes | Status | Concept Image Prompt & Visual Requirements |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `S3_BICYCLE_WHEEL` | Leaning roadster bicycle climb landmark | `assets_src/concept_art/act1/stage3/s3_bicycle_wheel.png` | `assets/models/act1/stage3/bicycle_wheel.glb` | Base `(0,0,0)`, tilted beside `BicycleLadder`; 2 anims: `wheel_spin_wobble`, `climb_creak` | `STITCHED_STAGE3` | Vintage Indian roadster bicycle on mossy chipped bricks, `.blend`: `assets_src/blender/act1/stage3/bicycle_wheel.blend`. |
| `S3_TIN_ROOF_LEDGE` | Upper tin-roof platform & cover | `assets_src/concept_art/act1/stage3/s3_tin_roof_ledge.png` | `assets/models/act1/stage3/tin_roof_ledge.glb` | Base `(0,0,0)`, corrugated roof + rain gutter + bricks; 2 anims: `wind_rattle`, `footstep_flex` | `STITCHED_STAGE3` | Galvanized tin, green moss valleys, timber X-frame, `.blend`: `assets_src/blender/act1/stage3/tin_roof_ledge.blend`. |
| `S3_CABLE_ANCHOR` | Catenary/climbable wire (`ClimbableCable`) | `assets_src/concept_art/act1/stage3/s3_cable_anchor.png` | `assets/models/act1/stage3/catenary_cable.glb` | Deep U-loop twisted cable span between brackets; 2 anims: `wind_sag_sway`, `climb_bounce` | `STITCHED_STAGE3` | Porcelain insulators, rusted iron wall brackets, `.blend`: `assets_src/blender/act1/stage3/catenary_cable.blend`. |
| `S3_ALLEY_WALL_UPPER` | Wall-only colonial upper-story backdrop (Stage 3–4) | Derived from Stage 1–3 colonial wall language | `assets/models/act1/stage3/alley_wall_upper.glb` | Thin wall `[-0.20, 0.44]` Z, height `[-5.6, +8.4]`m, zero floor overhang | `STITCHED_STAGE3` | Plastered Kolkata facade, teak shutters, stone string-courses, `.blend`: `assets_src/blender/act1/stage3/alley_wall_upper.blend`. |

---

## 7. Stage 4 — *The Haveli Drainpipe Escape & Demo Climax* Assets

| Asset ID | Role in Stage 4 | Concept Image Path | Target `.glb` Path | Origin & Scale Notes | Status | Concept Image Prompt & Visual Requirements |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `S4_TIN_SHEET_COVER` | Low-clearance crouch/crawl obstacle | `assets_src/concept_art/act1/stage4/s4_tin_sheet_cover.png` | `assets/models/act1/stage4/tin_sheet_barrier.glb` | Base `(0,0,0)`, bamboo A-frame + sandbags; 2 anims: `gust_rattle`, `crawl_brush_flex` | `STITCHED_STAGE4` | 45° yellow hazard stripes, rusted tin, burlap sandbags, `.blend`: `assets_src/blender/act1/stage4/tin_sheet_barrier.blend`. |
| `S4_HAVELI_DRAINPIPE` | Escape goal & Haveli corner landmark | `assets_src/concept_art/act1/stage4/s4_haveli_drainpipe.png` | `assets/models/act1/stage4/haveli_drainpipe.glb` | Base `(0,0,0)`, elbow facing street; 2 anims: `climb_vibrate`, `rain_surge_pulse` | `STITCHED_STAGE4` | Ornate scroll-relief hopper, mossy cast iron, `.blend`: `assets_src/blender/act1/stage4/haveli_drainpipe.blend`. |

---

## 8. Audio & Shader Assets (Planned for Stitching Phase)
- **Shaders (Existing / Shader Pass):** `monsoon_rain_spatial.gdshader`, `lens_grime_post.gdshader`, rain/steam particle emitters, and `GullyChaosDirector` dynamic tension/lighting hooks.
- **Audio Cues (`.ogg` / `.wav` under `assets/audio/`):** Monsoon rain loop, thunder/distant rumble, brass *diya* flame crackle/raise/douse cues, puddle splash/footstep variants, dog growl/bark/chase cues, crow caw/alert, rat scuttle/scatter, steam hiss/valve turn, and Haveli drainpipe/demo-end sting.

---

## 9. Stitching & Verification Log
- [x] Approve concept images (`IMG_APPROVED`) for Act I characters, threats & Stages 1–4 hero/prop set.
- [x] Generate/refine/export `.glb` files one asset at a time (`1.0m` scale, base origin, applied transforms, packed `UVMap` PBR textures, and comprehensive NLA animations across characters, AI, and props).
- [x] Stitch into `scenes/act1/` and run:
  - `godot --headless --path . --quit`
  - `godot --headless --path . -s res://tests/test_core_basics.gd`
  - `godot --headless --path . -s res://tests/test_player_and_diya.gd`
  - `godot --headless --path . -s res://tests/test_interactables_and_systems.gd`
  - `godot --headless --path . -s res://tests/test_ai_and_checkpoints.gd`
  - `godot --headless --path . -s res://tests/test_act1_levels.gd`
  - `godot --headless --path . -s res://tests/test_act1_comprehensive.gd`

---

## 10. Serialized Turnaround & Stage-Frame Image Request

This section tracks the requested image-only pass. It does not authorize or imply modifications to `.blend`, `.glb`, `.gltf`, `.fbx`, or `.tscn` files. Existing 3D assets remain untouched. No target below is approved until generated files exist and have been reviewed.

### Inventory and actual status

- Existing concept art: **24 PNGs** under `assets_src/concept_art/act1/`: 5 character/threat sheets; Stage 1 has 7 PNGs (including one mood `final_level_look.png`); Stage 2 has 5; Stage 3 has 4; Stage 4 has 3.
- Requested numbered sequence PNGs matching `s[1-4]_[0-9][0-9]_*.png`: **0**.
- Existing character/threat sheets: **5** under `characters_threats/`. The sampled Chotu and Giant sheets have a visible lower-right watermark and omit a top view; regenerate and review all sheets against the no-watermark/five-view specification.
- Existing `.glb` files in `assets/models/`: **22**. No `.glb` files were created or modified for this image-only request.
- Current status for the requested new images: **`IMG_PENDING_GENERATION`**. Google Nano Banana Pro / Antigravity image generation is unavailable in the current execution environment. Do not mark these as generated or `IMG_PENDING_APPROVAL` until image files actually exist.

### Turnaround targets

All five targets belong in `assets_src/concept_art/act1/turnarounds/`. Each sheet must present front, back, left profile, right profile, and top/high-angle or clear 3/4 views with consistent design and scale, a plain solid neutral studio background, and no scene props, logo, text, or watermark. Chotu’s diya stays attached/held; show its default, raised, and doused visual states where possible.

| Entity | Target image | Status |
| :--- | :--- | :--- |
| Chotu with brass diya | `chotu_diya_turnaround.png` | `IMG_PENDING_GENERATION` |
| Dog Stalker | `dog_stalker_turnaround.png` | `IMG_PENDING_GENERATION` |
| Crow Sentry | `crow_sentry_turnaround.png` | `IMG_PENDING_GENERATION` |
| Rat Swarm | `rat_swarm_turnaround.png` | `IMG_PENDING_GENERATION` |
| Giant Colossus | `giant_colossus_turnaround.png` | `IMG_PENDING_GENERATION` |

### Stage 1 sequence targets (0/15 present)

Folder: `assets_src/concept_art/act1/levels/stage1/` — current numbered-frame count **0/15**.

`s1_01_jute_spawn.png`, `s1_02_shuttered_stall.png`, `s1_03_puddle_jump.png`, `s1_04_low_shutter_crawl.png`, `s1_05_rat_drain.png`, `s1_06_raise_diya.png`, `s1_07_dry_archway.png`, `s1_08_rickshaw_approach.png`, `s1_09_rickshaw_crawlspace.png`, `s1_10_sleeping_dog.png`, `s1_11_puddle_stealth.png`, `s1_12_loose_tin_can.png`, `s1_13_push_crate.png`, `s1_14_crate_hideout.png`, `s1_15_checkpoint_ledge.png` — all `IMG_PENDING_GENERATION`.

### Stage 2 sequence targets (0/15 present)

Folder: `assets_src/concept_art/act1/levels/stage2/` — current numbered-frame count **0/15**.

`s2_01_stall_entry.png`, `s2_02_kulhad_platforms.png`, `s2_03_steel_tumblers.png`, `s2_04_samovar_reveal.png`, `s2_05_steam_telegraph.png`, `s2_06_steam_burst.png`, `s2_07_kulhad_cover.png`, `s2_08_giant_shadow.png`, `s2_09_searchlight_pass.png`, `s2_10_doused_cover.png`, `s2_11_tilted_tea_tray.png`, `s2_12_kettle_shelf.png`, `s2_13_kettle_counterweight.png`, `s2_14_valve_interaction.png`, `s2_15_exit_to_telephone_pole.png` — all `IMG_PENDING_GENERATION`.

### Stage 3 sequence targets (0/15 present)

Folder: `assets_src/concept_art/act1/levels/stage3/` — current numbered-frame count **0/15**.

`s3_01_bicycle_entry.png`, `s3_02_wheel_ladder.png`, `s3_03_jharokha_ledge.png`, `s3_04_first_cable.png`, `s3_05_crow_perch_one.png`, `s3_06_tin_awning.png`, `s3_07_wire_spark.png`, `s3_08_crow_perch_two.png`, `s3_09_doused_crossing.png`, `s3_10_balcony_entry.png`, `s3_11_rat_bridge.png`, `s3_12_crow_scan.png`, `s3_13_raise_and_scatter.png`, `s3_14_rain_gutter_slide.png`, `s3_15_raddi_landing.png` — all `IMG_PENDING_GENERATION`.

### Stage 4 sequence targets (0/15 present)

Folder: `assets_src/concept_art/act1/levels/stage4/` — current numbered-frame count **0/15**.

`s4_01_raddi_landing.png`, `s4_02_milk_canister_crash.png`, `s4_03_dog_ambush.png`, `s4_04_kulhad_shard_jump.png`, `s4_05_low_signboard.png`, `s4_06_crouch_slide.png`, `s4_07_flooded_gutter.png`, `s4_08_plank_ramp.png`, `s4_09_oil_drum_weave.png`, `s4_10_drainpipe_reveal.png`, `s4_11_haveli_approach.png`, `s4_12_grate_gap.png`, `s4_13_dog_at_grate.png`, `s4_14_culvert_escape.png`, `s4_15_golden_window_shaft.png` — all `IMG_PENDING_GENERATION`.

### Baseline verification for this request

Godot `4.7.2` headless commands below exited 0. Several print resource-leak `WARNING` and `ERROR: ... resources still in use` diagnostics at shutdown, so they do not satisfy a strict zero-error criterion.

- `godot --headless --path . --quit` — exit 0; resource-leak shutdown diagnostics.
- `godot --headless --path . -s res://tests/test_core_basics.gd --quit` — exit 0; emitted PASS checks for autoloads, renderer/resolution, physics layers, input actions, and audio buses.
- `godot --headless --path . -s res://tests/test_player_and_diya.gd --quit` — exit 0; resource-leak shutdown diagnostics; no PASS/FAIL lines emitted.
- `godot --headless --path . -s res://tests/test_interactables_and_systems.gd --quit` — exit 0; resource-leak shutdown diagnostics; no PASS/FAIL lines emitted.
- `godot --headless --path . -s res://tests/test_ai_and_checkpoints.gd --quit` — exit 0; resource-leak shutdown diagnostics; no PASS/FAIL lines emitted.
- `godot --headless --path . -s res://tests/test_act1_comprehensive.gd --quit` — exit 0; resource-leak shutdown diagnostics; no PASS/FAIL lines emitted.
- `godot --headless --path . -s res://tests/test_act1_levels.gd --quit` — exit 0; emitted PASS checks for scene loading, stage entities/checkpoints, and steam valve behavior.
- `godot --headless --path . -s res://tests/test_audio_act1.gd --quit` — exit 0; emitted PASS checks for all 48 audio entries; resource-leak shutdown diagnostics.
- `godot --headless --path . -s res://tests/test_edge_cases_act1.gd --quit` — exit 0; resource-leak shutdown diagnostics; no PASS/FAIL lines emitted.