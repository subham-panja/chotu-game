# CHOTU — Master Sound Design Blueprint & Complete Audio Generation Guide

**Status**: Runtime audio is **100% muted/removed** in `chotu-mobile/addons/gully_core/core/audio_manager.gd` (`AUDIO_ENABLED := false`). Zero procedural synth or placeholder tones play in-game.
**Workflow**: Generate each sound below using your preferred AI SFX/Music studio (ElevenLabs SFX, Gemini Studio, Suno/Udio, etc.), save each file to its **exact** `Target Path` under `chotu-mobile/game/assets/audio/`, and ask me to stitch them in — every `event_id` is already wired in GDScript!

---

## 1. Audio Technical Standards & Bus Routing

| Spec | One-Shot SFX / Foley | Looping Ambience & Music Stems |
|---|---|---|
| **Format** | `.wav` (16-bit PCM, 48 kHz) | `.ogg` (Vorbis, 48 kHz, seamless crossfade loop) |
| **Channels** | Mono (for 3D spatial `AudioStreamPlayer3D`) or Stereo (UI/2D) | Stereo |
| **Loudness Target** | Peak `-1.0 dBTP`, clean tail (no abrupt click) | `-18 LUFS` (ambience), `-16 LUFS` (music stems) |
| **Reverb** | Dry or subtle tight stone reflection (Godot spatial bus handles alley reverb) | Baked subtle wet Old Delhi monsoon canyon tail |

### Godot Mixer Buses (`default_bus_layout.tres`)
1. `Master`
2. `Ambience_Exterior` — Monsoon rain, thunder, storm wind, gutter water (muffled via LowPass filter when Chotu hides or crawls)
3. `Foley_Player` — Chotu footsteps, climbing, hiding, carrying, shivering, breath
4. `Foley_World` — Doors, crates, bricks, electric meter explosion, single steam valve, wall smash
5. `Enemies` — Rat stampede, Giant Colossus horror horn & stomps, Alley Cat, Rooftop Bandar, Dog Stalker, Crow Sentry
6. `Music_Adaptive` — Phase-locked 5-stem haunted Indian horror score (including Giant Dread Drone)
7. `UI_Diegetic` — Checkpoint ember, menu cues, death sting

---

## 2. Part A — Chotu Character Foley & Actions (`Foley_Player`)

