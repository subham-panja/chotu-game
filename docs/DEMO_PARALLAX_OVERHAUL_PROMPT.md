# Demo-Fidelity 3D Parallax Overhaul — Master Prompt & 22 New Assets

> **Reference Demos:** `example/demo_1.mp4`, `example/demo_2.mp4`, `example/demo_3.mp4`, `example/demo_4.mp4`  
> **Target Project:** `chotu-gully/` (`Godot 4.7.2`, `Forward+` / `Forward Mobile`, `10,000` faces `Quad` GLB budget)  
> **Existing Parallax Code:** `chotu-gully/game/scripts/graybox_stage_factory.gd` (`add_foreground_parallax_framing`, `add_distant_old_delhi_skyline`, `add_z_axis_side_alley`)

---

## Part 1: Copy-Paste Master Prompt for Agent Execution

Use the prompt below to instruct an AI agent to upgrade `chotu-gully/`'s 3D parallax, lighting, and animation to match `example/demo_1.mp4`–`example/demo_4.mp4`:

```text
Inspect example/demo_1.mp4, example/demo_2.mp4, example/demo_3.mp4, and example/demo_4.mp4, then upgrade chotu-gully/ so its 3D parallax depth, atmospheric separation, lighting contrast, and micro-animations match the demo videos:

1. ENFORCE TRUE 5-LAYER 3D PARALLAX DEPTH IN graybox_stage_factory.gd & stage_runner.gd:
   - Layer 0 (Foreground Lens Framing, Z = +2.2 to +3.6, zero collision, shadow-off):
     Place dark, high-contrast foreground silhouettes close to the camera (hanging power cables, dripping corrugated eaves, foreground tea kettles/brass pots on dark crates as seen in demo_4, foreground scrap tires/bicycle wheels as in demo_3, wrought-iron balcony rails, and wet stone curb lips). Keep the central vertical band around Chotu clear while framing top/bottom corners so foreground props sweep rapidly across the camera during horizontal movement.
   - Layer 1 (Playable Lane, Z = -1.8 to +1.6):
     Wet specular cobblestone slabs (roughness 0.20-0.32 with puddle mirror patches), grounded GLB props, crawlspaces, hiding crates (no artificial black box panels), and active characters/enemies.
   - Layer 2 (Near Alley Walls & Receding Z-Corridors, Z = -2.4 to -7.5):
     Alternate crumbling lime-plaster-over-lakhori-brick walls (demo_1 00:00-00:04) with deep Mughal cusped archways (demo_1 00:05-00:06) and narrow receding Z-alleys lit by cool/warm mist and dripping water. Never leave flat unbroken BoxMesh walls; break silhouettes with recessed wooden doors, hanging tarps, drain pipes, and corner shrines/niches.
   - Layer 3 (Midground Courtyard & Giant Patrol Vista, Z = -8.5 to -16.5):
     In open courtyard gaps (demo_1 00:07-00:09, demo_4 00:01-00:06), mount multi-story Haveli jharokha facades with glowing 3-arch amber windows casting diagonal volumetric light shafts, parked cycle/auto rickshaws, corrugated awnings, and a dedicated background patrol lane (Z = -6.0 to -10.0) where background Giants sweep their searchlights across the misty courtyard.
   - Layer 4 (Far Skyline & Monsoon Moon, Z = -20.0 to -48.0):
     Mount layered Old Delhi rooftop silhouettes, Mughal domes/minarets, rooftop water tanks, tangled utility poles, the Ghanta Ghar Clocktower (demo_4 00:00-00:05) at Z = -31, and the misty full moon with volumetric storm clouds (demo_3 00:00-00:09) at Z = -48.

2. ATMOSPHERIC DEPTH SEPARATION & WARM-VS-COOL LIGHTING:
   - Insert soft translucent mist cards / GPUParticles3D fog layers between Layer 2 (Z = -6.5), Layer 3 (Z = -15.5), and Layer 4 (Z = -26.0) so each parallax plane separates cleanly by atmospheric haze.
   - Match the demos' Little Nightmares color contrast: deep slate-blue monsoon night ambient/moonlight (6500K-8000K) vs warm amber sodium lamps, haveli window shafts, and clay diya embers (2800K-3400K).
   - Ensure every distant parallax GLB uses unshaded/muted cool-navy tinting as Z decreases (aerial perspective), except emissive windows and clocktower faces.

3. DEMO-STYLE MICRO-ANIMATIONS ON PARALLAX LAYERS:
   - Gently sway hanging cables, tarps, laundry lines, sign brackets, and lanterns in the monsoon wind.
   - Add dripping water droplets from foreground/midground corrugated eaves (demo_4) and rising steam/smoke wisps on braziers, samovars, and clay diyas (demo_1, demo_2, demo_3).
   - Keep distant silhouettes (rooftop pigeons/crows, swaying trees, flickering window panes) subtly animated so the background feels alive even when Chotu stands still.

4. ASSET GENERATION CONSTRAINTS:
   - Generate all 22 new parallax & dressing assets via Hyper3D Rodin using tier="Gen-2.5-Extreme-Low", mesh_mode="Quad", quality_override=10000, geometry_file_format="glb", saved under chotu-gully/assets/parallax/ and imported with `godot --headless --path chotu-gully --import --quit`.
```

