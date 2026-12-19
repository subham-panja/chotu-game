# Chotu Gully — Improvement Plan v1 (`improvement_v1.md`)

> **Goal:** Elevate **Chotu: Gully of Shadows** (Stages 01–06 first, using the same unified architecture for Stages 07–10) to **AAA Little Nightmares / Inside visual & animation quality**, calibrated directly against `example/demo_1.mp4`–`example/demo_4.mp4`, all 30 multi-angle diagnostic captures in `rnd/`, Blender mesh audits, and GDScript inspection.
>
> **Status:** Complete Audit & Plan — **Awaiting User Review & Approval** (zero gameplay/scene edits executed yet).

---

## 1. Verified Audit Summary (From `rnd/`, `example/demo_*.mp4`, Blender & Code)

### 1.1 Exact Wall-vs-Vista Coverage (Why the World Feels Like a Closed Virtual Set)
Measured directly from `chotu-gully/game/scripts/stage_runner.gd`:

| Stage | Solid `4.55m` Rear Wall | Open Low-Parapet Vista | Target Wall Coverage |
|---|---:|---:|---:|
| Stage 01 (`stage01_flooded_alley`) | `69.1m` (**63%**) | `40.5m` (37%) | **≤ 25–30%** |
| Stage 02 (`stage02_rickshaw_yard`) | `75.6m` (**64%**) | `41.8m` (36%) | **≤ 25–30%** |
| Stage 03 (`stage03_chai_bazaar`) | `84.0m` (**65%**) | `46.0m` (35%) | **≤ 25–30%** |
| Stage 04 (`stage04_halwai_spice_lane`) | `96.2m` (**79%**) | `25.0m` (21%) | **≤ 25–30%** |
| Stage 05 (`stage05_tailor_cloth_gully`) | `117.0m` (**100%**) | `0.0m` (0%) | **≤ 25–30%** |
| Stage 06 (`stage06_tangled_wire_ascent`) | `130.0m` (**100%**) | `0.0m` (0%) | **≤ 25–30%** |

> Because solid walls block 63–100% of every stage, Layer 3 (Havelis, bazaar stalls, Peepal trees, colonial streetlamps, patrolling Giants) and Layer 4 (tenements, Jama Masjid domes, Ghanta Ghar Clocktower, Moon, storm clouds) are hidden behind a flat wall strip instead of delivering true 5-layer parallax.

---

### 1.2 Stage-by-Stage Defects Observed in `rnd/` Captures & Code

1. **Stage 01 — Blocked "Cement Wall Gate" & Sealed Archways (`stage01_flooded_alley_play_start.png`, `play_mid.png`, `side_overview.png`):**
   - **Blender mesh audit confirmed:** `px_mughal_cusped_archway_34.glb` (`19,908` polys) has **`569` flat white polygons sealing the inside of the arch**, making every `ZAlley` entrance look like a solid white cement gate instead of a hollow receding alley (`demo_1.mp4` 00:05).
   - `s01_rat_drain_archway_34.glb` (`20,800` polys) also has `114` white center polygons (verify visually in Blender before hollowing out).
   - `LeftStormGrate` (`X = -2.4`) and `RightExitStormGrate` (`X = 110.4`) read as blunt wall-gate blocks; keep passage ends visually open into deep recessed mist/alley silhouettes instead of cement gates.

2. **Stage 01 — Duplicate Doors Side-by-Side Behind Auto-Rickshaw (`stage01_flooded_alley_play_start.png`):**
   - `S01_SpawnHaveliDoor` (`px_recessed_wooden_haveli_door_34.glb`, height `3.15m`, `X = 11.4`) sits directly next to `RecessedHaveliDoor_01` (same GLB, height `2.65m`, auto-spawned by `add_tiled_lakhori_walls()`), producing two identical doors side-by-side (one large, one small) behind `Stage01_AutoRickshaw`.

3. **Stage 01 — Broken Auto-Rickshaw Sitting on Floating Brick Stands (`stage01_flooded_alley_play_mid.png`):**
   - `Stage01_RickshawShell` (`X = 53.0`) sets `"ground_at_floor": false, "add_support_piers": true`, spawning two brown brick piers (`SupportPier_L`, `SupportPier_R`) that hold the broken rickshaw off the ground for no reason.
   - **Fix:** Set `"ground_at_floor": true, "add_support_piers": false` (matching `ScrappedRickshaw_02`), calibrate Chotu's crouch/hide-walk trigger cleanly around/under it so Chotu animates smoothly sneaking/hiding past it.

