# *Chotu* — Master VFX, Particle & `.gdshader` Production Bible (Act I: Stages 01–02)

* **Document ID:** `VFX_SHADERS_pc_v1.0_stage1_stage2.md`
* **Companion Documents:** `level_design_document_pc.md` (`v4.1`), `core_game_design_document_pc.md` (`v2.0`)
* **Engine & Renderer:** Godot `4.7.2+` | `Forward Mobile` | `1920x1080`
* **Scale Standard:** $1.0\text{ u} = 1.0\text{ m}$ (Chotu standing height $= 1.0\text{ u}$, playable track at $Z = 0.0$)

---

## 1. Global VFX Budget & `Forward Mobile` Rules

Because *Chotu* targets `Forward Mobile` with a strict $\le 4$ shadow-casting light budget per view, all VFX follow three rules:
1. **Zero Shadow-Casting Particles:** Every `GPUParticles3D` node must have `cast_shadow = SHADOW_CASTING_SETTING_OFF`.
2. **Shader-First Water & Rain:** Never spawn 50,000 individual 3D raindrop meshes. Combine **parallax rain-sheet shaders** (`monsoon_rain_sheet.gdshader`) with a lightweight camera-tracked `GPUParticles3D` (`amount = 800`–`1800`) and **procedural ground ripple shaders** (`wet_walkway_water.gdshader`).
3. **One-Shot Pooling for Footsteps:** Attach all Chotu movement `GPUParticles3D` nodes as children of `Chotu/VFXRig` and trigger them via `restart()` + `emitting = true` from animation tracks or physics callbacks—never `instantiate()`/`queue_free()` particles per step.

---

## 2. Core `.gdshader` Library (Copy-Paste Ready)

### 2.1 Wet Cobbles, Puddles & Dynamic Footstep Ripples
* **Filepath:** `res://assets/vfx/wet_walkway_water.gdshader`
* **Where to Use:** Apply as a `ShaderMaterial` to `WalkFloor_01A`, `WalkFloor_01B`, `WalkFloor_02A` (`wet_cob.glb`), and `PuddleZone_01`, `PuddleZone_02A`, `PuddleZone_02B`.
* **How It Works:** Darkens wet stone, lowers roughness in puddle masks, generates continuous procedural raindrop rings, and expands a live concentric ring whenever Chotu's feet hit the ground (updated via `set_shader_parameter("foot_ripple_pos", ...)`).

```glsl
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color;
uniform sampler2D normal_tex : hint_normal;
uniform sampler2D rm_tex; // R = Roughness, G = Metallic

uniform float wetness : hint_range(0.0, 1.0) = 0.85;
uniform float puddle_level : hint_range(0.0, 1.0) = 0.45;
uniform float rain_ripple_speed = 3.5;
uniform float rain_ripple_scale = 6.0;

// Dynamic Footstep Ripple (Updated from Chotu.gd)
uniform vec3 foot_ripple_pos = vec3(0.0, -99.0, 0.0);
uniform float foot_ripple_time = 10.0; // Reset to 0.0 on step, increment by delta
uniform float foot_ripple_strength : hint_range(0.0, 1.0) = 0.0; // 0.35 walk, 1.0 sprint

varying vec3 world_pos;

float hash21(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

// Procedural continuous monsoon raindrop rings
float rain_ripples(vec2 uv, float t) {
    vec2 g = floor(uv);
    vec2 f = fract(uv) - 0.5;
    float h = hash21(g);
    float cycle = fract(t * 0.65 + h);
    float dist = length(f);
    float ring = smoothstep(0.02, 0.0, abs(dist - cycle * 0.45)) * (1.0 - cycle);
    return ring;
}

void vertex() {
    world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
    vec3 base_col = texture(albedo_tex, UV).rgb;
    vec3 norm_map = texture(normal_tex, UV).rgb;
    float base_rough = texture(rm_tex, UV).r;

    // Wet stone darkening
    vec3 wet_col = base_col * mix(1.0, 0.42, wetness);

    // Raindrop micro-ripples in world space
    float r1 = rain_ripples(world_pos.xz * rain_ripple_scale, TIME * rain_ripple_speed);
    float r2 = rain_ripples(world_pos.xz * (rain_ripple_scale * 1.4) + 17.3, TIME * rain_ripple_speed * 1.15);
    float rain_ring = clamp(r1 + r2, 0.0, 1.0) * puddle_level;

    // Dynamic Chotu footstep / puddle ripple
    float foot_dist = length(world_pos.xz - foot_ripple_pos.xz);
    float wave_radius = foot_ripple_time * 1.4; // Expands at 1.4 u/s
    float foot_ring = smoothstep(0.08, 0.0, abs(foot_dist - wave_radius))
                    * exp(-foot_ripple_time * 3.2)
                    * foot_ripple_strength;

    float total_ripple = clamp(rain_ring * 0.45 + foot_ring, 0.0, 1.0);

    ALBEDO = wet_col + vec3(0.18, 0.25, 0.35) * total_ripple * 0.35;
    ROUGHNESS = mix(base_rough, 0.08, clamp(wetness * puddle_level + total_ripple, 0.0, 0.95));
    SPECULAR = mix(0.5, 0.9, wetness);
    NORMAL_MAP = mix(norm_map, vec3(0.5, 0.5, 1.0), clamp(puddle_level * 0.65, 0.0, 0.85));
    NORMAL_MAP_DEPTH = 1.0 - total_ripple * 0.4;
}
```

