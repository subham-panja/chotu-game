# GLB Asset Placement Mapper — Chotu Mobile (All 111 Assets)

> **Master Reference for Phase 2 GLB Integration (Godot 4.7+ Forward Mobile · Jolt 3D)**
> Maps **every single one of the 111 concept PNGs** (`assets_concept/<folder>/*.png`) to its exact target `.glb` path inside `chotu-mobile/game/assets/models/`, its Godot `.tscn` scene & `ModelMount` node hook, and its instancing/animation contract.

- **Total Mapped Assets:** 111 across 12 folders
- **Generated Concept PNGs:** 58 / 111 (single-object, pure `#00FF00` chroma-key)
- **Canonical Rule:** Every concept PNG and `.glb` is **strictly ONE single object or creature**. Swarms, flocks, stacked plates, candy jar rows, and debris rafts are **instanced multiple times inside Godot** from that single `.glb`.

---

## 1. Godot `.glb` Folder Layout Quick-Reference

Drop your converted `.glb` files into these exact paths inside `chotu-mobile/`:

```text
chotu-mobile/game/assets/models/
├── characters/          # chotu.glb (Hands-Free protagonist)
├── enemies/             # 10 single-unit enemy & giant GLBs (rat_swarm.glb, pigeon.glb, drain_rat.glb, dog_stalker.glb, ...)
├── act1/stage1/         # Stage 01 core graybox-wired GLBs (wet_cob.glb, lakhori_wall_brick.glb, collapse_pan_gate.glb, ...)
├── act1/stage2/         # Stage 02 core graybox-wired GLBs (rickshaw.glb, push_crate.glb, samovar_kettle.glb, ...)
├── stage01/ .. stage10/ # All remaining per-stage environmental, cover, hazard, and landmark GLBs
```

---

## 2. Single-Object Instancing Rules (Swarms, Flocks & Repeated Props)

Do **not** model multi-creature swarms or multi-item clusters inside a single `.glb`. Export ONE clean mesh per `.glb` and let Godot instance it:

| Asset ID | Single Concept PNG | Single `.glb` File | How Godot Instances It |
| :--- | :--- | :--- | :--- |
| `rat_swarm` | `assets_concept/enemies/rat_swarm_front.png` | `res://game/assets/models/enemies/rat_swarm.glb` | `RatSwarm` node spawns 8–12 individual rat instances with staggered `scurry_loop` offsets |
| `pigeon_flock` | `assets_concept/enemies/pigeon_flock_front.png` | `res://game/assets/models/enemies/pigeon.glb` | `PigeonFlock_05` spawns 5–8 individual pigeons perched along `RafterBeam` |
| `drain_swarm` | `assets_concept/enemies/drain_swarm_front.png` | `res://game/assets/models/enemies/drain_rat.glb` | Stage 08 storm-nala spawner instances 6–10 wet drain rats on floating debris |
| `s04_hanging_spice_sacks` | `assets_concept/stage04/s04_hanging_spice_sacks_34.png` | `res://game/assets/models/stage04/s04_hanging_spice_sacks.glb` | `stage_runner.gd` instances 4x `HangingSpiceSack_00..03` swaying platforms |
| `s04_brass_thali_stack` | `assets_concept/stage04/s04_brass_thali_stack_34.png` | `res://game/assets/models/stage04/s04_brass_thali_stack.glb` | Stacked vertically in Godot on `BrassThaliStack` pushable prop |
| `s04_glass_candy_jars` | `assets_concept/stage04/s04_glass_candy_jars_34.png` | `res://game/assets/models/stage04/s04_glass_candy_jars.glb` | Instanced 2–3x side-by-side along `GlassCandyJarsCover` stealth counter |
| `s08_floating_tea_crate` / `s08_blue_plastic_drum` | `assets_concept/stage08/*.png` | `res://game/assets/models/stage08/*.glb` | Instanced across 9 alternating `FloatingDebris_00..08` bobbing platforms |

---

## 3. Complete 111-Asset Placement Table (Folder by Folder)

### Protagonist (`characters/` — 1 Asset)

| Sec | Asset Name | Concept PNG (`assets_concept/`) | Target Godot `.glb` Path | Target Scene & `ModelMount` Hook | Scale / Instancing / Animation Notes | PNG |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 1.1 | Chotu (Hands-Free Canon) | `characters/chotu_front.png` | `res://game/assets/models/characters/chotu.glb` | `res://game/entities/chotu.tscn -> ModelMount` | Height 1.0u standing / 0.55u crouch; Hands-free; Clips: idle, walk, sprint, crouch_idle, crawl, jump, fall, ledge_hoist, push, pull, climb, death | Ready |

### Enemies & Giants (`enemies/` — 10 Single-Unit Assets)