4. **Stage 01 & Stage 04 — Unwanted Drainage Cutouts & Floor Holes:**
   - **Stage 01:** `GutterGap_01` (`X = 15.55`, `stage_runner.gd:372`) cuts a sharp vertical black trench straight through `WalkFloor_01A`/`01B` with a light cone poking **below the floor** (`stage01_flooded_alley_side_overview.png`) and a bike wheel stuck at the edge. Remove `GutterGap_01`, `FloorStormGrate_*`, `ZAlleyWetGutterChannel`, and `WallDrainPipe_*`; keep continuous wet cobblestones with localized reflective `PuddleZone` water.
   - **Stage 04:** `KadhaiHearthHazard_00/01` (`stage_runner.gd:1814`) cuts two bright glowing rectangular holes straight through the marble slab (`stage04_halwai_spice_lane_side_overview.png`, `play_mid.png`). Seat hearths **solidly atop** continuous stone/marble slabs with zero floor cutouts.

5. **Stage 02 — Oversized Tires, Floating Foreground Props & Floating Beacon (`stage02_rickshaw_yard_play_start.png`, `play_mid.png`, `iso_34.png`, `top.png`):**
   - `ScrapTires_01..03` scaled to `1.64m–1.78m` (nearly as tall as a door); `DelhiAutoRickshaw_01` is `2.75m` tall; `ScrappedRickshaw_02` is `2.55m` tall.
   - `FgUtilityPole` (`Z = +3.55`) and `FgArchJamb` (`BoxMesh` at `Z = +3.35`) float visually above the street edge without grounded curbs/foundations (`stage02_rickshaw_yard_play_start.png`).
   - `HaveliBeaconWindow` (`234.0, 13.0, -24.0`) floats standalone in midair above the skyline.
   - **`stage02_rickshaw_yard_top.png`:** Every `MidHaveliGlb` (`px_haveli_jharokha_facade_34.glb`) emits blinding flat white squares on its roof! **Blender audit confirmed:** `1,065` flat white top-roof polygons (`white_top = 1065`) cause blown-out white rooftops in `iso_34` and `top` captures.

6. **Stage 03 — Glossy Black Hollow Floor, Giant Bottles & Floating Steam Blob (`stage03_chai_bazaar_play_start.png`, `play_mid.png`, `iso_34.png`):**
   - **Root cause of glossy black empty floor:** `s03_chai_stall_counter_34.glb` stores its wooden plank tabletop in vertex band `Y ∈ [-0.30, -0.20)` (`2,219` verts). `add_tiled_deck_glb()` clips at `clip_max_y = -0.235`, **slicing straight through the tabletop**, leaving hollow corner trim rims over the dark glossy `DeckSubstructure` box!
   - **2nd-floor-tall props:** `ParleBiscuitJars_A/B` (`1.95m–2.05m`, taller than half a story), `StackedSteelTumblers` (`2.45m`), `BrassSamovar_01/02` (`3.45m–3.60m`), `CrackedKulhadAlcove` (`2.35m`), `CharcoalAngithi_01/02` (`1.65m–1.72m`, looks like a giant silver bucket).
   - **Floating `HaveliBeaconWindow`** (`344.0, 20.5, -34.0`) hovers in empty sky with a cone light hanging in nothingness (`stage03_chai_bazaar_side_overview.png`, `iso_34.png`).
   - **Harsh solid-white steam blob:** `VFX_SamovarSteam_01` (`stage03_chai_bazaar_play_start.png`) renders as an opaque white vertical smudge instead of soft curling translucent steam.
   - **`RearChaiBoothCanopy_00`** looks genuinely good (real full stall GLB) — keep this style and mix with other stage assets!

