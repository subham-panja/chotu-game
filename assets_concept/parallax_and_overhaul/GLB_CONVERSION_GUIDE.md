# Old Delhi Parallax & Gameplay Overhaul — Concept Art to GLB Guide

These 6 studio concept images were generated specifically for Tripo3D / Meshy image-to-3D `.glb` conversion to elevate background parallax depth and grounded setpieces across Stages 01–04.

Every asset path below is **already wired** in `chotu-gully/game/scripts/graybox_stage_factory.gd` with seamless automatic loading: as soon as you drop any converted `.glb` into the target path below, the game will automatically swap it in!

| Concept Image | Target GLB Path in `chotu-gully/` | Where It Appears |
|---|---|---|
| `old_delhi_clocktower_landmark.jpg` | `chotu-gully/assets/parallax/px_old_delhi_clocktower_34.glb` | Far `-Z` skyline landmark in Stages 01–04 (especially Stage 03 Ghanta Ghar vista) |
| `haveli_jharokha_parallax_facade.jpg` | `chotu-gully/assets/parallax/px_haveli_jharokha_facade_34.glb` | Midground `-Z` open courtyard vistas in Stages 01–04 |
| `old_delhi_cycle_rickshaw.jpg` | `chotu-gully/assets/parallax/px_old_delhi_cycle_rickshaw_34.glb` | Stage 01 & Stage 02 street dressing & midground courtyard silhouettes |
| `halwai_grounded_kadhai_hearth.jpg` | `chotu-gully/assets/stage04/s04_halwai_kadhai_hearth_34.glb` | Redesigned grounded Stage 04 Halwai lane sizzling hearth hazards |
| `heavy_ghee_tin_canister.jpg` | `chotu-gully/assets/stage02/s02_heavy_ghee_tin_34.glb` | Stage 02 heavy two-handed throwable tin canister prop |
| `old_delhi_rooftop_skyline_kit.jpg` | `chotu-gully/assets/parallax/px_old_delhi_rooftop_kit_34.glb` | Deep `-Z` monsoon rooftop silhouettes across all chapters |

## Recommended Conversion Settings (Tripo3D / Meshy)
- **Format**: `.glb` (single mesh with embedded PBR base color / roughness / normal maps).
- **Polycount**: `15,000–25,000` triangles for hero props (`heavy_ghee_tin_canister`, `halwai_grounded_kadhai_hearth`, `old_delhi_cycle_rickshaw`); `10,000–18,000` triangles for midground/far parallax buildings.
- **Orientation**: Front facing `+Z`, upright `+Y`, centered around origin.