| Event ID | Target Path (`res://game/assets/audio/...`) | Bus | dB | Duration | Trigger in Game | Detailed Generation Prompt |
|---|---|---|---|---|---|---|
| `sfx_chotu_step_wet_cobble_walk` (x4) | `foley/chotu/sfx_chotu_step_wet_cobble_walk_01..04.wav` | `Foley_Player` | `-10` | `0.22s` | Normal slow haunted walk on wet cobblestones | *Barefoot or thin wet sandal footstep of a small child walking cautiously on rain-slick Old Delhi stone cobbles, soft damp slap, subtle water film squish, close mic, dry, no music.* |
| `sfx_chotu_step_wet_cobble_crouch` (x3) | `foley/chotu/sfx_chotu_step_wet_cobble_crouch_01..03.wav` | `Foley_Player` | `-18` | `0.20s` | Crouched stealth step | *Very quiet tiptoe step of a small child sneaking on wet stone, gentle fabric brush, minimal splash, stealthy intimate foley, dry.* |
| `sfx_chotu_step_wet_cobble_sprint` (x4) | `foley/chotu/sfx_chotu_step_wet_cobble_sprint_01..04.wav` | `Foley_Player` | `-5` | `0.26s` | Urgent fleeing sprint step | *Urgent hurried footstep of a terrified child running on rain-soaked cobblestones, sharp wet slap and shallow splash spray, tense horror foley.* |
| `sfx_chotu_step_mossy_stone` (x3) | `foley/chotu/sfx_chotu_step_mossy_stone_01..03.wav` | `Foley_Player` | `-11` | `0.25s` | Walking on mossy stairs / ledges | *Soft damp footstep on wet mossy sandstone steps, muted earthy thud with slight grit slip, close mic.* |
| `sfx_puddle_splash_step_walk` (x3) | `foley/chotu/sfx_puddle_splash_step_walk_01..03.wav` | `Foley_Player` | `-6` | `0.45s` | Walking through rainwater puddle | *Small foot stepping into a shallow 2cm rainwater puddle on stone, crisp water ripple splash and droplets settling.* |
| `sfx_puddle_splash_step_sprint` (x3) | `foley/chotu/sfx_puddle_splash_step_sprint_01..03.wav` | `Foley_Player` | `-2` | `0.55s` | Running through rainwater puddle (alerts enemies!) | *Loud frantic foot splash kicking through a deep street puddle in heavy rain, bright water spray and heavy slosh.* |
| `sfx_chotu_jump_takeoff` (x2) | `foley/chotu/sfx_chotu_jump_takeoff_01..02.wav` | `Foley_Player` | `-9` | `0.30s` | Jumping up stairs or gaps | *Small child pushing off wet stone to jump, soft wet shoe push, quick raincoat rustle, subtle exhaled effort breath.* |
| `sfx_chotu_land_wet_stone` (x3) | `foley/chotu/sfx_chotu_land_wet_stone_01..03.wav` | `Foley_Player` | `-6` | `0.38s` | Landing after jump/drop | *Small lightweight landing of two feet onto wet cobblestones, damped thump with brief water scatter and wet raincoat snap.* |
| `sfx_chotu_ledge_grab_hoist` | `foley/chotu/sfx_chotu_ledge_grab_hoist.wav` | `Foley_Player` | `-8` | `0.85s` | Mantle / climbing up tall ledge | *Small hands slapping onto wet brick ledge, gritty stone scrape of knees and shoes pulling up, wet cotton & tarp rustle, strained quiet grunt.* |
| `sfx_chotu_ledge_climb_down` | `foley/chotu/sfx_chotu_ledge_climb_down.wav` | `Foley_Player` | `-9` | `1.10s` | Grabbing high ledge rim and climbing down slowly | *Careful hand-over-hand lowering down a wet sandstone wall, gritty fingers gripping wet edge, damp cloth rubbing stone, soft controlled drop onto cobbles.* |
| `sfx_chotu_stair_climb_step` (x2) | `foley/chotu/sfx_chotu_stair_climb_step_01..02.wav` | `Foley_Player` | `-8` | `0.45s` | Scrambling / climbing tall oversized stone stairs | *Small child scrambling up a tall wet stone stair riser, hands bracing on wet stone followed by quick knee/foot step up, gritty damp stone foley.* |
| `sfx_chotu_raincoat_rustle` (x2) | `foley/chotu/sfx_chotu_raincoat_rustle_01..02.wav` | `Foley_Player` | `-14` | `0.35s` | Crouching, turning, ducking | *Wet worn canvas/plastic yellow raincoat fabric rubbing and crinkling softly in the rain, intimate close foley.* |
| `sfx_chotu_pickup_prop` | `foley/chotu/sfx_chotu_pickup_prop.wav` | `Foley_Player` | `-9` | `0.55s` | Bending down to pick up brick, kulhad, diya | *Small hands grasping a rough wet terracotta clay cup or red brick off wet pavement, crisp stone/clay scrape and wet cloth shift.* |
| `sfx_chotu_pickup_heavy_block` | `foley/chotu/sfx_chotu_pickup_heavy_block.wav` | `Foley_Player` | `-6` | `0.95s` | Lifting heavy concrete/iron breaker block (for Electric Meter) | *Heavy gritty concrete and rusted iron breaker block lifted off wet stone by small straining hands, rough scraping weight, muffled child effort grunt.* |
| `sfx_chotu_throw_charge_strain` | `foley/chotu/sfx_chotu_throw_charge_strain.wav` | `Foley_Player` | `-12` | `1.10s` | Holding `[F]` to charge throw power (`0% -> 100%`) | *Short escalating physical wind-up sound: wet raincoat pulling tight, fingers tightening on stone, quiet sharp inhale of focus, subtle rising tension.* |
| `sfx_chotu_throw_release_whoosh` | `foley/chotu/sfx_chotu_throw_release_whoosh.wav` | `Foley_Player` | `-7` | `0.35s` | Releasing charged throw | *Quick snappy arm throw air whoosh with wet sleeve whip and brief breath release.* |
| `sfx_chotu_drag_crate_scrape` | `foley/chotu/sfx_chotu_drag_crate_scrape.wav` | `Foley_Player` | `-7` | `1.40s` | Pushing/pulling wooden crates or bricks across wet cobbles | *Heavy damp wooden crate scraping laboriously across rough wet cobblestones, grinding wood-on-stone friction with wet grit.* |
| `sfx_chotu_hide_enter` | `foley/chotu/sfx_chotu_hide_enter.wav` | `Foley_Player` | `-8` | `0.70s` | Holding `[H]` to slip into Hiding Spot alcove/crate | *Child slipping quickly into a tight shadowed wooden alcove/behind corrugated tin shutter, subtle wood creak, raincoat squeeze, held breath.* |
| `sfx_chotu_hide_exit` | `foley/chotu/sfx_chotu_hide_exit.wav` | `Foley_Player` | `-9` | `0.60s` | Holding `[H]` to creep back out of Hiding Spot | *Cautious slow emergence from hiding behind wet wood/shutter, gentle fabric brush, soft exhale, quiet foot plant on stone.* |
| `sfx_chotu_fear_shiver_whimper` (x2) | `foley/chotu/sfx_chotu_fear_shiver_whimper_01..02.wav` | `Foley_Player` | `-11` | `1.80s` | Idle fear animation when player stops pressing buttons | *Soft trembling child breath in cold monsoon dark, tiny shaky shiver inhale and barely audible frightened whimper, haunting and vulnerable, no dialogue words.* |
| `sfx_chotu_breath_tense_loop` (LOOP) | `foley/chotu/sfx_chotu_breath_tense_loop.ogg` | `Foley_Player` | `-14` | `8.0s` (Loop) | High tension / enemy nearby / hiding | *Seamless loop of anxious, shallow trembling child breathing in a quiet rainy alley, subtle heartbeat undertone, intimate horror realism.* |
| `sfx_player_caught_hurt_oneshot` | `foley/chotu/sfx_player_caught_hurt_oneshot.wav` | `UI_Diegetic` | `-1` | `1.10s` | Instant fatal hit / caught by enemy | *Visceral low horror impact thud combined with sharp terrified gasp cut short, dark cinematic sub-bass drop, eerie metallic ring-out.* |
| `sfx_player_death_collapse_oneshot` | `foley/chotu/sfx_player_death_collapse_oneshot.wav` | `UI_Diegetic` | `-2` | `2.40s` | Slow-motion death collapse & B&W fade | *Slow-motion cinematic horror collapse: muffled heavy wet fall onto cobblestones, echoing sub-bass boom fading into hollow ear-ringing silence as color drains.* |

