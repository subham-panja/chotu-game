import type { PromptCatalogItem } from './chotuLogic';

export interface GeneratedConceptAsset {
  id: string;
  title: string;
  filename: string;
  repoPath: string;
  publicUrl: string;
  category: 'Character' | 'Enemy' | 'Prop';
  viewAngle: 'Front View' | '3/4 Side View';
  stages: string;
  glbSlot: string;
  notes: string;
}

export interface StageEntityNode {
  id: string;
  name: string;
  kind: 'crawlspace' | 'enemy' | 'hazard' | 'checkpoint' | 'interactable' | 'exit' | 'climbable';
  x: number;
  y: number;
  width: number;
  height: number;
  glbSlot: string;
  detail: string;
}

export interface StageBlueprint {
  id: number;
  code: string;
  title: string;
  scenePath: string;
  xMin: number;
  xMax: number;
  baseY: number;
  atmosphere: string;
  primaryMechanic: string;
  threats: string[];
  sfxFocus: string[];
  nodes: StageEntityNode[];
}

export interface GodotSourceFile {
  id: string;
  path: string;
  category: 'Config' | 'Core' | 'Player & Actors' | 'AI' | 'Shaders' | 'Levels';
  summary: string;
  code: string;
}

export interface AudioBusSpec {
  name: string;
  send: string;
  volumeDb: string;
  effects: string;
  usage: string;
}

export interface ShaderSpec {
  filename: string;
  target: string;
  shaderType: 'spatial' | 'canvas_item';
  summary: string;
}

export const GENERATED_CONCEPT_ASSETS: GeneratedConceptAsset[] = [
  {
    id: 'chotu-front',
    title: 'Chotu (Hands-Free Canon)',
    filename: 'chotu_front.png',
    repoPath: 'chotu-mobile/assets_concept/characters/chotu_front.png',
    publicUrl: '/assets_concept/chotu_front.png',
    category: 'Character',
    viewAngle: 'Front View',
    stages: 'All Stages (01–10)',
    glbSlot: 'chotu.glb',
    notes: 'Symmetrical front A-pose, stitched saffron-ochre hooded raincoat, barefoot, empty-handed per GDD v2.0 & Level Design v4.1.',
  },
  {
    id: 'dog-stalker',
    title: 'Pariah Dog Stalker',
    filename: 'dog_stalker_front.png',
    repoPath: 'chotu-mobile/assets_concept/enemies/dog_stalker_front.png',
    publicUrl: '/assets_concept/dog_stalker_front.png',
    category: 'Enemy',
    viewAngle: 'Front View',
    stages: 'Stages 02, 05, 10',
    glbSlot: 'dog_stalker.glb',
    notes: '6-state stealth predator (Sleep → Alert → Investigate → Stalk → Chase → Lunge). Straight-on front standing view for skeletal rigging.',
  },
  {
    id: 'crow-sentry',
    title: 'Crow Sentry',
    filename: 'crow_sentry_front.png',
    repoPath: 'chotu-mobile/assets_concept/enemies/crow_sentry_front.png',
    publicUrl: '/assets_concept/crow_sentry_front.png',
    category: 'Enemy',
    viewAngle: 'Front View',
    stages: 'Stage 06',
    glbSlot: 'crow_sentry.glb',
    notes: 'Aerial telegraphing perch sentry scanning tin rooftops and overhead power wires. Clean front perched pose on #00FF00.',
  },
  {
    id: 'delhi-rickshaw',
    title: 'Old Delhi Auto-Rickshaw',
    filename: 's02_delhi_auto_rickshaw_34.png',
    repoPath: 'chotu-mobile/assets_concept/props/s02_delhi_auto_rickshaw_34.png',
    publicUrl: '/assets_concept/s02_delhi_auto_rickshaw_34.png',
    category: 'Prop',
    viewAngle: '3/4 Side View',
    stages: 'Stage 02',
    glbSlot: 'rickshaw.glb',
    notes: 'Primary Stage 02 crawlspace chassis cover (0.76m underside clearance) sheltering Chotu from the sleeping hound.',
  },
  {
    id: 'brass-samovar',
    title: 'Brass Samovar Boiler',
    filename: 's03_brass_samovar_boiler_34.png',
    repoPath: 'chotu-mobile/assets_concept/props/s03_brass_samovar_boiler_34.png',
    publicUrl: '/assets_concept/s03_brass_samovar_boiler_34.png',
    category: 'Prop',
    viewAngle: '3/4 Side View',
    stages: 'Stages 02–03',
    glbSlot: 'samovar_kettle.glb',
    notes: 'Hammered copper/brass Old Delhi chai boiler powering rhythmic scalding steam bursts along counter walkways.',
  },
  {
    id: 'haveli-beacon',
    title: 'Haveli Jharokha Beacon',
    filename: 's01_haveli_beacon_window_34.png',
    repoPath: 'chotu-mobile/assets_concept/props/s01_haveli_beacon_window_34.png',
    publicUrl: '/assets_concept/s01_haveli_beacon_window_34.png',
    category: 'Prop',
    viewAngle: '3/4 Side View',
    stages: 'Stages 01 & 10',
    glbSlot: 'haveli_beacon.glb',
    notes: 'Warm amber-lit Agra red-sandstone Mughal jharokha window serving as Chotu’s distant home landmark across Act I.',
  },
];