---

### 2.2 Chotu Moonlight Rim-Light Shader (Hands-Free Readability)
* **Filepath:** `res://assets/vfx/chotu_moonlight_rim.gdshader`
* **Where to Use:** Apply to `chotu.glb`'s raincoat material so Chotu's saffron-ochre silhouette remains readable in dark alleys without carrying a lantern or *diya*.

```glsl
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color;
uniform vec3 rim_color : source_color = vec3(0.45, 0.65, 0.95); // Cool moonlight
uniform float rim_power : hint_range(1.0, 8.0) = 3.2;
uniform float rim_intensity : hint_range(0.0, 1.5) = 0.45;
uniform float lightning_boost : hint_range(0.0, 2.0) = 0.0; // Driven by ThunderstormController

void fragment() {
    vec3 col = texture(albedo_tex, UV).rgb;
    float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), rim_power);
    vec3 rim = rim_color * fresnel * (rim_intensity + lightning_boost * 0.6);

    ALBEDO = col;
    ROUGHNESS = 0.55; // Wet stitched jute/cotton
    EMISSION = rim;
}
```

---

### 2.3 Monsoon Rain Sheet & Lightning Illumination Shader
* **Filepath:** `res://assets/vfx/monsoon_rain_sheet.gdshader`
* **Where to Use:** Apply to 2 large camera-parented `QuadMesh` planes (`Z = +1.8 u` foreground, `Z = -3.5 u` midground) inside `GullyCameraDirector`. Creates dense monsoon atmosphere at almost zero GPU cost.

```glsl
shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded;

uniform float speed = 4.2;
uniform float slant = -0.14; // -8 degrees monsoon wind slant
uniform float density = 38.0;
uniform float opacity : hint_range(0.0, 1.0) = 0.28;
uniform float lightning_flash : hint_range(0.0, 1.0) = 0.0; // 1.0 during lightning
uniform vec3 rain_color : source_color = vec3(0.55, 0.72, 0.92);

float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
    vec2 uv = UV;
    uv.x += uv.y * slant;

    vec2 grid = vec2(uv.x * density, uv.y * 6.0 - TIME * speed);
    vec2 id = floor(grid);
    vec2 f = fract(grid);

    float rand = hash(id);
    float streak_x = smoothstep(0.06, 0.0, abs(f.x - 0.5));
    float streak_y = smoothstep(0.0, 0.25, f.y) * smoothstep(1.0, 0.4, f.y);
    float drop = streak_x * streak_y * step(0.45, rand);

    // Brighten dramatically during lightning flashes
    float final_alpha = drop * (opacity + lightning_flash * 0.55);
    ALBEDO = mix(rain_color, vec3(0.92, 0.96, 1.0), lightning_flash);
    ALPHA = clamp(final_alpha, 0.0, 0.9);
}
```

---

### 2.4 Rushing Gutter Torrent & Rat-Flush Water Sheet
* **Filepath:** `res://assets/vfx/gutter_torrent_water.gdshader`
* **Where to Use:**
  * `GutterGap_01` (`X = 14.5 -> 16.7, Y = -0.8`) — lethal rushing floodwater pit.
  * `VFX_DrainFlushSheet` (`X = 66.0 -> 70.0, Y = 0.08`) — Stage 01's 7.0-second storm-water flush that washes `RatSwarm_01` up onto the arch ledges.