---

## 3. Part B — Weather, Realistic Monsoon Rain & Thunderstorms (`Ambience_Exterior`)

| Event ID | Target Path (`res://game/assets/audio/...`) | Bus | dB | Duration | Trigger in Game | Detailed Generation Prompt |
|---|---|---|---|---|---|---|
| `amb_monsoon_alley_base_loop` (LOOP) | `ambience/global/amb_monsoon_alley_base_loop.ogg` | `Ambience_Exterior` | `-6` | `30.0s` (Loop) | Always active across outdoor monsoon streets | *Seamless 30-second stereo recording of heavy Indian monsoon rain falling in a narrow Old Delhi stone alleyway at night, water drumming on corrugated tin awnings, rushing stone gutters, dripping eaves, moody and haunting, no voices or traffic.* |
| `amb_gutter_torrent_loop` (LOOP, 3D) | `ambience/global/amb_gutter_torrent_loop.ogg` | `Ambience_Exterior` | `-8` | `12.0s` (Loop) | Spatial near flooded gutters & drains (max 14m) | *Seamless loop of fast-rushing muddy storm water surging through a concrete street gutter and swirling down an iron storm grate, turbulent dark water bubbles.* |
| `sfx_lightning_flash_crack_oneshot` | `ambience/global/sfx_lightning_flash_crack_oneshot.wav` | `Ambience_Exterior` | `-4` | `1.40s` | Forked lightning bolt flashes in storm sky | *Sharp blindingly close cloud-to-ground lightning crack, high-voltage electric whip snap followed by immediate crisp atmospheric tear.* |
| `sfx_thunder_close_boom_oneshot` (x2) | `ambience/global/sfx_thunder_close_boom_oneshot_01..02.wav` | `Ambience_Exterior` | `-1.5` | `4.50s` | Close thunderstorm rumble (`0.6s-1.2s` after bolt) | *Massive chest-shaking Old Delhi monsoon thunderclap exploding directly overhead, deep resonant sub-bass boom rolling and echoing down narrow brick alleyways.* |
| `amb_distant_thunder_roll_oneshot` (x3) | `ambience/global/amb_distant_thunder_roll_oneshot_01..03.wav` | `Ambience_Exterior` | `-3` | `5.50s` | Distant storm thunder roll (masks Chotu footsteps!) | *Deep ominous distant monsoon thunder rolling across dark night clouds, low rumbling pressure wave fading slowly into rain.* |