export const FULL_PROMPT_CATALOG: PromptCatalogItem[] = [
  {
    id: 'cat-chotu',
    filename: 'characters/chotu_front.png',
    title: 'Chotu (Hands-Free Hero)',
    category: 'Character',
    stage: 1,
    viewAngle: 'Front View',
    status: 'Generated PNG',
    prompt: 'Single isolated stylized 3D game character, small Indian boy wearing oversized stitched saffron-ochre hooded monsoon raincoat, barefoot, empty hands in symmetrical front A-pose, straight-on front view, pure solid chroma-key green background (#00FF00), zero shadows, single view only.',
  },
  {
    id: 'cat-dog',
    filename: 'enemies/dog_stalker_front.png',
    title: 'Pariah Dog Stalker',
    category: 'Enemy',
    stage: 2,
    viewAngle: 'Front View',
    status: 'Generated PNG',
    prompt: 'Single isolated stylized 3D game creature, gaunt rain-soaked Indian pariah street dog standing facing directly forward, straight-on front view, brindle dark fur, glowing pale amber eyes, pure solid #00FF00 green background, no floor shadows.',
  },
  {
    id: 'cat-crow',
    filename: 'enemies/crow_sentry_front.png',
    title: 'Crow Sentry',
    category: 'Enemy',
    stage: 6,
    viewAngle: 'Front View',
    status: 'Generated PNG',
    prompt: 'Single isolated stylized 3D game bird, rain-slicked Old Delhi house crow perched facing directly forward, straight-on front view, matte obsidian and wet charcoal feathers, pure solid #00FF00 green background.',
  },
  {
    id: 'cat-rat',
    filename: 'enemies/rat_swarm_single_front.png',
    title: 'Sewer Rat (Swarm Unit)',
    category: 'Enemy',
    stage: 1,
    viewAngle: 'Front View',
    status: 'Prompt Ready',
    prompt: 'Single isolated stylized 3D game creature, dark damp Indian sewer rat standing facing directly forward, straight-on front view, arched spine, wet matted charcoal fur, glowing amber eyes, stylized Little-Nightmares miniature proportions, pure solid #00FF00 green background, no floor shadows, single view only.',
  },
  {
    id: 'cat-giant',
    filename: 'enemies/chai_stall_giant_front.png',
    title: 'Chai Stall / Sweeper Giant',
    category: 'Enemy',
    stage: 3,
    viewAngle: 'Front View',
    status: 'Prompt Ready',
    prompt: 'Single isolated stylized 3D game character, towering grotesque Old Delhi night watchman giant standing in symmetrical A-pose facing directly forward, straight-on front view, hunched shoulders, weathered khaki dhoti, dangling brass keychain, unnervingly long fingers, pure solid #00FF00 green background, no shadows.',
  },
  {
    id: 'cat-cat',
    filename: 'enemies/alley_cat_front.png',
    title: 'Nocturnal Alley Cat',
    category: 'Enemy',
    stage: 4,
    viewAngle: 'Front View',
    status: 'Prompt Ready',
    prompt: 'Single isolated stylized 3D game creature, sleek nocturnal Indian alley cat crouched alert facing directly forward, straight-on front view, dark tortoiseshell charcoal coat, reflective amber slit eyes, pure solid #00FF00 green background.',
  },
  {
    id: 'cat-pigeon',
    filename: 'enemies/pigeon_flock_single_front.png',
    title: 'Roosting Street Pigeon',
    category: 'Enemy',
    stage: 5,
    viewAngle: 'Front View',
    status: 'Prompt Ready',
    prompt: 'Single isolated stylized 3D game bird, damp blue-rock Old Delhi street pigeon perched facing directly forward, straight-on front view, slate-grey feathers with iridescent teal neck band, folded wings, pure solid #00FF00 green background.',
  },
  {
    id: 'cat-bandar',
    filename: 'enemies/rooftop_bandar_front.png',
    title: 'Rooftop Bandar (Macaque)',
    category: 'Enemy',
    stage: 7,
    viewAngle: 'Front View',
    status: 'Prompt Ready',
    prompt: 'Single isolated stylized 3D game creature, rain-soaked Old Delhi rhesus macaque monkey standing upright facing directly forward, straight-on front view, wet tan-grey fur, furrowed intense brow, neutral arms, pure solid #00FF00 green background.',
  },
  {
    id: 'cat-s01-beacon',
    filename: 'props/s01_haveli_beacon_window_34.png',
    title: 'Haveli Jharokha Beacon',
    category: 'Prop',
    stage: 1,
    viewAngle: '3/4 Side View',
    status: 'Generated PNG',
    prompt: 'Single 3/4 side view of carved Agra red-sandstone Old Delhi Mughal jharokha window frame with warm amber interior oil-lamp glow, wet stone filigree, pure #00FF00 green background.',
  },
  {
    id: 'cat-s01-shutter',
    filename: 'props/s01_fallen_teal_shutter_34.png',
    title: 'Fallen Teal Shop Shutter',
    category: 'Prop',
    stage: 1,
    viewAngle: '3/4 Side View',
    status: 'Prompt Ready',
    prompt: 'Single 3/4 side view of a collapsed rusted Old Delhi teal-painted corrugated rolling shop shutter wedged at a 25-degree tilt creating a low crawlspace gap beneath, weathered paint chips, hand-painted PBR 3D asset, pure #00FF00 green background.',
  },
  {
    id: 'cat-s01-diya',
    filename: 'props/s01_extinguished_clay_diya_34.png',
    title: 'Extinguished Clay Diya (Lore Clue)',
    category: 'Prop',
    stage: 1,
    viewAngle: '3/4 Side View',
    status: 'Prompt Ready',
    prompt: 'Single 3/4 side view of a wet hand-thrown terracotta clay diya oil lamp with a charred soaked cotton wick and faint soot stain, miniature Old Delhi prop, pure #00FF00 green background.',
  },
  {
    id: 'cat-s02-rickshaw',
    filename: 'props/s02_delhi_auto_rickshaw_34.png',
    title: 'Old Delhi Auto-Rickshaw',
    category: 'Prop',
    stage: 2,
    viewAngle: '3/4 Side View',
    status: 'Generated PNG',
    prompt: 'Single 3/4 side view of weathered dark green and saffron-yellow Old Delhi Bajaj auto-rickshaw with high crawlspace underside clearance, wet tires, pure #00FF00 green background.',
  },
  {
    id: 'cat-s02-crate',
    filename: 'props/s02_raddi_push_crate_34.png',
    title: 'Pushable Raddi Newspaper Crate',
    category: 'Prop',
    stage: 2,
    viewAngle: '3/4 Side View',
    status: 'Prompt Ready',
    prompt: 'Single 3/4 side view of a heavy twine-bound wooden crate stuffed with wet Hindi newspaper bundles (raddi), stylized pushable puzzle prop, pure #00FF00 green background.',
  },
  {
    id: 'cat-s02-valve',
    filename: 'props/s02_steam_valve_wheel_34.png',
    title: 'Boiler Steam Shutoff Valve',
    category: 'Prop',
    stage: 2,
    viewAngle: '3/4 Side View',
    status: 'Prompt Ready',
    prompt: 'Single 3/4 side view of a red-painted rusted cast-iron boiler steam shutoff wheel mounted on a bent brass pipe elbow, stylized PBR game prop, pure #00FF00 green background.',
  },
  {
    id: 'cat-s03-samovar',
    filename: 'props/s03_brass_samovar_boiler_34.png',
    title: 'Hammered Brass Samovar Boiler',
    category: 'Prop',
    stage: 3,
    viewAngle: '3/4 Side View',
    status: 'Generated PNG',
    prompt: 'Single 3/4 side view of ornate hammered copper and brass Old Delhi chai samovar boiler with tapered base, lid finial, and spigot, pure #00FF00 green background.',
  },
  {
    id: 'cat-s03-kulhad',
    filename: 'props/s03_cracked_giant_kulhad_alcove_34.png',
    title: 'Cracked Giant Kulhad Alcove',
    category: 'Prop',
    stage: 3,
    viewAngle: '3/4 Side View',
    status: 'Prompt Ready',
    prompt: 'Single 3/4 side view of a fractured oversized terracotta clay kulhad cup laid on its side forming a sheltering archway alcove, damp red clay texture, pure #00FF00 green background.',
  },
  {
    id: 'cat-s04-sacks',
    filename: 'props/s04_hanging_spice_sacks_34.png',
    title: 'Hanging Turmeric Spice Sacks',
    category: 'Prop',
    stage: 4,
    viewAngle: '3/4 Side View',
    status: 'Prompt Ready',
    prompt: 'Single 3/4 side view of a bulbous burlap spice sack suspended from a thick braided jute rope with golden turmeric dust staining the fabric, pure #00FF00 green background.',
  },
  {
    id: 'cat-s05-sari',
    filename: 'props/s05_hanging_sari_curtains_34.png',
    title: 'Hanging Embroidered Sari Drapes',
    category: 'Prop',
    stage: 5,
    viewAngle: '3/4 Side View',
    status: 'Prompt Ready',
    prompt: 'Single 3/4 side view of heavy damp crimson and ochre embroidered silk sari drapes hanging from a bamboo clothesline pole with a low bottom crawl gap, pure #00FF00 green background.',
  },
  {
    id: 'cat-s06-bike',
    filename: 'props/s06_roadster_bicycle_ladder_34.png',
    title: 'Rusted Roadster Bicycle Ladder',
    category: 'Prop',
    stage: 6,
    viewAngle: '3/4 Side View',
    status: 'Prompt Ready',
    prompt: 'Single 3/4 side view of a rusted vintage black Indian steel roadster bicycle leaned upright against a wall with climbable frame bars and spokes, pure #00FF00 green background.',
  },
  {
    id: 'cat-s07-tank',
    filename: 'props/s07_black_sintex_water_tank_34.png',
    title: 'Black Sintex Rooftop Tank',
    category: 'Prop',
    stage: 7,
    viewAngle: '3/4 Side View',
    status: 'Prompt Ready',
    prompt: 'Single 3/4 side view of a ribbed black plastic rooftop Sintex water tank propped on brick piers creating a wind-sheltered crawl hollow underneath, pure #00FF00 green background.',
  },
  {
    id: 'cat-s08-drum',
    filename: 'props/s08_blue_plastic_drum_34.png',
    title: 'Floating Blue HDPE Drum Raft',
    category: 'Prop',
    stage: 8,
    viewAngle: '3/4 Side View',
    status: 'Prompt Ready',
    prompt: 'Single 3/4 side view of a scuffed ribbed blue HDPE industrial water barrel floating horizontally with rope bindings, pure #00FF00 green background.',
  },
  {
    id: 'cat-s09-thela',
    filename: 'props/s09_handcart_thela_34.png',
    title: 'Old Delhi Wooden Handcart (Thela)',
    category: 'Prop',
    stage: 9,
    viewAngle: '3/4 Side View',
    status: 'Prompt Ready',
    prompt: 'Single 3/4 side view of a weathered Old Delhi wooden four-wheel pushcart (thela) with spoked iron wheels and generous under-chassis stealth clearance, pure #00FF00 green background.',
  },
  {
    id: 'cat-s09-lota',
    filename: 'props/s09_brass_lota_decoy_34.png',
    title: 'Brass Lota Audio Decoy',
    category: 'Prop',
    stage: 9,
    viewAngle: '3/4 Side View',
    status: 'Prompt Ready',
    prompt: 'Single 3/4 side view of a dented hammered brass Indian water vessel (lota) with tarnished patina, miniature interactive audio decoy prop, pure #00FF00 green background.',
  },
  {
    id: 'cat-s10-grate',
    filename: 'props/s10_haveli_iron_grate_escape_34.png',
    title: 'Bent Haveli Iron Escape Grate',
    category: 'Prop',
    stage: 10,
    viewAngle: '3/4 Side View',
    status: 'Prompt Ready',
    prompt: 'Single 3/4 side view of a tall ornate wrought-iron Haveli courtyard gate with one bent lower bar forming a child-sized escape crawl opening, pure #00FF00 green background.',
  },
  {
    id: 'cat-s10-pipe',
    filename: 'props/s10_haveli_drainpipe_34.png',
    title: 'Exterior Cast-Iron Drainpipe',
    category: 'Prop',
    stage: 10,
    viewAngle: '3/4 Side View',
    status: 'Prompt Ready',
    prompt: 'Single 3/4 side view of a tall weathered cast-iron exterior rainwater drainpipe clamped with rusted iron brackets for vertical climbing, pure #00FF00 green background.',
  },
];

