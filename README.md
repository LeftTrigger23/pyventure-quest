# Pyventure Quest

A 2D top-down pixel-art adventure that teaches core Python to high school
students. Walk around, talk to people, and solve Python challenges.

Pyventure Quest is a fresh rebuild, in Godot 4, of the Java/LibGDX game
**Trail Station** ([PythonTextAdventure_LibGDX](https://github.com/LeftTrigger23/PythonTextAdventure_LibGDX)).
The LibGDX version stays as the reference. Trail Station lives on as the first
area of this game, where Ada asks you to relight the beacon.

## What the prototype has
- One small map, built from a text layout in `scripts/world_map.gd`.
- A player who walks with arrows/WASD, or toward your finger while you hold the
  screen. On desktop, holding the mouse button does the same.
- Ada, an NPC with the first mission, **Signal the beacon**. A wrong answer
  shows a hint and lets you try again. The right answer shows a recap with a
  Python example, and the beacon lights up.

## Run it on a Mac
You need Godot 4.8 (`brew install --cask godot`).

From the editor: open Godot, choose **Import**, pick this folder's `project.godot`,
then press **F5** (or the ▶ Play button).

From Terminal:

```bash
godot --path ~/AndroidStudioProjects/PyventureQuest
```

### Controls
| Action | Keyboard | Touch / mouse |
|---|---|---|
| Walk | Arrows or WASD | Hold the screen where you want to go |
| Talk (when next to someone) | E, Space or Enter | Tap **Talk** |
| Choose an answer | 1 or 2 | Tap the answer |
| Continue | Enter or Space | Tap **Continue** |

## Automated playthrough
`tests/playthrough.tscn` walks to Ada using key and touch input, picks the wrong
answer and then the right one, and saves screenshots to
`~/Library/Application Support/Godot/app_userdata/Pyventure Quest/screenshots/`.

```bash
godot --path ~/AndroidStudioProjects/PyventureQuest res://tests/playthrough.tscn
```

`tests/edge_cases.tscn` checks collisions, talking out of range, movement
locked during dialogue, the touch Talk button, and that the dialogue fits
desktop, phone and tablet screens. It prints PASS/FAIL for each check and exits
with code 1 if any fail. Keep the mouse off the test window while it runs.

```bash
godot --path ~/AndroidStudioProjects/PyventureQuest res://tests/edge_cases.tscn
```

## Export (macOS, Windows, Android, iOS)
`export_presets.cfg` has presets for all four platforms. Builds go to `build/`,
which git ignores. Before the first export:

1. **Export templates** (once per Godot version): in Godot, open
   **Editor → Manage Export Templates → Download and Install**.
2. **Android:** Godot is set to use JDK 17 and the Android SDK from Homebrew.
   You can check this in **Editor Settings → Export → Android**:
   - Java SDK Path: `/opt/homebrew/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home`
   - Android SDK Path: `/opt/homebrew/share/android-commandlinetools`
3. **iOS (sideloading with a free Apple ID):** add your Apple ID in
   **Xcode → Settings → Accounts**. In Godot's iOS preset, enter your Team ID
   under *App Store Team ID*. The preset exports an Xcode project ("export
   project only"): open it in Xcode, pick your iPhone, and press Run. Apps
   signed with a free account stop opening after 7 days; run again from Xcode
   to re-sign them.
4. Use **Project → Export**, pick a preset, then **Export Project**.

Signing keys and export credentials (`.godot/export_credentials.cfg`,
keystores, `.p12`, provisioning profiles) are kept out of git by `.gitignore`.

## Project layout
```
assets/art/tiny16/   pixel art (see CREDITS.md)
scenes/              main, player and NPC scenes
scripts/             game code; missions.gd holds the Python challenges
tests/               automated playthrough
```

## Adding the next missions
`scripts/missions.gd` already contains three of the LibGDX game's missions.
To add an NPC, place another `scenes/npc.tscn` in `scenes/main.tscn`, set its
`mission_id`, and connect its `player_nearby_changed` signal the way `main.gd`
does for Ada.

## Credits
See [CREDITS.md](CREDITS.md). Art: Tiny 16: Basic by Lanea Zimmerman, CC-BY 4.0.
