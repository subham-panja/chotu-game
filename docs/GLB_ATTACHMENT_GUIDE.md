# GLB Model & Animation Attachment Guide — Chotu Mobile (Godot 4.7+)

This graybox codebase is engineered so that **every character, enemy, and stage prop** can be upgraded from graybox primitives to textured `.glb` assets with skeletal animations **without rewriting movement, AI, or level logic**.

---

## 1. Where to Drop Your `.glb` Assets

Place imported `.glb` models under:
- `res://game/assets/models/characters/chotu.glb`
- `res://game/assets/models/enemies/dog_stalker.glb`, `crow_sentry.glb`, `rat_swarm.glb`, `giant_colossus.glb`, `alley_cat.glb`, `rooftop_bandar.glb`, `pigeon.glb`
- `res://game/assets/models/props/<slot_name>.glb` (matching every `metadata/glb_slot` tag created in `GrayboxStageFactory`)

Place audio `.wav` / `.ogg` files under:
- `res://game/assets/audio/sfx/<sfx_id>.wav` (matching keys in `GullyAudioManager.SFX_CATALOG`)
- `res://game/assets/audio/music/stem_01_tanpura_drone.ogg` ... `stem_04_chase_percussion.ogg`
*(Until files are dropped in, `GullyAudioManager` automatically plays clean procedural WAV fallback tones so every trigger is immediately audible during graybox testing.)*

---

## 2. Automatic `ModelMount` & `AnimationPlayer` Contract

Every entity prefab (`chotu.tscn`, `dog_stalker.tscn`, `crow_sentry.tscn`, `rat_swarm.tscn`, `giant_colossus.tscn`) contains two sibling nodes:
- `GrayboxVisuals` — temporary colored primitives (auto-hidden the instant a `.glb` is mounted)
- `ModelMount` — `Node3D` anchor with `metadata/glb_slot`

### Runtime / Editor Attachment in `ChotuController25D`
Call `chotu.attach_glb_model(preload("res://game/assets/models/characters/chotu.glb"))` or drop the `.glb` as a child of `ModelMount` in the Godot editor. The controller automatically locates the embedded `AnimationPlayer` and plays these standard clip names (gracefully falling back if a clip name is absent):

| State | Expected Animation Clip | Loop |
| :--- | :--- | :--- |
| Idle | `idle` | Yes |
| Walk | `walk` | Yes |
| Sprint | `sprint` | Yes |
| Crouch Idle | `crouch_idle` | Yes |
| Crouch Crawl | `crawl` | Yes |
| Jump / Airborne | `jump` / `fall` | No / Yes |
| Ledge Hoist | `ledge_hoist` | No |
| Push / Pull Crate | `push` / `pull` | Yes |
| Cable / Pipe Climb | `climb` | Yes |
| Death | `death` | No |

### Enemy Animation Clips (`DogStalker`, `CrowSentry`, `RatSwarm`, `GiantBrain`)
- **DogStalker**: `sleep`, `idle_alert`, `walk_investigate`, `stalk`, `chase_run`, `lunge_bite`
- **CrowSentry**: `perch_idle`, `alert_caw`, `swoop_dive`
- **RatSwarm**: `scurry_loop`, `flee_scatter`
- **GiantBrain**: `idle_sweep`, `alert_spot`, `slam_grab`

### Next Phase Workflow
Once you generate `.glb` files from `assets_concept/*.png` and push them with your `.wav`/`.ogg` audio files to `chotu-mobile`, we can run a single pass to wire every `ModelMount`, bind `AnimationTree` blend states, and apply `chotu_moonlight_rim.gdshader` to the imported character materials.