export const STAGE_BLUEPRINTS: StageBlueprint[] = [
  {
    id: 1,
    code: 'STAGE 01',
    title: 'The Flooded Back-Alley',
    scenePath: 'res://game/levels/stage01_flooded_alley.tscn',
    xMin: 0,
    xMax: 110,
    baseY: 0,
    atmosphere: 'Heavy midnight monsoon downpour, slick dark cobbles, distant amber Haveli beacon.',
    primaryMechanic: 'Puddle stealth, Fallen Shutter crawl, 7-second Storm-Water Drain Flush vs RatSwarm.',
    threats: ['Gutter Torrent Pit', 'RatSwarm_01'],
    sfxFocus: ['sfx_monsoon_rain_ext_loop', 'sfx_s1_shutter_creak_oneshot', 'sfx_s1_drain_flush_surge'],
    nodes: [
      { id: 'cp1a', name: 'CP_01A (Spawn)', kind: 'checkpoint', x: 2, y: 0.2, width: 2, height: 1.5, glbSlot: 'jute_sacks.glb', detail: 'Chotu awakens barefoot beside damp jute sacks; distant Haveli beacon visible.' },
      { id: 'pud1', name: 'PuddleZone_01', kind: 'hazard', x: 11.6, y: 0, width: 3.2, height: 0.3, glbSlot: 'wet_cob.glb', detail: 'Shallow puddle teaching crouch-walk vs loud splash noise ring.' },
      { id: 'gap1', name: 'GutterGap_01', kind: 'hazard', x: 15.6, y: -0.8, width: 2.2, height: 0.8, glbSlot: 'gutter_torrent_water.gdshader', detail: '2.2m rushing monsoon drain gap requiring sprint-jump clearance.' },
      { id: 'cr1', name: 'FallenShutter_Gate', kind: 'crawlspace', x: 32, y: 0, width: 5.2, height: 1.5, glbSlot: 'collapse_pan_gate.glb', detail: '0.72m crawl gap beneath collapsed teal shutter + extinguished clay diya lore clue.' },
      { id: 'cp1b', name: 'CP_01B', kind: 'checkpoint', x: 56, y: 0.2, width: 2, height: 1.5, glbSlot: 'arched_passage.glb', detail: 'Mid-stage auto-checkpoint prior to the Rat Drain Archway.' },
      { id: 'rat1', name: 'RatSwarm_01 + DrainFlush', kind: 'enemy', x: 68, y: 0, width: 6.5, height: 1.4, glbSlot: 'rat_swarm.glb', detail: 'Hands-free counter: wait for 7-second cyclic storm-water surge to flush rats aside.' },
      { id: 'ex1', name: 'MossySteps → Exit', kind: 'exit', x: 109, y: 1.5, width: 2.2, height: 2.4, glbSlot: 'stairs.glb', detail: 'Ascends Y=0 → Y=1.2m into the Auto-Rickshaw Yard.' },
    ],
  },
  {
    id: 2,
    code: 'STAGE 02',
    title: 'The Auto-Rickshaw Yard & Chai Outskirts',
    scenePath: 'res://game/levels/stage02_rickshaw_yard.tscn',
    xMin: 110,
    xMax: 230,
    baseY: 0,
    atmosphere: 'Claustrophobic parked rickshaws, corrugated tin awnings, scalding chai steam.',
    primaryMechanic: 'Sound discipline around DogStalker_02, TinCanTrap avoidance, RaddiCrate push, SteamValve shutoff.',
    threats: ['TinCanTrap_02', 'DogStalker_02 (6-State FSM)', 'Boiling Steam Pipe'],
    sfxFocus: ['sfx_s2_rickshaw_frame_creak_oneshot', 'sfx_s2_dog_snore_loop', 'sfx_s2_tin_can_rattle'],
    nodes: [
      { id: 'cr2a', name: 'DelhiAutoRickshaw_01', kind: 'crawlspace', x: 118, y: 0, width: 4.4, height: 1.85, glbSlot: 'rickshaw.glb', detail: 'CP_02A + 0.76m underside stealth chassis hiding spot.' },
      { id: 'can2', name: 'TinCanTrap_02', kind: 'hazard', x: 138, y: 0.2, width: 1.6, height: 0.6, glbSlot: 'tin_cans.glb', detail: 'Acoustic tripwire emitting 0.95 noise impulse if walked into standing.' },
      { id: 'dog2', name: 'DogStalker_02', kind: 'enemy', x: 154, y: 0, width: 4.0, height: 1.5, glbSlot: 'dog_stalker.glb', detail: 'Sleeps under tin awning; wakes on noise > 0.45 and patrols X=128..205.' },
      { id: 'cr2b', name: 'ScrappedRickshaw_02', kind: 'crawlspace', x: 178, y: 0, width: 4.2, height: 1.6, glbSlot: 'rickshaw_scrapped.glb', detail: 'CP_02B shelter splitting the hound patrol corridor.' },
      { id: 'crate2', name: 'RaddiCrate_02', kind: 'interactable', x: 204, y: 0.55, width: 1.6, height: 1.1, glbSlot: 's02_raddi_push_crate_34.png', detail: 'Pushable crate (X=197..217.5) required to reach SteamValve_02 and Kulhad steps.' },
      { id: 'stm2', name: 'SteamValve_02 + Boiler', kind: 'hazard', x: 212, y: 1.3, width: 2.6, height: 2.2, glbSlot: 'samovar_kettle.glb', detail: 'Turn valve to permanently cut boiling steam guarding KulhadStep_Low.' },
      { id: 'ex2', name: 'KulhadPlatform → Exit', kind: 'exit', x: 229, y: 3.4, width: 2.4, height: 2.4, glbSlot: 'kulhad_platforms.glb', detail: 'Climbs Y=1.85 → Y=2.90 onto Stage 03 Chai Bazaar counters.' },
    ],
  },
  {
    id: 3,
    code: 'STAGE 03',
    title: 'The Boiling Chai Bazaar',
    scenePath: 'res://game/levels/stage03_chai_bazaar.tscn',
    xMin: 230,
    xMax: 350,
    baseY: 2.9,
    atmosphere: 'Elevated wet wooden counters, billowing amber-lit steam clouds, towering shadow.',
    primaryMechanic: 'Background Giant searchlight timing + rhythmic boiler steam cycling.',
    threats: ['Cyclic Steam Vent', 'ChaiStallGiant (Searchlight Sweep)'],
    sfxFocus: ['sfx_steam_burst_loop', 'sfx_giant_footstep_distant'],
    nodes: [
      { id: 'cp3a', name: 'CP_03A', kind: 'checkpoint', x: 234, y: 3.1, width: 2, height: 1.4, glbSlot: 'chai_counter.glb', detail: 'Elevated counter entry deck at Y=2.9m.' },
      { id: 'stm3a', name: 'Rhythmic Steam Vent', kind: 'hazard', x: 256, y: 4.2, width: 2.6, height: 1.8, glbSlot: 'steam_plume_soft.gdshader', detail: '3s burst / 3s cooldown cadence.' },
      { id: 'cr3a', name: 'CrackedKulhadAlcove', kind: 'crawlspace', x: 268, y: 2.9, width: 3.6, height: 1.5, glbSlot: 's03_cracked_giant_kulhad_alcove.glb', detail: 'Blocks Giant searchlight sightline.' },
      { id: 'g3', name: 'ChaiStallGiant', kind: 'enemy', x: 296, y: 2.9, width: 9.0, height: 3.2, glbSlot: 'giant_colossus.glb', detail: 'Sweeps 18m foreground searchlight cone from Z=-5.5 background plane.' },
      { id: 'ket3', name: 'AluminumKettleProp', kind: 'interactable', x: 316, y: 3.45, width: 1.8, height: 1.2, glbSlot: 's03_aluminum_kettle_prop_34.png', detail: 'Pushable metal kettle to reach final shutoff valve.' },
      { id: 'ex3', name: 'Exit → Halwai Lane', kind: 'exit', x: 348, y: 4.3, width: 2.2, height: 2.2, glbSlot: 'chai_counter.glb', detail: 'Transitions seamlessly into Stage 04.' },
    ],
  },
  {
    id: 4,
    code: 'STAGE 04',
    title: 'The Halwai & Spice Lane',
    scenePath: 'res://game/levels/stage04_halwai_spice_lane.tscn',
    xMin: 350,
    xMax: 470,
    baseY: 2.9,
    atmosphere: 'Turmeric-stained sacks swinging over boiling kadhai shadows, marble sweet slabs.',
    primaryMechanic: 'Swaying platform momentum + AlleyCat ambush avoidance + Brass Thali ramp.',
    threats: ['Kadhai Pit', 'AlleyCat_04 (Ledge Pouncer)'],
    sfxFocus: ['sfx_rope_creak_sway', 'sfx_cat_hiss_alert'],
    nodes: [
      { id: 'cp4a', name: 'CP_04A', kind: 'checkpoint', x: 354, y: 3.1, width: 2, height: 1.4, glbSlot: 's04_halwai_marble_slab.glb', detail: 'Entry marble counter overlooking the 26m spice pit.' },
      { id: 'sw4', name: '4× HangingSpiceSacks', kind: 'interactable', x: 400, y: 2.8, width: 20, height: 1.0, glbSlot: 's04_hanging_spice_sacks.glb', detail: 'Phase-offset swaying platforms spanning SpicePit.' },
      { id: 'cp4b', name: 'CP_04B', kind: 'checkpoint', x: 416, y: 3.1, width: 2, height: 1.4, glbSlot: 's04_halwai_marble_slab.glb', detail: 'Post-gap checkpoint before glass candy jars.' },
      { id: 'cr4', name: 'GlassCandyJarsCover', kind: 'crawlspace', x: 430, y: 2.9, width: 3.6, height: 1.5, glbSlot: 's04_glass_candy_jars.glb', detail: 'Hides Chotu beneath the AlleyCat perch line of sight.' },
      { id: 'cat4', name: 'AlleyCat_04', kind: 'enemy', x: 436, y: 5.2, width: 3.2, height: 1.2, glbSlot: 'cat.glb', detail: 'Telegraphs pounce from overhead awning if Chotu sprints past.' },
      { id: 'th4', name: 'BrassThaliStack', kind: 'interactable', x: 452, y: 3.45, width: 2.0, height: 1.1, glbSlot: 's04_brass_thali_stack_34.png', detail: 'Pushable hammered brass tray stack.' },
      { id: 'ex4', name: 'Exit → Cloth Gully', kind: 'exit', x: 468, y: 4.3, width: 2.2, height: 2.2, glbSlot: 's04_halwai_marble_slab.glb', detail: 'Drops down to Stage 05 Tailor’s Cloth Gully.' },
    ],
  },
  {
    id: 5,
    code: 'STAGE 05',
    title: "The Tailor's Cloth Gully",
    scenePath: 'res://game/levels/stage05_tailor_cloth_gully.tscn',
    xMin: 470,
    xMax: 590,
    baseY: 0,
    atmosphere: 'Wind-whipped crimson & saffron saris hanging across narrow stone gullies.',
    primaryMechanic: 'Silent crouch past PigeonFlock acoustic alarm + patrolling DogStalker_05.',
    threats: ['PigeonFlock_05 (Acoustic Alarm)', 'DogStalker_05'],
    sfxFocus: ['sfx_pigeon_wing_burst', 'sfx_wet_cloth_flap_loop'],
    nodes: [
      { id: 'cp5a', name: 'CP_05A', kind: 'checkpoint', x: 474, y: 0.2, width: 2, height: 1.5, glbSlot: 'wet_cob.glb', detail: 'Street-level cloth bazaar entry.' },
      { id: 'cr5a', name: 'HangingSariCover_01', kind: 'crawlspace', x: 494, y: 0, width: 4.8, height: 2.2, glbSlot: 's05_hanging_sari_curtains.glb', detail: 'Low silk curtain gap concealing movement.' },
      { id: 'pig5', name: 'PigeonFlock_05', kind: 'enemy', x: 514, y: 1.2, width: 4.5, height: 1.8, glbSlot: 's05_pigeon_rafter_beam.glb', detail: 'Startles if Chotu stands/sprints nearby, instantly alerting DogStalker_05.' },
      { id: 'dog5', name: 'DogStalker_05', kind: 'enemy', x: 546, y: 0, width: 4.5, height: 1.6, glbSlot: 'dog_stalker.glb', detail: 'Patrols X=520..576 between pressing tables.' },
      { id: 'cr5b', name: 'IronPressingTable', kind: 'crawlspace', x: 558, y: 0, width: 4.0, height: 1.2, glbSlot: 's05_iron_pressing_table.glb', detail: 'Tailor’s heavy wooden table crawlspace.' },
      { id: 'ex5', name: 'ClothBoltSteps → Exit', kind: 'exit', x: 588, y: 1.6, width: 2.2, height: 2.2, glbSlot: 's05_stacked_cloth_bolts.glb', detail: 'Leads to the Tangled Wire Ascent.' },
    ],
  },
  {
    id: 6,
    code: 'STAGE 06',
    title: 'The Tangled Wire Ascent',
    scenePath: 'res://game/levels/stage06_tangled_wire_ascent.tscn',
    xMin: 590,
    xMax: 710,
    baseY: 0,
    atmosphere: 'Vertical ascent across wet tin awnings and sagging Old Delhi electrical webs.',
    primaryMechanic: 'Bicycle ladder climb, catenary cable traversal, CrowSentry swoop timing.',
    threats: ['CrowSentry_06 (Aerial Swooper)'],
    sfxFocus: ['sfx_crow_caw_alert', 'sfx_wire_hum_rain'],
    nodes: [
      { id: 'cp6a', name: 'CP_06A', kind: 'checkpoint', x: 594, y: 0.2, width: 2, height: 1.5, glbSlot: 'wet_cob.glb', detail: 'Base of the vertical ascent.' },
      { id: 'cl6a', name: 'RoadsterBicycleLadder', kind: 'climbable', x: 616, y: 0, width: 2.0, height: 3.8, glbSlot: 's06_roadster_bicycle_ladder.glb', detail: 'Climbable leaned vintage roadster bicycle reaching TinRoofLedge_01.' },
      { id: 'crow6', name: 'CrowSentry_06', kind: 'enemy', x: 644, y: 5.8, width: 5.0, height: 1.4, glbSlot: 'crow_sentry.glb', detail: 'Scans 12m rooftop span; freezes Chotu into RainwaterTroughCover.' },
      { id: 'cl6b', name: 'CatenaryPowerCable', kind: 'climbable', x: 658, y: 3.4, width: 10.0, height: 1.0, glbSlot: 's06_catenary_power_cable.glb', detail: 'Sagging power wire spanning gap to JharokhaBalcony.' },
      { id: 'cr6', name: 'RainwaterTroughCover', kind: 'crawlspace', x: 678, y: 3.6, width: 3.6, height: 1.1, glbSlot: 's06_rainwater_trough_cover.glb', detail: 'Overhead cover shielding Chotu from aerial swoops.' },
      { id: 'ex6', name: 'Jharokha Exit → Rooftops', kind: 'exit', x: 706, y: 5.0, width: 2.2, height: 2.2, glbSlot: 's06_collapsed_jharokha_balcony.glb', detail: 'Ascends onto Stage 07 Bandar Rooftops.' },
    ],
  },
  {
    id: 7,
    code: 'STAGE 07',
    title: 'The Bandar Rooftops',
    scenePath: 'res://game/levels/stage07_bandar_rooftops.tscn',
    xMin: 710,
    xMax: 830,
    baseY: 3.8,
    atmosphere: 'High lightning-lit sandstone parapets battered by periodic monsoon wind gusts.',
    primaryMechanic: 'WindGustZone sheltering behind Sintex tanks + RooftopBandar evasion.',
    threats: ['MonsoonWindZone (Horizontal Push)', 'RooftopGap_07', 'RooftopBandar_07'],
    sfxFocus: ['sfx_monsoon_gust_howl', 'sfx_lightning_flash_crack_oneshot'],
    nodes: [
      { id: 'cp7a', name: 'CP_07A', kind: 'checkpoint', x: 714, y: 4.0, width: 2, height: 1.4, glbSlot: 's07_sandstone_rooftop_parapet.glb', detail: 'Exposed rooftop parapet entry.' },
      { id: 'cr7a', name: 'BlackSintexWaterTank', kind: 'crawlspace', x: 734, y: 3.8, width: 4.2, height: 2.6, glbSlot: 's07_black_sintex_water_tank.glb', detail: 'Wind-proof crawl hollow resisting MonsoonWindZone gusts.' },
      { id: 'cr7b', name: 'BrickChimneyShelter', kind: 'crawlspace', x: 760, y: 3.8, width: 3.4, height: 2.2, glbSlot: 's07_brick_chimney_stack.glb', detail: 'Second wind break before rooftop chasm.' },
      { id: 'cl7', name: 'ClotheslineSpan', kind: 'climbable', x: 780, y: 4.5, width: 9.0, height: 1.0, glbSlot: 's07_swaying_clothesline_span.glb', detail: 'High-wire crossing over RooftopGap_07.' },
      { id: 'ban7', name: 'RooftopBandar_07', kind: 'enemy', x: 804, y: 4.3, width: 3.2, height: 1.5, glbSlot: 'monkey.glb', detail: 'Territorial macaque patrolling rooftop charpai.' },
      { id: 'cr7c', name: 'BambooCharpaiCover', kind: 'crawlspace', x: 814, y: 3.8, width: 3.6, height: 0.9, glbSlot: 's07_bamboo_charpai_bed.glb', detail: 'Low rope-cot stealth crawlspace.' },
      { id: 'ex7', name: 'Drain Chute → Nala', kind: 'exit', x: 828, y: 5.2, width: 2.2, height: 2.2, glbSlot: 's07_sandstone_rooftop_parapet.glb', detail: 'Drops down into Stage 08 Flooded Storm Nala.' },
    ],
  },
  {
    id: 8,
    code: 'STAGE 08',
    title: 'The Flooded Storm Nala',
    scenePath: 'res://game/levels/stage08_flooded_storm_nala.tscn',
    xMin: 830,
    xMax: 950,
    baseY: 0,
    atmosphere: 'Swollen dark drainage canal with bobbing tea crates and blue HDPE drums.',
    primaryMechanic: 'Rhythmic floating platforming across 9 bobbing rafts + vertical culvert rung climb.',
    threats: ['FloodedNalaWater (86m Kill Pit)'],
    sfxFocus: ['sfx_gutter_torrent_loop', 'sfx_wood_raft_creak'],
    nodes: [
      { id: 'cp8a', name: 'CP_08A (Start Pier)', kind: 'checkpoint', x: 834, y: 0.2, width: 2, height: 1.5, glbSlot: 's08_broken_concrete_culvert_pier.glb', detail: 'Concrete pier launching onto the nala.' },
      { id: 'pit8', name: 'FloodedNalaWater', kind: 'hazard', x: 892, y: -1.2, width: 86, height: 1.0, glbSlot: 'gutter_torrent_water.gdshader', detail: 'Rushing storm culvert current spanning X=849..935.' },
      { id: 'rf8a', name: 'Floating Tea Crates (×5)', kind: 'interactable', x: 868, y: -0.1, width: 16, height: 0.7, glbSlot: 's08_floating_tea_crate.glb', detail: 'Buoyant slatted Assam tea chests bobbing on sine wave.' },
      { id: 'rf8b', name: 'Blue HDPE Drums (×4)', kind: 'interactable', x: 904, y: -0.1, width: 16, height: 0.7, glbSlot: 's08_blue_plastic_drum.glb', detail: 'Slippery cylindrical barrels alternating with crates.' },
      { id: 'cp8b', name: 'CP_08B (Exit Pier)', kind: 'checkpoint', x: 928, y: 0.2, width: 2, height: 1.5, glbSlot: 's08_broken_concrete_culvert_pier.glb', detail: 'Safe concrete landing.' },
      { id: 'cl8', name: 'CulvertExitLadder', kind: 'climbable', x: 944, y: 0, width: 1.8, height: 4.6, glbSlot: 's08_culvert_exit_grate_ladder.glb', detail: 'Rusted iron masonry rungs ascending to Raddi Press.' },
    ],
  },
  {
    id: 9,
    code: 'STAGE 09',
    title: 'The Raddi Press & Giant Sweeper',
    scenePath: 'res://game/levels/stage09_raddi_press.tscn',
    xMin: 950,
    xMax: 1070,
    baseY: 0,
    atmosphere: 'Soggy towers of bundled Hindi newspapers, narrow pallet hollows, sweeping lantern.',
    primaryMechanic: 'Brass Lota audio decoy distraction + GiantSweeper_09 searchlight evasion.',
    threats: ['GiantSweeper_09 (22m Sweep)'],
    sfxFocus: ['sfx_brass_lota_clang', 'sfx_giant_lantern_hum'],
    nodes: [
      { id: 'cp9a', name: 'CP_09A', kind: 'checkpoint', x: 954, y: 0.2, width: 2, height: 1.5, glbSlot: 'wet_cob.glb', detail: 'Raddi press alley entry.' },
      { id: 'cr9a', name: 'PalletHollow_01', kind: 'crawlspace', x: 974, y: 0, width: 3.8, height: 1.2, glbSlot: 's09_wooden_pallet_hollow.glb', detail: 'First dark pallet crawl shelter.' },
      { id: 'cr9b', name: 'HandcartThela', kind: 'crawlspace', x: 996, y: 0, width: 4.4, height: 1.4, glbSlot: 's09_handcart_thela.glb', detail: 'Four-wheel pushcart stealth tunnel.' },
      { id: 'dec9', name: 'BrassLotaDecoy', kind: 'interactable', x: 1018, y: 0.4, width: 1.6, height: 0.9, glbSlot: 's09_brass_lota_decoy.glb', detail: 'Tipping the brass lota rings out to lure GiantSweeper away.' },
      { id: 'g9', name: 'GiantSweeper_09', kind: 'enemy', x: 1030, y: 0, width: 10.0, height: 3.4, glbSlot: 'giant_colossus.glb', detail: 'Sweeps 22m press courtyard.' },
      { id: 'cr9c', name: 'PalletHollow_02', kind: 'crawlspace', x: 1044, y: 0, width: 3.8, height: 1.2, glbSlot: 's09_wooden_pallet_hollow.glb', detail: 'Final shelter prior to the Haveli gate.' },
      { id: 'ex9', name: 'Exit → Haveli Courtyard', kind: 'exit', x: 1068, y: 1.5, width: 2.2, height: 2.2, glbSlot: 'wet_cob.glb', detail: 'Opens onto Stage 10 climax.' },
    ],
  },
  {
    id: 10,
    code: 'STAGE 10',
    title: 'The Haveli Courtyard & Escape',
    scenePath: 'res://game/levels/stage10_haveli_courtyard.tscn',
    xMin: 1070,
    xMax: 1200,
    baseY: 0,
    atmosphere: 'Flooded red-sandstone courtyard illuminated by the warm amber Haveli jharokha.',
    primaryMechanic: 'Climax sprint-chase gauntlet combining GiantColossus, DogStalker_10, hurdles, bent grate, and drainpipe ascent.',
    threats: ['GiantColossus_10', 'DogStalker_10 (Active Chase)'],
    sfxFocus: ['stem_04_chase_percussion', 'sfx_dog_chase_bark', 'sfx_drainpipe_climb'],
    nodes: [
      { id: 'cp10a', name: 'CP_10A', kind: 'checkpoint', x: 1074, y: 0.2, width: 2, height: 1.5, glbSlot: 's10_flooded_courtyard_flagstones.glb', detail: 'Courtyard threshold.' },
      { id: 'cr10a', name: 'OverturnedMetalTub', kind: 'crawlspace', x: 1094, y: 0, width: 3.6, height: 1.2, glbSlot: 's10_overturned_metal_tub.glb', detail: 'First cover beneath GiantColossus_10.' },
      { id: 'g10', name: 'GiantColossus_10', kind: 'enemy', x: 1112, y: 0, width: 10.0, height: 3.6, glbSlot: 'giant_colossus.glb', detail: '24m sweeping courtyard sentinel.' },
      { id: 'dog10', name: 'DogStalker_10 (Awake)', kind: 'enemy', x: 1124, y: 0, width: 4.5, height: 1.6, glbSlot: 'dog_stalker.glb', detail: 'Triggers final high-tension courtyard chase.' },
      { id: 'cr10b', name: 'TinSheetBarrier', kind: 'crawlspace', x: 1164, y: 0, width: 4.4, height: 1.6, glbSlot: 's10_tin_sheet_barrier.glb', detail: 'Slide/crawl gap breaking hound pursuit.' },
      { id: 'cr10c', name: 'HaveliIronGrateEscape', kind: 'crawlspace', x: 1184, y: 0, width: 2.4, height: 3.4, glbSlot: 's10_haveli_iron_grate_escape.glb', detail: 'Bent wrought-iron bar only small Chotu can squeeze through.' },
      { id: 'cl10', name: 'HaveliDrainpipe → Finale', kind: 'exit', x: 1194, y: 0, width: 2.0, height: 7.0, glbSlot: 's10_haveli_drainpipe.glb', detail: '7.2m vertical pipe climb to the glowing home jharokha window.' },
    ],
  },
];