| Sec | Asset Name | Concept PNG (`assets_concept/`) | Target Godot `.glb` Path | Target Scene & `ModelMount` Hook | Scale / Instancing / Animation Notes | PNG |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 1.2 | Dog Stalker | `enemies/dog_stalker_front.png` | `res://game/assets/models/enemies/dog_stalker.glb` | `res://game/entities/dog_stalker.tscn -> ModelMount (Stages 02, 05, 10, Gym)` | Single actor; Clips: sleep, idle_alert, walk_investigate, stalk, chase_run, lunge_bite | Ready |
| 1.3 | Crow Sentry | `enemies/crow_sentry_front.png` | `res://game/assets/models/enemies/crow_sentry.glb` | `res://game/entities/crow_sentry.tscn -> ModelMount (Stage 06)` | Single actor; Clips: perch_idle, alert_caw, swoop_dive | Ready |
| 1.4 | Sewer Rat (Single Unit — Swarm Instanced) | `enemies/rat_swarm_front.png` | `res://game/assets/models/enemies/rat_swarm.glb` | `res://game/entities/rat_swarm.tscn -> ModelMount (Stage 01, 06)` | SINGLE RAT GLB — instanced 8–12x inside RatSwarm node; Clips: scurry_loop, flee_scatter | Ready |
| 1.5 | Alley Cat | `enemies/alley_cat_front.png` | `res://game/assets/models/enemies/cat.glb` | `stage04_halwai_spice_lane.tscn -> AlleyCat_04/CatVisual/ModelMount (`cat.glb`)` | Single actor perched on spice shelves; Clips: perch_idle, hiss_alert, pounce_leap | Ready |
| 1.6 | Old Delhi Rock Pigeon (Single Unit — Flock Instanced) | `enemies/pigeon_flock_front.png` | `res://game/assets/models/enemies/pigeon.glb` | `stage05_tailor_cloth_gully.tscn -> PigeonFlock_05/ModelMount (`pigeon.glb`)` | SINGLE PIGEON GLB — instanced 5–8x along RafterBeam; Clips: roost_idle, startled_takeoff, flutter_loop | Ready |
| 1.7 | Rooftop Bandar | `enemies/rooftop_bandar_front.png` | `res://game/assets/models/enemies/monkey.glb` | `stage07_bandar_rooftops.tscn -> RooftopBandar_07/BandarVisual/ModelMount (`monkey.glb`)` | Single actor guarding rooftop parapet; Clips: crouch_idle, screech_warn, chase_bound | Ready |
| 1.8 | Storm-Drain Rat (Single Unit — Swarm Instanced) | `enemies/drain_swarm_front.png` | `res://game/assets/models/enemies/drain_rat.glb` | `stage08_flooded_storm_nala.tscn -> RatSwarm (Storm Nala variant)` | SINGLE DRAIN RAT GLB — instanced 6–10x on floating debris; Clips: scurry_loop, swim_paddle, flee_scatter | Ready |
| 1.9 | Chai Stall Giant | `enemies/chai_stall_giant_front.png` | `res://game/assets/models/enemies/chai_stall_giant.glb` | `res://game/entities/giant_colossus.tscn -> ModelMount (Stage 03 `ChaiStallGiant`)` | Foreground/background giant silhouette; Clips: idle_sweep, alert_spot, slam_grab | Ready |
| 1.10 | Giant Sweeper | `enemies/giant_sweeper_front.png` | `res://game/assets/models/enemies/giant_sweeper.glb` | `res://game/entities/giant_colossus.tscn -> ModelMount (Stage 09 `GiantSweeper_09`)` | Broom-sweeping giant silhouette; Clips: idle_sweep, alert_spot, slam_grab | Ready |
| 1.11 | Giant Colossus | `enemies/giant_colossus_front.png` | `res://game/assets/models/enemies/giant_colossus.glb` | `res://game/entities/giant_colossus.tscn -> ModelMount (Stage 10 `GiantColossus_10`)` | Climax courtyard colossus; Clips: idle_sweep, alert_spot, slam_grab | Ready |

### Stage 01 — The Flooded Back-Alley (`stage01/` — 10 Assets)

| Sec | Asset Name | Concept PNG (`assets_concept/`) | Target Godot `.glb` Path | Target Scene & `ModelMount` Hook | Scale / Instancing / Animation Notes | PNG |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 2.1 | Jute Sacks | `stage01/s01_jute_sacks_34.png` | `res://game/assets/models/stage01/s01_jute_sacks.glb` | `res://game/levels/stage01_flooded_alley.tscn -> Props/JuteSacks/ModelMount (`s01_jute_sacks.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 01 scene | Ready |
| 2.2 | Lakhori Brick Wall | `stage01/s01_lakhori_brick_wall_34.png` | `res://game/assets/models/act1/stage1/lakhori_wall_brick.glb` | `stage01_flooded_alley.tscn (all stages) -> LakhoriWall_00..N/ModelMount (`lakhori_wall_brick.glb`)` | Modular 11.6u x 10.0u backdrop wall tiled along Z = -2.6 | Ready |
| 2.3 | Wet Cobble Gutter Slab | `stage01/s01_wet_cobble_gutter_slab_34.png` | `res://game/assets/models/stage01/s01_wet_cobble_gutter_slab.glb` | `res://game/levels/stage01_flooded_alley.tscn -> Props/WetCobbleGutterSlab/ModelMount (`s01_wet_cobble_gutter_slab.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 01 scene | Ready |
| 2.4 | Rusted Storm Grate | `stage01/s01_rusted_storm_grate_34.png` | `res://game/assets/models/stage01/s01_rusted_storm_grate.glb` | `res://game/levels/stage01_flooded_alley.tscn -> Props/RustedStormGrate/ModelMount (`s01_rusted_storm_grate.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 01 scene | Ready |
| 2.5 | Fallen Teal Shutter | `stage01/s01_fallen_teal_shutter_34.png` | `res://game/assets/models/act1/stage1/collapse_pan_gate.glb` | `stage01_flooded_alley.tscn & Gym -> FallenShutter_Gate_Roof/ModelMount (`collapse_pan_gate.glb`)` | Crawlspace roof clearance Y = 0.72u; triggers sfx_s1_shutter_creak_oneshot | Ready |
| 2.6 | Shuttered Paan Stall | `stage01/s01_shuttered_paan_stall_34.png` | `res://game/assets/models/act1/stage1/shuttered_stall.glb` | `stage01_flooded_alley.tscn -> ShutteredPaanStall/ModelMount (`shuttered_stall.glb`)` | Background stall landmark at X = 43.0, Z = -1.9 | Ready |
| 2.7 | Rat Drain Archway | `stage01/s01_rat_drain_archway_34.png` | `res://game/assets/models/act1/stage1/arched_passage.glb` | `stage01_flooded_alley.tscn -> RatDrainArchway/ModelMount (`arched_passage.glb`)` | Archway housing RatSwarm_01 + 7s DrainFlush_01 cycle at X = 68.0 | Ready |
| 2.8 | Extinguished Clay Diya Clue | `stage01/s01_extinguished_clay_diya_clue_34.png` | `res://game/assets/models/stage01/s01_extinguished_clay_diya_clue.glb` | `res://game/levels/stage01_flooded_alley.tscn -> Props/ExtinguishedClayDiyaClue/ModelMount (`s01_extinguished_clay_diya_clue.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 01 scene | Ready |
| 2.9 | Mossy Stone Steps | `stage01/s01_mossy_stone_steps_34.png` | `res://game/assets/models/act1/stage1/stairs.glb` | `stage01_flooded_alley.tscn -> MossyStep_1..3/ModelMount (`stairs.glb`)` | Stepped ascent Y = 0.0 -> 1.2u leading to Stage 01 Exit Portal | Ready |
| 2.10 | Haveli Beacon Window | `stage01/s01_haveli_beacon_window_34.png` | `res://game/assets/models/stage01/s01_haveli_beacon_window.glb` | `res://game/levels/stage01_flooded_alley.tscn -> Props/HaveliBeaconWindow/ModelMount (`s01_haveli_beacon_window.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 01 scene | Ready |

### Stage 02 — The Auto-Rickshaw Yard & Chai Outskirts (`stage02/` — 10 Assets)

