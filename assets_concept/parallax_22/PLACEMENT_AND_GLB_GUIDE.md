# 5-Layer 3D Parallax Asset Pack — Placement & GLB Conversion Guide (22 Assets)

All 22 parallax asset paths below are **already auto-wired** in `chotu-gully/game/scripts/graybox_stage_factory.gd` (with rich atmospheric fallbacks active immediately). As soon as you convert each image to `.glb` and drop it into `chotu-gully/assets/parallax/`, Godot automatically loads the high-detail 3D mesh in its exact 5-layer parallax slot!

**Recommended Hyper3D Rodin Settings:**
- `tier = "Gen-2.5-Extreme-Low"` | `mesh_mode = "Quad"` | `quality_override = 10000` | `geometry_file_format = "glb"`
- Target folder: `chotu-gully/assets/parallax/`
- After dropping new `.glb` files: run `godot --headless --path chotu-gully --import --quit`

---

## Batch 1 — Generated Concept Renders Ready in This Folder (`assets_concept/parallax_22/`)

| # | Concept Image (Ready Now) | Target GLB Path | Layer & Z-Depth | Auto-Wired Placement |
|---|---|---|---|---|
| 1 | `px_fg_corrugated_eave_drip_34.jpg` | `chotu-gully/assets/parallax/px_fg_corrugated_eave_drip_34.glb` | Layer 0 (`Z = +2.85`) | Top lens frame in Stages 01–04 with live animated monsoon water drips (`add_foreground_parallax_framing`) |
| 2 | `px_fg_tea_kettle_crate_cluster_34.jpg` | `chotu-gully/assets/parallax/px_fg_tea_kettle_crate_cluster_34.glb` | Layer 0 (`Z = +2.45`) | Bottom foreground silhouettes in Stage 03 & Stage 04 Chai/Halwai lanes (`demo_4` framing) |
| 6 | `px_mughal_cusped_archway_34.jpg` | `chotu-gully/assets/parallax/px_mughal_cusped_archway_34.glb` | Layer 2 (`Z = -3.15`) | Entrance portals to deep receding Z-axis cross-alleys in Stages 01–05 (`add_z_axis_side_alley`) |
| 7 | `px_crumbling_plaster_brick_panel_34.jpg` | `chotu-gully/assets/parallax/px_crumbling_plaster_brick_panel_34.glb` | Layer 2 (`Z = -3.15`) | Alternates with red lakhori brick wall tiles across Stages 01–02 (`add_tiled_lakhori_walls`) |
| 13 | `px_mid_bazaar_stall_row_34.jpg` | `chotu-gully/assets/parallax/px_mid_bazaar_stall_row_34.glb` | Layer 3 (`Z = -10.5`) | Shuttered midground courtyard bazaar rows behind open parapets in Stages 01–04 (`add_distant_old_delhi_skyline`) |
| 18 | `px_far_jama_masjid_dome_34.jpg` | `chotu-gully/assets/parallax/px_far_jama_masjid_dome_34.glb` | Layer 4 (`Z = -26.0`) | Far monsoon skyline Mughal dome & minaret landmarks (`add_distant_old_delhi_skyline`) |

---

## Remaining 16 Assets (Already Auto-Wired in Code — Say "Generate Next 6" for Batch 2–4 Renders!)

### Layer 0 — Foreground Lens Framing (`Z = +2.2 .. +3.6`)
- **#3 `px_fg_bicycle_wheel_scrap_34.glb`** (`Z = +2.55`): Stage 01 & 02 lower foreground lens silhouette.
- **#4 `px_fg_wrought_iron_balcony_rail_34.glb`** (`Z = +2.90`): Stages 05–07 upper foreground framing.
- **#5 `px_fg_hanging_lantern_hook_34.glb`** (`Z = +2.45`, animated wind sway): Top/side foreground hanging storm lantern in alley transitions.

### Layer 2 — Near Alley Walls & Receding Z-Corridors (`Z = -2.4 .. -7.5`)
- **#8 `px_recessed_wooden_haveli_door_34.glb`** (`Z = -3.05`): Recessed teak double-door alcoves breaking flat wall runs in Stages 01–05.
- **#9 `px_alley_drain_pipe_cluster_34.glb`** (`Z = -2.85`): Vertical rusted cast-iron rainwater downspouts along brick walls.
- **#10 `px_hanging_monsoon_laundry_line_34.glb`** (`Z = -2.60`, animated wind sway): Overhead damp cloth lines spanning alley walls.
- **#11 `px_mossy_stone_corbel_ledge_34.glb`** (`Z = -2.75`): Carved sandstone wall ledges & bird perches.
- **#12 `px_corner_shrine_niche_34.glb`** (`Z = -2.95`): Recessed wall diya niche with warm amber accent light beside Z-alleys.

### Layer 3 — Midground Courtyard & Giant Patrol Vista (`Z = -8.5 .. -16.5`)
- **#14 `px_mid_courtyard_peepal_tree_34.glb`** (`Z = -11.5`, animated wind sway): Gnarled courtyard peepal tree silhouette between havelis.
- **#15 `px_mid_colonial_streetlamp_34.glb`** (`Z = -9.2`): Midground cast-iron streetlamp casting warm amber pools across courtyard cobbles.
- **#16 `px_mid_handcart_thela_34.glb`** (`Z = -9.8`): Four-wheeled wooden street vendor handcart parked in midground courtyards.
- **#17 `px_mid_arched_bridge_walkway_34.glb`** (`Z = -13.5`): Overhead brick sky-bridge spanning between midground havelis.

### Layer 4 — Far Skyline & Atmospheric Silhouettes (`Z = -20.0 .. -48.0`)
- **#19 `px_far_rooftop_water_tank_tower_34.glb`** (`Z = -22.5`): Elevated rooftop steel truss water tank silhouettes.
- **#20 `px_far_tenement_block_cluster_34.glb`** (`Z = -24.0`): Narrow crooked Old Delhi 4-story tenement facades with tiny warm window slits.
- **#21 `px_far_broken_minaret_ruin_34.glb`** (`Z = -28.0`): Heritage brick watchtower ruin anchor for late stages.
- **#22 `px_far_telegraph_pylon_wire_34.glb`** (`Z = -21.0`): Rusted lattice power mast & sagging sky wires.

---

## Already Imported & Live in `chotu-gully/assets/` (Verified Dimensions)
- `chotu-gully/assets/parallax/px_haveli_jharokha_facade_34.glb` — Layer 3 Midground (`Z = -10.8..-13.2`)
- `chotu-gully/assets/parallax/px_old_delhi_clocktower_34.glb` — Layer 4 Far Landmark (`Z = -31.5`, `target_height = 24.5m`)
- `chotu-gully/assets/parallax/px_old_delhi_cycle_rickshaw_34.glb` — Layer 3 Courtyard Road (`Z = -7.6..-9.8`, rotated ±90° side-on)
- `chotu-gully/assets/parallax/px_old_delhi_rooftop_kit_34.glb` — Layer 4 Far Rooftops (`Z = -20.5..-27.0`)
- `chotu-gully/assets/stage02/s02_heavy_ghee_tin_34.glb` — Stage 02 Heavy Carryable & Throwable Prop
- `chotu-gully/assets/stage04/s04_halwai_kadhai_hearth_34.glb` — Stage 04 Grounded Sizzling Kadhai Hearths (`box_size = 2.35 x 2.55 x 2.65`, rim flush at counter height)
