# *Chotu: A Diya in the Dark* — UI, HUD & Menu Image Generation Prompt Library (PC)

## How to Use This Prompt Library

1. **Always paste the Core UI Art Direction Prompt first** at the top of every generation to lock in the exact *Little Nightmares* / *Inside* diegetic restraint, Old Delhi heritage brass detailing, and midnight monsoon slate color palette.
2. **Append the specific Screen or HUD Asset Prompt** right below it.
3. **Aspect Ratio:** Generate all full-screen mockups in **16:9 (`1920x1080`)** to match the Godot 4.7 PC viewport. Generate isolated UI element sheets in **16:9** or **1:1** on a flat dark background (`#070B12`) for easy slicing into Godot `StyleBoxTexture` / `NinePatchRect` assets.

---

## Core UI Art Direction Prompt (Paste First on Every Generation)

```text
[CORE UI & HUD ART DIRECTION — CHOTU: A DIYA IN THE DARK (PC)]
Design Philosophy: Minimalist, atmospheric, diegetic PC horror-platformer UI (comparable to Little Nightmares, Inside, and Bramble: The Mountain King) fused with tactile Old Delhi heritage craftsmanship. Zero RPG clutter, zero health bars, zero minimaps, zero neon sci-fi glow.
Visual Theme & Materials: Weathered antique hammered brass hairline borders (#B8863B), soot-stained dark midnight monsoon slate panels (#0F1622 at 85-90% opacity with subtle frosted glass blur), warm off-white parchment typography (#EDE3D2), muted slate secondary text (#8E99A8), and warm diya saffron-amber focus highlights (#FF9E2C) with a soft candlelit bloom.
Typography: High-contrast, slightly distressed heritage serif font for titles and headers; ultra-clean, legible sans-serif font with subtle dark drop shadow (#05070A) for prompts, buttons, and settings.
Atmosphere: Rain-drenched Old Delhi (Chawri Bazar / Chandni Chowk) midnight monsoon aesthetic—cool slate-blue shadows (#0D1726), wet reflective cobblestones, falling rain streaks, and localized warm amber firelight.
Strict Negative Rules: NO cluttered RPG HUDs, NO health/stamina bars, NO minimaps, NO cartoonish/mobile game glossy buttons, NO bright neon cyberpunk colors, NO generic sci-fi holograms, NO watermarks.
```

---

## Section 1: In-Game Diegetic HUD Mockups (16:9 Gameplay)

### 1.1 Calm Exploration HUD (Default Gameplay State)
*Shows how clean and atmospheric the zero-clutter HUD looks during normal exploration.*
```text
[CORE UI ART DIRECTION PROMPT ABOVE]

Subject: A 16:9 widescreen PC gameplay screenshot mockup of a 2.5D atmospheric stealth-horror platformer set in a rain-soaked Old Delhi back-alley at midnight, showcasing an ultra-clean, minimalist diegetic HUD.
Scene Context: Small protagonist Chotu (wearing a damp indigo-slate kurta and holding a softly glowing brass diya) stands near a weathered wooden shipping crate beside a flooded cobblestone alley, with a blurry Old Delhi Lakhori brick archway and distant glowing golden Haveli window in the background.
HUD Elements (Strict Minimalism):
1. Soft Atmospheric Vignette: Very subtle dark rain-drenched vignette around the extreme edges of the screen.
2. World-Anchored Interact Prompt: Floating cleanly just above the wooden crate is a small, sleek rounded dark slate pill (#0F1622 at 75% opacity) with a 1px antique brass hairline border (#B8863B), displaying a crisp glowing keycap icon "[E]" in warm saffron-amber (#FF9E2C) next to the clean parchment text "Grab".
3. Subtle Onboarding Hint Toast (Bottom-Center): Near the bottom center of the screen, a whisper-quiet, borderless translucent fade bar displaying "[Ctrl] Crouch" in soft parchment white (#EDE3D2) with a subtle dark drop shadow.
4. Nothing else on screen—95% of the frame is pure, unobstructed cinematic 2.5D gameplay.
```

### 1.2 High-Tension / Predator Pursuit HUD (Tension Index `0.85+`)
*Shows how danger, noise, and stealth are communicated diegetically without numbers or meters.*
```text
[CORE UI ART DIRECTION PROMPT ABOVE]

Subject: A 16:9 widescreen PC gameplay screenshot mockup during a high-tension stealth chase in a dark, stormy Old Delhi alley, demonstrating diegetic danger feedback with zero numeric meters.
Scene Context: Chotu is crouched tightly beneath a weathered green-and-yellow Delhi auto-rickshaw chassis while a gaunt, wet feral street dog stalks inches away in the pouring rain, illuminated by a sudden cool-blue lightning flash.
Diegetic HUD & Screen-Space Feedback:
1. Tightened Tension Vignette: Heavy, moody dark midnight-blue vignette (#070B12) creeping inward from all four corners with subtle organic raindrop condensation and lens grime clinging to the glass edges.
2. Subtle Chromatic Aberration: Faint, tasteful optical lens distortion along the outer screen perimeter to convey panic and heartbeat tension.
3. Optional Accessibility Visual Sound Cue: A delicate, thin, translucent warm-red curved directional arc (#C94A38) glowing softly near the right edge of the screen, indicating the direction of the dog's growl.
4. Zero text boxes, zero health bars, zero minimaps—pure cinematic dread.
```