| Sec | Asset Name | Concept PNG (`assets_concept/`) | Target Godot `.glb` Path | Target Scene & `ModelMount` Hook | Scale / Instancing / Animation Notes | PNG |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 3.1 | Delhi Auto Rickshaw | `stage02/s02_delhi_auto_rickshaw_34.png` | `res://game/assets/models/act1/stage2/rickshaw.glb` | `stage02_rickshaw_yard.tscn -> DelhiAutoRickshaw_01_Roof/ModelMount (`rickshaw.glb`)` | Crawlspace shelter (0.76u clearance) at CP_02A (X = 118.0) | Ready |
| 3.2 | Tilted Rickshaw Shell | `stage02/s02_tilted_rickshaw_shell_34.png` | `res://game/assets/models/stage02/s02_tilted_rickshaw_shell.glb` | `res://game/levels/stage02_rickshaw_yard.tscn -> Props/TiltedRickshawShell/ModelMount (`s02_tilted_rickshaw_shell.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 02 scene | Ready |
| 3.3 | Raddi Push Crate | `stage02/s02_raddi_push_crate_34.png` | `res://game/assets/models/act1/stage2/push_crate.glb` | `stage02_rickshaw_yard.tscn & Gym -> RaddiCrate_02/ModelMount (`push_crate.glb`)` | Physics push/pull InteractableProp (1.1u cube, mass 12.0) | Ready |
| 3.4 | Overturned Veg Crate | `stage02/s02_overturned_veg_crate_34.png` | `res://game/assets/models/act1/stage2/overturned_crate.glb` | `stage02_rickshaw_yard.tscn -> OverturnedVegCrate_Roof/ModelMount (`overturned_crate.glb`)` | Stealth hidebox past DogStalker_02 at X = 165.0 | Ready |
| 3.5 | Tin Can Noise Trap | `stage02/s02_tin_can_noise_trap_34.png` | `res://game/assets/models/stage02/s02_tin_can_noise_trap.glb` | `res://game/levels/stage02_rickshaw_yard.tscn -> Props/TinCanNoiseTrap/ModelMount (`s02_tin_can_noise_trap.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 02 scene | Ready |
| 3.6 | Corrugated Dog Awning | `stage02/s02_corrugated_dog_awning_34.png` | `res://game/assets/models/stage02/s02_corrugated_dog_awning.glb` | `res://game/levels/stage02_rickshaw_yard.tscn -> Props/CorrugatedDogAwning/ModelMount (`s02_corrugated_dog_awning.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 02 scene | Ready |
| 3.7 | Wooden Chai Bench | `stage02/s02_wooden_chai_bench_34.png` | `res://game/assets/models/act1/stage2/tea_shop_bench.glb` | `stage02_rickshaw_yard.tscn -> WoodenChaiBench_Roof/ModelMount (`tea_shop_bench.glb`)` | Low crawl-under bench at X = 194.0 | Ready |
| 3.8 | Scrap Tire Stack | `stage02/s02_scrap_tire_stack_34.png` | `res://game/assets/models/stage02/s02_scrap_tire_stack.glb` | `res://game/levels/stage02_rickshaw_yard.tscn -> Props/ScrapTireStack/ModelMount (`s02_scrap_tire_stack.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 02 scene | Ready |
| 3.9 | Delhi Electric Meter Box | `stage02/s02_delhi_electric_meter_box_34.png` | `res://game/assets/models/stage02/s02_delhi_electric_meter_box.glb` | `res://game/levels/stage02_rickshaw_yard.tscn -> Props/DelhiElectricMeterBox/ModelMount (`s02_delhi_electric_meter_box.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 02 scene | Ready |
| 3.10 | Retaining Wall Ledge | `stage02/s02_retaining_wall_ledge_34.png` | `res://game/assets/models/stage02/s02_retaining_wall_ledge.glb` | `res://game/levels/stage02_rickshaw_yard.tscn -> Props/RetainingWallLedge/ModelMount (`s02_retaining_wall_ledge.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 02 scene | Ready |

### Stage 03 — The Boiling Chai Bazaar (`stage03/` — 10 Assets)

| Sec | Asset Name | Concept PNG (`assets_concept/`) | Target Godot `.glb` Path | Target Scene & `ModelMount` Hook | Scale / Instancing / Animation Notes | PNG |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 4.1 | Kulhad Step Platforms | `stage03/s03_kulhad_step_platforms_34.png` | `res://game/assets/models/stage03/s03_kulhad_step_platforms.glb` | `res://game/levels/stage03_chai_bazaar.tscn -> Props/KulhadStepPlatforms/ModelMount (`s03_kulhad_step_platforms.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 03 scene | Ready |
| 4.2 | Chai Stall Counter | `stage03/s03_chai_stall_counter_34.png` | `res://game/assets/models/stage03/s03_chai_stall_counter.glb` | `res://game/levels/stage03_chai_bazaar.tscn -> Props/ChaiStallCounter/ModelMount (`s03_chai_stall_counter.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 03 scene | Ready |
| 4.3 | Brass Samovar Boiler | `stage03/s03_brass_samovar_boiler_34.png` | `res://game/assets/models/stage03/s03_brass_samovar_boiler.glb` | `res://game/levels/stage03_chai_bazaar.tscn -> Props/BrassSamovarBoiler/ModelMount (`s03_brass_samovar_boiler.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 03 scene | Ready |
| 4.4 | Red Steam Valve | `stage03/s03_red_steam_valve_34.png` | `res://game/assets/models/stage03/s03_red_steam_valve.glb` | `res://game/levels/stage03_chai_bazaar.tscn -> Props/RedSteamValve/ModelMount (`s03_red_steam_valve.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 03 scene | Ready |
| 4.5 | Cracked Giant Kulhad Alcove | `stage03/s03_cracked_giant_kulhad_alcove_34.png` | `res://game/assets/models/stage03/s03_cracked_giant_kulhad_alcove.glb` | `stage03_chai_bazaar.tscn -> CrackedKulhadAlcove_Roof/ModelMount (`s03_cracked_giant_kulhad_alcove.glb`)` | Crawlspace shelter from ChaiStallGiant searchlight at X = 268.0 | Ready |
| 4.6 | Stacked Steel Tumblers | `stage03/s03_stacked_steel_tumblers_34.png` | `res://game/assets/models/stage03/s03_stacked_steel_tumblers.glb` | `stage03_chai_bazaar.tscn -> StackedSteelTumblers_Roof/ModelMount (`s03_stacked_steel_tumblers.glb`)` | Crawlspace cover at X = 286.0 before CP_03B | Ready |
| 4.7 | Charcoal Angithi Brazier | `stage03/s03_charcoal_angithi_brazier_34.png` | `res://game/assets/models/stage03/s03_charcoal_angithi_brazier.glb` | `res://game/levels/stage03_chai_bazaar.tscn -> Props/CharcoalAngithiBrazier/ModelMount (`s03_charcoal_angithi_brazier.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 03 scene | Ready |
| 4.8 | Aluminum Chai Kettle | `stage03/s03_aluminum_chai_kettle_34.png` | `res://game/assets/models/stage03/s03_aluminum_chai_kettle.glb` | `res://game/levels/stage03_chai_bazaar.tscn -> Props/AluminumChaiKettle/ModelMount (`s03_aluminum_chai_kettle.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 03 scene | Ready |
| 4.9 | Tilted Metal Tea Tray | `stage03/s03_tilted_metal_tea_tray_34.png` | `res://game/assets/models/stage03/s03_tilted_metal_tea_tray.glb` | `res://game/levels/stage03_chai_bazaar.tscn -> Props/TiltedMetalTeaTray/ModelMount (`s03_tilted_metal_tea_tray.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 03 scene | Ready |
| 4.10 | Parle Biscuit Jar Row | `stage03/s03_parle_biscuit_jar_row_34.png` | `res://game/assets/models/stage03/s03_parle_biscuit_jar_row.glb` | `res://game/levels/stage03_chai_bazaar.tscn -> Props/ParleBiscuitJarRow/ModelMount (`s03_parle_biscuit_jar_row.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 03 scene | Ready |

