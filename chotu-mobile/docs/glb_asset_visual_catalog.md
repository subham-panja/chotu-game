# CHOTU — Visual GLB Asset Inspection Catalog (All 31 `.glb` Assets)

Every `.glb` model in `chotu-mobile/assets/` was opened and visually rendered from **Front (`+Z`)**, **3/4 Perspective**, and **Right Side (`+X`)** using the standalone WebGL2 inspector at `chotu-mobile/tools/glb_opener.html` (launch locally with `python3 -m http.server` inside `chotu-mobile/` and open `http://localhost:8000/tools/glb_opener.html`).

> **Material Note (All 31 GLBs):** Every `.glb` file embeds a shaded PNG texture on `material.emissiveTexture` with `pbrMetallicRoughness.baseColorFactor = [0, 0, 0, 1]`. `GlbAssetLoader` promotes `emissive_texture` to `albedo_texture` cleanly at runtime so directional moonlight, shadows, and warm lantern lighting shade them properly in Godot 4.

---

## 1. Playable Character (1 GLB)

| Asset | Native Bounds (`X × Y × Z`) | True Front Axis | Godot Yaw Rule & Placement |
| :--- | :--- | :--- | :--- |
| `assets/characters/chotu_front.glb` | `0.86 × 1.81 × 0.89` | **`+Z`** (feet grounded at `minY`) | `+90°` faces `+X` (right), `-90°` faces `-X` (left). Mounted at `0.66m` height in `ChotuController25D`. |

---

## 2. Enemies & Wildlife (10 GLBs)

All 10 enemy GLBs share an identical convention: **front faces `+Z`**, feet/paws/wings grounded cleanly at `minY`.

| Asset | Native Bounds (`X × Y × Z`) | True Front Axis | Visual Notes & Placement |
| :--- | :--- | :--- | :--- |
| `assets/enemies/alley_cat_front.glb` | `0.73 × 1.50 × 1.71` | **`+Z`** | Hunched prowling alley cat, tail curving right. Grounded on paan roof & yard parapet ledges. |
| `assets/enemies/chai_stall_giant_front.glb` | `0.85 × 1.81 × 0.85` | **`+Z`** | Aproned giant holding heavy ladle/pot. Towers behind Stage 03 parapet. |
| `assets/enemies/crow_sentry_front.glb` | `0.84 × 1.38 × 1.78` | **`+Z`** | Perched black crow facing forward. Seated on wall brackets (`CrowPerchBracket_*`). |
| `assets/enemies/dog_stalker_front.glb` | `0.78 × 1.54 × 1.81` | **`+Z`** | Lean feral street hound with lowered snout. Sleeps under `DogShelterAwning` (`Z = -0.92`) and patrols Stage 02 yard. |
| `assets/enemies/drain_swarm_front.glb` | `1.39 × 0.72 × 1.77` | **`+Z`** | Low crawling drain vermin cluster. Used in Stage 08 storm nala. |
| `assets/enemies/giant_colossus_front.glb` | `0.94 × 1.82 × 0.74` | **`+Z`** | Looming tattered monsoon colossus with lantern glow. Stalks behind open courtyard parapets (`10.4–10.6m`). |
| `assets/enemies/giant_sweeper_front.glb` | `0.92 × 1.81 × 0.73` | **`+Z`** | Giant sweeper clutching long jhadu broom. |
| `assets/enemies/pigeon_flock_front.glb` | `0.97 × 1.44 × 1.76` | **`+Z`** | Standing blue-grey Delhi pigeon (single bird, instanced per flock member). |
| `assets/enemies/rat_swarm_front.glb` | `0.98 × 0.72 × 1.80` | **`+Z`** | Single low street rat (instanced into writhing swarm members). |
| `assets/enemies/rooftop_bandar_front.glb` | `0.97 × 1.54 × 1.76` | **`+Z`** | Crouched rhesus macaque with long curled tail. Perched on Haveli chhajja ledge & Stage 07 rooftop. |

---

## 3. Stage 01 — The Monsoon Alleyway (10 GLBs)

