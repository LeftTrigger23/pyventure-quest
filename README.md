# Pyventure Quest

A 2D top-down pixel-art adventure that teaches core Python to high school
students. Walk around, talk to people, and solve Python challenges.

Pyventure Quest is a fresh rebuild, in Godot 4, of the Java/LibGDX game
**Trail Station** ([PythonTextAdventure_LibGDX](https://github.com/LeftTrigger23/PythonTextAdventure_LibGDX)).
The LibGDX version stays as the reference. Trail Station lives on as the first
area of Stage 2, where Ada asks you to relight the beacon.

## Platforms
- **macOS:** playable now (Apple Silicon and Intel).
- **Windows:** playable now (64-bit, one `PyventureQuest.exe`), tested on a
  Windows PC with Xbox, PlayStation-mode and Switch-mode controllers.
  [docs/windows-testing.md](docs/windows-testing.md) is the prompt used for
  that testing, by a Claude Code session on the PC.
- **Download:** the latest Mac and Windows builds are on the
  [Releases](https://github.com/LeftTrigger23/pyventure-quest/releases) page.
- **Android and iOS:** coming soon. Export presets exist, but these builds are
  not tested yet.
- **Controllers:** Xbox, DualShock 4 (PS4), DualSense (PS5), Switch Pro and
  Switch 2 Pro, over USB or Bluetooth. Godot reads them directly (through
  SDL), so no extra drivers such as DS4Windows or Steam are needed. The game
  switches hints, icons and the Controls tab to whichever controller was used
  last. On Switch controllers, A confirms and B goes back by their printed
  letters, as on a Switch, even with an Xbox pad connected too. Some
  third-party pads in Switch mode put A at the bottom; the letters still
  match.

## What's in the game
**Stage 1 · The Archive** (the prologue), where a new game starts:
- Four lessons: what a computer is (Ram), what a program is (Pip), why Python
  (Monty), and a history hall of six exhibits (Hex).
- An optional knowledge test at the end of the stage (Sudo): 5 questions,
  4 right earns the Stage 1 badge. Passing it also opens the door, so you can
  skip lessons you already know.
- One optional, harder topic: binary (Byte). A sign warns you first, and it
  never blocks your way. Finishing it earns a star.
- Finish the lessons, or pass the test, and the door opens to Stage 2.

**Stage 2 · Trail Station** (Basic Python), through the Archive door:
- Six lessons along the road, two checks each: starting Python and the beacon
  (Ada), variables and names (Var), data types (Flo), lists (Indy), strings
  and tuples (Charlie), and dictionaries (Dixie).
- An optional knowledge test at the east gate (Root): 5 questions from 12,
  4 right earns the Stage 2 badge and also opens the gate.
- Two optional, harder topics in the grove, behind a warning sign: other data
  types, `None` and sets (Nona), and files (Pickle). Each earns a star.
- The gate leads to Stage 3.

**Stage 3 · The Citadel** (Advanced Python), through Root's gate:
- Five lessons: conditions (Elif), loops (Whilma), functions (Def), modules
  (Imogen) and classes (Classy).
- An optional knowledge test with Kernel: 4 of 5 right earns the Stage 3
  badge and also opens the final door.
- Three optional, harder topics in the east wing: errors (Tracey),
  debugging (Bugsy) and advanced functions (Lambda).
- The final door leads to the ending, which lists the badges and stars you
  earned. You can keep exploring afterwards.

Every stage ends with an optional test and has optional, harder topics:
1 in Stage 1, 2 in Stage 2 and 3 in Stage 3. The plans are in
[docs/](docs/).

## Saving
- **3 save slots.** New game asks for a slot and the player's name. **Load
  game** lists each slot's name, stage and when it was last played.
  **Continue** opens the most recently played slot.
- **Autosave** (on by default) saves after every lesson and door. Turn it off
  in **Settings**.
- **Game menu** (Esc, or **Menu** at the top right): Resume, **Save**,
  Settings, **Save and exit**. With autosave off and unsaved progress, it also
  offers **Exit without saving**.
- **Closing the window** (or Cmd+Q) with autosave off and unsaved progress
  asks first: **Save and quit**, **Quit without saving** or **Keep playing**,
  even in the middle of a conversation. Closing again quits.

## Settings
On the title screen, or in the game menu (Esc → Settings):
- **Text size:** Normal, Large or Extra large, for all conversation and
  lesson text. At the larger sizes, answers are stacked in a column.
- **Music** and **Effects** volume sliders (0–100%).
- **Sound** on/off (also the M key) and **Autosave** on/off.
- **Window** (Mac and Windows): **Fit screen** (the default: the largest
  sharp size that fits), 960×540, 1280×720, 1600×900, 1920×1080, 2560×1440
  or 3840×2160 (sizes bigger than the screen are left out), or **Full
  screen**. F11 or Alt+Enter switches full screen on and off. The game is
  drawn at 320×180 and scaled by whole numbers, so pixels stay sharp; on
  1366×768, 16:10, 4:3 and ultrawide screens it shows a little more of the
  map instead of stretching.
- **Text speed:** Instant, Fast or Slow. With Fast or Slow, the first press of
  Continue shows the whole page.
- **Font:** Standard or OpenDyslexic, a font designed for readers with dyslexia.
- **High contrast:** black panels, white outlined text and a thick yellow
  outline on the selected button.
- **Controls:** a page with the keyboard and mouse, Xbox, DualShock 4,
  DualSense, Switch Pro and Switch 2 Pro layouts, each controller with its
  picture and what every button does. Moving onto a tab shows its page. On
  the Keyboard tab you can change keys (Reset keys puts them back). Arrow keys,
  Space, Enter and Esc always work too.
- A save from v0.1 moves into slot 1 automatically.

## Play on a Mac
1. Download the **macOS zip** (for example PyventureQuest-v0.5-macOS.zip) from the
   [latest release](https://github.com/LeftTrigger23/pyventure-quest/releases/latest).
2. Double-click the zip to unzip it, and move **Pyventure Quest.app** to
   Applications if you like.
3. Open the app. The first time, macOS blocks it because the app isn't
   notarized (that needs a paid Apple developer account). Click **Done**.
4. Open **System Settings → Privacy & Security**, scroll down, click
   **Open Anyway** next to the message about Pyventure Quest, and confirm.

After that, it opens normally. Works on Apple Silicon and Intel Macs.

## Play on Windows
1. Download the **Windows zip** (for example PyventureQuest-v0.5-Windows.zip)
   from the [latest release](https://github.com/LeftTrigger23/pyventure-quest/releases/latest).
2. Right-click the zip and choose **Extract All**. Keep `PyventureQuest.exe`
   anywhere you like (Documents, for example); it's the whole game.
3. Open `PyventureQuest.exe`. The game isn't code-signed, so Windows may warn
   you the first time. If it says **"Windows protected your PC"**, click
   **More info**, then **Run anyway**. If it shows **"Open File - Security
   Warning"** instead, click **Run** (untick **Always ask before opening this
   file** to stop it asking every time).

Windows 10 or 11, 64-bit. Saves and settings are kept in
`%APPDATA%\Godot\app_userdata\Pyventure Quest\`.

## Run from source (for developers)
You need Git and Godot 4.8 (the standard build, not .NET):
- **Mac:** `brew install --cask godot` (Git comes with Xcode's command line
  tools, or `brew install git`).
- **Windows:** `winget install Git.Git`, and download Godot 4.8 from
  [godotengine.org](https://godotengine.org/download/windows/). Unzip it; the
  `.exe` inside is Godot itself. Below, `godot` means that file's full path
  (for example `& "$HOME\Godot\Godot_v4.8-stable_win64.exe"` in PowerShell).

```bash
git clone https://github.com/LeftTrigger23/pyventure-quest.git
```

```bash
godot --path pyventure-quest
```

The first start takes a little longer while Godot imports the art and sound.
Or open Godot, choose **Import**, pick this folder's `project.godot`, and press **F5**.

### Controls
| Action | Keyboard | Xbox | DualShock 4 / DualSense | Switch Pro / Switch 2 Pro | Touch / mouse |
|---|---|---|---|---|---|
| Walk | Arrows or WASD | Left stick or D-pad | Left stick or D-pad | Left stick or D-pad | Hold where you want to go |
| Talk, read or open (when next to it) | E, Space or Enter | A | Cross | A | Tap the button at the bottom right |
| Choose an answer | 1, 2 or 3 | D-pad, then A | D-pad, then Cross | D-pad, then A | Tap the answer |
| Continue | Enter or Space | A | Cross | A | Tap **Continue** |
| Back, close a menu | Esc | B | Circle | B | Tap **Back** |
| Game menu (save, settings, exit) | Esc | Menu | Options | + | Tap **Menu** at the top right |
| Sound on/off | M | View | Share (DS4) / Create (DualSense) | − | Game menu → Sound |
| Pointer | Mouse | | Touchpad: slide to move, press to click | | |

Conversation buttons show how to press them with what you're using: with the
keyboard, answers are numbered 1, 2, 3 and Continue reads "Continue (Enter)";
with the mouse, a mouse icon marks every answer and Continue; with a
controller, its A button icon sits on the selected answer and on Continue,
and menus show its A and B buttons at the bottom. Maximized or full screen, the game fills the
screen; in a normal window it scales by whole numbers so pixels stay even.

Keys can be changed in Settings → Controls. On-screen hints switch to the
controller's button icons as soon as a controller is used, and the mouse
pointer hides until the mouse or keyboard is used again.

## Automated tests
Each test prints PASS/FAIL for every check, exits with code 1 if any fail, and
uses its own save slot or folder, so real saves are never touched. Run them
with `--always-on-top`: macOS slows down a game window hidden behind other
windows, which can stall a test. Keep the mouse off the test window.

| Test | What it checks |
|---|---|
| `tests/stage1_tour.tscn` | All of Stage 1 from a new game, then the door to Trail Station |
| `tests/stage1_edges.tscn` | Stage 1's other paths: locked door, wrong answers, Hex before the exhibits, saying no to Byte, failing then passing the test, save/load and a damaged save, mute, touch Talk, long text on several screen sizes |
| `tests/stage2_tour.tscn` | All of Stage 2: the locked gate, six lessons, the beacon, both optional topics, Root's test, the gate and the door back |
| `tests/stage3_tour.tscn` | All of Stage 3: the locked final door, five lessons, three optional topics, Kernel's test and the ending |
| `tests/stage3_edges.tscn` | Stage 3's other paths: wrong answers, saying no to each optional topic, failing then passing Kernel's test, the ending's summary |
| `tests/stage2_edges.tscn` | Stage 2's other paths: wrong answers, saying no to Nona and Pickle, failing then passing Root's test, an old v0.1 save position, long code on several screen sizes |
| `tests/menus.tscn` | Title menu, save slots, names, Load game, overwrite warning, Settings, the game menu, manual Save with autosave off, moving a v0.1 save |
| `tests/quit_check.tscn` | Closing the game while music plays prints no leak warnings |
| `tests/controller.tscn` | Controller support: which names count as Xbox, DualShock 4 or DualSense, walking with the stick and D-pad, a whole lesson with only the controller, the menu with Menu/Options and B, sound with View/Share, button-icon hints, and the controls page with its tabs |
| `tests/settings.tscn` | Text speed, high contrast, the OpenDyslexic font, changing keys (swaps, refused keys, cancel, reset), the touchpad click, the Window setting and F11 full screen, and that both settings pages fit in every look. Puts your own settings file back afterwards |
| `tests/resolutions.tscn` | Every screen at 12 window sizes (720p to 4K, 1366×768, 16:10, 4:3, ultrawide): title menu, settings, credits, HUD, game menu, Controls page tabs, quit box and a dialogue page with code all fit |

```bash
godot --path ~/Projects/PyventureQuest --always-on-top res://tests/stage2_tour.tscn
```

The tours also check that every page and question fits on screen. To run
them at a larger text size, set `PQ_TEXT_SIZE` to 1 (Large) or 2 (Extra large):

```bash
PQ_TEXT_SIZE=2 godot --path ~/Projects/PyventureQuest --always-on-top res://tests/stage1_tour.tscn
```

Add `PQ_FONT=1` for the OpenDyslexic font and `PQ_CONTRAST=1` for high
contrast. None of these are saved to your settings.

Screenshots go to
`~/Library/Application Support/Godot/app_userdata/Pyventure Quest/screenshots/`.

## Export
`export_presets.cfg` has presets for macOS, Windows, and Android and iOS
(coming soon). Builds go to `build/`, which git ignores. Either platform can
build both games. Run these from the project folder (`pyventure-quest`).

Once per Godot version, install the **export templates**: in Godot, open
**Editor → Manage Export Templates → Download and Install**.

Make the `build` folders first: `mkdir -p build/macos build/windows` on a
Mac, or `mkdir build\macos, build\windows` in PowerShell. To build the Mac
app (a zip holding `Pyventure Quest.app`):

```bash
godot --headless --path . --export-release macOS build/macos/PyventureQuest.zip
```

To build the Windows game (one `.exe` with everything inside):

```bash
godot --headless --path . --export-release Windows build/windows/PyventureQuest.exe
```

The Windows build isn't code-signed, so Windows may warn you the first time
it's opened; [Play on Windows](#play-on-windows) says what to click.

Before the first Android or iOS export:

1. **Android:** Godot is set to use JDK 17 and the Android SDK from Homebrew.
   You can check this in **Editor Settings → Export → Android**:
   - Java SDK Path: `/opt/homebrew/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home`
   - Android SDK Path: `/opt/homebrew/share/android-commandlinetools`
2. **iOS (sideloading with a free Apple ID):** add your Apple ID in
   **Xcode → Settings → Accounts**. In Godot's iOS preset, enter your Team ID
   under *App Store Team ID*. The preset exports an Xcode project ("export
   project only"): open it in Xcode, pick your iPhone, and press Run. Apps
   signed with a free account stop opening after 7 days; run again from Xcode
   to re-sign them.
3. Use **Project → Export**, pick a preset, then **Export Project**.

Signing keys and export credentials (`.godot/export_credentials.cfg`,
keystores, `.p12`, provisioning profiles) are kept out of git by `.gitignore`.

## Project layout
```
assets/art/tiny16/   pixel art (see CREDITS.md)
assets/audio/        music and sound effects (see CREDITS.md)
assets/controls/     controller pictures and button icons (see CREDITS.md)
assets/fonts/        the OpenDyslexic font (see CREDITS.md)
assets/icon.png      the app icon, built by tools/make_icon.gd
docs/                stage plans, Windows test prompt
scenes/              title, game and player scenes
scripts/             game code: levels.gd (maps), stage1.gd and stage2.gd
                     and stage3.gd (lessons), stage_tools.gd (tests, optional topics),
                     missions.gd (Python challenges), game_state.gd (saves),
                     title.gd and ui.gd (menus), controls.gd and
                     controls_page.gd (keys, controllers), look.gd (font, contrast)
tests/               automated tests
tools/               make_icon.gd (left out of builds)
```

## Adding content
Maps are text layouts in `scripts/levels.gd`; each character is one tile.
Characters, exhibits, signs and doors go in a level's `things` list, and what
they say lives in the stage's script (for example `scripts/stage2.gd`).

## Credits
See [CREDITS.md](CREDITS.md). Art: Tiny 16: Basic by Lanea Zimmerman, CC-BY 4.0.
Music and sound: Juhani Junkala (SubspaceAudio), CC0. No AI-generated art or audio.