7. **Stage 04 — Oversized "Gamla"/Sacks, Wall Coverage & Small Gate (`stage04_halwai_spice_lane_play_start.png`, `play_mid.png`, `side_overview.png`):**
   - `OpenTurmericSack_Entry/Lane` (`1.55m–1.65m`, the oversized "gamla"/sack taller than adjacent door proportions); `CopperMilkCauldron` (`2.25m–2.35m`); `SpiceShelfUnit_A/B/C` (`4.25m`); `BrassWeighingScale` (`1.42m`); `PaintedHalwaiSignboard` (`2.15m`, overlapping/blocking the `2.65m` doorway right below it).
   - **79% solid wall** hides the courtyard parallax.
   - Two glowing floor-hole cutouts under Kadhai hearths (`stage04_halwai_spice_lane_side_overview.png`).

8. **Stage 05 — 100% Solid Wall & Sealed White Archways (`stage05_tailor_cloth_gully_side_overview.png`, `play_start.png`, `iso_34.png`):**
   - **Zero open vistas** (`117.0m` continuous solid wall) with two sealed white Mughal archways.
   - Oversized foreground `FgArchJamb` & floating `FgYardTires` clipped into street edge (`play_mid.png`).

9. **Stage 06 — 100% Solid Wall, Giant Bicycle, Floating Facades & Void Floors (`stage06_tangled_wire_ascent_play_start.png`, `play_mid.png`, `side_overview.png`):**
   - **`S06_RoadsterBicycleLadder` is `3.65m` tall** (a bicycle taller than an entire building floor!).
   - **`S06_UpperFacade_*`** (`s06_upper_colonial_facade_34.glb`) sit perched above the brick wall with no supporting ground-floor structure (`play_start.png`).
   - **Right half of Stage 06 (`X = 626..708`) drops into black empty void** below `TinRoofLedge_01` and `JharokhaBalcony`, with **volumetric light cones poking straight down under the floor** (`side_overview.png`, `play_mid.png`).

10. **Identical Skyline, Moon & Landmark Clones Across Stages 03–06 (`stage03..06_side_overview.png`):**
    - Stacking the side overviews of Stages 03, 04, 05, and 06 reveals the **exact same Moon position, Clocktower, `MidHaveliGlb` sequence, and `SkylineTenement` rhythm** copied verbatim.
    - Background buildings sit as **isolated islands with empty dark voids** between them in `top` views (`stage02_rickshaw_yard_top.png`).
    - Every stage needs its own deterministic `moon_x`, `clocktower_x`, `jama_xs`, building spacing, and **continuous background ground/street silhouette** so the world reads as a real city, not a repeated strip.

11. **Virtual-Set Primitives, Hardcoded Elements & Exit Portal:**
    - **Keep lampposts!** (User explicitly instructed: *ignore previous suggestion to remove lampposts — keep them!*) Upgrade `add_warm_lantern()`'s hardcoded `BoxMesh` arms/braces and `SphereMesh`/`CylinderMesh` hoods to real GLB fixtures (`px_mid_colonial_streetlamp_34.glb`, `px_fg_hanging_lantern_hook_34.glb`, `s06_hanging_sign_bracket_34.glb`).
    - Replace hardcoded `BoxMesh` foreground pillars (`FgArchJamb` / `FgArchEave` in `add_alley_atmosphere_dressing()`, `graybox_stage_factory.gd:746–770`) that slice vertically right across `play_start` views (`stage02`, `stage03`, `stage04`).
    - Replace `add_exit_portal()`'s flat glowing orange `BoxMesh` (`graybox_stage_factory.gd:1776`) with an atmospheric backlit open doorway / archway lantern + soft light shaft.
    - Add dark stone foundation skirts/aprons under **all** streets and elevated roof decks (`Y = floor_y` down to `-3.5m`) so no level looks like a floating plank in `iso_34` or camera tilts.

