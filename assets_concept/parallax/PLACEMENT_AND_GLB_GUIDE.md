# 5-Layer 3D Parallax Asset Pack — Single Folder Placement & GLB Guide

All parallax concept PNGs live in this single folder (`assets_concept/parallax/`), and every `.glb` target below is **already auto-wired** in Stage 01 (`stage_runner.gd` & `graybox_stage_factory.gd`).

**Recommended Hyper3D Rodin Settings:**
- `tier = "Gen-2.5-Extreme-Low"` | `mesh_mode = "Quad"` | `quality_override = 10000` | `geometry_file_format = "glb"`
- Target GLB folder: `chotu-gully/assets/parallax/`
- After dropping `.glb` files: run `godot --headless --path chotu-gully --import --quit`

---

## Live in `chotu-gully/assets/parallax/` Right Now (16 GLBs Active in Stage 01!)

| Concept PNG | Live GLB in Godot | Layer & Stage 01 Placement |
|---|---|---|
| `px_fg_corrugated_eave_drip_34.png` | `px_fg_corrugated_eave_drip_34.glb` | Layer 0 (`Z = +3.25`): Top lens dripping awning eaves in Stage 01 |
| `px_fg_tea_kettle_crate_cluster_34.png` | `px_fg_tea_kettle_crate_cluster_34.glb` | Layer 0 (`Z = +3.12`): Bottom corner silhouettes (rotated `±74°`) |
| `px_fg_bicycle_wheel_scrap_34.png` | `px_fg_bicycle_wheel_scrap_34.glb` | Layer 0 (`Z = +3.18`): Bottom corner spoked wheel scrap (rotated `±78°`) |
| `px_fg_hanging_lantern_hook_34.png` | `px_fg_hanging_lantern_hook_34.glb` | Layer 0 (`Z = +3.18`): Swinging iron wall hook & hurricane lantern (`±88°`) |
| `px_mughal_cusped_archway_34.png` | `px_mughal_cusped_archway_34.glb` | Layer 2 (`Z = -2.95`): Monumental receding Z-alley portals (`demo_1/2`) |
| `px_crumbling_plaster_brick_panel_34.png` | `px_crumbling_plaster_brick_panel_34.glb` | Layer 2 (`Z = -3.15`): Peeling lime-plaster & lakhori brick alley walls |
| `px_recessed_wooden_haveli_door_34.png` | `px_recessed_wooden_haveli_door_34.glb` | Layer 2 (`Z = -2.77`): Recessed carved teak double-door alcoves |
| `px_haveli_jharokha_facade_34.png` | `px_haveli_jharokha_facade_34.glb` | Layer 3 (`Z = -10.2`): Hero Courtyard A & Finale glowing Havelis with god-rays |
| `px_mid_bazaar_stall_row_34.png` | `px_mid_bazaar_stall_row_34.glb` | Layer 3 (`Z = -10.8`): Giant Colossus courtyard flanking bazaar rows |
| `px_mid_courtyard_peepal_tree_34.png` | `px_mid_courtyard_peepal_tree_34.glb` | Layer 3 (`Z = -11.4`): Wind-swaying gnarled courtyard Peepal trees |
| `px_mid_colonial_streetlamp_34.png` | `px_mid_colonial_streetlamp_34.glb` | Layer 3 (`Z = -8.2`): Rotated `±90°` cast-iron lamps pooling amber light |
| `px_old_delhi_cycle_rickshaw_34.png` | `px_old_delhi_cycle_rickshaw_34.glb` | Layer 1/3: Spawn brick-wall rickshaw (`demo_2`) & courtyard parked rickshaws |
| `px_far_jama_masjid_dome_34.png` | `px_far_jama_masjid_dome_34.glb` | Layer 4 (`Z = -30.0`): Far skyline Mughal onion dome & minaret landmarks |
| `px_far_tenement_block_cluster_34.png` | `px_far_tenement_block_cluster_34.glb` | Layer 4 (`Z = -21.0`): Crooked 4-story Old Delhi tenements with lit windows |
| `px_old_delhi_clocktower_34.png` | `px_old_delhi_clocktower_34.glb` | Layer 4 (`Z = -29.0`): Glowing Ghanta Ghar centered behind Colossus (`demo_4`) |
| `px_old_delhi_rooftop_kit_34.png` | `px_old_delhi_rooftop_kit_34.glb` | Layer 4 (`Z = -22.5`): Layered Old Delhi rooftop skyline silhouettes |

---

## Brand-New PNGs Ready to Convert to `.glb` Right Now (6 New Stage 01 Assets!)

| # | Concept PNG (Ready in `assets_concept/parallax/`) | Target GLB Path | Stage 01 Auto-Wired Slot |
|---|---|---|---|
| 9 | `px_alley_drain_pipe_cluster_34.png` | `chotu-gully/assets/parallax/px_alley_drain_pipe_cluster_34.glb` | Layer 2 (`Z = -2.67`): Vertical rusted rain downspouts flanking Stage 01 walls & arches (`demo_1`) |
| 10 | `px_hanging_monsoon_laundry_line_34.png` | `chotu-gully/assets/parallax/px_hanging_monsoon_laundry_line_34.glb` | Layer 2 (`Z = -2.40`): Overhead wind-swaying wet kurtas & cloths across Stage 01 alleys |
| 11 | `px_mossy_stone_corbel_ledge_34.png` | `chotu-gully/assets/parallax/px_mossy_stone_corbel_ledge_34.glb` | Layer 2 (`Z = -2.72`): Carved mossy sandstone upper cornices along Stage 01 brick walls |
| 12 | `px_corner_shrine_niche_34.png` | `chotu-gully/assets/parallax/px_corner_shrine_niche_34.glb` | Layer 2 (`Z = -2.69`): Warm glowing wall diya niche beside Stage 01 Z-alley entrances |
| 16 | `px_mid_handcart_thela_34.png` | `chotu-gully/assets/parallax/px_mid_handcart_thela_34.glb` | Layer 3 (`Z = -7.6`): Wooden 4-wheeled vendor handcart parked in Stage 01 open courtyards |
| 17 | `px_mid_arched_bridge_walkway_34.png` | `chotu-gully/assets/parallax/px_mid_arched_bridge_walkway_34.glb` | Layer 3 (`Z = -13.5`): Overhead brick sky-bridge spanning between midground Havelis (`demo_1`) |

---

## Final 4 Parallax PNGs Remaining (Reply "Last 4" Anytime!)

- **#4 `px_fg_wrought_iron_balcony_rail_34.png`** — Layer 0 (`Z = +3.16`): Foreground wrought-iron balcony railing silhouette.
- **#19 `px_far_rooftop_water_tank_tower_34.png`** — Layer 4 (`Z = -22.5`): Elevated rooftop steel truss water tank.
- **#21 `px_far_broken_minaret_ruin_34.png`** — Layer 4 (`Z = -29.8`): Heritage brick watchtower ruin anchor.
- **#22 `px_far_telegraph_pylon_wire_34.png`** — Layer 4 (`Z = -22.0`): Rusted lattice power mast & sky wires.