### Stage 04 — The Halwai & Spice Lane (`stage04/` — 10 Assets)

| Sec | Asset Name | Concept PNG (`assets_concept/`) | Target Godot `.glb` Path | Target Scene & `ModelMount` Hook | Scale / Instancing / Animation Notes | PNG |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 5.1 | Hanging Spice Sacks | `stage04/s04_hanging_spice_sacks_34.png` | `res://game/assets/models/stage04/s04_hanging_spice_sacks.glb` | `stage04_halwai_spice_lane.tscn -> HangingSpiceSack_00..03/SackVisual/ModelMount (`s04_hanging_spice_sacks.glb`)` | SINGLE SACK GLB — instanced 4x on SwayingPlatform nodes over SpicePit | Ready |
| 5.2 | Halwai Iron Kadhai | `stage04/s04_halwai_iron_kadhai_34.png` | `res://game/assets/models/stage04/s04_halwai_iron_kadhai.glb` | `stage04_halwai_spice_lane.tscn -> SpicePit/KadhaiHazardProps (`s04_halwai_iron_kadhai.glb`)` | Single kadhai + brick chulha base below swaying sacks; pair with boiling steam VFX | Ready |
| 5.3 | Spice Shelf Unit | `stage04/s04_spice_shelf_unit_34.png` | `res://game/assets/models/stage04/s04_spice_shelf_unit.glb` | `stage04_halwai_spice_lane.tscn -> BackgroundSpiceShelves/ModelMount (`s04_spice_shelf_unit.glb`)` | Modular wall shelf tiled behind AlleyCat_04 perch (Y = 5.4) | Ready |
| 5.4 | Hammered Brass Thali Platter (Single Unit) | `stage04/s04_brass_thali_stack_34.png` | `res://game/assets/models/stage04/s04_brass_thali_stack.glb` | `stage04_halwai_spice_lane.tscn -> BrassThaliStack/ModelMount (`s04_brass_thali_stack.glb`)` | SINGLE THALI GLB — instanced & stacked in Godot on pushable platform at X = 452.0 | Ready |
| 5.5 | Halwai Glass Candy Jar (Single Unit) | `stage04/s04_glass_candy_jars_34.png` | `res://game/assets/models/stage04/s04_glass_candy_jars.glb` | `stage04_halwai_spice_lane.tscn -> GlassCandyJarsCover_Roof/ModelMount (`s04_glass_candy_jars.glb`)` | SINGLE JAR GLB — instanced 2–3x side-by-side for crawlspace cover at X = 430.0 | Ready |
| 5.6 | Open Turmeric Sack | `stage04/s04_open_turmeric_sack_34.png` | `res://game/assets/models/stage04/s04_open_turmeric_sack.glb` | `res://game/levels/stage04_halwai_spice_lane.tscn -> Props/OpenTurmericSack/ModelMount (`s04_open_turmeric_sack.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 04 scene | Ready |
| 5.7 | Brass Weighing Scale | `stage04/s04_brass_weighing_scale_34.png` | `res://game/assets/models/stage04/s04_brass_weighing_scale.glb` | `res://game/levels/stage04_halwai_spice_lane.tscn -> Props/BrassWeighingScale/ModelMount (`s04_brass_weighing_scale.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 04 scene | Ready |
| 5.8 | Halwai Marble Slab | `stage04/s04_halwai_marble_slab_34.png` | `res://game/assets/models/stage04/s04_halwai_marble_slab.glb` | `stage04_halwai_spice_lane.tscn -> SpiceEntryFloor & SpiceLaneMain/ModelMount (`s04_halwai_marble_slab.glb`)` | Modular wet marble counter floor surface | Ready |
| 5.9 | Copper Milk Cauldron | `stage04/s04_copper_milk_cauldron_34.png` | `res://game/assets/models/stage04/s04_copper_milk_cauldron.glb` | `res://game/levels/stage04_halwai_spice_lane.tscn -> Props/CopperMilkCauldron/ModelMount (`s04_copper_milk_cauldron.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 04 scene | Ready |
| 5.10 | Painted Halwai Signboard | `stage04/s04_painted_halwai_signboard_34.png` | `res://game/assets/models/stage04/s04_painted_halwai_signboard.glb` | `res://game/levels/stage04_halwai_spice_lane.tscn -> Props/PaintedHalwaiSignboard/ModelMount (`s04_painted_halwai_signboard.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 04 scene | Ready |

### Stage 05 — The Tailor's Cloth Gully (`stage05/` — 10 Assets)