---

## 4. Part C — World Props, Interactions, Electric Meter Smash & Single Valve (`Foley_World`)

| Event ID | Target Path (`res://game/assets/audio/...`) | Bus | dB | Duration | Trigger in Game | Detailed Generation Prompt |
|---|---|---|---|---|---|---|
| `sfx_s1_jute_sack_rustle_oneshot` | `foley/stage01/sfx_s1_jute_sack_rustle_oneshot.wav` | `Foley_World` | `-7` | `0.55s` | Brushing past wet burlap spice sacks | *Heavy damp woven jute burlap sacks shifting and rustling with dry grain settling inside.* |
| `sfx_s1_storm_grate_rattle_oneshot` | `foley/stage01/sfx_s1_storm_grate_rattle_oneshot.wav` | `Foley_World` | `-8` | `0.45s` | Stepping on rusted iron storm grate | *Heavy cast-iron street drain grate clanking and rattling slightly in its stone frame with hollow wet echo underneath.* |
| `sfx_s1_shutter_creak_oneshot` (x2) | `foley/stage01/sfx_s1_shutter_creak_oneshot_01..02.wav` | `Foley_World` | `-8` | `1.10s` | Wind swaying fallen teal shop shutter | *Eerie rusted metal and warped wood Old Delhi shop shutter groaning and creaking slowly in monsoon wind gusts.* |
| `sfx_s1_story_diya_clue_chime` | `foley/stage01/sfx_s1_story_diya_clue_chime.wav` | `UI_Diegetic` | `-12` | `2.80s` | Inspecting extinguished clay diya clue (`[E]`) | *Haunting lonely single brass temple bell harmonic blended with a soft warm melancholic bansuri whisper, poignant memory sting.* |
| `sfx_s1_drainpipe_drip_ping` (x3) | `foley/stage01/sfx_s1_drainpipe_drip_ping_01..03.wav` | `Foley_World` | `-11` | `0.35s` | Periodic metallic drip onto tin awning | *Single heavy rainwater drop pinging sharply onto hollow rusted tin roof sheet in a quiet alley.* |
| `sfx_s2_rickshaw_frame_creak_oneshot` | `foley/stage02/sfx_s2_rickshaw_frame_creak_oneshot.wav` | `Foley_World` | `-9` | `0.65s` | Crawling/climbing over rusted auto-rickshaw frame | *Old abandoned Delhi auto-rickshaw rusted suspension springs and sheet-metal chassis groaning softly under small weight.* |
| `sfx_s2_tin_can_clatter_oneshot` | `foley/stage02/sfx_s2_tin_can_clatter_oneshot.wav` | `Foley_World` | `-4` | `1.20s` | Kicking tin-can noise trap (alerts Dog!) | *Cluster of empty rusted tin cans tumbling and clattering loudly across wet cobblestones, ringing metallic panic noise.* |
| `sfx_s2_meter_box_spark_oneshot` | `foley/stage02/sfx_s2_meter_box_spark_oneshot.wav` | `Foley_World` | `-10` | `0.45s` | Idle live Delhi electric meter box crackling in rain | *Wet exposed high-voltage street electric meter box emitting sharp electrical arc buzz and sizzling raindrop hiss.* |
| `sfx_s2_meter_box_smash_explosion` | `foley/stage02/sfx_s2_meter_box_smash_explosion.wav` | `Foley_World` | `-1.5` | `2.10s` | Heavy breaker block smashing `ElectricMeterBox_02` permanently | *Heavy concrete/iron block violently smashing a live metal electric meter box: loud metal crunch, blinding electrical short-circuit bang, shower of buzzing sparks, heavy floodlight transformer powering down into dead silence.* |
| `sfx_s2_heavy_block_thud` | `foley/stage02/sfx_s2_heavy_block_thud.wav` | `Foley_World` | `-3` | `0.65s` | Heavy concrete/iron breaker block hitting cobbles | *Dense heavy concrete block thudding heavily onto wet cobblestones with gritty stone impact and muffled splash.* |
| `sfx_s2_kulhad_clink_oneshot` | `foley/stage02/sfx_s2_kulhad_clink_oneshot.wav` | `Foley_World` | `-7` | `0.65s` | Clay kulhad cup shattering on stone (decoy distraction!) | *Fragile unglazed terracotta clay chai cup shattering sharply on wet stone into small clinking ceramic shards.* |
| `sfx_brick_impact_stone` (x2) | `foley/global/sfx_brick_impact_stone_01..02.wav` | `Foley_World` | `-5` | `0.55s` | Thrown Lakhori brick hitting ground/wall | *Solid red clay brick impacting hard wet cobblestone pavement with crisp stony crack and short tumble.* |
| `sfx_s2_valve_wheel_turn_oneshot` | `foley/stage03/sfx_s3_valve_wheel_turn_oneshot.wav` | `Foley_World` | `-5` | `1.30s` | Turning the ONLY working Steam Valve (Stage 03 Samovar Pipe) | *Rusted cast-iron pipe valve wheel squeaking and grinding laboriously as it is cranked shut, tight metallic groan and final lock clunk.* |
| `sfx_s3_steam_jet_hiss_shutdown` | `foley/stage03/sfx_s3_steam_jet_hiss_shutdown.wav` | `Foley_World` | `-4` | `1.90s` | Boiling samovar steam jet dying down when valve shuts | *Fierce high-pressure boiling steam jet hissing furiously then steadily choking down into wet bubbling silence.* |
| `sfx_wall_smash_collapse` | `foley/global/sfx_wall_smash_collapse.wav` | `Foley_World` | `0.0` | `3.20s` | Giant Colossus smashing through a `BreakableWall` | *Terrifying massive demolition impact as a giant bursts through an old Lakhori brick wall: thunderous masonry shatter, cascading wet bricks tumbling across cobbles, billowing dust rumble, sub-bass shockwave.* |