---

## Part 2: 22 New Assets to Generate for Demo-Accurate 3D Parallax

All 22 assets below complement the 6 already generated in `assets_concept/parallax_and_overhaul/GLB_CONVERSION_GUIDE.md` and target `chotu-gully/assets/parallax/`.

### Layer 0 — Foreground Lens Silhouettes (`Z = +2.2 .. +3.6`) — 5 Assets

1. **`px_fg_corrugated_eave_drip_34.glb`** (`Z = +2.85`, top lens frame)
   - **Where:** `add_foreground_parallax_framing()` top edge in Stages 01–04 (`demo_4.mp4` dripping eaves).
   - **Prompt:** `Single isolated stylized-realistic 3D game prop render (Little Nightmares / Inside PBR style, Old Delhi monsoon). Subject: A weathered, sagging corrugated tin awning eave edge with rusted iron support brackets, bent rain gutter lip, and peeling dark paint, viewed from slightly below for foreground camera framing. Material: Dark galvanized zinc (#2B3138) with heavy orange-brown rust (#6E3824) and wet glossy rain sheen. Pose & Framing: Clean 3/4 view, uncropped, solid pure chroma-key green #00FF00 background, zero cast shadow.`

2. **`px_fg_tea_kettle_crate_cluster_34.glb`** (`Z = +2.35`, bottom lens frame)
   - **Where:** Stage 03 & Stage 04 foreground bottom silhouette (`demo_4.mp4` 00:00–00:05 foreground kettles & cups).
   - **Prompt:** `Single isolated stylized-realistic 3D game prop render (Little Nightmares / Inside PBR style, Old Delhi monsoon). Subject: A dark weathered wooden crate topped with an antique blackened aluminum chai kettle and two stacked steel tea tumblers, designed as a dark foreground parallax silhouette. Material: Wet charred timber (#241C16), soot-darkened aluminum (#3A3E44), damp specular sheen. Pose & Framing: Clean 3/4 view, uncropped, solid pure chroma-key green #00FF00 background, zero cast shadow.`

3. **`px_fg_bicycle_wheel_scrap_34.glb`** (`Z = +2.55`, bottom/side lens frame)
   - **Where:** Stage 01 & Stage 02 foreground edge (`demo_2.mp4` / `demo_3.mp4` dark foreground scrap).
   - **Prompt:** `Single isolated stylized-realistic 3D game prop render (Little Nightmares / Inside PBR style, Old Delhi monsoon). Subject: A bent, rusted classic Indian roadster bicycle front fork and spoked wheel leaning against a mossy broken brick pile. Material: Chipped black steel (#1C1E22), heavy orange rust (#6E3824), cracked rubber tire. Pose & Framing: Clean 3/4 view, uncropped, solid pure chroma-key green #00FF00 background, zero cast shadow.`

4. **`px_fg_wrought_iron_balcony_rail_34.glb`** (`Z = +2.90`, bottom/side lens frame)
   - **Where:** Stages 05–07 rooftop & upper-story foreground framing.
   - **Prompt:** `Single isolated stylized-realistic 3D game prop render (Little Nightmares / Inside PBR style, Old Delhi monsoon). Subject: A broken section of ornate Old Delhi wrought-iron balcony railing with twisted vertical bars and missing finials on a cracked sandstone base. Material: Rusted dark iron (#22252A, #5E3220 rust), damp grey sandstone (#46423D). Pose & Framing: Clean 3/4 view, uncropped, solid pure chroma-key green #00FF00 background, zero cast shadow.`