```glsl
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back;

uniform vec3 water_deep : source_color = vec3(0.05, 0.11, 0.18);
uniform vec3 foam_color : source_color = vec3(0.68, 0.80, 0.90);
uniform vec2 flow_dir = vec2(0.0, 2.8); // +Z toward camera
uniform float foam_threshold : hint_range(0.0, 1.0) = 0.58;

float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float a = fract(sin(dot(i, vec2(12.9898, 78.233))) * 43758.5453);
    float b = fract(sin(dot(i + vec2(1.0, 0.0), vec2(12.9898, 78.233))) * 43758.5453);
    float c = fract(sin(dot(i + vec2(0.0, 1.0), vec2(12.9898, 78.233))) * 43758.5453);
    float d = fract(sin(dot(i + vec2(1.0, 1.0), vec2(12.9898, 78.233))) * 43758.5453);
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void fragment() {
    vec2 uv1 = UV * vec2(4.0, 2.0) - TIME * flow_dir;
    vec2 uv2 = UV * vec2(8.0, 4.0) - TIME * flow_dir * 1.45;
    float n = (noise(uv1) * 0.6 + noise(uv2) * 0.4);
    float foam = smoothstep(foam_threshold, foam_threshold + 0.18, n);

    ALBEDO = mix(water_deep, foam_color, foam);
    ROUGHNESS = mix(0.12, 0.65, foam);
    ALPHA = mix(0.88, 0.98, foam);
}
```

---

### 2.5 Soft-Edged Scalding Steam & Breath Vapor Shader
* **Filepath:** `res://assets/vfx/steam_plume_soft.gdshader`
* **Where to Use:** Apply to the particle `QuadMesh` of `VFX_SteamJetHazard` (`X = 212.0`), `VFX_SamovarWisps` (`X = 215.5`), `VFX_ColdBreathVapor` (Chotu), and `VFX_DogBreathVapor` (`DogStalker_02`).

```glsl
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded;

uniform vec3 steam_color : source_color = vec3(0.85, 0.90, 0.95);
uniform float softness = 2.2;

void vertex() {
    // Billboard particle quad to always face camera
    MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
        INV_VIEW_MATRIX[0],
        INV_VIEW_MATRIX[1],
        INV_VIEW_MATRIX[2],
        MODEL_MATRIX[3]
    );
}

void fragment() {
    float dist = length(UV - vec2(0.5)) * 2.0;
    float radial = clamp(1.0 - pow(dist, softness), 0.0, 1.0);
    ALBEDO = steam_color * COLOR.rgb;
    ALPHA = radial * COLOR.a;
}
```

---

### 2.6 Tension Lens Vignette & Chromatic Aberration (Post-Process)
* **Filepath:** `res://assets/vfx/tension_lens.gdshader`
* **Where to Use:** Full-screen `ColorRect` inside `CanvasLayer` (`Layer = 10`). Driven every frame by `GullyChaosDirector`'s Tension Index $T \in [0.0, 1.0]$.

```glsl
shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float tension : hint_range(0.0, 1.0) = 0.0; // Driven by GullyChaosDirector T

void fragment() {
    vec2 uv = SCREEN_UV;
    vec2 centered = uv - 0.5;
    float dist = length(centered);

    // Chromatic aberration scales with Tension T
    float ca_offset = tension * 0.0045 * dist;
    float r = texture(screen_tex, uv + vec2(ca_offset, 0.0)).r;
    float g = texture(screen_tex, uv).g;
    float b = texture(screen_tex, uv - vec2(ca_offset, 0.0)).b;
    vec3 col = vec3(r, g, b);

    // Cold claustrophobic vignette
    float vig = smoothstep(0.35, 0.85, dist) * (0.25 + tension * 0.55);
    col = mix(col, vec3(0.02, 0.04, 0.08), vig);

    COLOR = vec4(col, 1.0);
}
```

---

### 2.7 Fail-State Death Desaturation (Post-Process)
* **Filepath:** `res://assets/vfx/death_desaturate.gdshader`
* **Where to Use:** Full-screen `ColorRect` inside `CanvasLayer` (`Layer = 11`). Animated `desat_amount: 0.0 -> 1.0` over `0.4s` when Chotu is caught by `RatSwarm_01`, `DogStalker_02`, `GutterGap_01`, or `SteamHazard_02`.