---

## 5. Part D — All Enemies & Horror Predators (`Enemies`)

| Event ID | Target Path (`res://game/assets/audio/...`) | Bus | dB | Duration | Trigger in Game | Detailed Generation Prompt |
|---|---|---|---|---|---|---|
| `sfx_rat_swarm_hiss_surge_oneshot` | `enemies/rats/sfx_rat_swarm_hiss_surge_oneshot.wav` | `Enemies` | `-2` | `1.40s` | Grounded Rat Swarm telegraphing charge from drain archway | *Dozens of agitated sewer rats shrieking, hissing, and chittering angrily inside an echoing wet stone drain right before surging out.* |
| `sfx_rat_swarm_stampede_pass` | `enemies/rats/sfx_rat_swarm_stampede_pass.wav` | `Enemies` | `-3` | `3.20s` | Rat Swarm stampeding down the alley past Chotu's hiding spot | *Swarm of dozens of wet sewer rats scurrying frantically across wet cobblestones in a terrifying wave: rapid tiny wet claws pattering, frantic squeaks, passing left-to-right stereo rush.* |
| `sfx_rat_swarm_scatter_oneshot` | `enemies/rats/sfx_rat_swarm_scatter_oneshot.wav` | `Enemies` | `-3` | `1.10s` | Rats retreating back into drain / distracted | *Startled rat pack squeaking in panic and scattering rapidly back into a wet iron culvert.* |
| `sfx_s1_distant_dog_bark_foreshadow` | `enemies/foreshadow/sfx_s1_distant_dog_bark_foreshadow.wav` | `Enemies` | `-10` | `1.50s` | Atmospheric foreshadow bark in Stage 01 | *Echoing distant stray street dog double-bark down a rain-soaked narrow Old Delhi alleyway at night, ominous and lonely.* |
| `sfx_dog_stalker_growl_alert_oneshot` | `enemies/dog/sfx_dog_stalker_growl_alert_oneshot.wav` | `Enemies` | `-4` | `1.40s` | Dog Stalker entering suspicious / searching state | *Low menacing guttural stray dog growl vibrating in the dark, wet snarling breath, predatory warning.* |
| `sfx_dog_stalker_bark_aggro_oneshot` | `enemies/dog/sfx_dog_stalker_bark_aggro_oneshot.wav` | `Enemies` | `-2` | `0.85s` | Dog Stalker spotting Chotu and beginning lethal chase | *Fierce aggressive feral street dog bark and snarl echoing sharply off brick walls, sudden jump-scare threat.* |
| `sfx_dog_stalker_paw_steps` (x3) | `enemies/dog/sfx_dog_stalker_paw_steps_01..03.wav` | `Enemies` | `-8` | `0.25s` | Grounded paw steps of prowling/running Dog | *Heavy wet dog paws with clicking nails trotting on damp cobblestone pavement, realistic spatial animal step.* |
| `sfx_giant_emerge_horror_horn` | `enemies/giant/sfx_giant_emerge_horror_horn.wav` | `Enemies` | `-1` | `4.20s` | Giant Colossus emerging from alleyway to hunt Chotu | *Bone-chilling horrific cinematic sound cue when a monstrous giant emerges from a dark alley: distorted low brass/conch horror braam, scraping rusted iron, oppressive sub-bass dread swell.* |
| `sfx_giant_heavy_footstep` (x3) | `enemies/giant/sfx_giant_heavy_footstep_01..03.wav` | `Enemies` | `-2` | `0.95s` | Every grounded stride of the hunting Giant Colossus | *Earth-shaking heavy wet footstep of a 4-meter monstrous giant walking through flooded alleyways: deep sub-bass stone thud, heavy puddle stomp, gravel rattle.* |
| `sfx_giant_roar_hunt` | `enemies/giant/sfx_giant_roar_hunt.wav` | `Enemies` | `-1.5` | `2.60s` | Giant spotting Chotu / smashing through brick wall | *Terrifying low inhuman guttural bellow/groan of a colossal shadowy stalker echoing through rain-drenched Old Delhi walls, monstrous and resonant.* |
| `sfx_giant_grab_chotu_oneshot` | `enemies/giant/sfx_giant_grab_chotu_oneshot.wav` | `Enemies` | `-1.0` | `1.35s` | Giant Colossus swooping hand down to snatch Chotu off the alley floor | *Sudden heavy air whoosh of a colossal hand snatching through rain, harsh wet cloth grip and panicked muffled child gasp, visceral horror capture.* |
| `sfx_giant_devour_bite_oneshot` | `enemies/giant/sfx_giant_devour_bite_oneshot.wav` | `Enemies` | `0.0` | `1.80s` | Giant Colossus hoisting Chotu to jaws and devouring him on lethal catch | *Chilling monstrous deep wet jaw snap and low bass impact reverberating briefly then dropping into eerie hollow tinnitus silence, psychological horror death cue.* |
| `sfx_s1_rat_surge_warning_oneshot` | `enemies/rats/sfx_s1_rat_surge_warning_oneshot.wav` | `Enemies` | `-2.0` | `2.40s` | Timed Hide-or-Die Rat Swarm warning triggered from right-side storm drain | *Ominous rising low sub-bass tension swell blended with distant echoing storm-drain flood rumble and hundreds of frenzied rat squeaks surging closer from the right stereo channel.* |
| `sfx_chotu_heartbeat_threat_loop` | `chotu/sfx_chotu_heartbeat_threat_loop.wav` | `UI_Diegetic` | `-3.0` | `4.00s` (loop) | Directional crimson screen-edge threat aura & Hide-or-Die survival countdown | *Intimate muffled terrified child heartbeat lub-dub thumping inside ears, starting tense at 85 BPM and accelerating urgently toward 135 BPM with subtle low-pass underwater ear pressure, seamless rhythmic pulse.* |
| `sfx_alley_cat_hiss_telegraph` | `enemies/cat/sfx_alley_cat_hiss_telegraph.wav` | `Enemies` | `-4` | `0.95s` | Alley Cat crouching on ledge about to pounce | *Vicious feral alley cat screeching hiss and low yowl warning before lunging off a wet wooden roof.* |
| `sfx_alley_cat_pounce_attack` | `enemies/cat/sfx_alley_cat_pounce_attack.wav` | `Enemies` | `-3` | `0.75s` | Alley Cat leaping down onto alley lane to strike | *Quick agile feral cat snarl, paws slapping wet cobbles with sharp claws scraping stone in sudden lunge.* |
| `sfx_bandar_screech_alert` | `enemies/bandar/sfx_bandar_screech_alert.wav` | `Enemies` | `-3` | `1.10s` | Rooftop Bandar spotting Chotu from parapet | *Aggressive rhesus macaque monkey loud barking chatter and shrill territorial screech on a wet Delhi rooftop.* |
| `sfx_bandar_debris_throw` | `enemies/bandar/sfx_bandar_debris_throw.wav` | `Enemies` | `-5` | `0.65s` | Bandar hurling loose brick/terracotta down at Chotu | *Monkey angry grunt + quick whoosh of hurled broken clay roof tile flying through rain.* |
| `sfx_crow_sentry_caw_alarm` | `enemies/crow/sfx_crow_sentry_caw_alarm.wav` | `Enemies` | `-3` | `1.40s` | Crow Sentry startled and alerting nearby predators | *Harsh frantic Indian house crow triple-caw alarm with sudden frantic wet wing flaps echoing off brick roofs.* |
| `sfx_pigeon_flock_wing_burst` | `enemies/pigeon/sfx_pigeon_flock_wing_burst.wav` | `Foley_World` | `-5` | `1.35s` | Pigeon Flock startled into flight | *Startled flock of city pigeons exploding upward in rain, rapid rhythmic snapping wing flaps and soft panicked coos fading skyward.* |