5. **`px_fg_hanging_lantern_hook_34.glb`** (`Z = +2.45`, top/side lens frame)
   - **Where:** Foreground dark iron bracket & unlit storm lantern framing alley transitions (`demo_1.mp4` 00:01).
   - **Prompt:** `Single isolated stylized-realistic 3D game prop render (Little Nightmares / Inside PBR style, Old Delhi monsoon). Subject: A forged iron wall hook holding an unlit battered brass-and-glass storm hurricane lantern dangling from a short chain. Material: Dark oxidized iron (#1F2226), tarnished brass (#5C4A2E), rain-streaked glass. Pose & Framing: Clean 3/4 view, uncropped, solid pure chroma-key green #00FF00 background, zero cast shadow.`

---

### Layer 2 — Near Alley Architecture & Receding Z-Corridors (`Z = -2.4 .. -7.5`) — 7 Assets

6. **`px_mughal_cusped_archway_34.glb`** (`Z = -3.15`)
   - **Where:** `demo_1.mp4` (00:05–00:06) and `demo_2.mp4` (00:05–00:07) carved sandstone Mughal archway opening into deep misty Z-alley!
   - **Prompt:** `Single isolated stylized-realistic 3D game prop render (Little Nightmares / Inside PBR style, Old Delhi monsoon). Subject: A monumental weathered Old Delhi Mughal cusped-arch stone doorway frame (mehrab arch) with carved floral spandrels, crumbling lakhori brick flanking piers, and damp moss in the crevices. Material: Damp ochre-grey sandstone (#4C443D), aged red lakhori brick (#5A3229), dark moss (#2A3828). Pose & Framing: Straight-on 3/4 view, uncropped, solid pure chroma-key green #00FF00 background, zero cast shadow.`

7. **`px_crumbling_plaster_brick_panel_34.glb`** (`Z = -3.15`)
   - **Where:** `demo_1.mp4` (00:00–00:04) peeling lime plaster revealing exposed red lakhori brick patches along Stage 01–02 walls.
   - **Prompt:** `Single isolated stylized-realistic 3D game prop render (Little Nightmares / Inside PBR style, Old Delhi monsoon). Subject: A modular Old Delhi heritage wall section with thick cracked grey-green lime plaster peeling away in jagged islands to reveal sunken rows of weathered red lakhori bricks and water stains. Material: Damp stained plaster (#5A5D58), exposed dark red brick (#593128), dark rain streaks. Pose & Framing: Clean 3/4 view, uncropped, solid pure chroma-key green #00FF00 background, zero cast shadow.`

8. **`px_recessed_wooden_haveli_door_34.glb`** (`Z = -3.05`)
   - **Where:** Recessed heritage double-door alcoves breaking up long brick walls in Stages 01–05.
   - **Prompt:** `Single isolated stylized-realistic 3D game prop render (Little Nightmares / Inside PBR style, Old Delhi monsoon). Subject: A heavy weathered Old Delhi carved teak double door set into a recessed stone frame, studded with rusted iron bosses, brass ring knockers, and a rusted padlock chain. Material: Dark rain-soaked teak (#2E221A), peeling teal paint traces (#284442), rusted iron hardware. Pose & Framing: Clean 3/4 view, uncropped, solid pure chroma-key green #00FF00 background, zero cast shadow.`

9. **`px_alley_drain_pipe_cluster_34.glb`** (`Z = -2.85`)
   - **Where:** Vertical cast-iron monsoon downspouts & cracked junction pipes along Stage 01–06 walls.
   - **Prompt:** `Single isolated stylized-realistic 3D game prop render (Little Nightmares / Inside PBR style, Old Delhi monsoon). Subject: A vertical cluster of two rusted cast-iron rainwater drain pipes bolted to masonry with iron straps, with a flared collector funnel at the top and a mossy splash bend at the base. Material: Rusted dark iron (#2B2E33, #663624 rust), green algae streaks (#2B3B26). Pose & Framing: Clean 3/4 view, uncropped, solid pure chroma-key green #00FF00 background, zero cast shadow.`

10. **`px_hanging_monsoon_laundry_line_34.glb`** (`Z = -2.60`, animated sway)
    - **Where:** Overhead alley cross-lines between buildings (`demo_3.mp4` / Stage 05).
    - **Prompt:** `Single isolated stylized-realistic 3D game prop render (Little Nightmares / Inside PBR style, Old Delhi monsoon). Subject: A sagging hemp clothesline strung between two rusted wall hooks with three damp, tattered cloth rags and faded kurtas hanging heavily in the rain. Material: Soaked muted indigo (#232D3B), faded ochre (#6B522D), and grey-white damp cotton (#6A6E73). Pose & Framing: Clean 3/4 view, uncropped, solid pure chroma-key green #00FF00 background, zero cast shadow.`