export const AUDIO_BUS_LAYOUT: AudioBusSpec[] = [
  { name: 'Master', send: 'Output', volumeDb: '0.0 dB', effects: 'Limiter (-0.5 dB ceiling)', usage: 'Global peak protection across mobile speakers & headphones' },
  { name: 'Ambience_Exterior', send: 'Master', volumeDb: '-3.0 dB', effects: 'LowPassFilter (1400 Hz dynamic) + Reverb', usage: 'Monsoon downpour, wind gusts, muffled automatically inside crawlspaces' },
  { name: 'Ambience_Interior', send: 'Master', volumeDb: '-4.0 dB', effects: 'Room Reverb', usage: 'Enclosed shelter resonance, tin awning drips, culvert echo' },
  { name: 'Foley_Player', send: 'Master', volumeDb: '0.0 dB', effects: 'Dry', usage: 'Barefoot cobble/puddle footsteps, crouch rustle, ledge hoist, crate drag' },
  { name: 'Foley_World', send: 'Master', volumeDb: '-1.5 dB', effects: 'Stereo Panner', usage: 'Shutter creak, rickshaw chassis groan, tin cans, steam bursts, brass lota' },
  { name: 'Enemies', send: 'Master', volumeDb: '+1.0 dB', effects: 'High-Priority Bus', usage: 'Dog snores/growls/barks, crow caws, rat scurry, giant footsteps' },
  { name: 'Music_Adaptive', send: 'Master', volumeDb: '-2.5 dB', effects: '4-Stem Crossfader', usage: 'Tanpura Drone, Bansuri/Sarangi, Tabla/Dhol Pulse, Chase Percussion' },
  { name: 'UI_Diegetic', send: 'Master', volumeDb: '-3.0 dB', effects: 'Dry', usage: 'Subtle wood-click menu hover, checkpoint chime, pause transition' },
];