| Sec | Asset Name | Concept PNG (`assets_concept/`) | Target Godot `.glb` Path | Target Scene & `ModelMount` Hook | Scale / Instancing / Animation Notes | PNG |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 6.1 | Hanging Sari Curtain Panel (Single Unit) | `stage05/s05_hanging_sari_curtains_34.png` | `res://game/assets/models/stage05/s05_hanging_sari_curtains.glb` | `stage05_tailor_cloth_gully.tscn -> HangingSariCover_01_Roof/ModelMount (`s05_hanging_sari_curtains.glb`)` | Cloth stealth cover at X = 494.0 | Ready |
| 6.2 | Cast Iron Sewing Treadle | `stage05/s05_cast_iron_sewing_treadle_34.png` | `res://game/assets/models/stage05/s05_cast_iron_sewing_treadle.glb` | `res://game/levels/stage05_tailor_cloth_gully.tscn -> Props/CastIronSewingTreadle/ModelMount (`s05_cast_iron_sewing_treadle.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 05 scene | Ready |
| 6.3 | Pigeon Rafter Beam | `stage05/s05_pigeon_rafter_beam_34.png` | `res://game/assets/models/stage05/s05_pigeon_rafter_beam.glb` | `stage05_tailor_cloth_gully.tscn -> PigeonFlock_05/RafterBeam/ModelMount (`s05_pigeon_rafter_beam.glb`)` | Wooden acoustic alarm perch at X = 514.0 (hosts instanced `pigeon.glb` units) | Ready |
| 6.4 | Rolled Cloth Bolt (Single Unit — Stacked in Godot) | `stage05/s05_stacked_cloth_bolts_34.png` | `res://game/assets/models/stage05/s05_stacked_cloth_bolts.glb` | `stage05_tailor_cloth_gully.tscn -> ClothBoltSteps/ModelMount (`s05_stacked_cloth_bolts.glb`)` | Exit climb steps at X = 578.0 | Ready |
| 6.5 | Tailor Alcove Shopfront | `stage05/s05_tailor_alcove_shopfront_34.png` | `res://game/assets/models/stage05/s05_tailor_alcove_shopfront.glb` | `res://game/levels/stage05_tailor_cloth_gully.tscn -> Props/TailorAlcoveShopfront/ModelMount (`s05_tailor_alcove_shopfront.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 05 scene | Ready |
| 6.6 | Wooden Dress Mannequin | `stage05/s05_wooden_dress_mannequin_34.png` | `res://game/assets/models/stage05/s05_wooden_dress_mannequin.glb` | `res://game/levels/stage05_tailor_cloth_gully.tscn -> Props/WoodenDressMannequin/ModelMount (`s05_wooden_dress_mannequin.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 05 scene | Ready |
| 6.7 | Hanging Tarp Canopy | `stage05/s05_hanging_tarp_canopy_34.png` | `res://game/assets/models/stage05/s05_hanging_tarp_canopy.glb` | `res://game/levels/stage05_tailor_cloth_gully.tscn -> Props/HangingTarpCanopy/ModelMount (`s05_hanging_tarp_canopy.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 05 scene | Ready |
| 6.8 | Iron Pressing Table | `stage05/s05_iron_pressing_table_34.png` | `res://game/assets/models/stage05/s05_iron_pressing_table.glb` | `stage05_tailor_cloth_gully.tscn -> IronPressingTable_Roof/ModelMount (`s05_iron_pressing_table.glb`)` | Crawlspace shelter past DogStalker_05 at X = 558.0 | Pending |
| 6.9 | Bamboo Drying Rack | `stage05/s05_bamboo_drying_rack_34.png` | `res://game/assets/models/stage05/s05_bamboo_drying_rack.glb` | `res://game/levels/stage05_tailor_cloth_gully.tscn -> Props/BambooDryingRack/ModelMount (`s05_bamboo_drying_rack.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 05 scene | Pending |
| 6.10 | Brass Trunk Box | `stage05/s05_brass_trunk_box_34.png` | `res://game/assets/models/stage05/s05_brass_trunk_box.glb` | `res://game/levels/stage05_tailor_cloth_gully.tscn -> Props/BrassTrunkBox/ModelMount (`s05_brass_trunk_box.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 05 scene | Pending |

### Stage 06 — The Tangled Wire Ascent (`stage06/` — 10 Assets)

| Sec | Asset Name | Concept PNG (`assets_concept/`) | Target Godot `.glb` Path | Target Scene & `ModelMount` Hook | Scale / Instancing / Animation Notes | PNG |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 7.1 | Roadster Bicycle Ladder | `stage06/s06_roadster_bicycle_ladder_34.png` | `res://game/assets/models/stage06/s06_roadster_bicycle_ladder.glb` | `stage06_tangled_wire_ascent.tscn -> RoadsterBicycleLadder/ModelMount (`s06_roadster_bicycle_ladder.glb`)` | ClimbableCable node at X = 616.0 | Pending |
| 7.2 | Tin Roof Ledge | `stage06/s06_tin_roof_ledge_34.png` | `res://game/assets/models/stage06/s06_tin_roof_ledge.glb` | `stage06_tangled_wire_ascent.tscn -> TinRoofLedge_01/ModelMount (`s06_tin_roof_ledge.glb`)` | Elevated corrugated roof walkway Y = 3.2 | Pending |
| 7.3 | Catenary Power Cable | `stage06/s06_catenary_power_cable_34.png` | `res://game/assets/models/stage06/s06_catenary_power_cable.glb` | `stage06_tangled_wire_ascent.tscn & Gym -> CatenaryPowerCable/ModelMount (`s06_catenary_power_cable.glb`)` | Horizontal wire traverse at X = 658.0, Y = 3.8 | Pending |
| 7.4 | Delhi Tangled Utility Pole | `stage06/s06_delhi_tangled_utility_pole_34.png` | `res://game/assets/models/stage06/s06_delhi_tangled_utility_pole.glb` | `res://game/levels/stage06_tangled_wire_ascent.tscn -> Props/DelhiTangledUtilityPole/ModelMount (`s06_delhi_tangled_utility_pole.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 06 scene | Pending |
| 7.5 | Sparking Junction Box | `stage06/s06_sparking_junction_box_34.png` | `res://game/assets/models/stage06/s06_sparking_junction_box.glb` | `res://game/levels/stage06_tangled_wire_ascent.tscn -> Props/SparkingJunctionBox/ModelMount (`s06_sparking_junction_box.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 06 scene | Pending |
| 7.6 | Collapsed Jharokha Balcony | `stage06/s06_collapsed_jharokha_balcony_34.png` | `res://game/assets/models/stage06/s06_collapsed_jharokha_balcony.glb` | `stage06_tangled_wire_ascent.tscn -> JharokhaBalcony/ModelMount (`s06_collapsed_jharokha_balcony.glb`)` | Elevated carved sandstone balcony landing at X = 686.0 | Pending |
| 7.7 | Rainwater Trough Cover | `stage06/s06_rainwater_trough_cover_34.png` | `res://game/assets/models/stage06/s06_rainwater_trough_cover.glb` | `stage06_tangled_wire_ascent.tscn -> RainwaterTroughCover_Roof/ModelMount (`s06_rainwater_trough_cover.glb`)` | CrowSentry stealth shelter at X = 678.0 | Pending |
| 7.8 | Upper Colonial Facade | `stage06/s06_upper_colonial_facade_34.png` | `res://game/assets/models/stage06/s06_upper_colonial_facade.glb` | `res://game/levels/stage06_tangled_wire_ascent.tscn -> Props/UpperColonialFacade/ModelMount (`s06_upper_colonial_facade.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 06 scene | Pending |
| 7.9 | Rusted Ac Unit Ledge | `stage06/s06_rusted_ac_unit_ledge_34.png` | `res://game/assets/models/stage06/s06_rusted_ac_unit_ledge.glb` | `res://game/levels/stage06_tangled_wire_ascent.tscn -> Props/RustedAcUnitLedge/ModelMount (`s06_rusted_ac_unit_ledge.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 06 scene | Pending |
| 7.10 | Hanging Sign Bracket | `stage06/s06_hanging_sign_bracket_34.png` | `res://game/assets/models/stage06/s06_hanging_sign_bracket.glb` | `res://game/levels/stage06_tangled_wire_ascent.tscn -> Props/HangingSignBracket/ModelMount (`s06_hanging_sign_bracket.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 06 scene | Pending |