11. **`px_mossy_stone_corbel_ledge_34.glb`** (`Z = -2.75`)
    - **Where:** Upper wall stone cornices & pigeon perch ledges in Stages 01–07.
    - **Prompt:** `Single isolated stylized-realistic 3D game prop render (Little Nightmares / Inside PBR style, Old Delhi monsoon). Subject: A weathered Old Delhi carved red sandstone balcony corbel ledge with two ornate bracket supports and damp moss-covered top slab. Material: Darkened sandstone (#54433B), wet green moss (#2A3B28). Pose & Framing: Clean 3/4 view, uncropped, solid pure chroma-key green #00FF00 background, zero cast shadow.`

12. **`px_corner_shrine_niche_34.glb`** (`Z = -2.95`)
    - **Where:** Recessed wall diya niche with warm amber glow along Z-alley intersections.
    - **Prompt:** `Single isolated stylized-realistic 3D game prop render (Little Nightmares / Inside PBR style, Old Delhi monsoon). Subject: A small arched masonry wall niche (aalha) carved into aged brick, housing an unlit weathered brass oil lamp and soot-blackened arch top. Material: Dark lakhori brick (#4D2E27), blackened soot (#161618), tarnished brass (#6B532C). Pose & Framing: Clean 3/4 view, uncropped, solid pure chroma-key green #00FF00 background, zero cast shadow.`

---

### Layer 3 — Midground Courtyard & Giant Patrol Vista (`Z = -8.5 .. -16.5`) — 5 Assets

13. **`px_mid_bazaar_stall_row_34.glb`** (`Z = -10.5`)
    - **Where:** Midground shuttered bazaar stalls behind open courtyards (`demo_3.mp4` 00:05–00:09, `demo_4.mp4` 00:01–00:06).
    - **Prompt:** `Single isolated stylized-realistic 3D game prop render (Little Nightmares / Inside PBR style, Old Delhi monsoon). Subject: A low-poly modular row of two shuttered Old Delhi bazaar wooden stalls with corrugated tin roofs, rolled canvas awnings, and stacked crates in deep moody monsoon shadow. Material: Darkened timber (#2B231D), rusted tin (#3D434A), faded tarp (#303842). Pose & Framing: Clean 3/4 view, uncropped, solid pure chroma-key green #00FF00 background, zero cast shadow.`

14. **`px_mid_courtyard_peepal_tree_34.glb`** (`Z = -11.5`)
    - **Where:** Gnarled Old Delhi courtyard peepal/neem tree silhouette breaking up masonry between havelis.
    - **Prompt:** `Single isolated stylized-realistic 3D game prop render (Little Nightmares / Inside PBR style, Old Delhi monsoon). Subject: A gnarled, twisted Old Delhi courtyard peepal tree with exposed aerial roots, dark wet bark, and sparse wind-swept dark monsoon foliage canopy. Material: Dark wet bark (#241F1C), deep slate-green wet leaves (#1E2B24). Pose & Framing: Clean 3/4 view, uncropped, solid pure chroma-key green #00FF00 background, zero cast shadow.`

15. **`px_mid_colonial_streetlamp_34.glb`** (`Z = -9.2`)
    - **Where:** Midground courtyard cast-iron streetlamp casting warm pools across background cobbles (`demo_3.mp4`).
    - **Prompt:** `Single isolated stylized-realistic 3D game prop render (Little Nightmares / Inside PBR style, Old Delhi monsoon). Subject: A tall weathered Old Delhi colonial cast-iron streetlamp post with fluted base, ornate bracket arm, and hexagonal glass lantern housing glowing faintly amber. Material: Rusted black-green iron (#1D2224), warm amber glass glow (#FFB84D). Pose & Framing: Clean 3/4 view, uncropped, solid pure chroma-key green #00FF00 background, zero cast shadow.`

16. **`px_mid_handcart_thela_34.glb`** (`Z = -9.8`)
    - **Where:** Midground wooden street vendor handcart (`thela`) parked in Stage 01–04 courtyards.
    - **Prompt:** `Single isolated stylized-realistic 3D game prop render (Little Nightmares / Inside PBR style, Old Delhi monsoon). Subject: A weathered Old Delhi four-wheeled wooden vendor pushcart (thela) with spoked iron-rimmed wheels, wet plank bed, and a sagging bamboo canopy frame. Material: Dark soaked timber (#362A22), rusted iron wheel rims (#473228). Pose & Framing: Clean 3/4 view, uncropped, solid pure chroma-key green #00FF00 background, zero cast shadow.`