```glsl
shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float desat_amount : hint_range(0.0, 1.0) = 0.0;
uniform float fade_to_black : hint_range(0.0, 1.0) = 0.0;

void fragment() {
    vec3 col = texture(screen_tex, SCREEN_UV).rgb;
    float luma = dot(col, vec3(0.299, 0.587, 0.114));
    vec3 final_col = mix(col, vec3(luma * 0.85, luma * 0.9, luma), desat_amount);
    final_col *= (1.0 - fade_to_black);
    COLOR = vec4(final_col, 1.0);
}
```

---

## 3. Walking, Movement & Footstep Particle Systems (`GPUParticles3D`)

Attach these nodes under `Chotu/VFXRig`. All droplet particles use a tiny `SphereMesh` (`radius = 0.015`, `radial_segments = 4`, `rings = 2`) with an unshaded translucent blue-white `StandardMaterial3D` (`#7EA3C4`, `alpha = 0.75`).

| Particle Node Name | `amount` | `lifetime` | `one_shot` & `explosiveness` | Velocity, Gravity & Scale | Trigger & Shader Pairing |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **`VFX_FootstepMicroSplash`** | `6` | `0.25s` | `true` / `0.95` | `vel: 0.4–0.8 u/s` (`+Y` cone `35°`), `grav: -9.8`, `scale: 0.015–0.025` | Fires on Walk foot-plant frame. Also sets `foot_ripple_strength = 0.35` on `wet_walkway_water.gdshader`. |
| **`VFX_CrouchFootFilm`** | `2` | `0.15s` | `true` / `1.0` | `vel: 0.15 u/s`, `grav: -9.8`, `scale: 0.008` | Fires on Crouch-Creep foot-plant. Zero airborne spray; `foot_ripple_strength = 0.10`. |
| **`VFX_SprintSpray`** | `16` | `0.38s` | `true` / `0.90` | `vel: 1.4–2.2 u/s` (kicked backward opposite facing), `grav: -9.8`, `scale: 0.02–0.03` | Fires on Sprint foot-plant. Sets `foot_ripple_strength = 0.80`. |
| **`VFX_PuddleRingWalk`** | `10` | `0.35s` | `true` / `0.95` | `vel: 1.1 u/s` (upward crown), `grav: -9.8`, `scale: 0.02` | Fires when walking inside `PuddleZone_01 / 02A / 02B`. Sets `foot_ripple_strength = 0.65`. |
| **`VFX_PuddleCrownSprint`** | `28` | `0.45s` | `true` / `0.92` | `vel: 1.8–2.6 u/s` (wide crown), `grav: -9.8`, `scale: 0.025–0.04` | Fires when sprinting inside puddles. Sets `foot_ripple_strength = 1.0`. |
| **`VFX_MossGritBurst`** | `7` | `0.30s` | `true` / `0.95` | `vel: 0.5 u/s`, `grav: -9.8`, `scale: 0.012`, Color: `#4A5D3F` (damp moss) | Fires when stepping on `MossyStoneSteps` (`stairs.glb`, `X = 92.0 -> 96.0`). |
| **`VFX_JumpPushBurst`** | `12` | `0.30s` | `true` / `1.0` | `vel: 1.2 u/s` (radial ring), `grav: -9.8`, `scale: 0.018` | Fires on `jump` takeoff. |
| **`VFX_LandImpactSpray`** | `20` | `0.35s` | `true` / `1.0` | `vel: 1.6 u/s` (`angle 15°–35°` low spray), `grav: -9.8`, `scale: 0.02` | Fires on landing (`is_on_floor()` transition). Sets `foot_ripple_strength = 0.90`. |
| **`VFX_LedgeDripScrape`** | `8` | `0.45s` | `true` / `0.60` | `vel: 0.2 u/s` (straight `-Y`), `grav: -9.8`, `scale: 0.012`, Color: `#8C4A32` (Lakhori brick dust + water) | Fires at hand-contact point during two-handed ledge hoist (`kulhad_step.glb`, `kulhad_platforms.glb`). |
| **`VFX_RaincoatShake`** | `5` | `0.30s` | `true` / `0.85` | `vel: 0.6 u/s` (outward from hood), `grav: -9.8`, `scale: 0.015` | Fires on crouch enter/exit and every `4.0s` during spawn idle. |
| **`VFX_PropDragWake`** | `14` | `0.40s` | `false` (continuous while pushing) | `vel: 0.3 u/s` (rearward), `grav: -2.0`, `scale: 0.06` (`steam_plume_soft.gdshader`) | Attached to bottom corners of `RaddiCrate_02` (`push_crate.glb`, `X = 204.0 -> 216.2`). |