12. **Hidden VFX / Shader Bugs Discovered in Code Audit:**
    - **`monsoon_rain_rig.gd:153`** tries to load `"res://game/assets/vfx/monsoon_mist.gdshader"`, **which does NOT exist** (actual files are `monsoon_ground_mist.gdshader` and `monsoon_mist_layer.gdshader`)! So `MonsoonMistLayer` silently falls back to a **flat translucent rectangle `StandardMaterial3D`**.
    - **`monsoon_rain_rig.gd:227–229`** sets shader params `"ripple_world_pos"`, `"ripple_time"`, `"ripple_strength"`, but **`wet_walkway_water.gdshader:18–20` expects `"foot_ripple_pos"`, `"foot_ripple_time"`, `"foot_ripple_strength"`** — so dynamic footstep puddle ripples **never fire**!
    - **`camera_director_25d.gd:59–62`**: `dof_blur_amount = 0.025` is barely visible and `dof_blur_near_distance = 2.10` with `cam.base_offset.z = 5.55` only blurs items closer than `Z = +3.45`, missing Layer 0 foreground silhouettes at `Z = +2.85..+3.25`.
    - **Moon & Clouds (`graybox_stage_factory.gd:3600–3660`):** `MonsoonFullMoon` + `MonsoonMoonHalo` are two flat unshaded concentric spheres (`bull's-eye target`); `MonsoonStormCloud_00..05` use `Color(0.05, 0.08, 0.14)` against a `Color(0.032, 0.050, 0.092)` sky, making the clouds **completely invisible**.
    - **Asset Import Hygiene:** `px_*.glb` and `s02_heavy_ghee_tin_34.glb` emit `invalid UID` resource warnings on load; re-import/refresh `.import` files once meshes are cleaned up.

---

## 2. Canonical Realistic Scale Table (Highest Priority — Props, Characters & Enemies)

Anchor everything to **`1 Godot unit = 1 meter`** with grounded Old Delhi architecture matching `demo_1.mp4`–`demo_4.mp4` (Chotu = small 7–8-year-old boy at **`0.90m`**, doorway = **`2.20m`**, 1-story floor = **`3.40m`**, 2-story Haveli = **`8.0–9.5m`**, 3-story Skyline = **`11.5–14.5m`**):

### 2.1 Characters, Enemies & Wildlife (Huge Overscaling Caught in Code!)

| Actor / Enemy | Current Height (Code) | Target Realistic Height | Notes |
|---|---:|---:|---|
| **Chotu (`chotu_front.glb`)** | `0.66m` | **`0.90m`** | Matches `demo_1.mp4` / `demo_2.mp4` (~half a doorway) |
| **Giant Colossus / Chai Giant (`giant_brain.gd`)** | `4.0m–4.2m` | **`3.20m–3.45m`** | Placed at `Z = -6.5..-7.5`; dwarfed ~3× by `8.5–11.5m` buildings |
| **Dog Stalker (`dog_stalker.gd:108`)** | **`1.58m`** | **`0.78m–0.84m`** | Currently pony-sized! Keep intimidating yet realistic hound |
| **Alley Cat (`alley_cat.gd:27`)** | **`0.64m`** | **`0.36m–0.42m`** | Currently leopard-sized |
| **Crow Sentry (`crow_sentry.gd:50`)** | **`0.94m`** | **`0.34m–0.42m`** | Currently eagle-sized |
| **Rooftop Bandar (`rooftop_bandar.gd:45`)** | **`0.92m`** | **`0.58m–0.68m`** | Realistic macaque silhouette |
| **Pigeon Flock (`pigeon_flock.gd:38`)** | **`0.58m`** | **`0.24m–0.28m`** | Currently turkey-sized |
| **Rat Swarm (`rat_swarm.gd:112`)** | **`0.22m–0.33m`** | **`0.13m–0.18m`** | Realistic large sewer rat swarm |

### 2.2 Architecture, Vehicles & Stage Props (Preserving Native GLB Proportions — No Blind Stretching!)