17. **`px_mid_arched_bridge_walkway_34.glb`** (`Z = -13.5`)
    - **Where:** Overhead connecting brick sky-bridge / arch span between midground buildings (`demo_1.mp4` 00:08–00:09).
    - **Prompt:** `Single isolated stylized-realistic 3D game prop render (Little Nightmares / Inside PBR style, Old Delhi monsoon). Subject: A weathered Old Delhi brick-and-stone arched overhead walkway bridge spanning between two building piers with a rusted iron railing along the top. Material: Aged dark masonry (#3B3532), damp slate-grey stone (#363B42), rusted iron. Pose & Framing: Clean 3/4 view, uncropped, solid pure chroma-key green #00FF00 background, zero cast shadow.`

---

### Layer 4 — Far Skyline & Atmospheric Silhouettes (`Z = -20.0 .. -48.0`) — 5 Assets

18. **`px_far_jama_masjid_dome_34.glb`** (`Z = -26.0`)
    - **Where:** Far `-Z` skyline Mughal onion dome & twin minarets rising through monsoon mist.
    - **Prompt:** `Single isolated stylized-realistic 3D game prop render (Little Nightmares / Inside PBR style, Old Delhi monsoon). Subject: A distant Old Delhi Mughal mosque silhouette featuring a ribbed onion dome, weathered lotus finial, and flanking slender minaret turret in dark atmospheric haze. Material: Muted dark slate-sandstone (#232933) with subtle wet rim highlights. Pose & Framing: Clean 3/4 view, uncropped, solid pure chroma-key green #00FF00 background, zero cast shadow.`

19. **`px_far_rooftop_water_tank_tower_34.glb`** (`Z = -22.5`)
    - **Where:** Far `-Z` skyline rooftop steel truss water tank (`demo_3.mp4` / Stage 07 rooftops).
    - **Prompt:** `Single isolated stylized-realistic 3D game prop render (Little Nightmares / Inside PBR style, Old Delhi monsoon). Subject: A weathered Old Delhi rooftop cylindrical corrugated steel water tank elevated on a rusted angle-iron truss frame. Material: Dark slate-grey metal (#262C34) with rust streaks (#4A2E24). Pose & Framing: Clean 3/4 view, uncropped, solid pure chroma-key green #00FF00 background, zero cast shadow.`

20. **`px_far_tenement_block_cluster_34.glb`** (`Z = -24.0`)
    - **Where:** Far `-Z` multi-story Old Delhi tenement silhouettes with tiny warm lit window slits (`demo_3.mp4` 00:00–00:09).
    - **Prompt:** `Single isolated stylized-realistic 3D game prop render (Little Nightmares / Inside PBR style, Old Delhi monsoon). Subject: A tight cluster of three narrow, crooked Old Delhi 4-story tenement facades with flat parapets, rooftop antennas, and two tiny warm amber-lit shuttered windows. Material: Deep charcoal-navy silhouette masonry (#1B212B), tiny warm amber window glow (#FFA940). Pose & Framing: Clean 3/4 view, uncropped, solid pure chroma-key green #00FF00 background, zero cast shadow.`

21. **`px_far_broken_minaret_ruin_34.glb`** (`Z = -28.0`)
    - **Where:** Far `-Z` skyline silhouette anchor for Stages 08–10.
    - **Prompt:** `Single isolated stylized-realistic 3D game prop render (Little Nightmares / Inside PBR style, Old Delhi monsoon). Subject: A tall, weathered heritage Old Delhi brick-and-sandstone minaret watchtower with an octagonal balcony gallery and crumbling top spire. Material: Darkened slate-brown masonry (#242730). Pose & Framing: Clean 3/4 view, uncropped, solid pure chroma-key green #00FF00 background, zero cast shadow.`

22. **`px_far_telegraph_pylon_wire_34.glb`** (`Z = -21.0`)
    - **Where:** Far `-Z` skyline high-voltage lattice mast & sagging wire silhouettes (`demo_3.mp4` / Stage 06).
    - **Prompt:** `Single isolated stylized-realistic 3D game prop render (Little Nightmares / Inside PBR style, Old Delhi monsoon). Subject: A tall rusted steel lattice power pylon / telegraph mast with cross-arms and porcelain insulator strings silhouetted against a stormy night sky. Material: Dark weathered steel (#1B2028). Pose & Framing: Clean 3/4 view, uncropped, solid pure chroma-key green #00FF00 background, zero cast shadow.`
