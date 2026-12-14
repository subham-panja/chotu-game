# 5-Layer 3D Parallax Asset Pack — Single Folder Placement & GLB Guide

All parallax concept PNGs live in this single folder (`assets_concept/parallax/`), and every target `.glb` path below is **already auto-wired** in `chotu-gully/game/scripts/graybox_stage_factory.gd` (with grounded fallbacks active until each `.glb` is dropped in).

**Recommended Hyper3D Rodin Settings:**
- `tier = "Gen-2.5-Extreme-Low"` | `mesh_mode = "Quad"` | `quality_override = 10000` | `geometry_file_format = "glb"`
- Target GLB folder: `chotu-gully/assets/parallax/`
- After dropping `.glb` files: run `godot --headless --path chotu-gully --import --quit`

---

## Ready Now in `assets_concept/parallax/` — 16 PNG Files

### Already Converted & Live as `.glb` (4 Assets)
| Concept PNG | Live GLB Path | Layer & Z-Depth | Placement |
|---|---|---|---|
| `px_haveli_jharokha_facade_34.png` | `chotu-gully/assets/parallax/px_haveli_jharokha_facade_34.glb` | Layer 3 (`Z = -10.8..-13.2`) | Midground multi-story Havelis with glowing amber window light shafts |
| `px_old_delhi_cycle_rickshaw_34.png` | `chotu-gully/assets/parallax/px_old_delhi_cycle_rickshaw_34.glb` | Layer 3 (`Z = -7.6..-9.8`) | Parked side-on (`±90°`) in midground courtyard roads |
| `px_old_delhi_clocktower_34.png` | `chotu-gully/assets/parallax/px_old_delhi_clocktower_34.glb` | Layer 4 (`Z = -31.5`) | Far skyline Ghanta Ghar landmark (`24.5m` tall) |
| `px_old_delhi_rooftop_kit_34.png` | `chotu-gully/assets/parallax/px_old_delhi_rooftop_kit_34.glb` | Layer 4 (`Z = -20.5..-27.0`) | Far Old Delhi layered rooftop silhouettes |

### Ready to Convert to `.glb` (12 of 22 New Parallax Assets)
| # | Concept PNG (Ready Now) | Target GLB Path | Layer & Z-Depth | Auto-Wired Placement |
|---|---|---|---|---|
| 1 | `px_fg_corrugated_eave_drip_34.png` | `chotu-gully/assets/parallax/px_fg_corrugated_eave_drip_34.glb` | Layer 0 (`Z = +2.85`) | Top foreground lens frame in Stages 01–04 with live rain drips |
| 2 | `px_fg_tea_kettle_crate_cluster_34.png` | `chotu-gully/assets/parallax/px_fg_tea_kettle_crate_cluster_34.glb` | Layer 0 (`Z = +2.45`) | Bottom foreground silhouettes in Stage 03 & 04 lanes |
| 3 | `px_fg_bicycle_wheel_scrap_34.png` | `chotu-gully/assets/parallax/px_fg_bicycle_wheel_scrap_34.glb` | Layer 0 (`Z = +2.55`) | Lower corner foreground silhouettes in Stages 01 & 02 |
| 5 | `px_fg_hanging_lantern_hook_34.png` | `chotu-gully/assets/parallax/px_fg_hanging_lantern_hook_34.glb` | Layer 0 (`Z = +2.45`) | Top/side foreground hanging storm lantern with wind sway |
| 6 | `px_mughal_cusped_archway_34.png` | `chotu-gully/assets/parallax/px_mughal_cusped_archway_34.glb` | Layer 2 (`Z = -3.15`) | Entrance portals to receding Z-axis cross-alleys in Stages 01–05 |
| 7 | `px_crumbling_plaster_brick_panel_34.png` | `chotu-gully/assets/parallax/px_crumbling_plaster_brick_panel_34.glb` | Layer 2 (`Z = -3.15`) | Alternates with red lakhori brick walls in Stages 01–02 |
| 8 | `px_recessed_wooden_haveli_door_34.png` | `chotu-gully/assets/parallax/px_recessed_wooden_haveli_door_34.glb` | Layer 2 (`Z = -3.05`) | Recessed carved teak double-door alcoves breaking flat wall runs |
| 13 | `px_mid_bazaar_stall_row_34.png` | `chotu-gully/assets/parallax/px_mid_bazaar_stall_row_34.glb` | Layer 3 (`Z = -10.5`) | Shuttered midground bazaar rows behind open parapets |
| 14 | `px_mid_courtyard_peepal_tree_34.png` | `chotu-gully/assets/parallax/px_mid_courtyard_peepal_tree_34.glb` | Layer 3 (`Z = -11.5`) | Gnarled courtyard peepal tree with monsoon wind sway |
| 15 | `px_mid_colonial_streetlamp_34.png` | `chotu-gully/assets/parallax/px_mid_colonial_streetlamp_34.glb` | Layer 3 (`Z = -9.2`) | Midground cast-iron streetlamp with warm amber glow |
| 18 | `px_far_jama_masjid_dome_34.png` | `chotu-gully/assets/parallax/px_far_jama_masjid_dome_34.glb` | Layer 4 (`Z = -26.0`) | Far monsoon skyline Mughal dome & minaret landmark |
| 20 | `px_far_tenement_block_cluster_34.png` | `chotu-gully/assets/parallax/px_far_tenement_block_cluster_34.glb` | Layer 4 (`Z = -24.0`) | Far crooked 4-story Old Delhi tenement silhouettes with lit windows |

---

## Remaining 10 Parallax PNGs (Already Auto-Wired — Reply "Next 6" to Continue!)

- **#4 `px_fg_wrought_iron_balcony_rail_34.png`** — Layer 0 (`Z = +2.90`): Stages 05–07 foreground balcony railing.
- **#9 `px_alley_drain_pipe_cluster_34.png`** — Layer 2 (`Z = -2.85`): Vertical rusted cast-iron rainwater downspouts.
- **#10 `px_hanging_monsoon_laundry_line_34.png`** — Layer 2 (`Z = -2.60`): Overhead wind-swaying damp cloth lines.
- **#11 `px_mossy_stone_corbel_ledge_34.png`** — Layer 2 (`Z = -2.75`): Carved sandstone wall ledges & bird perches.
- **#12 `px_corner_shrine_niche_34.png`** — Layer 2 (`Z = -2.95`): Recessed brick wall diya shrine niche.
- **#16 `px_mid_handcart_thela_34.png`** — Layer 3 (`Z = -9.8`): Midground four-wheeled wooden vendor handcart.
- **#17 `px_mid_arched_bridge_walkway_34.png`** — Layer 3 (`Z = -13.5`): Overhead brick sky-bridge between havelis.
- **#19 `px_far_rooftop_water_tank_tower_34.png`** — Layer 4 (`Z = -22.5`): Elevated rooftop steel truss water tank.
- **#21 `px_far_broken_minaret_ruin_34.png`** — Layer 4 (`Z = -28.0`): Heritage brick watchtower ruin anchor.
- **#22 `px_far_telegraph_pylon_wire_34.png`** — Layer 4 (`Z = -21.0`): Rusted lattice power mast & sky wires.
