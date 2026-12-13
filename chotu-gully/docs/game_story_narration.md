The opening narration works best as a **65-to-75-second dark Indian bedtime fable** spoken by Chotu’s father—starting warm and nostalgic in golden-hour Chandni Chowk before cooling into a quiet, chilling moral warning that drops the player straight into the monsoon nightmare.

### 1. The Narration Story Arc

* **Beat 1 — Ordinary Old Delhi:** Establishes Chotu as an everyday schoolboy walking home through Chandni Chowk, surrounded by familiar, bustling life—making the sudden horror feel earned rather than random.
* **Beat 2 — The Small Cruelty:** Chotu spots a tiny beetle crawling across the sunlit stones and carelessly crushes it, not out of malice, just casual childhood power over something smaller than himself.
* **Beat 3 — The Father’s Warning:** His father sees it at the doorway. Instead of shouting, he delivers a quiet, haunting warning: *never hurt the small, or God will teach you what it feels like to be small.*
* **Beat 4 — The Monsoon Dream:** Night falls, thunder cracks, and the father’s voice fades into an eerie memory echo as Chotu shrinks to three inches tall in a colossal, rain-drenched Chandni Chowk—handing control straight to the player with zero hard cuts.

---

### 2. Voice Tone & Background Sound Direction

* **Narrator Voice & Tone:** One voice throughout—a **deep, calm, mature Indian male** (Chotu's father).
* *Opening (0:00–0:20):* Warm, unhurried, slightly fond—like someone reminiscing over evening chai.
* *The Stomp & Warning (0:20–0:45):* Tempo slows by 15%, warmth drops out, voice lowers into a steady, weighty hush (never angry or shouting—quiet gravity is far scarier).
* *The Nightmare Shift (0:45–1:10):* Distant, whispered, bathed in dark room reverb and faint delay so it sounds like guilt echoing inside Chotu’s dream.


* **Background Sound Design (Keep Music Minimal):** Avoid heavy horror strings or loud jump-scare stingers. Let **real Delhi foley + silence** carry the dread:
* **Act 1:** Soft bicycle bells, distant street murmur, fluttering pigeons, steady school-shoe footsteps on cobblestones.
* **The Turning Point:** Drop *all* street ambience to near-silence for 2 seconds right after the dry crunch of the insect—silence makes players lean in.
* **Act 2:** Low evening breeze, a single distant temple bell, and a subtle **40–60 Hz sub-bass / low cello drone** creeping in at `-22 dB`.
* **Act 3:** Sharp thunderclap, sudden torrential monsoon rain slamming corrugated tin awnings, rushing drain water, and a low distant stray dog growl as gameplay begins.



---

### 3. Opening Narration Script (`.md` Format)

Copy and save this directly into your project (for example, `docs/opening_narration.md`):

```markdown
# Opening Narration & Audio Script — Chotu (Working Title)

- **Scene:** Game Intro / Prologue-to-Stage 1 Transition
- **Total Runtime:** ~70 seconds (seamless transition into playable Stage 1: Chandni Chowk)
- **Narrator:** Chotu's Father (Deep, calm, mature Indian male baritone)
- **Language Options:** English (Primary for global Steam build) + Hindi (Optional VO / Subtitle track)
- **Visual Style:** 2.5D stylized-realistic PBR (No held light/props; environmental lighting only)

---

## TTS / Voice Direction Prompt (Google AI Studio / ElevenLabs)

> **Style Prompt:** Speak as a mature, deep-voiced Indian father telling a quiet, haunting folk tale at dusk. Start warm, grounded, and unhurried. Slowly drop the warmth into a calm, solemn, hushed warning—never shouting, always measured and heavy with quiet gravity. Leave deliberate 1.5-second pauses at every ellipsis. End the final line in a soft, distant, echoing whisper.

---

## Scene-by-Scene Narration Script

### BEAT 1: Golden Hour in Chandni Chowk (`00:00 – 00:18`)

- **Visual / Camera:** Smooth 2.5D side-tracking shot moving left-to-right along a warm, sunlit Chandni Chowk lane. Dust motes float in amber afternoon light. Chotu walks home from school with his backpack, kicking small pebbles along the cobblestones.
- **Vocal Tone:** `[warm, nostalgic, unhurried]`
- **Background Sound:**
  - `amb_chandni_day.ogg` at `-16 dB` (distant street murmur, faint bicycle bell, soft pigeon coos)
  - `sfx_footsteps_stone.wav` at `-14 dB` (light, rhythmic footsteps)
  - No music.

**English Narration:**
> "In the narrow lanes of Old Delhi... where the evening sun spills like honey over broken brick... lived a boy named Chotu.
>
> Like every child, he thought the world belonged to the big... and never once looked down to see who shared the ground beneath his feet."

**Hindi Narration (Optional):**
> "Purani Dilli ki tang galiyon mein... jahan shaam ki dhoop purani eenton par ghulti thi... wahan ek ladka rehta tha — Chotu.
>
> Har bacche ki tarah, use bhi lagta tha ki duniya sirf badon ki hai... aur usne kabhi neeche jhuk kar nahi dekha ki uske kadmon ke neeche aur kaun rehta hai."

---

### BEAT 2: The Careless Stomp (`00:18 – 00:30`)

- **Visual / Camera:** Chotu stops. Camera slowly pushes in low to the cobblestones. A tiny dark glossy beetle crawls across a patch of sunlight. Chotu pauses, raises his right shoe, and carelessly stomps down on it.
- **Vocal Tone:** `[quieter, slightly colder, deliberate]`
- **Background Sound:**
  - `amb_chandni_day.ogg` fades rapidly from `-16 dB` down to `-36 dB` as the shoe lifts.
  - At `00:24`: `sfx_insect_crunch.wav` at `-6 dB` (one crisp, dry, uncomfortable snap).
  - `00:25 – 00:28`: **Near-total silence** (2.5 seconds of dead air except faint dusty wind).

**English Narration:**
> "Until one afternoon... he saw something tiny crossing his path.
>
> *(beat — stomp crunch, then silence)*
>
> It took him less than a heartbeat... to end a whole little life."

**Hindi Narration (Optional):**
> "Jab tak ek shaam... usne apne raste mein ek chhote se keede ko rengte nahi dekha.
>
> *(beat — stomp crunch, then silence)*
>
> Ek pal se bhi kam laga... ek chhoti si zindagi khatam karne mein."

---

### BEAT 3: The Father’s Shadow & Warning (`00:30 – 00:48`)

- **Visual / Camera:** A long dark shadow falls over Chotu from the doorway. Warm sunlight drains into cold blue-grey dusk. Camera dollies back slightly to reveal his father standing calmly in the shadowed wooden frame, looking down at him. Chotu lowers his head in guilt.
- **Vocal Tone:** `[low, grave, calm paternal authority — slow pacing, 0.88x speed]`
- **Background Sound:**
  - `sfx_evening_wind_bell.ogg` at `-18 dB` (distant hollow wind + one faint temple bell).
  - `mus_low_drone_cello.ogg` fades in gently from `-40 dB` to `-20 dB` (dark, sustained low note).
  - **Audio FX on Voice:** Light wooden-doorway room reverb (`Room Size: 45%`, `Wet: -12 dB`).

**English Narration:**
> "His father did not raise his voice. He only looked at the boy... and spoke softly.
>
> *(1.5-second pause)*
>
> *'Never hurt the small, Chotu... never crush what cannot fight back.*
>
> *For one day... God will make you small too... and let the world walk over you.'"*

**Hindi Narration (Optional):**
> "Uske pita ne awaaz unchi nahi ki. Bas use dekha... aur dheeme se kaha.
>
> *(1.5-second pause)*
>
> *'Chhote jeevon ko kabhi mat maarna, Chotu... jo lad nahi sakta, use kabhi mat kuchalna.*
>
> *Warna ek din... bhagwan tumhe bhi chhota bana denge... aur yeh poori duniya tum par bhaari pad jayegi.'"*

---

### BEAT 4: Nightfall & The Shrinking Dream (`00:48 – 01:00`)

- **Visual / Camera:** Dissolve to top-down view of Chotu asleep on his modest bed (no schoolbag). Rain taps against the barred window. Blue lightning cracks across the bedroom. On the flash, the camera plunges straight down through darkness into slick black cobblestones.
- **Vocal Tone:** `[hushed, eerie, fading into a dreamlike whisper]`
- **Background Sound:**
  - `sfx_rain_window_build.ogg` rises from `-24 dB` to `-12 dB`.
  - At `00:54`: `sfx_thunder_crack.wav` at `-2 dB` (sharp impact synchronized with lightning match-cut).
  - `mus_low_drone_cello.ogg` swells briefly, then drops out beneath the rain.

**English Narration:**
> "That night, the monsoon broke over Delhi...
>
> ...and inside his sleep, the walls grew taller... the shadows grew hungry... and Chotu began to shrink."

**Hindi Narration (Optional):**
> "Us raat, Dilli par baarish ka toofan toot pada...
>
> ...aur neend mein, deewarein badi hoti gayin... saaye gehre hote gaye... aur Chotu chhota hota chala gaya."

---

### BEAT 5: Stage 1 Reveal & Player Control Handoff (`01:00 – 01:12`)

- **Visual / Camera:** Camera settles into the playable 2.5D side-scrolling view in monsoon-drenched Chandni Chowk at night. Chotu—now only 3 inches tall, barefoot, hands empty—crouches beside a towering rusted auto-rickshaw tire. Rain pours off corrugated tin roofs. Far down the foggy lane under a flickering streetlamp, the giant silhouette of a stray street dog steps into view.
- **Vocal Tone:** `[distant ghostly whisper — memory echo]`
- **Background Sound:**
  - `amb_monsoon_alley_loop.ogg` at `-10 dB` (heavy rain hitting corrugated tin, gushing drain water).
  - **Audio FX on Final Echo Line:** Band-pass EQ (`300 Hz – 3,000 Hz`) + stereo delay (`0.45s`, `3 echoes`) at `-10 dB`.
  - At `01:08`: `sfx_dog_growl_distant.wav` at `-14 dB`.
  - At `01:10`: Camera locks smoothly onto Chotu. Subtle faint prompt fades in if player doesn't move after 3 seconds (`A / D` or `Left Stick` to move). **Gameplay begins.**

**English Narration (Echoing Whisper):**
> *"...God will make you small too..."*
>
> *(pause — dog growl in the fog)*
>
> *"Wake up, Chotu... survive the night."*

**Hindi Narration (Echoing Whisper):**
> *"...bhagwan tumhe bhi chhota bana denge..."*
>
> *(pause — dog growl in the fog)*
>
> *"Jaag ja, Chotu... is raat se bach kar nikal."*

---

## Audio Bus & Mixing Checklist (Godot 4)

| Audio Bus | Assigned Assets | Target Level | Godot Effects |
| :--- | :--- | :--- | :--- |
| `Voiceover` | Father narration `.ogg` | `-3 dB` to `-1 dB` | `AudioEffectReverb` (toggled higher for Beat 3 & 5) |
| `VO_Echo` | Beat 5 whispered echo tail | `-10 dB` | `AudioEffectBandPassFilter` + `AudioEffectDelay` |
| `Ambience` | Day street / Monsoon alley loops | `-16 dB` (day) / `-10 dB` (rain) | Smooth `Tween` crossfade on lightning flash |
| `SFX` | Footsteps, insect crunch, thunder, dog growl | `-14 dB` to `-2 dB` | Dry mix (spatialized via `AudioStreamPlayer3D` once gameplay starts) |
| `Music_Drone` | Low cello / sub-bass bed | `-22 dB` to `-18 dB` | `AudioEffectLowPassFilter` (`800 Hz` cutoff so it never clashes with the voice) |

```

Would you like me to write the matching **Ending / Epilogue narration script** in `.md` format next—where Chotu wakes up in morning sunlight, spares the beetle on his windowsill, and walks off to school?