### Stage 07 — The Bandar Rooftops (`stage07/` — 10 Assets)

| Sec | Asset Name | Concept PNG (`assets_concept/`) | Target Godot `.glb` Path | Target Scene & `ModelMount` Hook | Scale / Instancing / Animation Notes | PNG |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 8.1 | Black Sintex Water Tank | `stage07/s07_black_sintex_water_tank_34.png` | `res://game/assets/models/stage07/s07_black_sintex_water_tank.glb` | `stage07_bandar_rooftops.tscn -> BlackSintexWaterTank_Roof/ModelMount (`s07_black_sintex_water_tank.glb`)` | Monsoon wind-gust shelter crawlspace at X = 734.0 | Pending |
| 8.2 | Sandstone Rooftop Parapet | `stage07/s07_sandstone_rooftop_parapet_34.png` | `res://game/assets/models/stage07/s07_sandstone_rooftop_parapet.glb` | `stage07_bandar_rooftops.tscn -> RooftopParapet_A & B/ModelMount (`s07_sandstone_rooftop_parapet.glb`)` | Modular rooftop floor + low sandstone parapet wall | Pending |
| 8.3 | Swaying Clothesline Span | `stage07/s07_swaying_clothesline_span_34.png` | `res://game/assets/models/stage07/s07_swaying_clothesline_span.glb` | `stage07_bandar_rooftops.tscn -> ClotheslineSpan/ModelMount (`s07_swaying_clothesline_span.glb`)` | Gap-crossing ClimbableCable over RooftopGap_07 at X = 780.0 | Pending |
| 8.4 | Clay Flowerpots Cluster | `stage07/s07_clay_flowerpots_cluster_34.png` | `res://game/assets/models/stage07/s07_clay_flowerpots_cluster.glb` | `res://game/levels/stage07_bandar_rooftops.tscn -> Props/ClayFlowerpotsCluster/ModelMount (`s07_clay_flowerpots_cluster.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 07 scene | Pending |
| 8.5 | Brick Chimney Stack | `stage07/s07_brick_chimney_stack_34.png` | `res://game/assets/models/stage07/s07_brick_chimney_stack.glb` | `stage07_bandar_rooftops.tscn -> BrickChimneyShelter_Roof/ModelMount (`s07_brick_chimney_stack.glb`)` | Second wind-gust shelter at X = 760.0 | Pending |
| 8.6 | Pigeon Coop Kabootarkhana | `stage07/s07_pigeon_coop_kabootarkhana_34.png` | `res://game/assets/models/stage07/s07_pigeon_coop_kabootarkhana.glb` | `res://game/levels/stage07_bandar_rooftops.tscn -> Props/PigeonCoopKabootarkhana/ModelMount (`s07_pigeon_coop_kabootarkhana.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 07 scene | Pending |
| 8.7 | Bamboo Charpai Bed | `stage07/s07_bamboo_charpai_bed_34.png` | `res://game/assets/models/stage07/s07_bamboo_charpai_bed.glb` | `stage07_bandar_rooftops.tscn -> BambooCharpaiCover_Roof/ModelMount (`s07_bamboo_charpai_bed.glb`)` | Crawl-under charpai shelter past RooftopBandar_07 at X = 814.0 | Pending |
| 8.8 | Rusted Dish Antenna | `stage07/s07_rusted_dish_antenna_34.png` | `res://game/assets/models/stage07/s07_rusted_dish_antenna.glb` | `res://game/levels/stage07_bandar_rooftops.tscn -> Props/RustedDishAntenna/ModelMount (`s07_rusted_dish_antenna.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 07 scene | Pending |
| 8.9 | Corrugated Gutter Chute | `stage07/s07_corrugated_gutter_chute_34.png` | `res://game/assets/models/stage07/s07_corrugated_gutter_chute.glb` | `res://game/levels/stage07_bandar_rooftops.tscn -> Props/CorrugatedGutterChute/ModelMount (`s07_corrugated_gutter_chute.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 07 scene | Pending |
| 8.10 | Rooftop Dome Skyline Bg | `stage07/s07_rooftop_dome_skyline_bg_34.png` | `res://game/assets/models/stage07/s07_rooftop_dome_skyline_bg.glb` | `res://game/levels/stage07_bandar_rooftops.tscn -> Props/RooftopDomeSkylineBg/ModelMount (`s07_rooftop_dome_skyline_bg.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 07 scene | Pending |

### Stage 08 — The Flooded Storm Nala (`stage08/` — 10 Assets)