export const SHADER_SPECS: ShaderSpec[] = [
  { filename: 'wet_walkway_water.gdshader', target: 'Cobbles & Flagstones', shaderType: 'spatial', summary: 'Animated concentric raindrop ripple normals with low-roughness puddle Fresnel reflections.' },
  { filename: 'chotu_moonlight_rim.gdshader', target: 'Chotu Saffron Raincoat', shaderType: 'spatial', summary: 'Cool moonlight rim highlight keeping Chotu’s miniature silhouette readable in pitch-dark gullies.' },
  { filename: 'monsoon_rain_sheet.gdshader', target: 'Layered 2.5D Rain Planes', shaderType: 'spatial', summary: 'Scrolling slanted raindrop streaks with wind shear angle synced to ThunderstormController.' },
  { filename: 'gutter_torrent_water.gdshader', target: 'Drain & Nala Kill Pits', shaderType: 'spatial', summary: 'Fast-scrolling foam-streaked monsoon runoff water shader.' },
  { filename: 'steam_plume_soft.gdshader', target: 'Chai Boiler & Pipe Vents', shaderType: 'spatial', summary: 'Soft depth-faded rising vapor plume with warm amber rim tint.' },
  { filename: 'tension_lens.gdshader', target: 'Fullscreen HUD Post-FX', shaderType: 'canvas_item', summary: 'Tension-driven vignette darkening, subtle radial breath pulse, and chromatic edge split.' },
  { filename: 'death_desaturate.gdshader', target: 'Instant Respawn Transition', shaderType: 'canvas_item', summary: 'Rapid grayscale desaturation wash over 0.6s before seamless checkpoint restore.' },
];