| Asset | Native Bounds (`X × Y × Z`) | True Front Axis | Visual Inspection Findings & Exact Placement |
| :--- | :--- | :--- | :--- |
| `s01_wet_cobble_gutter_slab_34.glb` | `1.88 × 0.40 × 1.88` | Curbs on `±Z`, channel along `X` | Wet slate cobblestone slab with recessed stone gutter. Tiled at `yaw = 0°` with **no** water sheet painted over it (`roughness = 0.44`). |
| `s01_lakhori_brick_wall_34.glb` | `1.65 × 1.79 × 0.86` | **`+Z`** | Peeling lime plaster over Lakhori bricks. Tiled along rear wall at `yaw = 0°`. |
| `s01_haveli_beacon_window_34.glb` | `1.41 × 1.82 × 0.56` | **`+Z`** | Ornate arched glowing amber haveli window. Framed in distant skyline vista (`yaw = 0° / -10°`). |
| `s01_shuttered_paan_stall_34.glb` | `1.74 × 1.82 × 1.60` | **`+Z`** | Closed teal shop shutters with corrugated awning overhanging `+Z`. Placed flush against rear wall (`Z = -2.30, yaw = 0°`). |
| `s01_jute_sacks_34.glb` | `1.76 × 1.52 × 1.78` | Omnidirectional | Stacked burlap grain sacks. Tucked cleanly against rear wall (`Z = -2.18`). |
| `s01_rat_drain_archway_34.glb` | `1.23 × 1.67 × 1.87` | **`+Z`** (sides `±X` are flat gray tunnel walls!) | **Fixed from `yaw = 90°` -> `0°` (`Z = -2.35`, `H = 3.90m`)** so the ornate carved brick drain archway faces the camera instead of a plain gray side wall. |
| `s01_rusted_storm_grate_34.glb` | `1.76 × 1.72 × 0.53` | **`+Z`** | Upright arched stone grate with vertical rusted bars. Used at alley ends (`yaw = 90°`) and flush on rear wall above `GutterGap_01` (`yaw = 0°, Z = -2.30`). |
| `s01_mossy_stone_steps_34.glb` | `1.82 × 1.11 × 1.67` | Ascends `+Z -> -Z` | **`yaw = -90°`** aligns bottom step to `-X` and top landing to `+X` (climbs left-to-right cleanly over `MossyStepsRamp`). |
| `s01_fallen_teal_shutter_34.glb` | `1.78 × 1.40 × 1.05` | Slanted `+Z` low -> `-Z` high | Solid brick supports on `±X`. Mounted elevated at `clearance_y = 0.54m` with brick piers so Chotu crawls visibly underneath. |
| `s01_extinguished_clay_diya_clue_34.glb` | `1.12 × 1.03 × 1.87` | Long axis along `Z` | **Already includes its own dark stone plinth + saffron cloth + clay diya!** Removed redundant gray `DiyaShrinePlinth`; grounded directly at `Y = 0.0, H = 0.62m, yaw = 78°`. |

---

## 4. Stage 02 — Auto-Rickshaw Yard & Chai Outskirts (10 GLBs)

| Asset | Native Bounds (`X × Y × Z`) | True Front Axis | Visual Inspection Findings & Exact Placement |
| :--- | :--- | :--- | :--- |
| `s02_delhi_auto_rickshaw_34.glb` | `0.86 × 1.21 × 1.78` | **`+Z`** (windshield/headlight) | **`yaw = 90°`** points headlight along `+X` (right) with grounded tires and `0.55m` chassis crawlspace. |
| `s02_tilted_rickshaw_shell_34.glb` | `0.98 × 1.31 × 1.88` | **`-Z`** (crushed cab at `-Z`) | **Fixed to `yaw = -90°`** so the crushed cab aligns forward along `+X` with full wrecked profile facing camera. |
| `s02_corrugated_dog_awning_34.glb` | `1.64 × 1.72 × 1.83` | **`+Z`** (open front, tire on roof) | Placed flush against rear wall (`Z = -2.18, yaw = 0°`) with roof-only collider so `DogStalker_02` sleeps underneath cleanly. |
| `s02_delhi_electric_meter_box_34.glb` | `0.75 × 1.82 × 0.65` | **`+Z`** (warning triangle door) | Mounted flush on rear brick wall (`X = 127.0, Z = -2.18, yaw = 0°`) with live sparks & floodlight toggle. |
| `s02_overturned_veg_crate_34.glb` | `1.82 × 1.70 × 1.52` | **`+Z`** (broken hole on `+Z`, solid wood slats on `±X`) | **Fixed from grounded -> propped on low brick piers (`ground_at_floor = false`, `clearance_y = 0.54m`, `H = 1.32m`)** so Chotu visibly crawls underneath instead of clipping through solid side slats. |
| `s02_raddi_push_crate_34.glb` | `1.83 × 1.71 × 1.78` | Omnidirectional | Newspaper-stuffed wooden push crate (`X = 204.0`, `yaw = 0°`). |
| `s02_retaining_wall_ledge_34.glb` | `1.63 × 1.84 × 0.38` | **`+Z`** (brick face + mossy top coping) | Stepped retaining ledges (`KulhadStep_Low` at `1.85m`, `KulhadPlatform_Exit` at `2.90m`, `yaw = 0°`). |
| `s02_scrap_tire_stack_34.glb` | `1.39 × 1.54 × 1.78` | Leaning against `-Z` stone post | Tucked flush against rear wall (`Z = -2.22`) at three yard landmarks. |
| `s02_tin_can_noise_trap_34.glb` | `1.83 × 0.96 × 1.63` | Wide along `X` | Mounted at `X = 138.0, H = 0.46m, yaw = 15°` as acoustic decoy/hazard trap. |
| `s02_wooden_chai_bench_34.glb` | `1.82 × 0.96 × 0.62` | **`+Z`** (seat front, backrest `-Z`) | Grounded open-legged bench (`X = 194.0, yaw = 0°`) with clear `0.54m` underside crawlspace. |