| Sec | Asset Name | Concept PNG (`assets_concept/`) | Target Godot `.glb` Path | Target Scene & `ModelMount` Hook | Scale / Instancing / Animation Notes | PNG |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 9.1 | Nala Brick Culvert Arch | `stage08/s08_nala_brick_culvert_arch_34.png` | `res://game/assets/models/stage08/s08_nala_brick_culvert_arch.glb` | `res://game/levels/stage08_flooded_storm_nala.tscn -> Props/NalaBrickCulvertArch/ModelMount (`s08_nala_brick_culvert_arch.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 08 scene | Pending |
| 9.2 | Floating Tea Crate | `stage08/s08_floating_tea_crate_34.png` | `res://game/assets/models/stage08/s08_floating_tea_crate.glb` | `stage08_flooded_storm_nala.tscn -> FloatingDebris_00,02,04,06,08/RaftVisual/ModelMount (`s08_floating_tea_crate.glb`)` | SINGLE CRATE GLB — instanced 5x as bobbing SwayingPlatform rafts | Pending |
| 9.3 | Blue Plastic Drum | `stage08/s08_blue_plastic_drum_34.png` | `res://game/assets/models/stage08/s08_blue_plastic_drum.glb` | `stage08_flooded_storm_nala.tscn -> FloatingDebris_01,03,05,07/RaftVisual/ModelMount (`s08_blue_plastic_drum.glb`)` | SINGLE DRUM GLB — instanced 4x as bobbing SwayingPlatform rafts | Pending |
| 9.4 | Iron Wall Rungs | `stage08/s08_iron_wall_rungs_34.png` | `res://game/assets/models/stage08/s08_iron_wall_rungs.glb` | `res://game/levels/stage08_flooded_storm_nala.tscn -> Props/IronWallRungs/ModelMount (`s08_iron_wall_rungs.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 08 scene | Pending |
| 9.5 | High Brick Safety Niche | `stage08/s08_high_brick_safety_niche_34.png` | `res://game/assets/models/stage08/s08_high_brick_safety_niche.glb` | `res://game/levels/stage08_flooded_storm_nala.tscn -> Props/HighBrickSafetyNiche/ModelMount (`s08_high_brick_safety_niche.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 08 scene | Pending |
| 9.6 | Wedged Timber Plank | `stage08/s08_wedged_timber_plank_34.png` | `res://game/assets/models/stage08/s08_wedged_timber_plank.glb` | `res://game/levels/stage08_flooded_storm_nala.tscn -> Props/WedgedTimberPlank/ModelMount (`s08_wedged_timber_plank.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 08 scene | Pending |
| 9.7 | Stone Sewer Outfall Pipe | `stage08/s08_stone_sewer_outfall_pipe_34.png` | `res://game/assets/models/stage08/s08_stone_sewer_outfall_pipe.glb` | `res://game/levels/stage08_flooded_storm_nala.tscn -> Props/StoneSewerOutfallPipe/ModelMount (`s08_stone_sewer_outfall_pipe.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 08 scene | Pending |
| 9.8 | Broken Concrete Culvert Pier | `stage08/s08_broken_concrete_culvert_pier_34.png` | `res://game/assets/models/stage08/s08_broken_concrete_culvert_pier.glb` | `stage08_flooded_storm_nala.tscn -> NalaStartPier & NalaExitPier/ModelMount (`s08_broken_concrete_culvert_pier.glb`)` | Concrete storm-nala entry & exit piers | Pending |
| 9.9 | Flood Debris Raft | `stage08/s08_flood_debris_raft_34.png` | `res://game/assets/models/stage08/s08_flood_debris_raft.glb` | `res://game/levels/stage08_flooded_storm_nala.tscn -> Props/FloodDebrisRaft/ModelMount (`s08_flood_debris_raft.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 08 scene | Pending |
| 9.10 | Culvert Exit Grate Ladder | `stage08/s08_culvert_exit_grate_ladder_34.png` | `res://game/assets/models/stage08/s08_culvert_exit_grate_ladder.glb` | `stage08_flooded_storm_nala.tscn -> CulvertExitLadder/ModelMount (`s08_culvert_exit_grate_ladder.glb`)` | Vertical climbable exit grate at X = 944.0 | Pending |

### Stage 09 — The Raddi Press & Giant Sweeper (`stage09/` — 10 Assets)

| Sec | Asset Name | Concept PNG (`assets_concept/`) | Target Godot `.glb` Path | Target Scene & `ModelMount` Hook | Scale / Instancing / Animation Notes | PNG |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 10.1 | Raddi Newspaper Tower | `stage09/s09_raddi_newspaper_tower_34.png` | `res://game/assets/models/stage09/s09_raddi_newspaper_tower.glb` | `res://game/levels/stage09_raddi_press.tscn -> Props/RaddiNewspaperTower/ModelMount (`s09_raddi_newspaper_tower.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 09 scene | Pending |
| 10.2 | Ignitable Oil Brazier | `stage09/s09_ignitable_oil_brazier_34.png` | `res://game/assets/models/stage09/s09_ignitable_oil_brazier.glb` | `res://game/levels/stage09_raddi_press.tscn -> Props/IgnitableOilBrazier/ModelMount (`s09_ignitable_oil_brazier.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 09 scene | Pending |
| 10.3 | Wooden Pallet Hollow | `stage09/s09_wooden_pallet_hollow_34.png` | `res://game/assets/models/stage09/s09_wooden_pallet_hollow.glb` | `stage09_raddi_press.tscn -> PalletHollow_01 & 02_Roof/ModelMount (`s09_wooden_pallet_hollow.glb`)` | Crawlspace stealth shelters against GiantSweeper_09 | Pending |
| 10.4 | Brass Lota Decoy | `stage09/s09_brass_lota_decoy_34.png` | `res://game/assets/models/stage09/s09_brass_lota_decoy.glb` | `stage09_raddi_press.tscn -> BrassLotaDecoy/LotaVisual/ModelMount (`s09_brass_lota_decoy.glb`)` | Interactive AudioDecoyProp at X = 1018.0 to distract GiantSweeper_09 | Pending |
| 10.5 | Vintage Printing Press | `stage09/s09_vintage_printing_press_34.png` | `res://game/assets/models/stage09/s09_vintage_printing_press.glb` | `res://game/levels/stage09_raddi_press.tscn -> Props/VintagePrintingPress/ModelMount (`s09_vintage_printing_press.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 09 scene | Pending |
| 10.6 | Handcart Thela | `stage09/s09_handcart_thela_34.png` | `res://game/assets/models/stage09/s09_handcart_thela.glb` | `stage09_raddi_press.tscn -> HandcartThela_Roof/ModelMount (`s09_handcart_thela.glb`)` | Crawl-under wooden thela cart at X = 996.0 | Pending |
| 10.7 | Ink Drum Barrels | `stage09/s09_ink_drum_barrels_34.png` | `res://game/assets/models/stage09/s09_ink_drum_barrels.glb` | `res://game/levels/stage09_raddi_press.tscn -> Props/InkDrumBarrels/ModelMount (`s09_ink_drum_barrels.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 09 scene | Pending |
| 10.8 | Loading Bay Shutter Wall | `stage09/s09_loading_bay_shutter_wall_34.png` | `res://game/assets/models/stage09/s09_loading_bay_shutter_wall.glb` | `res://game/levels/stage09_raddi_press.tscn -> Props/LoadingBayShutterWall/ModelMount (`s09_loading_bay_shutter_wall.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 09 scene | Pending |
| 10.9 | Hanging Cage Bulb | `stage09/s09_hanging_cage_bulb_34.png` | `res://game/assets/models/stage09/s09_hanging_cage_bulb.glb` | `res://game/levels/stage09_raddi_press.tscn -> Props/HangingCageBulb/ModelMount (`s09_hanging_cage_bulb.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 09 scene | Pending |
| 10.10 | Cracked Sandstone Archway | `stage09/s09_cracked_sandstone_archway_34.png` | `res://game/assets/models/stage09/s09_cracked_sandstone_archway.glb` | `res://game/levels/stage09_raddi_press.tscn -> Props/CrackedSandstoneArchway/ModelMount (`s09_cracked_sandstone_archway.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 09 scene | Pending |