---

## 6. Part E — 5-Stem Adaptive Haunted Horror Music (`Music_Adaptive`)

> **CRITICAL**: All 5 stems MUST share the exact same tempo (**64 BPM**), key (**D Phrygian / Bhairav-Todi dark modal scale**), and loop length (**32 bars = 120.0 seconds** or **16 bars = 60.0 seconds**) so they play phase-locked and crossfade seamlessly!

| Stem | Target Path (`res://game/assets/audio/...`) | Mix Rule | Detailed Generation Prompt |
|---|---|---|---|
| **Stem 01 — Haunted Tanpura Drone** | `music/adaptive_act1/mus_act1_stem01_tanpura_drone_loop.ogg` | Always active (`-14 dB`) | *64 BPM, D minor / Bhairav drone, dark brooding detuned Indian tanpura and deep cello sub-drone, misty haunted Old Delhi midnight monsoon horror atmosphere, slow hypnotic unease, seamless loop, no percussion.* |
| **Stem 02 — Lonely Bansuri Motif** | `music/adaptive_act1/mus_act1_stem02_bansuri_motif_loop.ogg` | Calm exploration (`Tension 0.0 -> 0.35`) | *64 BPM, D Phrygian, solitary fragile breathy Indian bamboo bansuri flute playing sparse melancholic lullaby fragments with long eerie silences and wet night reverb, lost child horror mood, seamless loop.* |
| **Stem 03 — Sarangi Dissonance** | `music/adaptive_act1/mus_act1_stem03_sarangi_dissonance_loop.ogg` | Stalking threat (`Tension 0.30 -> 1.0`) | *64 BPM, D Phrygian, bowed Indian sarangi playing trembling dissonant microtonal slides and scraped string harmonics, creeping dread and claustrophobia like Little Nightmares in Old Delhi, seamless loop.* |
| **Stem 04 — Dholak Heartbeat** | `music/adaptive_act1/mus_act1_stem04_dholak_heartbeat_loop.ogg` | Active chase (`Tension 0.60 -> 1.0`) | *64 BPM, urgent double-time muted low Indian dholak and deep frame drum pounding like a terrified child's racing heartbeat, dark metallic chimes, relentless chase tension, seamless loop.* |
| **Stem 05 — Giant Dread Horror Layer** | `music/adaptive_act1/mus_giant_dread_horror_drone_loop.ogg` | Giant emerging/hunting (`giant_presence > 0.1`) | *64 BPM, D minor horror, terrifying oppressive sub-bass abyssal bowed brass, warped temple gong swells, eerie metallic wind screech, overwhelming Lovecraftian dread when a colossal predator stalks from the alleyway, seamless loop.* |

