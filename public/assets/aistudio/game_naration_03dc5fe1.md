Yes—Chotu walking home from school in Chandni Chowk, squishing the small insect, his father warning him *"don't kill small creatures, or God will make you small,"* and that night's dream where he shrinks to tiny *Little Nightmares* scale.

Because most AI video generators (like Veo 3.1, Kling, or Sora) hold character consistency and voiceover timing best in **6–8 second shots**, here is a **3-shot animatic prompt pack** designed specifically with a **matte-grey 3D proxy (greybox) character**, native voiceover cues, and clean camera motion so you can easily match-move, rotoscope, or rebuild the final 3D character over it later in Blender or Godot.

---

### Shot 1: Chandni Chowk Walk & Squishing the Insect (6–8 sec)

*Sets up the normal-sized daylight world and the careless act.*

```text
3D game pre-visualization animatic style, cinematic 2.5D side-tracking camera moving smoothly right along a narrow golden-hour Old Delhi Chandni Chowk alley with warm sunlit weathered brick walls, shuttered shops, and hanging electrical wires. The main character is an untextured, featureless matte-grey 3D greybox proxy mannequin (small 8-year-old child proportions with clean geometric limbs, simple rounded head, carrying a blocky grey backpack, no facial details, no textures). The greybox child walks casually along the dusty cobblestone lane, stops, looks down at a tiny dark beetle crawling on the ground, raises one grey foot, and carelessly stomps down on it. Camera smoothly pushes in low toward the ground on the stomp. Consistent soft warm late-afternoon lighting, clean readable shadows on the ground for 3D character replacement later. Native audio: subtle distant Chandni Chowk street ambience, bicycle bell, soft footsteps on stone, a brief sharp crunch sound on the stomp, then sudden quiet. No background music.

```

---

### Shot 2: The Father’s Warning & Voiceover (6–8 sec)

*Delivers the moral hook and shifts the mood from warm afternoon to heavy guilt.*

```text
3D game pre-visualization animatic style, locked medium-wide shot with a very slow, smooth camera dolly-in inside a dimly lit Old Delhi doorway at dusk. Two untextured matte-grey 3D greybox proxy mannequins stand facing each other: a tall adult male greybox figure in the doorway looking down sternly, and the small 8-year-old greybox child mannequin standing with head lowered, looking at the floor. Warm evening street light spills from behind while long dark shadows stretch across the doorway. As the tall greybox father slowly gestures downward in warning, the lighting gradually cools into moody blue twilight. Clean, featureless neutral-grey surfaces on both proxy figures for easy 3D rig reference. Native audio: quiet evening wind, distant temple bells, and a calm, deep, slightly echoing Indian male voiceover speaking clearly in English: "Never crush the small, Chotu... or one day, God will make you small too." Voiceover ends with a faint low ominous drone.

```

*(Optional Hindi VO line—swap the quoted line above if you want Hindi audio: `"Chhote jeevon ko kabhi mat maarna, Chotu... warna ek din bhagwan tumhe bhi chhota bana denge."`)*

---

### Shot 3: The Nightmare Shift — Shrunk in Monsoon Chandni Chowk (6–8 sec)

*Transitions from Chotu sleeping to waking up 3 inches tall in the horror world.*

```text
3D game pre-visualization animatic style, seamless cinematic match-cut transition. Starts on a top-down shot of the small matte-grey 3D greybox child mannequin lying still on a simple blocked-out bed in a dark bedroom as thunder rumbles and blue lightning flashes through a barred window. On the lightning flash, the camera rapidly zooms out and lowers to ground level into a dark, rain-soaked Old Delhi Chandni Chowk monsoon alley at night. The same featureless matte-grey 3D greybox child mannequin now stands tiny—only 3 inches tall—beside a colossal rusted auto-rickshaw tire and deep shining rain puddles, looking up in terror as heavy monsoon rain pours down. Smooth 2.5D side-scrolling camera pull-back revealing the massive scale of the dark alley and tangled overhead wires in volumetric fog. Native audio: thunder crack, sudden heavy monsoon rain hitting corrugated tin roofs, a soft echoing whisper of the father's voice fading out ("...make you small too"), and a deep low cinematic horror bass swell.

```

---

### Single All-in-One Prompt (If You Want Everything in One 8-Second Teaser)

```text
3D game engine pre-visualization animatic in stylized-realistic atmospheric horror lighting. Smooth continuous side-tracking camera in a Chandni Chowk Old Delhi alley. A small untextured matte-grey 3D greybox proxy child mannequin (featureless smooth grey dummy, child proportions, blocky schoolbag) walks in warm dusk light, stomps on a tiny insect on the cobblestones, and freezes as a towering matte-grey adult silhouette shadow falls over him across the alley wall. Thunder cracks and the lighting snaps into a dark, rain-drenched night monsoon alley as the tiny greybox child rapidly shrinks to 3 inches tall beside a colossal rusted auto-rickshaw tire in volumetric rain fog. Native audio: distant Old Delhi evening street sounds, soft crunch, sudden quiet, a deep calm Indian father voiceover saying: "Don't hurt the small, Chotu... or God will make you small." Followed by a thunderclap and heavy pouring monsoon rain.

```

