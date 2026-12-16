# Credits

All art, music and sound in this game was made by people and comes from free,
properly licensed packs. No AI-generated art or audio is used.

## Art

### Tiny 16: Basic
- **Author:** Lanea Zimmerman (Sharm)
- **Source:** https://opengameart.org/content/tiny-16-basic
- **License:** CC-BY 4.0 (https://creativecommons.org/licenses/by/4.0/). The pack is also offered as CC-BY 3.0 and OGA-BY 3.0.
- **Attribution asked for by the author:** "Please credit Lanea Zimmerman." The author waived the anti-DRM clause of CC-BY 3.0.
- **Files used, unchanged:**
  - `assets/art/tiny16/basictiles.png`: map tiles, the terminal sign and the beacon torch
  - `assets/art/tiny16/characters.png`: the player, Ada, Pip (the ghost) and Byte (the slime), with walking animations
- **Changes:** Ram, Monty, Hex, Sudo, Var, Flo, Indy, Charlie, Dixie, Root, Elif,
  Whilma, Def, Imogen, Classy, Tracey, Lambda and Kernel are recoloured
  versions of the two people in `characters.png`; Nona is a recoloured ghost
  and Pickle a recoloured slime. Bugsy is the pack's bat, unchanged. The game swaps colours at run
  time (`scripts/character_frames.gd`); the PNG files themselves are unchanged.
- **App icon:** `assets/icon.png` is the pack's torch tile and player sprite,
  copied pixel for pixel onto a plain frame and scaled up by
  `tools/make_icon.gd`. Nothing in it is newly drawn or AI-generated.
- **Downloaded:** 2026-12-12

## Music

### Chiptune Adventures (4 Chiptunes: Adventure)
- **Author:** Juhani Junkala (SubspaceAudio)
- **Source:** https://opengameart.org/content/4-chiptunes-adventure
- **License:** CC0 (https://creativecommons.org/publicdomain/zero/1.0/)
- **Files used** (renamed, otherwise unchanged): `assets/audio/music/stage1.ogg`
  (track 1, "Stage 1"), `stage2.ogg` (track 2, "Stage 2"), `title.ogg` (track 4, "Stage Select").
  The author's notes are in `assets/audio/music/INFO-music.txt`.
- **Downloaded:** 2026-12-12

## Sound effects

### The Essential Retro Video Game Sound Effects Collection [512 sounds]
- **Author:** Juhani Junkala (SubspaceAudio)
- **Source:** https://opengameart.org/content/512-sound-effects-8-bit-style
- **License:** CC0 (https://creativecommons.org/publicdomain/zero/1.0/)
- **Files used** (renamed, otherwise unchanged), in `assets/audio/sfx/`:
  `text.wav` (sfx_menu_move1), `select.wav` (sfx_menu_select1),
  `correct.wav` (sfx_sounds_powerup3), `wrong.wav` (sfx_sounds_error1),
  `fanfare.wav` (sfx_sounds_fanfare1), `talk.wav` (sfx_sounds_interaction1),
  `door.wav` (sfx_movement_dooropen1). The author's notes are in `INFO-sfx.txt`.
- **Downloaded:** 2026-12-12

## Controller, keyboard and mouse pictures

### Input Prompts
- **Author:** Kenney (www.kenney.nl)
- **Source:** https://kenney.nl/assets/input-prompts (version 1.5A)
- **License:** CC0 (https://creativecommons.org/publicdomain/zero/1.0/); the
  pack's license file is `assets/controls/License-Kenney-Input-Prompts.txt`.
- **Files used, unchanged,** in `assets/controls/`: the vector (SVG)
  versions of the Xbox Series, DualShock 4, DualSense, Nintendo Switch Pro
  and Switch 2 Pro controller pictures (the Switch 2 one saved as
  `controller_switch2_pro.svg`); the button, stick, D-pad and touchpad
  icons for those controllers; and the keyboard and mouse pictures. Godot draws them at a
  larger size when importing, so they stay sharp.
- **Downloaded:** 2026-12-15

## Font

### OpenDyslexic
- **Author:** Abbie Gonzalez (https://opendyslexic.org)
- **Source:** https://github.com/antijingoist/opendyslexic
- **License:** SIL Open Font License 1.1; the license is in
  `assets/fonts/OpenDyslexic-OFL.txt`.
- **File used, unchanged:** `assets/fonts/OpenDyslexic-Regular.otf`, for the
  Font setting.
- **Downloaded:** 2026-12-15

## Engine

Made with Godot Engine (https://godotengine.org), MIT licence.

## Python content

The mission text comes from Trail Station, the LibGDX version of this game
(https://github.com/LeftTrigger23/PythonTextAdventure_LibGDX).