| Category / Asset (Raw Aspect `X:Y:Z` from `measure_glbs.gd`) | Current Height | Target Height | Placement Rule |
|---|---:|---:|---|
| **Clocktower (`px_old_delhi_clocktower_34`)** | `14.2m` | **`16.50m`** | Towers clearly above 3-story skyline |
| **Far Tenements / Rooftop Kit** | `9.0–12.6m` | **`11.0–14.5m`** | Continuous city block backdrop (no dark gaps) |
| **Midground Haveli (`px_haveli_jharokha_facade_34`)** | `7.6–8.1m` | **`8.50–10.20m`** | Fix `1,065` white roof polys; dwarfs Giant ~3× |
| **Haveli / Shop Doorway (`px_recessed_wooden_haveli_door_34`)** | `2.65–3.15m` | **`2.20–2.35m`** | Strictly **one** door per building bay |
| **Paan Stall (`s01_shuttered_paan_stall_34`)** | `3.15–3.65m` | **`2.45m`** | Single-story kiosk (`demo_1.mp4` 00:00) |
| **Auto-Rickshaw (`s02_delhi_auto_rickshaw_34`, `0.86:1.21:1.78`)** | `2.52–2.75m` | **`1.75m`** | Real Bajaj RE proportions (`2.57m` long × `1.75m` tall) |
| **Broken Rickshaw Shell (`s02_tilted_rickshaw_shell_34`, `0.98:1.31:1.89`)** | `1.72–2.55m` | **`1.55m`** | `ground_at_floor: true`, zero brick piers |
| **Cycle Rickshaw (`px_old_delhi_cycle_rickshaw_34`, `0.81:1.29:1.78`)** | `1.50–2.05m` | **`1.68m`** | Consistent foreground/midground |
| **Chai Bench (`s02_wooden_chai_bench_34`, `1.83:0.96:0.62`)** | `1.32–1.44m` | **`0.85m`** | Seat height ~`0.48–0.52m` |
| **Jute / Turmeric Sacks (`s01_jute_sacks`, `s04_open_turmeric_sack`)** | `0.95–1.65m` | **`0.62–0.75m`** | Waist-high burlap sacks (`demo_1.mp4` 00:02) |
| **Scrap Tire Stack (`s02_scrap_tire_stack_34`)** | `1.15–1.78m` | **`0.82–0.92m`** | 3–4 stacked tires, grounded on street |
| **Clay Diya Clue (`s01_extinguished_clay_diya_clue_34`)** | `0.40m` | **`0.36m`** | Matches `demo_1.mp4` 00:02 |
| **Veg Crate / Raddi Push Crate (`s02_*`)** | `1.05–1.32m` | **`0.68–0.82m`** | Reachable push/hide height for `0.90m` Chotu |
| **S03 Parle Biscuit Jars (`s03_parle_biscuit_jar_row_34`)** | **`1.95–2.05m`** | **`0.62m`** | Placed atop counter/crate, never 2nd-floor tall |
| **S03 Stacked Steel Tumblers (`s03_stacked_steel_tumblers_34`)** | **`2.45m`** | **`0.78m`** | Realistic tabletop stack / side prop |
| **S03 Brass Samovar (`s03_brass_samovar_boiler_34`)** | **`3.45–3.60m`** | **`1.35m`** | Commercial bazaar samovar |
| **S03 Charcoal Angithi (`s03_charcoal_angithi_brazier_34`)** | **`1.65–1.72m`** | **`0.75m`** | Realistic waist-high coal brazier + live embers |
| **S03 Cracked Kulhad Alcove (`s03_cracked_giant_kulhad_alcove_34`)** | **`2.35m`** | **`1.18m`** | Stylized crouch-crawlable clay cup (~1.3× Chotu) |
| **S04 Copper Milk Cauldron (`s04_copper_milk_cauldron_34`)** | **`2.25–2.35m`** | **`1.05m`** | Grounded on hearth/chulha base |
| **S04 Spice Shelf Unit (`s04_spice_shelf_unit_34`)** | **`4.25m`** | **`2.55m`** | Fits inside a single-story shop bay |
| **S04 Brass Weighing Scale (`s04_brass_weighing_scale_34`)** | **`1.42m`** | **`0.68m`** | Seated on table/counter |
| **S04 Painted Halwai Signboard (`s04_painted_halwai_signboard_34`)** | **`2.15m`** | **`1.10m`** | Mounted cleanly above doorway without overlap |
| **S05 Sewing Treadle / Mannequin / Brass Trunk** | `1.38 / 1.72 / 1.15m` | **`0.92 / 1.52 / 0.72m`** | Grounded tailor shop proportions |
| **S06 Roadster Bicycle Ladder (`s06_roadster_bicycle_ladder_34`)** | **`3.65m`** | **`1.30m`** | Realistic vintage bicycle leaning on wall/crate |
| **S06 Junction Box / AC Unit (`s06_*`)** | `1.35 / 1.15m` | **`0.68 / 0.78m`** | Wall-mounted realistic scale |
| **S06 Tangled Utility Pole (`s06_delhi_tangled_utility_pole_34`)** | `6.2–6.8m` | **`5.8–6.2m`** | Realistic Delhi street utility pole (keeps grounding!) |

---