---

## 7. Part F — Minimal Diegetic UI (`UI_Diegetic`)

| Event ID | Target Path (`res://game/assets/audio/...`) | Bus | dB | Duration | Trigger in Game | Detailed Generation Prompt |
|---|---|---|---|---|---|---|
| `sfx_ui_checkpoint_ember_oneshot` | `ui/sfx_ui_checkpoint_ember_oneshot.wav` | `UI_Diegetic` | `-10` | `1.80s` | Reaching a glowing diya checkpoint | *Warm flickering clay oil lamp ignition crackle blended with a soft reassuring muted singing-bowl shimmer.* |
| `sfx_ui_menu_hover_oneshot` | `ui/sfx_ui_menu_hover_oneshot.wav` | `UI_Diegetic` | `-14` | `0.15s` | Moving between menu buttons | *Ultra-subtle muted wooden click / damp paper brush, dark atmospheric UI tick.* |
| `sfx_ui_menu_select_oneshot` | `ui/sfx_ui_menu_select_oneshot.wav` | `UI_Diegetic` | `-9` | `0.45s` | Confirming menu item / Start Journey | *Deep resonant muted brass thrum with warm damp wooden lock click.* |
| `sfx_ui_pause_open_close_oneshot` | `ui/sfx_ui_pause_open_close_oneshot.wav` | `UI_Diegetic` | `-12` | `0.35s` | Opening / closing Pause & Graphics Settings | *Soft airy low-pass whoosh like stepping behind a heavy wet curtain, subtle dark horror UI transition.* |

---

## 8. How We Will Stitch Your Audio Later
Once you drop your generated `.wav` and `.ogg` files into `chotu-mobile/game/assets/audio/` matching the paths above, simply tell me **"stitch the audio now"** and I will flip `AUDIO_ENABLED := true` in `audio_manager.gd`, wire up the 5-stem adaptive music & Giant Dread crossfade, and attach spatial `AudioStreamPlayer3D` emitters with zero broken paths!