# Review: FPS Combat (phase 2: art, sound, flair)

## What was missing or weak

- Art: the whole field was engine boxes. A red cube stood in for the target, a flat green slab for the floor, and two grey slabs for walls. Nothing read as a shooting range, and there was no weapon in view.
- Feedback: a shot gave no visual or audio response. Hit, miss, empty, and reload rejected only changed one small line of text in the corner, so the two rejects were easy to miss.
- Audio: none.
- HUD: one default-font label. No ammo display, no hit marker, no pause screen (Escape froze the game with no message).
- Level: only the east and west walls existed and they had no collision, so the walker could leave the field. North and south were open.
- Follow-on scene: a yellow box on a green slab, with the note in the default font.
- Demo driver: real mouse motion and clicks leaked into the scripted run (a stray click fired an extra shot and failed checks).

## What changed

- Arena from KayKit Prototype Bits: tiled floor, four walls with window and target-board pieces, collision on every wall, crates, barrels, pillars, and dummy stands with box colliders. The mark is the KayKit target on a short post. It still shrinks with each hit and hides at zero.
- First-person wand (KayKit Fantasy Weapons) held in view. Each shot kicks it back (recoil), lights a purple flare at the tip, and fires a glowing bolt to the target or to the first wall, prop, or floor along the view. Bolts throw small cubes where they land: gold on a hit, lilac on a miss.
- Hits punch and wobble the target, flash the crosshair green, and shake the view a little. Clearing the mark plays a jingle and a bigger burst, then opens the second mark after 0.45 s.
- Every rule has a notice line and a sound: Hit, Miss, `Empty! Leap to reload` (red, error tone, wand dips), `Reload rejected: rounds left` (red, error tone), `Refilled 6 / 6` (green, power-up sound, wand swings).
- HUD in m5x7 with the Hub colours (#231C37 panels, #AD41DE accent bar): status panel with mark pips, ammo panel with a count and six round pips, a start banner that explains the goal, and a "Made with Blazium" line. Escape shows a "Paused / Esc to resume" veil.
- Sky, ACES tonemap, SSAO, light fog, and glow in a shared `scenes/arena_sky.tres`, used by both scenes. Second mark scene restyled with the same floor, props, and HUD panel.
- Demo driver: `DEMO_NO_CAPTIONS=1` hides captions, captions use m5x7, and the driver unbinds real input and ignores real mouse motion so recordings are repeatable.
- README: header, screenshot, video as absolute URLs; publish and credits sections; controls and paths updated.
- Media re-recorded: preview.mp4 (with sound), screenshot.png, header.png.

## Still left

- Props are dressing only. Nothing besides the one mark can be shot, and props do not react to bolts.
- The second mark is still a placeholder scene with no player or rule, as the starter intends.
- The aim test is still a generous cone (dot >= 0.65, under 8 m), not a raycast against the target. A shot can count as a hit while the crosshair sits off the disc. This is the documented rule, so it was kept.
- The engine prints `ERROR: Parameter "t" is null.` once per gltf model on the first headless import (an importer bug in 0.6.927). A second import is clean and the models render.
- No music. No volume control in game (BootGuard.set_loudness exists for scripts).