---

## 4. Thunderstorm & Weather Choreography

Managed by a single `ThunderstormController.gd` node in both Stage 01 and Stage 02:

1. **Continuous Rain Layering:**
   * **Near/Mid Planes:** 2 `QuadMesh` sheets running `monsoon_rain_sheet.gdshader`.
   * **3D Depth Streaks (`VFX_LightningRainSheet`):** Camera-parented `GPUParticles3D` (`amount = 800` normal, `1800` during lightning; `BoxShape` emission `18.0 x 1.0 x 8.0` at `Y = +8.0`; `vel = (-1.8, -14.0, 0.0)` for `-8°` slant; stretched thin quad `0.015 x 0.45 u`).
2. **Lightning Flash Sequence (Triggered at `X = 8.0` and every `18s–28s`):**
   * `t = 0.00s`: `Moonlight.light_energy` spikes `0.65 -> 2.40` (double-flicker curve over `0.18s`).
   * `t = 0.00s`: Set `lightning_flash = 1.0` on `monsoon_rain_sheet.gdshader` and `lightning_boost = 1.5` on `chotu_moonlight_rim.gdshader`.
   * `t = 0.00s`: Visual Exposure $E \rightarrow 1.0$ if Chotu is outside a `CrawlspaceZone`. Play `sfx_lightning_flash_crack_oneshot.wav`.
   * `t = 0.18s -> 0.55s`: Decay `Moonlight.light_energy` back to `0.65` and shader uniforms back to `0.0`.
   * `t = 1.20s`: Play `amb_distant_thunder_roll_oneshot_01.wav` and damp Chotu's Noise $N$ by `70%` for `2.5s`.
3. **Environmental Rain Drips:**
   * **`VFX_TinAwningRunoff`:** Linear `BoxShape` emitter (`length = 4.5 u`) along the front lip of `ShutteredPaanStall` (`X = 43.0, Z = -0.8`), `amount = 45`, `vel = (0, -3.5, 0)`.
   * **`VFX_ShutterDrip`:** `amount = 5`, `one_shot = true`, synced every `10.0s` with `sfx_s1_shutter_creak_oneshot_01..02.wav` on `FallenShutter_Gate` (`X = 32.0`).
   * **`VFX_ForegroundDrop`:** Single large out-of-focus droplet (`scale = 0.06`) falling from `FG_Drainpipe_01` (`(88.0, 1.5, 2.8)`), synced with `sfx_s1_drainpipe_drip_ping_01..03.wav`.

---

## 5. Small Environmental & Creature Particle Animations

| Particle Node Name | `amount` | `lifetime` | Shader / Material | Behavior & Gameplay Role |
| :--- | :--- | :--- | :--- | :--- |
| **`VFX_StoryMoteHint`** | `6` | `1.8s` | Unshaded soft circle (`#FFB347`, additive) | Gently rises `0.4 u` above `StoryClue_ClayDiya` (`(33.5, 0.0, -0.5)`) when Chotu approaches `< 1.5 u`. |
| **`VFX_RatEyeGlints`** | `18` | `0.8s` | Unshaded pinprick (`#FF3B1F`, additive, `scale 0.015`) | Twinkles inside `RatDrainArchway` (`X = 68.0`) during Phase A so players spot `RatSwarm_01` in the dark. |
| **`VFX_MeterSpark`** | `8` | `0.45s` | Unshaded stretched streak (`#66B2FF`, additive) | Fires every `5.5s` from `AlleyMeterBox_01/02` (`X = 130.0`, `186.0`) with a `0.12s` `OmniLight3D` flash. |
| **`VFX_SteamJetHazard`** | `90` | `0.55s` | `steam_plume_soft.gdshader` (`#EEF4FA`) | High-velocity downward cone (`vel Y = -6.5 u/s`) from `BoilingPipeValve` (`X = 212.0`). Scales to `0.0` over `0.6s` when `ShutoffValve_02` is closed. |
| **`VFX_SamovarWisps`** | `12` | `2.2s` | `steam_plume_soft.gdshader` (`alpha 0.25 -> 0.0`) | Slow rising warm steam (`vel Y = +0.45 u/s`) above `BrassSamovar_02` (`(215.5, 1.75, -1.6)`). |
| **`VFX_ColdBreathVapor`** | `3` | `1.0s` | `steam_plume_soft.gdshader` (`alpha 0.18 -> 0.0`) | Emits from Chotu's hood every `1.1s` whenever Tension $T > 0.4$. |
| **`VFX_DogBreathVapor`** | `4` | `1.4s` | `steam_plume_soft.gdshader` (`scale 0.18 -> 0.45`) | Rhythmic puffs synced to `sfx_dog_stalker_sleep_breath_loop.ogg` on `DogStalker_02` (`X = 154.0`). |
| **`VFX_DogWetShake`** | `25` | `0.45s` | Translucent droplet (`#7EA3C4`) | Radial burst (`vel = 2.4 u/s`) when `DogStalker_02` wakes from `SLEEPING` to `ALERTED`. |