## 3. Architecture, 5-Layer Parallax & Cross-Stage Mixing Plan

1. **Open Rear Walls Across ALL Stages 01–06 (≤ 30% Wall, ≥ 70% Open Vistas):**
   - Replace continuous `add_tiled_lakhori_walls()` segments with **low broken parapets (`0.65m–0.95m`)**, **wrought-iron railings (`px_fg_wrought_iron_balcony_rail_34.glb`)**, and **open street-to-courtyard transitions**.
   - Retain tall masonry **only** behind localized wall-mounted setpieces (meter box, paan stall, tailor alcove, alley corners).

2. **Hollow Out Sealed Archway GLBs & Fix White Roofs in Blender:**
   - Remove the `569` flat white arch-fill polygons inside **`px_mughal_cusped_archway_34.glb`** (and inspect/clean `s01_rat_drain_archway_34.glb`) so every Z-alley archway opens cleanly into misty depth (`demo_1.mp4` 00:05).
   - Darken/re-texture the `1,065` flat white top-roof polygons on **`px_haveli_jharokha_facade_34.glb`** so rooftops no longer bloom into blown-out white squares in `iso_34` and `top` captures.
   - Re-import affected GLBs in Godot (`godot --headless --path chotu-gully --import --quit`) to also clear `invalid UID` warnings.

3. **Fix Stage 01, 03, 04, 05, 06 Structural Issues:**
   - **Stage 01:** Remove duplicate `RecessedHaveliDoor_01`; remove `GutterGap_01` floor trench + unneeded drain grates/pipes; replace `LeftStormGrate`/`RightExitStormGrate` cement gate look with open misty recesses; ground `Stage01_RickshawShell` directly on cobbles (`ground_at_floor: true, add_support_piers: false`).
   - **Stage 03:** Fix `add_tiled_deck_glb()` `clip_max_y` (`-0.235` → intact tabletop `-0.12` or cobble/marble deck blend) so `ChaiCounterDeck` and `ChaiExitLanding` are solid textured wood/stone instead of glossy black voids. Anchor `HaveliBeaconWindow` onto a real 3-story Haveli facade (never floating in sky!). Replace white steam blob with soft layered curl wisps.
   - **Stage 04:** Close the two floor-cutting `KadhaiHearthHazard` holes; place braziers solidly atop continuous stone/marble slabs; cut wall coverage from 79% → ≤ 30%.
   - **Stage 05 & 06:** Open walls from 100% → ≤ 30% with balconies, courtyards, and alleys. Add grounded building facades/pillars under Stage 06's `TinRoofLedge_01` & `JharokhaBalcony` down to `Y = -4.0` so no platform floats over black void and no light cones poke beneath floors.

4. **Cross-Stage Asset Mix-and-Match & Per-Stage Skyline Uniqueness:**
   - **Cross-stage mixing:** Reuse `s01_jute_sacks`, `s02_wooden_chai_bench`, `s02_overturned_veg_crate`, `s03_aluminum_chai_kettle`, `s04_open_turmeric_sack`, `s05_brass_trunk_box`, `s05_hanging_tarp_canopy`, `s06_hanging_sign_bracket`, `px_mid_handcart_thela`, and `px_fg_tea_kettle_crate_cluster` across Stages 01–06 for authentic, lived-in Old Delhi richness.
   - **Per-stage skyline parameters:** Give each stage distinct `moon_x`, `clocktower_x`, `jama_xs`, building heights/tints, and a continuous distant rooftop/courtyard base so Stages 03–06 never share cloned skylines or floating isolated building islands.

5. **Rich Layer 0 Foreground Framing (`Z = +2.2 .. +3.4`) & Street Aprons:**
   - Enable grounded foreground framing across **ALL Stages 01–06** (removing the Stage 01 restriction that skipped `FgLowParapetCurb` and shrank props to `0.58m`).
   - Place dark, near-DOF bottom silhouettes (`px_fg_tea_kettle_crate_cluster_34`, `px_fg_bicycle_wheel_scrap_34`, `px_fg_wrought_iron_balcony_rail_34`, tires, sacks — `0.85m–1.15m`) and top-corner dripping eaves (`px_fg_corrugated_eave_drip_34`, `px_fg_hanging_lantern_hook_34`, sagging cables), **strictly removing** hardcoded vertical `FgArchJamb` `BoxMesh` pillars that cut across the lens.
   - Add continuous dark stone foundation aprons (`Y = floor_y` down to `-3.5m`) beneath all playable lanes and roof ledges so no camera angle reveals a floating cut-out plank.