---

### Two Quick Tips Before You Add Your 3D Character Later

* **If you want to composite your 3D character directly onto the AI video:** Keep the prompt wording `"locked shot"` or `"slow smooth linear dolly"` (avoid shaky handheld cameras) so Blender’s camera tracker can solve the 3D scene cleanly—or better yet, generate the background plates **without** the greybox character at all once you like the timing, and render your Godot/Blender character pass on top with matching rain lighting.
* **If you are using the video purely as a 3D animatic / timing blueprint:** Keeping the matte-grey proxy mannequin inside the shots is ideal—you can drop the video onto a reference plane in Blender or Godot's `AnimationPlayer` to match the exact timing of the walk, stomp, head-drop, and camera pull-back with your rigged Chotu `.glb`.

Would you like me to adjust the voiceover tone (more eerie/whispered vs. warm paternal), or add Shot 4 showing the first tiny-scale chase in Chandni Chowk?



[FORMAT & VISUAL DIRECTION]
Cinematic 3D game pre-visualization animatic and cut-scene sequence rendered in a high-craft stylized-realistic PBR aesthetic inspired by Little Nightmares and Inside. 16:9 widescreen, 24fps, real-time 3D engine look with physically accurate wet surfaces, atmospheric depth, volumetric lighting, and rich environmental storytelling. Zero UI, zero HUD, zero on-screen text or subtitles, zero watermarks.