### Stage 10 — The Haveli Courtyard & Escape (`stage10/` — 10 Assets)

| Sec | Asset Name | Concept PNG (`assets_concept/`) | Target Godot `.glb` Path | Target Scene & `ModelMount` Hook | Scale / Instancing / Animation Notes | PNG |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 11.1 | Tin Sheet Barrier | `stage10/s10_tin_sheet_barrier_34.png` | `res://game/assets/models/stage10/s10_tin_sheet_barrier.glb` | `stage10_haveli_courtyard.tscn -> TinSheetBarrier_Roof/ModelMount (`s10_tin_sheet_barrier.glb`)` | Chase slide/crawl barrier at X = 1164.0 | Pending |
| 11.2 | Haveli Drainpipe | `stage10/s10_haveli_drainpipe_34.png` | `res://game/assets/models/stage10/s10_haveli_drainpipe.glb` | `stage10_haveli_courtyard.tscn -> HaveliDrainpipe/ModelMount (`s10_haveli_drainpipe.glb`)` | Climax 7.2u vertical climb into Haveli Beacon window at X = 1194.0 | Pending |
| 11.3 | Milk Canister Stack | `stage10/s10_milk_canister_stack_34.png` | `res://game/assets/models/stage10/s10_milk_canister_stack.glb` | `res://game/levels/stage10_haveli_courtyard.tscn -> Props/MilkCanisterStack/ModelMount (`s10_milk_canister_stack.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 10 scene | Pending |
| 11.4 | Kulhad Shard Barrier | `stage10/s10_kulhad_shard_barrier_34.png` | `res://game/assets/models/stage10/s10_kulhad_shard_barrier.glb` | `stage10_haveli_courtyard.tscn -> KulhadShardBarrier/ModelMount (`s10_kulhad_shard_barrier.glb`)` | Sprint-jump hurdle during DogStalker_10 chase at X = 1148.0 | Pending |
| 11.5 | Overturned Metal Tub | `stage10/s10_overturned_metal_tub_34.png` | `res://game/assets/models/stage10/s10_overturned_metal_tub.glb` | `stage10_haveli_courtyard.tscn -> OverturnedMetalTub_Roof/ModelMount (`s10_overturned_metal_tub.glb`)` | Crawlspace cover before GiantColossus_10 at X = 1094.0 | Pending |
| 11.6 | Storm Gutter Plank Ramp | `stage10/s10_storm_gutter_plank_ramp_34.png` | `res://game/assets/models/stage10/s10_storm_gutter_plank_ramp.glb` | `res://game/levels/stage10_haveli_courtyard.tscn -> Props/StormGutterPlankRamp/ModelMount (`s10_storm_gutter_plank_ramp.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 10 scene | Pending |
| 11.7 | Rusted Oil Drums Pair | `stage10/s10_rusted_oil_drums_pair_34.png` | `res://game/assets/models/stage10/s10_rusted_oil_drums_pair.glb` | `res://game/levels/stage10_haveli_courtyard.tscn -> Props/RustedOilDrumsPair/ModelMount (`s10_rusted_oil_drums_pair.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 10 scene | Pending |
| 11.8 | Haveli Iron Grate Escape | `stage10/s10_haveli_iron_grate_escape_34.png` | `res://game/assets/models/stage10/s10_haveli_iron_grate_escape.glb` | `stage10_haveli_courtyard.tscn -> HaveliIronGrateEscape_Roof/ModelMount (`s10_haveli_iron_grate_escape.glb`)` | Final dog-blocking crawl grate at X = 1184.0 | Pending |
| 11.9 | Haveli Courtyard Arcade | `stage10/s10_haveli_courtyard_arcade_34.png` | `res://game/assets/models/stage10/s10_haveli_courtyard_arcade.glb` | `res://game/levels/stage10_haveli_courtyard.tscn -> Props/HaveliCourtyardArcade/ModelMount (`s10_haveli_courtyard_arcade.glb`)` | Single-object prop prop; drop as child of ModelMount in Stage 10 scene | Pending |
| 11.10 | Flooded Courtyard Flagstones | `stage10/s10_flooded_courtyard_flagstones_34.png` | `res://game/assets/models/stage10/s10_flooded_courtyard_flagstones.glb` | `stage10_haveli_courtyard.tscn -> CourtyardFlagstones/ModelMount (`s10_flooded_courtyard_flagstones.glb`)` | Modular wet red sandstone flagstones across X = 1070..1200 | Pending |

---

## 4. Phase 2 Auto-Attachment Checklist (When You Push Your `.glb` Files)

1. Generate one `.glb` per single-object `.png` (keep pivot at bottom-center `Y = 0`, facing `+Z` for props or `+X` aligned in `ModelMount` for 2.5D actors).
2. Place each `.glb` at its exact **Target Godot `.glb` Path** listed in Section 3 above and push to `chotu-mobile`.
3. Every `GrayboxStageFactory` node already includes a `ModelMount` child with `metadata/glb_slot`; once `.glb` files are committed, we run a single pass to auto-mount meshes, hide `GrayboxMesh` / `GrayboxVisuals`, bind `AnimationPlayer` clips, and apply `chotu_moonlight_rim.gdshader` to characters.