---

## Section 2: Menus & Overlays (16:9 PC Screens)

### 2.1 Live 3D Main Menu Diorama
*Seamless 3D title screen that transitions directly into Stage 01 gameplay.*
```text
[CORE UI ART DIRECTION PROMPT ABOVE]

Subject: A breathtaking 16:9 PC Main Menu screen for "CHOTU: A DIYA IN THE DARK" featuring a live-rendered 3D Old Delhi monsoon alley diorama.
Composition (Rule of Thirds):
- Right Two-Thirds (Live 3D Scene): Rain pours down a narrow, wet Lakhori-brick Old Delhi alley at midnight. Chotu huddles beneath a rusted corrugated tin awning beside stacked jute sacks, cupping his warm glowing brass diya. High in the misty dark background, a single ornate Haveli window glows warm golden amber (#FFAA44).
- Left Third (Minimalist UI Column): Over a soft dark gradient fade on the left side, display the game title "CHOTU" in large, elegant, subtly weathered antique gold-parchment serif lettering (#EDE3D2), with the subtitle "A DIYA IN THE DARK" spaced cleanly beneath it in smaller tracked-out uppercase letters with a thin ornate antique brass divider line (#B8863B).
- Menu Navigation List (Left-Aligned below title): Clean vertical list with generous spacing:
  * "Continue — Stage 04" (Highlighted/Focused state: glowing warm saffron-amber text #FF9E2C with a tiny minimalist brass diya-flame icon beside it and a soft warm horizontal underline)
  * "New Game" (Muted slate-parchment #8E99A8)
  * "Stage Select"
  * "Settings"
  * "Quit to Desktop"
- Bottom-Right Corner: Tiny, unobtrusive controller/keyboard hint icons ("[Enter / A] Select   [Esc / B] Back").
```

### 2.2 Pause Menu Overlay
*Centered frosted dark modal with antique brass hairline framing.*
```text
[CORE UI ART DIRECTION PROMPT ABOVE]

Subject: A 16:9 PC game Pause Menu UI overlay resting over a softly blurred, dimmed (#070B12 at 78% opacity) screenshot of a rainy Old Delhi tea-stall alley.
Center Modal Design:
- A sleek, minimalist vertical panel (#0F1622 at 90% opacity) with a 1px weathered antique brass border (#B8863B), delicate corner filigree accents (very subtle, inspired by Mughal sandstone geometry), and soft outer drop shadow.
- Top Header: "PAUSED" in refined parchment serif (#EDE3D2), with a smaller muted subtitle beneath: "Stage 03 — The Boiling Chai Bazaar" (#8E99A8) and a thin horizontal brass separator line.
- Vertical Button Stack (Centered):
  * "Resume" (Focused state: subtle warm amber glow fill, saffron-amber text #FF9E2C, crisp brass left-accent bar)
  * "Restart Last Checkpoint"
  * "Settings"
  * "Return to Main Menu"
  * "Quit to Desktop" (Muted terracotta-red hover/danger accent #C94A38)
- Clean, spacious, premium indie PC aesthetic.
```

### 2.3 Settings Menu & Diya Gamma Calibration
*Clean tabbed PC settings screen featuring the custom horror brightness calibration bar.*
```text
[CORE UI ART DIRECTION PROMPT ABOVE]

Subject: A 16:9 PC Settings Menu UI screen for a dark atmospheric horror game, laid out inside a wide, frosted midnight-slate modal container (#0F1622 at 92% opacity) framed by a thin antique brass border (#B8863B).
Layout:
- Top Navigation Tabs: "DISPLAY & GRAPHICS" (Active, highlighted in warm saffron-amber #FF9E2C with brass underline), "AUDIO", "CONTROLS & ACCESSIBILITY".
- Left/Center Settings Rows: Clean, evenly spaced rows with crisp parchment labels on the left and minimalist brass-accented dropdowns/sliders on the right:
  * Window Mode: [ Borderless Fullscreen ]
  * Resolution: [ 1920 x 1080 ]
  * Shadow Quality: [ High ]
  * Background Blur (DoF): [ On ]
  * Gamma / Brightness: [ ----●------- ] (Saffron-amber slider track and brass knob)
- Bottom Calibration Box: A dark recessed preview strip showing three small minimalist brass diya flame icons fading from nearly invisible on the left to clearly visible on the right, with small caption text: "Adjust Gamma until the left diya symbol is barely visible."
- Footer Bar: Subtle "[Esc / B] Back" and "[R / Y] Reset Defaults" prompts.
```