---

## 4. Realism, Lampposts, Moon, Clouds & VFX Upgrades

1. **Keep Lampposts — Use Real GLB Models (No Hardcoded Brackets/Shapes):**
   - **Keep colonial streetlamps & alley lanterns** across all stages as requested.
   - Replace `add_warm_lantern()`'s hardcoded `BoxMesh` arms/plates/braces and `SphereMesh`/`CylinderMesh` hoods with real GLB fixtures (`px_mid_colonial_streetlamp_34.glb` for freestanding lampposts; `px_fg_hanging_lantern_hook_34.glb` & `s06_hanging_sign_bracket_34.glb` for wall-mounted lamps) paired with warm flickering `OmniLight3D` / `SpotLight3D` pools and volumetric dust shafts.
   - Replace `add_exit_portal()`'s glowing orange `BoxMesh` with an atmospheric backlit doorway/lantern glow.

2. **Realistic Moon & Visible Drifting Monsoon Clouds:**
   - Add **`res://game/assets/vfx/moon_disc.gdshader`**: procedural lunar maria/crater shading + soft exponential atmospheric scatter glow (completely eliminating the two-circle bull's-eye `MonsoonFullMoon` + `MonsoonMoonHalo`).
   - Upgrade **`monsoon_mist_layer.gdshader`** (`cloud_mode = 1.0`) with **2–3 cloud depth bands** (`Z = -38.0`, `-43.5`) featuring **moonlit silver-blue rim highlights** (`Color(0.28, 0.38, 0.56)` facing the moon vs `Color(0.04, 0.06, 0.11)` undersides) so storm clouds visibly drift across and veil the moon (`demo_3.mp4`).

3. **Fix Broken VFX Shaders & Upgrade Atmosphere (`demo_1..4` Quality):**
   - **Fix `monsoon_rain_rig.gd:153`:** Wire `MonsoonMistLayer` to existing `monsoon_mist_layer.gdshader` / `monsoon_ground_mist.gdshader` instead of missing `monsoon_mist.gdshader`.
   - **Fix `monsoon_rain_rig.gd:227–229`:** Rename pushed uniforms to **`foot_ripple_pos`, `foot_ripple_time`, `foot_ripple_strength`** to match `wet_walkway_water.gdshader` so live concentric footstep ripples actually appear on wet cobbles!
   - **Upgrade Camera DOF (`camera_director_25d.gd:56–62`):** Increase `dof_blur_amount` from `0.025` → `0.065–0.085` and push `dof_blur_near_distance` so Layer 0 foreground silhouettes (`Z = +2.85..+3.25`) softly bokeh out like `demo_3.mp4` / `demo_4.mp4`.
   - **Fix `VFX_SamovarSteam` / `VFX_KadhaiSteam`:** Tune alpha/softness/scale so steam reads as wispy translucent curling plumes rather than solid white blobs; add subtle ground-hugging ankle mist (`monsoon_ground_mist.gdshader`) and warm-vs-coolAgX grading (`6500K–7800K` moonlight vs `2800K–3200K` sodium lamps).

---

## 5. Chotu & Enemy Animation Audit & Upgrade Plan

### 5.1 Chotu (`chotu_front.glb`, `chotu_controller_25d.gd`, `chotu_procedural_animator.gd`)
- `chotu_front.glb` contains 5 baked clips: `idle`, `walk`, `sprint`, `crouch_walk`, `jump` — all other stealth/interact/hide/crawl poses are procedural bone overlays.
- **Scale-to-Stride Calibration:**
  - Raise `model_target_height` `0.66m` → **`0.90m`**, `STAND_HEIGHT` `0.64m` → **`0.88m`**, `CROUCH_HEIGHT` `0.38m` → **`0.52m`**, `CAPSULE_RADIUS` `0.145m` → **`0.18m`**.
  - Re-tune `WALK_SPEED` (`0.86` → **`1.28`**), `CROUCH_SPEED` (`0.50` → **`0.78`**), `SPRINT_SPEED` (`1.36` → **`2.15`**), `JUMP_VELOCITY` (`4.55` → **`5.15`**), and match `WALK_ANIM_STRIDE_SPEED` / `CROUCH_ANIM_STRIDE_SPEED` / `SPRINT_ANIM_STRIDE_SPEED` so bare feet plant cleanly with zero skating.
- **Smooth Crawl, Grounded-Vehicle Hide-Walk & Expressive Stealth:**
  - Ensure crouch-walking and hiding-walking beside/under ground-seated `Stage01_AutoRickshaw` (`1.75m`) and `Stage01_RickshawShell` (`1.55m`) uses smooth spine curvature, lowered head, steady hand balance, and seamless `HIDE_CRAWL_ENTER` / `COVER_HUDDLE` / `CROUCH_PEEK` / `HIDE_CRAWL_EXIT` easing (zero snap at `crawl_out` exit!).
  - Polish jump anticipation → `JUMP_APEX_TUCK` → `LAND_SOFT`/`LAND_HEAVY` squash/knee compression, raincoat hood lag on `SKID_STOP`, subtle breathing/shiver in `idle`, and automatic threat-tracking head look (`GIANT_AWE_LOOK`, `FEAR_CREEP`).

### 5.2 Enemies & Wildlife
- **Giant Colossus (`giant_brain.gd`):** Scale `3.20m–3.45m` (vs `8.5–10.2m` Havelis); heavier slower footstep cadence synced with micro-trauma & soft dust rings; smooth forward crouch-lean on `PAUSE_PEER`; ominous reach during `SPOT_LOCK`.
- **Dog Stalker (`dog_stalker.gd`):** Rescale `1.58m` → **`0.80m`**; smooth curled sleeping breathing loop → ear-perk wake-up → low prowling `sneak` → chase lunge.
- **Alley Cat (`0.38m`), Crow (`0.38m`), Bandar (`0.62m`), Pigeon (`0.26m`), Rat Swarm (`0.15m`):** Rescale from giant/oversized heights to realistic proportions, tighten ground contact shadows, and smooth cross-fades across `idle`/`sneak`/`walk`/`run`/`takeoff`.

---

## 6. Execution Phases (Upon Your Approval)

1. **Phase 1 — Blender GLB Repairs & Asset Re-Import:** Hollow out `px_mughal_cusped_archway_34.glb` (remove `569` white arch-fill polys; verify `s01_rat_drain_archway_34.glb`), darken/re-texture `1,065` white roof polys on `px_haveli_jharokha_facade_34.glb`, re-import GLBs in Godot to clear `invalid UID` warnings.
2. **Phase 2 — Stage 03 Floor Fix & Canonical Scale Calibration:** Fix `add_tiled_deck_glb()` clipping for `s03_chai_stall_counter_34.glb`, apply the full prop + Chotu (`0.90m`) + enemy/wildlife scale tables across Stages 01–06.
3. **Phase 3 — Open Rear Walls, Stage Fixes, Cross-Stage Mixing & Layer 0 Framing:** Cut walls from 63–100% down to ≤ 30%, remove Stage 01 duplicate door, drainage cutouts, cement gates, and rickshaw stands; close Stage 04 Kadhai holes; ground Stage 06 decks; diversify skylines & anchor floating `HaveliBeaconWindow`s; add cross-stage props, street foundation aprons, and bold Layer 0 foreground silhouettes (minus hardcoded `FgArchJamb` boxes).
4. **Phase 4 — Real GLB Lampposts, Moon, Clouds & Broken VFX Fixes:** Keep lampposts using real GLB fixtures; add `moon_disc.gdshader` + visible silver-rimmed drifting clouds; fix `monsoon_rain_rig.gd` missing mist shader & mismatched `foot_ripple_*` uniforms; tune DOF, steam plumes, exit portal, and warm-vs-cool AgX lighting.
5. **Phase 5 — Chotu & Enemy Animation Polish + Verification Loop:** Apply `0.90m` stride/crouch/hide/enemy animations, re-capture all 30 multi-angle `rnd/` screenshots (Stages 01–06), inspect visually side-by-side against `example/demo_1..4.mp4`, run headless gameplay tests (`test_core_basics.gd`, `test_frame_by_frame_gameplay.gd`), and iterate until every stage meets AAA quality!