[GREYBOX PROXY CHARACTER SPECIFICATIONS — STRICT]
All characters are untextured, featureless 3D matte-grey proxy mannequins specifically designed as animation placeholders for later 3D character replacement in Blender/Godot:
1. PROTAGONIST PROXY ("CHOTU"): 8-year-old boy proportions, smooth matte neutral-grey clay shader (#808080) with subtle geometric joint bevels at shoulders, elbows, knees, and ankles for clean rig tracking. Simple smooth rounded oval head with zero facial features, zero hair, zero clothing folds or textures. In the daylight scenes, he wears a simple blocky matte-grey rectangular school backpack. His hands are completely empty at all times, arms moving freely with no held objects or props of any kind.
2. FATHER PROXY: Tall, broad-shouldered adult Indian male proportions, same untextured matte neutral-grey clay shader (#757575), smooth featureless head and limbs, casting a sharp, grounded shadow.
Both proxy figures must maintain crisp, physically accurate ground-contact shadows and consistent scale proportions across every frame so a rigged 3D character can replace them cleanly in post-production.

[SETTING & ENVIRONMENT EVOLUTION]
The world transitions seamlessly across three grounded Old Delhi environments:
- PHASE 1 (GOLDEN HOUR CHANDNI CHOWK): A narrow, authentic historic Old Delhi lane in late afternoon. Peeling ochre and weathered brick walls, rusted metal shop shutters, overhanging corrugated tin awnings, tangled black overhead electrical wires silhouetted against a dusty amber sky, worn uneven stone cobblestones, and warm diagonal shafts of late-afternoon sunlight filled with floating dust motes.
- PHASE 2 (DUSK DOORWAY & NIGHT BEDROOM): A shadowed colonial-Mughal wooden doorway transitioning into a modest, dimly lit Indian bedroom with a simple blocked-out wooden bed, plaster walls, and a barred concrete window overlooking the monsoon night sky.
- PHASE 3 (MONSOON NIGHTMARE CHANDNI CHOWK): The exact same Old Delhi alley transformed into a colossal, oppressive, rain-drenched night world. Slick black cobblestones glistening with deep reflective puddles, torrential monsoon rain pouring off rusted corrugated tin roofs like waterfalls, thick volumetric cold blue-teal fog, dim flickering warm sodium streetlamps cutting through the downpour, and massive everyday objects—a towering rusted yellow-and-black auto-rickshaw, stacked wooden crates, tin cans, and cavernous stone street drains.

[BEAT-BY-BEAT CINEMATIC TIMELINE & CAMERA BLOCKING]
Camera movement must remain mathematically smooth, deliberate, and tripod-stable (pure linear tracking, smooth slow dollies, locked static frames—no shaky handheld camera, no erratic whip pans) to preserve 3D camera-tracking accuracy.

- BEAT 1 — THE WALK HOME (00:00 to 00:06):
  A smooth 2.5D side-tracking camera glides left-to-right at child eye-level down the sunlit Chandni Chowk alley. The small matte-grey proxy child walks casually from left to right wearing his blocky grey backpack, arms swinging freely. Mid-stride, he slows down, stops, and tilts his smooth grey head downward toward a tiny, dark glossy beetle crawling slowly across a sunlit cobblestone near the edge of the drain.

- BEAT 2 — THE CARELESS STOMP (00:06 to 00:11):
  The camera performs a slow, smooth linear push-in low to the cobblestone ground, framing the tiny beetle in the foreground and the greybox child's legs behind it. The matte-grey child pauses for half a beat, raises his right grey foot deliberately, and carelessly stomps straight down onto the insect. Dust motes hang still in the golden sunbeam as his foot lifts slightly.

- BEAT 3 — THE FATHER’S SHADOW & WARNING (00:11 to 00:19):
  Abruptly, a long, looming dark shadow stretches across the cobblestones from the right, completely engulfing the small matte-grey child. The camera smoothly dollies backward and tilts slightly upward as the warm golden afternoon light cools rapidly into somber dusk twilight. Standing inside a shadowed wooden doorway is the tall matte-grey Father proxy, posture rigid and stern, head angled downward toward the child. The father slowly raises one matte-grey hand in a calm, grave downward warning gesture. The small greybox child lowers his head and pulls his shoulders inward in quiet guilt.

- BEAT 4 — NIGHTFALL & THE SHRINKING DREAM (00:19 to 00:25):
  A smooth atmospheric dissolve transitions into a locked top-down shot of the small matte-grey child (now without the backpack) lying still on a simple bed in a dark bedroom. Heavy rain begins to drum against the window. A jagged blue lightning flash illuminates the room through the barred window. On the flash, the camera executes a seamless downward plunge match-cut straight through the darkness into the wet ground of the nightmare world.

- BEAT 5 — SHRUNK IN MONSOON CHANDNI CHOWK (00:25 to 00:35):
  Camera locks into a wide 2.5D side-scrolling platformer perspective low to the glistening cobblestones, then begins a slow, dread-filled backward pull-out. The exact same featureless matte-grey child proxy now stands tiny—only three inches tall, completely empty-handed—crouching nervously beside a colossal rusted yellow-and-black auto-rickshaw tire that towers ten times his height. Monsoon rain lashes down in visible diagonal streaks, splashing violently in mirror-like puddles around his tiny grey feet. Thick volumetric mist rolls down the alley. Farther down the rain-soaked lane, partially silhouetted beneath a flickering overhead streetlamp, the massive towering silhouette of a wet stray street dog slowly steps out of the fog, sniffing the air as the tiny greybox child shrinks back into the shadow of the rickshaw tire.

[LIGHTING, LENS & RENDER QUALITY]
Shot on a 35mm anamorphic cinema lens with subtle shallow depth-of-field so background Old Delhi architecture softens into moody bokeh while the foreground plane stays razor-sharp. High-contrast chiaroscuro lighting in the nightmare half—cool cyan-slate monsoon ambience contrasted against isolated warm amber pools from distant streetlamps and shop cracks. Physically realistic water droplets, splash ripples, specular wet-brick reflections, and crisp ambient occlusion around the matte-grey proxy figures.

[VOICEOVER SCRIPT & NATIVE AUDIO DESIGN]
Clean, studio-grade spatial audio mix with zero distracting background pop music:
- (00:00–00:06): Warm, authentic distant Old Delhi afternoon ambience—faint bicycle bells, distant murmur of Chandni Chowk vendors, soft rhythmic footsteps on stone.
- (00:06–00:11): Ambient city sound gently dips; a crisp, sudden, dry crunch as the foot stomps down, followed immediately by an unsettling, heavy silence.
- (00:11–00:19): Low distant evening wind and a faint temple bell. A deep, calm, resonant Indian male voiceover (paternal, warm yet hauntingly serious, speaking slowly with natural room reverb) delivers the line clearly in English:
  "Never hurt the small, Chotu... or one day, God will make you small too."
- (00:19–00:25): Soft low cello/sub-bass drone rises; distant thunder rolls, followed by a sharp crack of lightning and sudden burst of rain.
- (00:25–00:35): Full immersive monsoon soundscape—heavy rain hammering on corrugated tin awnings, water rushing through street drains, soft wet breathing, a faint eerie echo of the father's final words ("...make you small too..."), and a low, guttural distant stray dog growl resonating through the alley.

[STRICT CONSTRAINTS]
Keep all proxy characters strictly untextured matte-grey mannequins with empty hands and zero held props or handheld light sources. Maintain steady, predictable camera motion with no erratic cuts or jitter. No cartoon or anime outlines, no bright neon colors, no text overlays, no watermarks.