### 2.4 Stage Select Screen (Act I: Stages 01–10)
*Atmospheric horizontal gallery for replaying unlocked Old Delhi stages.*
```text
[CORE UI ART DIRECTION PROMPT ABOVE]

Subject: A 16:9 PC Stage Select menu screen styled like a moody, rain-streaked Old Delhi heritage gallery over a dark midnight-slate backdrop (#070B12).
Layout:
- Top Header: "ACT I — SELECT STAGE" in weathered parchment serif (#EDE3D2) with a thin brass rule.
- Center Horizontal Card Row: 4 visible tall rectangular stage cards in a horizontal scrollable strip:
  * Card 1 (Unlocked): Moody atmospheric thumbnail of a flooded back-alley, labeled "01 — The Flooded Back-Alley".
  * Card 2 (Unlocked): Moody thumbnail of an auto-rickshaw in the rain, labeled "02 — The Auto-Rickshaw Yard".
  * Card 3 (Selected / Focused): Slightly scaled up, framed by a glowing saffron-amber & antique brass border (#FF9E2C / #B8863B), showing a steaming brass samovar tea stall, labeled "03 — The Boiling Chai Bazaar".
  * Card 4 (Locked): Darkened, desaturated silhouette with a minimalist tarnished brass padlock icon in the center, labeled "04 — Locked".
- Bottom Progress Dots: 10 tiny minimalist brass dots indicating Stages 01 through 10, with the active dot glowing amber.
```

### 2.5 Demo End Overlay & Steam Wishlist Card
*Emotional, high-conversion end card after climbing the Stage 10 Haveli Drainpipe.*
```text
[CORE UI ART DIRECTION PROMPT ABOVE]

Subject: A 16:9 PC Demo Completion overlay screen resting over a cinematic, softly blurred view of Chotu looking up at a glowing Golden Haveli Window in the Old Delhi monsoon night.
Center Card Design:
- Frosted dark slate panel (#0F1622 at 88% opacity) with an ornate hairline antique brass border (#B8863B) and subtle warm top-edge glow.
- Header: "ACT I DEMO COMPLETE" in elegant parchment serif, followed by "CHOTU: A DIYA IN THE DARK" in smaller gold-amber lettering.
- Run Summary Strip: Three clean, minimalist stat columns separated by thin vertical brass hairlines:
  * "TIME PLAYED — 18:42"
  * "DEATHS — 4"
  * "STAGES CLEARED — 10 / 10"
- Primary Call-to-Action Button: A prominent, tactile warm saffron-amber & antique brass button reading "WISHLIST ON STEAM" with a subtle glow.
- Secondary Links Below: Clean horizontal row of muted parchment text buttons: "Replay Act I" | "Stage Select" | "Main Menu" | "Quit".
```

---

## Section 3: Isolated UI Asset Kit (For Godot 4.7 Implementation)

### 3.1 Modular UI Kit & Input Glyph Sprite Sheet
*Generate this to slice directly into Godot `NinePatchRect`, `StyleBoxTexture`, and dynamic `TextureRect` glyphs.*
```text
[CORE UI ART DIRECTION PROMPT ABOVE]

Subject: A clean, neatly organized 2D game UI asset kit and icon sheet arranged on a completely flat, solid dark midnight-slate background (#070B12) for easy slicing in a game engine.
Included UI Elements (Spaced cleanly apart with zero overlap):
1. Panel Frame (9-Slice Ready): One square dark slate panel (#0F1622) with a 1px weathered antique brass border (#B8863B) and subtle Mughal-inspired geometric corner notches.
2. Button States (3 Horizontal Bars): Normal (dark slate + faint brass border), Focused/Hovered (warm saffron-amber border #FF9E2C + subtle amber inner glow + tiny diya flame icon on left), and Danger/Quit (muted terracotta-red border #C94A38).
3. World Interact Pills (3 Variations): Compact rounded dark pills with brass borders showing "[E] Grab", "[F] Raise Diya", and "[X] Climb" (Xbox gamepad glyph).
4. Slider & Toggle Controls: A horizontal brass slider bar with a glowing amber fill and hammered brass circular knob; sleek On/Off toggle switches.
5. Minimalist Input Glyphs Row: Clean, high-contrast parchment-and-brass icons for Keyboard keys (E, F, C, Ctrl, Shift, Space, Esc) and Gamepad buttons (A, B, X, Y, LB, RB, LT, RT).
6. Diya Flame & Lock Icons: A tiny minimalist golden diya flame cursor icon, a tarnished brass padlock icon for locked stages, and a subtle curved red/amber sound-cue arc.
Strict Rule: Flat orthographic 2D UI presentation, crisp vector-like edges with subtle metallic brass texture, zero perspective tilt, zero background clutter.
```