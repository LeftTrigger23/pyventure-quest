# Windows test report — Pyventure Quest 0.5

First run of Pyventure Quest on Windows, on 15 Dec 2026. The project was cloned
fresh at commit `27c5895`. No game code was changed. All paths below use
`%USERPROFILE%` and `%APPDATA%`.

**Summary:** the project imports cleanly, and 17 of 18 automated runs passed. The one
failure, `settings`, fails some runs and passes others. The Windows export
works and its file details are correct. Hand checks 1–7 and 9 were OK. Check 8 failed: the unsaved-progress
warning didn't appear when the player closed the window. Two feature requests for
both builds are at the end.

## The PC

| | |
|---|---|
| Windows | Windows 11 Home, version 10.0.26300 (build 26300), 64-bit |
| CPU | AMD Ryzen 7 9700F, 8 cores / 16 threads |
| Graphics | NVIDIA GeForce RTX 5070, driver 32.0.16.2147, Vulkan 1.4.357 (Forward Mobile) |
| Screen | 2560×1440 at 165 Hz, **150 % scaling** (144 DPI; 1707×960 logical); work area 2560×1368 |
| Godot | `4.8.stable.official.6b1d9928d`, standard build, win64, from the official `4.8-stable` release (SHA-512 checked) |
| Git | 2.56.1.windows.2 (winget `Git.Git`) |
| Controller | Xbox-compatible USB pad (USB VID 3537, PID 100B), Steam running |

## Setup

- Import (`--headless --editor --quit`): no `SCRIPT ERROR`, `Parse Error`, `ERROR` or `WARNING` lines.
- **Line endings after import:** `git status` lists all 36 `.import` files under
  `assets/` as modified. The content doesn't change. Git for Windows checks files
  out with CRLF (`core.autocrlf=true` by default), and Godot rewrites `.import`
  files with LF. Git warns: `LF will be replaced by CRLF the next time Git touches it`.
  A `.gitattributes` with `* text=auto eol=lf` would stop every Windows import
  from showing these changes. They weren't committed.

## Automated tests

Each test was run with `--always-on-top --position 0,0`, one at a time, using
`Godot_v4.8-stable_win64_console.exe`.

| Test | Default look | Hardest look (`PQ_TEXT_SIZE=2`, `PQ_FONT=1`, `PQ_CONTRAST=1`) |
|---|---|---|
| stage1_tour | PASS | PASS |
| stage1_edges | PASS | — |
| stage2_tour | PASS | PASS |
| stage2_edges | PASS | — |
| stage3_tour | PASS | PASS |
| stage3_edges | PASS | — |
| menus | PASS | — |
| controller | PASS | PASS |
| settings | **FAIL** (fails some runs, passes others; see below) | — |
| quit_check | PASS (no `leak` / `still in use` / `ERROR` lines) | — |

### settings: fails some runs, passes others

```
FAIL  touchpad press clicks Resume  
RESULT: FAIL (1 failures)
```

| Run | Result |
|---|---|
| 1, with `--position 0,0` | FAIL |
| 2, with `--position 0,0` | FAIL |
| 3, with `--position 0,0` | PASS |
| 4, without `--position` | PASS |

The check is in `tests/settings.gd:148-164`. It warps the mouse to the centre of
**Resume**, sends a `JOY_BUTTON_TOUCHPAD` press, and expects the menu to close.
`Controls.touchpad_click` (`scripts/controls.gd:221`) clicks at
`_pointer_in_window()`, which is
`DisplayServer.mouse_get_position() - window.position` (`controls.gd:237`).

At 150% scaling the click sometimes doesn't land on Resume. There are two likely
causes:
- On Windows `Input.warp_mouse` can still be pending when the test reads the
  pointer back.
- `window.position` and `mouse_get_position()` may not agree for a window placed
  at 0,0, where the title bar is partly off-screen.

The Mac session could log `_pointer_in_window()` next to the Resume rectangle to
find out.

### Messages printed at exit (tests still PASS)

`controller`, `settings` and `stage2_edges` each print the following at exit:

```
WARNING: 4 ObjectDB instances were leaked at exit (run with `--verbose` for details).
   at: cleanup (core/object/object.cpp:2609)
ERROR: 2 resources still in use at exit (run with --verbose for details).
   at: clear (core/io/resource.cpp:822)
```