export const GODOT_SOURCE_PREVIEWS: GodotSourceFile[] = [
  {
    id: 'project-godot',
    path: 'chotu-mobile/project.godot',
    category: 'Config',
    summary: 'Godot 4.7 Forward Mobile renderer, Jolt Physics 3D, 6 named physics layers, unified PC/Gamepad/Touch InputMap, 6 Autoloads.',
    code: `config_version=5

[application]
config/name="Chotu"
run/main_scene="res://game/ui/main_menu_diorama.tscn"
config/features=PackedStringArray("4.7", "Mobile")

[audio]
buses/default_bus_layout="res://default_bus_layout.tres"
driver/mix_rate=48000

[autoload]
GullyEventBus="*res://addons/gully_core/core/event_bus.gd"
PlatformBridge="*res://addons/gully_core/core/platform_bridge.gd"
GullyChaosDirector="*res://addons/gully_core/core/gully_chaos_director.gd"
CheckpointManager="*res://addons/gully_core/core/checkpoint_manager.gd"
GullyAudioManager="*res://addons/gully_core/core/audio_manager.gd"
StageProgressManager="*res://addons/gully_core/core/stage_progress_manager.gd"

[physics]
3d/physics_engine="Jolt Physics"
3d/default_gravity=24.0

[rendering]
renderer/rendering_method="mobile"
textures/vram_compression/import_etc2_astc=true`,
  },
  {
    id: 'chotu-controller',
    path: 'chotu-mobile/addons/gully_core/actors/chotu_controller_25d.gd',
    category: 'Player & Actors',
    summary: 'Hands-free 2.5D CharacterBody3D with coyote jump, automatic ledge hoist, push/pull props, cable climb, noise/exposure signals, and attach_glb_model() hook.',
    code: `class_name ChotuController25D
extends CharacterBody3D
## Canonical hands-free Chotu controller (GDD v2.0 + Level Design v4.1)

@export var walk_speed: float = 3.2
@export var crouch_speed: float = 1.65
@export var sprint_speed: float = 5.4
@export var jump_velocity: float = 9.4
@export var coyote_time: float = 0.14
@export var jump_buffer_time: float = 0.14

@onready var graybox_visuals: Node3D = $GrayboxVisuals
@onready var model_mount: Node3D = $ModelMount
var anim_player: AnimationPlayer = null

func attach_glb_model(glb_scene: PackedScene) -> void:
	for child in model_mount.get_children():
		child.queue_free()
	var inst := glb_scene.instantiate()
	model_mount.add_child(inst)
	graybox_visuals.visible = false
	anim_player = _find_animation_player(inst)

func _play_anim(clip: StringName) -> void:
	if anim_player and anim_player.has_animation(clip):
		if anim_player.current_animation != clip:
			anim_player.play(clip, 0.15)`,
  },
  {
    id: 'chaos-director',
    path: 'chotu-mobile/addons/gully_core/core/gully_chaos_director.gd',
    category: 'Core',
    summary: 'Deterministic stealth tension director driving adaptive 4-stem music, camera FOV tighten, and tension_lens.gdshader.',
    code: `extends Node
## GullyChaosDirector — Deterministic Tension Index T in [0, 1]
## T = clamp(0.35*N + 0.25*E + 0.15*H + 0.25*P, 0, 1)

var noise_level: float = 0.0
var enemy_proximity: float = 0.0
var light_exposure: float = 0.15
var pacing_pressure: float = 0.10
var tension_index: float = 0.0
var thunder_mask_timer: float = 0.0
var lightning_flash_timer: float = 0.0

func _process(delta: float) -> void:
	thunder_mask_timer = maxf(0.0, thunder_mask_timer - delta)
	lightning_flash_timer = maxf(0.0, lightning_flash_timer - delta)
	var eff_n := noise_level * (0.35 if thunder_mask_timer > 0.0 else 1.0)
	var eff_h := clampf(light_exposure + (0.45 if lightning_flash_timer > 0.0 else 0.0), 0.0, 1.0)
	var target := clampf(0.35 * eff_n + 0.25 * enemy_proximity + 0.15 * eff_h + 0.25 * pacing_pressure, 0.0, 1.0)
	tension_index = lerpf(tension_index, target, clampf(delta * 4.5, 0.0, 1.0))
	GullyEventBus.tension_changed.emit(tension_index)`,
  },
  {
    id: 'dog-stalker',
    path: 'chotu-mobile/addons/gully_core/ai/dog_stalker.gd',
    category: 'AI',
    summary: '6-state Pariah Dog Stalker FSM reacting to GullyEventBus noise impulses, lightning exposure, and crawlspace occlusion.',
    code: `class_name DogStalker
extends CharacterBody3D

enum State { SLEEP, ALERT, INVESTIGATE, STALK, CHASE, LUNGE }
var state: State = State.SLEEP
@export var start_sleeping: bool = true
@export var hearing_radius: float = 11.5
@export var patrol_min_x: float = 128.0
@export var patrol_max_x: float = 205.0

func _on_noise_emitted(pos: Vector3, intensity: float, _source: StringName) -> void:
	var dist := global_position.distance_to(pos)
	if dist <= hearing_radius * maxf(0.45, intensity):
		_last_heard_x = pos.x
		if state == State.SLEEP and intensity >= 0.42:
			_transition(State.ALERT)
			GullyAudioManager.play_sfx("sfx_s2_dog_wake_growl")`,
  },
  {
    id: 'audio-manager',
    path: 'chotu-mobile/addons/gully_core/core/audio_manager.gd',
    category: 'Core',
    summary: 'Full 8-bus SFX router + 4-stem adaptive Indian music mixer + crawlspace LPF muffle + procedural WAV fallback synth.',
    code: `extends Node
## GullyAudioManager — Maps all SFX IDs to real WAV/OGG paths with automatic procedural fallback
## until final audio assets are pushed to res://game/assets/audio/

func set_crawlspace_muffle(inside: bool) -> void:
	var idx := AudioServer.get_bus_index("Ambience_Exterior")
	if idx == -1 or AudioServer.get_bus_effect_count(idx) == 0:
		return
	var lpf := AudioServer.get_bus_effect(idx, 0) as AudioEffectLowPassFilter
	if lpf:
		lpf.cutoff_hz = 620.0 if inside else 1400.0`,
  },
  {
    id: 'tension-shader',
    path: 'chotu-mobile/game/assets/vfx/tension_lens.gdshader',
    category: 'Shaders',
    summary: 'Fullscreen canvas_item post-process shader driven by GullyChaosDirector tension_index.',
    code: `shader_type canvas_item;

uniform float tension : hint_range(0.0, 1.0) = 0.0;
uniform float flash_amount : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 centered = uv - vec2(0.5);
	float dist = length(centered);
	float pulse = sin(TIME * (2.5 + tension * 6.5)) * 0.03 * tension;
	float vig = smoothstep(0.35 - tension * 0.12, 0.88, dist + pulse);
	vec3 dark_tint = mix(vec3(0.02, 0.03, 0.06), vec3(0.14, 0.03, 0.03), tension);
	vec3 col = mix(vec3(0.0), dark_tint, vig * (0.28 + tension * 0.52));
	col += vec3(0.75, 0.86, 1.0) * flash_amount * 0.45;
	COLOR = vec4(col, clamp(vig * (0.26 + tension * 0.52) + flash_amount * 0.35, 0.0, 0.85));
}`,
  },
];