---

## 6. Master "Where to Use Which" Placement Matrix (Stages 01 & 02)

| Stage | World Coordinate `(X, Y, Z)` | Scene Node | Assigned `.gdshader` | Assigned `GPUParticles3D` |
| :--- | :--- | :--- | :--- | :--- |
| **Global** | Camera-Tracked | `GullyCameraDirector` | `monsoon_rain_sheet.gdshader` | `VFX_LightningRainSheet` |
| **Global** | Screen Overlay | `CanvasLayer` (`L10`, `L11`) | `tension_lens.gdshader`, `death_desaturate.gdshader` | — |
| **Global** | Dynamic | `Chotu` (`chotu.glb`) | `chotu_moonlight_rim.gdshader` | All 10 Footstep/Movement VFX + `VFX_ColdBreathVapor` |
| **Stage 01** | `X = -2.0 .. 108.0` | `WalkFloor_01A`, `WalkFloor_01B` | `wet_walkway_water.gdshader` | — |
| **Stage 01** | `(14.5 -> 16.7, -0.8, 0.0)` | `GutterGap_01` | `gutter_torrent_water.gdshader` | `VFX_GutterFoamTorrent` |
| **Stage 01** | `(32.0, 0.72, 0.0)` | `FallenShutter_Gate` | — | `VFX_ShutterDrip` |
| **Stage 01** | `(33.5, 0.0, -0.5)` | `StoryClue_ClayDiya` | — | `VFX_StoryMoteHint` |
| **Stage 01** | `(43.0, 2.2, -0.8)` | `ShutteredPaanStall` | — | `VFX_TinAwningRunoff` |
| **Stage 01** | `(68.0, 0.0, 0.0)` | `RatDrainArchway` / `RatSwarm_01` | `gutter_torrent_water.gdshader` (Flush) | `VFX_RatEyeGlints`, `VFX_SurgeWarningTrickle` |
| **Stage 01** | `(88.0, 1.5, 2.8)` | `FG_Drainpipe_01` | — | `VFX_ForegroundDrop` |
| **Stage 02** | `X = 108.0 .. 224.0` | `WalkFloor_02A` | `wet_walkway_water.gdshader` | — |
| **Stage 02** | `(130.0, 2.2, -2.15)` & `(186.0, 2.4, -2.15)` | `AlleyMeterBox_01`, `AlleyMeterBox_02` | — | `VFX_MeterSpark` |
| **Stage 02** | `(154.0, 0.0, 0.0)` | `DogStalker_02` | — | `VFX_DogBreathVapor`, `VFX_DogWetShake` |
| **Stage 02** | `(204.0 -> 216.2, 0.0, 0.0)` | `RaddiCrate_02` (`push_crate.glb`) | — | `VFX_PropDragWake` |
| **Stage 02** | `(212.0, 1.8, -0.95)` | `BoilingPipeValve` (`steam_valve.glb`) | `steam_plume_soft.gdshader` | `VFX_SteamJetHazard` |
| **Stage 02** | `(215.5, 1.75, -1.6)` | `BrassSamovar_02` | `steam_plume_soft.gdshader` | `VFX_SamovarWisps` |