`stage1_edges` prints `WARNING: Save slot 0 is damaged.` (`game_state.gd:293`).
That's expected, because the test damages the save on purpose
(`stage1_edges.gd:88-91`).

## Screenshots

Folder: `%APPDATA%\Godot\app_userdata\Pyventure Quest\screenshots\`. The
`controller` and `tour*` folders show the hardest look, because those tests ran last.

- **`controller\02_controls_*.png`:** OK. The Keyboard, Xbox and DualSense pages
  fit, and nothing is cut off. On every controller tab the **Xbox** tab button
  keeps a yellow focus border while another tab is selected, so two tabs look
  highlighted. This is a small issue. The controller drawing on the left is
  softer, less crisp, than the button icons.
- **`settings\03_menu_settings_*.png`:** the screenshots don't show what their
  names say. Every one shows "Text size: Normal / Font: Standard / High
  contrast: off". The `2_*` ones (text size 2) also show normal-size text. The
  test sets `Game.text_size`, `font_choice` and `high_contrast` directly
  (`settings.gd:72-80`). The labels only refresh when the button is pressed
  (`ui.gd:66-78`), and the text-size change doesn't reach the open menu. Font and
  contrast do show in the images. This is a gap in the test, not a game bug: by
  hand, every setting updates its label and the text (check 6). But it means
  these screenshots don't check that large text fits in the game menu.
- **Default look:** the HUD line "Lessons 1/4" is partly hidden behind the top edge
  of the settings panel. This is a small issue.
- **Hardest look, `tour3\kernel_test_q13.png`:** the HUD badge "★ Lambda" runs
  under the **Menu (Esc)** button in the top-right corner. At the largest text
  size, the Stage 3 badge row is too wide.
- **`tour3\lesson_def_q04.png`:** the code block, both answers and the HUD fit. OK.

## Windows export

```
godot --headless --path <project> --export-release Windows build/windows/PyventureQuest.exe
```

- The export templates were the official `Godot_v4.8-stable_export_templates.tpz`
  (SHA-512 checked), installed to `%APPDATA%\Godot\export_templates\4.8.stable\`.
- The export exited with code 0 and printed no errors or warnings.
- `build\windows\PyventureQuest.exe` is **109,914,264 bytes** (about 110 MB).
- Properties → Details:

  | Field | Value |
  |---|---|
  | Product name | Pyventure Quest |
  | File description | Pyventure Quest |
  | Product version | 0.5.0.0 |
  | File version | 0.5.0.0 |
  | Company, Copyright, Original filename | *(empty)* |

## Hand checks (exported `.exe`)

| # | Check | Result |
|---|---|---|
| 1 | SmartScreen | **No prompt** — expected, because the file was built on this PC and has no internet mark (Zone.Identifier). A downloaded, unsigned copy will most likely show "Windows protected your PC". Untested. |
| 2 | Window | OK. The game area is 1280×720 physical pixels, and the outer window is 1302×776. It opens centred (629,279 to 1931,1055) with the title bar and taskbar visible, and the pixel art is sharp. At 150% scaling the window covers only about half the screen width. |
| 3 | Title screen: New game with a name, Settings, Credits, Quit | OK |
| 4 | Keyboard: arrows, WASD, E, 1/2/3, Esc, M | OK |
| 5 | Mouse: buttons, hold on the map to walk | OK |
| 6 | Settings: every option; Controls → change a key, then Reset keys | OK |
| 7 | Saving: Save, Save and exit, then Continue and Load game show name, stage and date | OK. `save_1.json` and `settings.cfg` are in `%APPDATA%\Godot\app_userdata\Pyventure Quest\` |
| 8 | Autosave off + unsaved progress, close with X | **PROBLEM: no warning.** The game closed on the first X, twice. See below. |
| 9 | Xbox controller (USB, Steam running) | OK: walking, A, B, Menu, View, the hint icons and the Controls tab all work. See the notes below. |

### Check 8: closing with X didn't warn

What the tester saw:
- **First try:** with autosave off, the window closed on the first X with no
  warning.
- **Second try:** the tester loaded the save with Continue, finished a
  conversation (or went through a door), then clicked X with no dialogue box
  open. The game still closed at once with no warning.
- **Log:** the game log (`logs\godot.log`) for those runs shows only the startup
  lines, with no errors.
- **Save file:** `save_1.json` was written at Continue (`load_game` calls
  `save_game`) and not after, so autosave was off as expected.

What I found when trying to reproduce it:
- **The same steps from source don't fail.** I used a throwaway copy of the
  project, outside the repo. A scene started `main.tscn` with
  `change_scene_to_file` (as the title screen does), set `Game.autosave =
  false`, and called `Game.mark_done(...)`. Then a real Win32 `WM_CLOSE` was
  posted to the window.
- **The first close was held, the second quit, as designed.** The script's
  output:
  ```
  ARMED unsaved=true autosave=false scene=Main has_allow_quit=true
  t=5.0 menu_visible=true note=Unsaved progress! Save, or quit again to leave without saving. quit_warned=true
  ```

So the `NOTIFICATION_WM_CLOSE_REQUEST` → `Audio._notification` →
`Main.allow_quit()` path works on Windows when run from source. Possible causes
the Mac session should check:

1. **`allow_quit()` lets the game close without a warning when a dialogue is
   open** (`main.gd:412-413`: it sets `_quit_warned` and returns `true`). If X
   is clicked during a conversation, the unsaved progress is lost with no
   warning. This is the same on every platform.
2. **Only the exported release build was tested by hand.** It's possible the
   release build behaves differently.
3. **The automated test never clicks a real close button.** `tests/menus.gd:152`
   calls `main.allow_quit()` directly with `main` as a child of the test scene,
   so the real path through `get_tree().current_scene` isn't covered.
   `tests/quit_check.gd` only checks for leaks.

**Request for both builds (Windows and Mac):** the close warning should work
everywhere, including with a dialogue box open, so unsaved progress is never
lost. On the Mac, check it with the red close button and with Cmd+Q.

### Check 9: Xbox controller notes

- **Hardware:** a third-party Xbox-compatible pad over USB (VID 3537, PID 100B). Windows
  lists it as "Xbox 360 Controller for Windows". Steam was running during the test.
- **Godot sees one controller as three devices.** What it reports:
  ```
  JOY device=0 name=XInput Controller  raw_name="XInput Controller #1"  vendor_id=13623 product_id=4107 xinput_index=0
  JOY device=1 name=(Xbox 360 Controller for Windows)  vendor_id=13623 product_id=4107
  JOY device=2 name=(Xbox 360 Controller for Windows)  vendor_id=13623 product_id=4107
  ```
  All three are detected as `xbox` by `Controls.kind_of_device`, so the icons are
  right. Gameplay didn't show double input, but anything that counts controllers
  or picks "the first one" should expect duplicates on Windows. The PC also has
  "XBOX Synthetic Gamepad Bus" and "AMD Controller Emulation" devices, which may
  explain the extra entries.
- **Not tested:** the pad without Steam, Xbox over Bluetooth, DualShock 4, and DualSense
  (a DualSense is paired over Bluetooth but wasn't used).

## Requests for both builds (Windows and Mac)

1. **Unsaved-progress warning on close.** See check 8. It should always warn
   when autosave is off and there's unsaved progress, including when a dialogue
   box is open. Check it on the Mac with the close button and Cmd+Q.
2. **Hide the mouse pointer while a controller is in use.** As soon as the
   player uses a controller, the pointer should disappear. It should come back
   when the keyboard or mouse is used again, for example
   `Input.mouse_mode = MOUSE_MODE_HIDDEN` / `MOUSE_MODE_VISIBLE` in the place
   where `Controls.note_event` switches `last_kind`. Exception: sliding a finger
   on a DualShock 4 or DualSense touchpad moves the pointer, so it should show the
   pointer.

## Every error message

```
FAIL  touchpad press clicks Resume  
RESULT: FAIL (1 failures)
```
```
WARNING: 4 ObjectDB instances were leaked at exit (run with `--verbose` for details).
   at: cleanup (core/object/object.cpp:2609)
ERROR: 2 resources still in use at exit (run with --verbose for details).
   at: clear (core/io/resource.cpp:822)
```
(printed by `controller`, `settings` and `stage2_edges`)
```
WARNING: Save slot 0 is damaged.
   at: push_warning (core/variant/variant_utility.cpp:1034)
```
(printed by `stage1_edges`, on purpose)

The game logged no errors during hand testing, and the import and export logged none either.
