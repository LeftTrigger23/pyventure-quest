# Windows test report — Pyventure Quest 0.5

First run of Pyventure Quest on Windows, on 15 Dec 2026. The project was cloned
fresh at commit `27c5895`. No game code was changed. All paths below use
`%USERPROFILE%` and `%APPDATA%`.

**Summary:** the project imports cleanly, and 17 of 18 automated runs passed. The one
failure, `settings`, fails some runs and passes others. The Windows export
works and its file details are correct. Hand checks 1–7 and 9 were OK. Check 8 failed: the unsaved-progress
warning didn't appear when the player closed the window. Two feature requests for
both builds are at the end.

Newest first: **Release check (v0.5)**, **Re-test 4** (`main` at `4d2397b`),
**Re-test 3** (`18a5c3c`), **Re-test 2** (`5d979b6`), **Re-test 1** (`ba9053b`),
then the first run, each unchanged.

---

## Release check (v0.5)

I checked the published `PyventureQuest-v0.5-Windows.zip` from the
[v0.5 release](https://github.com/LeftTrigger23/pyventure-quest/releases/tag/v0.5)
as a player would get it, as `docs/windows-testing.md` (`main` at `8202b76`) asks.

### Download

| | |
|---|---|
| Browser | **Google Chrome**, saved to Downloads |
| Size | 42,954,252 bytes |
| SHA-256 | `f550d1e99998f4d1002264ec56936027e6f133bb5640a45579d0fbe95fe68f07`, **matches** the release notes |
| Internet mark (`Zone.Identifier`) | **Missing.** The file had no `Zone.Identifier` stream at all |

**Finding: Chrome didn't add the internet mark on this PC.** Windows'
attachment policy (`SaveZoneInformation`) isn't set, and the only Chrome
policies on the PC are about AI features, so nothing obvious explains it.
Without the mark, Windows shows no warning at all when the game is opened.
To test the warning anyway, I wrote the mark onto the zip by hand, the
same `ZoneId=3` record a browser writes (with the release's `HostUrl` and
`ReferrerUrl`). The SHA-256 stayed the same.

### Extract

I used right-click → **Extract All** with the suggested folder. The mark carried over:
`PyventureQuest.exe` has `ZoneId=3`, 110,008,904 bytes, version 0.5.0.0, the
game's own icon, and **NotSigned** (Authenticode).

### Opening `PyventureQuest.exe`

**SmartScreen's "Check apps and files" is off on this PC**
(`HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\SmartScreenEnabled = Off`;
read only, not changed). So instead of the blue "Windows protected your PC"
window, Windows showed the older Attachment Manager warning:

> **Open File - Security Warning**
> The publisher could not be verified. Are you sure you want to run this software?
> Name: …\PyventureQuest-v0.5-Windows\PyventureQuest.exe
> Publisher: **Unknown Publisher**  · Type: Application
> Buttons: **Run** / **Cancel**, and a ticked checkbox "Always ask before opening this file"
> Footer: "This file does not have a valid digital signature that verifies its publisher. You should only run software from publishers you trust."

| Step | Result |
|---|---|
| First double-click | The warning above |
| **Run** | The game starts normally (title screen and music) |
| Second double-click | **The warning comes back.** "Always ask before opening this file" was still ticked |
| Defender / antivirus | Nothing shown. No Defender detections in the last two hours |

The blue SmartScreen window ("More info" → "Run anyway") couldn't be checked on
this PC without turning SmartScreen on, which the rules say not to do.

### Release notes vs what happened

The notes say: "The first time, Windows SmartScreen may say it protected your PC,
because the game isn't signed. Click **More info**, then **Run anyway**."

- **Correct for most players:** SmartScreen is on by default in Windows 10 and 11.
- **This PC showed a different box:** "Open File - Security Warning", with the
  button **Run** (no "More info" or "Run anyway").
- **The warning can come back on every launch** while "Always ask before
  opening this file" is ticked. Unticking it before clicking Run stops it.
- **A download that isn't marked** (as Chrome produced here) shows no warning
  at all.

**Suggested wording for the notes:**

> 2. Open **PyventureQuest.exe**. Windows may warn you because the game isn't
>    signed. If it says **"Windows protected your PC"**, click **More info**,
>    then **Run anyway**. If it shows **"Open File - Security Warning"** instead,
>    click **Run** (untick **Always ask before opening this file** to stop it
>    asking every time).

---

## Re-test 4 — `main` at `4d2397b` (conversation button hints)

I tested only the conversation hints, as `docs/windows-testing.md` asks. The
import printed no errors or warnings. Tests ran with `--audio-driver Dummy` and
a visible window.

### Automated tests

| Test | Result |
|---|---|
| controller | PASS |
| controller, hardest look | PASS |

No `leaked` or `still in use` lines at exit.

**Screenshots** (hardest look):

| Screenshot | What it shows |
|---|---|
| `01c_answers_controller.png` | Green A icon on the selected answer only, no numbers |
| `01d_answers_keys.png` | "1  alpha", "2  beta", no icons |
| `01e_answers_mouse.png` | A mouse icon on both answers, no numbers |

Everything fits. One small thing in `01d` and `01e`: a thin white edge of
something behind the dialogue box, probably the HUD's Talk button, shows under
the box's bottom-right corner. The tester didn't report it in play.

### Export

The export exited with code 0 and printed no errors. `PyventureQuest.exe` is
110,008,904 bytes, version 0.5.0.0, and it's copied to `Documents` (same hash).

### Hand checks (`Documents\PyventureQuest.exe`)

All checked at a page (Continue) and at a question:

| Check | Result |
|---|---|
| Keyboard: `1  …`, `2  …`, "Continue (Enter)", no icons | OK |
| Mouse: mouse icon on every answer and Continue, no numbers, clicking works | OK |
| Xbox: A on Continue and on the selected answer only, moving with the D-pad, no numbers | OK |
| Cyclone 2 in PS4 mode (Cross) and in Switch mode (A) | OK |
| Switching input mid-question updates the hints at once | OK |
| Largest text with OpenDyslexic: icons and text fit | OK |

No new problems.

---

## Re-test 3 — `main` at `18a5c3c`

I tested only R7–R9, as `docs/windows-testing.md` asks. Tests ran with
`--audio-driver Dummy` and the game window minimized, except where noted.

### Automated tests

| Test | Result |
|---|---|
| controller (minimized) | PASS, including the new check that the Menu button shows with a controller |
| settings, window visible, real mouse moving over it | **PASS**, so R9 is fixed |
| settings (minimized) | 2 FAILs, caused by minimizing, not a bug (see below) |

```
FAIL  pointer moved over Resume  [(0.0, 0.0), [P: (360.0, 156.0), S: (560.0, 76.0)]]
FAIL  touchpad press clicks Resume  
RESULT: FAIL (2 failures)
```

These checks move the real pointer with `Input.warp_mouse`, which can't put it
over a minimized window. They pass with the window visible, so run `settings`
visible. The screenshots of minimized runs come out normally.
`controller\01b_menu_button_controller.png` shows the top-right **Menu** button
with the Xbox Menu icon, and `02_controls_switch.png` shows the new note. The
import and the runs printed no `leaked` or `still in use` lines.

### Export

The export exited with code 0 and printed no errors. `PyventureQuest.exe` is
110,008,104 bytes, version 0.5.0.0, and it's copied to `Documents` (same hash).

### Hand checks (`Documents\PyventureQuest.exe`)

| Check | Result |
|---|---|
| **R7:** top-right Menu button with a controller (Xbox, and the Cyclone 2 in PS4 and Switch mode), and the Talk button's A/Cross icon | **OK, fixed** |
| **R8:** the Switch Pro tab says "A and B work by their printed letters.", and it's true on the Cyclone 2 in Switch mode | **OK, fixed** |

No new problems.

---

## Re-test 2 — `main` at `5d979b6`

I tested only what changed, as `docs/windows-testing.md` asks. Tests ran with
`--audio-driver Dummy`, so there was no sound.

### Automated tests

| Test | Result |
|---|---|
| controller | PASS |
| settings | PASS |
| resolutions | PASS |
| controller, hardest look | PASS |
| resolutions, hardest look | PASS |
| controller, with the real mouse moving over the window | PASS |
| settings, with the real mouse moving over the window | **FAIL, 3 out of 3 times** (it passes with the mouse still) |

- **The leak messages at exit are fixed.** No `leaked` or `still in use` lines
  appeared in any run.
- **With the mouse moving, one check fails:**
  ```
  FAIL  Window button moves to the next choice  Window: Fit screen
  RESULT: FAIL (1 failures)
  ```
  The mouse was moved by a script, `SetCursorPos`, every 150 ms over the test window.
  `Controls.ignore_real_mouse` (`controls.gd:337`) only stops the real mouse
  from switching the hints. The GUI still gets the real mouse movement, so the
  test's simulated press and release on the Window button (`helpers.gd:91`,
  `settings.gd:187`) no longer land on the same button.
- **The `resolutions` screenshots show no real save names.** The title shows New
  game and a greyed-out Load game, and Quit now fits.

### Export

The export exited with code 0 and printed no errors.

| | |
|---|---|
| `PyventureQuest.exe` | **110,008,088 bytes**, version 0.5.0.0 |
| Copied to `Documents\PyventureQuest.exe` | Yes, identical (same hash). Documents is redirected to OneDrive on this PC, so the file syncs there. |

### Hand checks (`Documents\PyventureQuest.exe`)

| Check | Result |
|---|---|
| Maximize with the title bar button: the title screen, map, HUD and menus fill the window, and Restore goes back | OK (R1 fixed) |
| Settings → Controls: moving onto a tab shows its page; six tabs | OK (R2 fixed) |
| Xbox: answers without 1/2/3, A Choose / B Back icons in the game menu, title menus and quit box; the keyboard brings the numbers back | OK (R3 and R4 fixed) |
| Cyclone 2 in **PS4 mode**: icons, Cross and Circle, Options and Share, touchpad pointer and click, Controls tab | OK. The HUD Menu button is missing here too (R7) |
| Cyclone 2 in **Switch mode**: Godot's name, the game's kind, buttons | Works, but the guide is wrong for this pad (see R8) |
| **HUD Menu button with a controller** | **Problem** (see R7) |

**What Godot reports for the GameSir Cyclone 2** (one pad, USB, in two modes):

```
PS4 mode:    name=PS4 Controller                  kind=ps4     vendor=1356 (0x054C) product=2508 (0x09CC)
Switch mode: name=Nintendo Switch Pro Controller  kind=switch  vendor=1406 (0x057E) product=8201 (0x2009)
```

**Switch mode, button by button** (from a throwaway probe that calls `Controls.setup()`, run three times):

```
labelled A -> BUTTON index=1 (Godot B/right)  confirm=true  cancel=false
labelled B -> BUTTON index=0 (Godot A/bottom) confirm=false cancel=true
```

So the controls follow the printed letters: A confirms and B goes back, correctly.

### Requests for the Mac session

- **R7. The HUD's top-right Menu button disappears with a controller.** In real
  play with a controller, the top-right Menu button isn't shown at all. With
  keyboard and mouse it shows "Menu (Esc)". It's missing with **every
  controller tried**: Xbox, and the Cyclone 2 in PS4 and Switch mode.
  `main.gd:228-235` should
  turn it into "Menu" with the controller's Start icon, and `tests/controller.gd:72`
  passes, so the button is lost somewhere the test doesn't reach. One guess: an
  icon or text that sizes the button to zero, or the button being hidden.
- **R8. The Switch Pro guide doesn't match pads with Xbox-style labels.** The
  Switch Pro tab, its picture and the note "A is on the right, as on the Switch."
  are right for a real Nintendo controller. Third-party pads in Switch mode,
  such as the GameSir Cyclone 2, report themselves as a Switch Pro Controller
  (0x057E/0x2009) but have **A at the bottom and B on the right**. The buttons
  work by their letters, but the picture and note show A in the wrong place, so
  the tester thought A and B were swapped. The game can't tell such a pad from a
  real one by name or IDs. Possible fixes: describe the buttons by letter only
  (no "on the right"), or add a setting to choose the button layout picture.
- **R9. Make the `settings` test survive a moving mouse.** See the FAIL above.
  For example, send the test's clicks with `pressed`/`released` at the same
  position while ignoring real `InputEventMouseMotion` in the GUI, or press the
  button with `pressed.emit()` for this check.

---

## Re-test 1 — after the fixes, `main` at `ba9053b`

Same PC, same Godot. I pulled 5 commits: `9bc4ae5`, `2c84278`, `eeee1bc`,
`c398194` and `ba9053b`. The new `.gitattributes` works: after the import,
`git status` is clean.

**Summary:** every automated test passes, though four checks are unreliable
(details below). The close warning now works, also mid-conversation. The pointer
hides while a controller is in use, and the bigger window and the app icon work.
Four new problems or requests for the Mac session are listed at the end of this
section.

### Automated tests

The import printed no `SCRIPT ERROR`, `Parse Error`, `ERROR` or `WARNING` lines.

| Test | First run | Repeats |
|---|---|---|
| stage1_tour, stage1_edges, stage2_tour, stage2_edges, stage3_tour, stage3_edges, menus, resolutions *(new)* | PASS | — |
| controller | PASS | 2 more: PASS |
| settings | **FAIL** (2 checks) | 6 more: all PASS |
| quit_check | PASS (no `leak` / `still in use` / `ERROR`) | — |
| stage1_tour, stage2_tour, stage3_tour, hardest look | PASS | — |
| controller, hardest look | **FAIL** (3 checks) | 3 more: all PASS |

These checks failed only on the first run:

```
FAIL  touchpad press clicks Resume  
FAIL  Window button moves to the next choice  Window: Fit screen
RESULT: FAIL (2 failures)
```
```
FAIL  using a controller now  keyboard
FAIL  controller hint on Menu  Menu (Esc)
FAIL  talk hint shows the A icon  Talk (E)
RESULT: FAIL (3 failures)
```

**Probable cause: the tests can't ignore the real mouse.** `Controls.note_event`
(`controls.gd:268-272`) now switches back to `keyboard` when the mouse moves more
than 2 px. A real mouse movement over the test window, by the tester or by
Windows, flips the controller state partway through a test. In the repeat runs the
cursor was left still over the window, and nothing failed. The tests should
ignore real mouse input, for example by testing with the pointer outside the
window or by filtering events that the test didn't create.

**Leaks at exit** now show up in 9 of the 10 tests (they still pass):

```
WARNING: 4 ObjectDB instances were leaked at exit (run with `--verbose` for details).
ERROR: 2 resources still in use at exit (run with --verbose for details).
```

`menus` and `settings` report `6 ObjectDB instances` and `3 resources`.

### Screenshots

- **Fixed:** in `tour3\kernel_test_q13.png` (hardest look), the topic stars are on their own line, clear of
  **Menu (Esc)**.
- **Fixed:** `controller\02_controls_ps5.png` has only the selected tab
  highlighted, and the pictures are sharp.
- **New problem: the `resolutions` test shows the player's real save.** The
  `resolutions\title_*.png` screenshots show **Continue (<the player's real
  name>)**, taken from the real `save_1.json`. Unlike `menus`,
  `tests/resolutions.gd` doesn't set `Game.save_folder` to a test folder, so the
  title screen lists the player's real saves, and real names end up in the test
  screenshots. It only writes slot 0 (`save_test.json`), so the real saves
  aren't changed.
- **Small issue:** in `resolutions\title_1920x1080.png` and
  `title_2560x1080.png`, the **Quit** button ends 5 px above the bottom edge
  of the window.

### Export

The export exited with code 0 and printed no errors.

| | |
|---|---|
| `build\windows\PyventureQuest.exe` | **109,995,552 bytes** |
| Product name / description | Pyventure Quest |
| Product and file version | 0.5.0.0 |
| Icon | The new torch-and-player icon (checked from the `.exe`) |

### Hand checks (exported `.exe`)

| Check | Result |
|---|---|
| Window size | OK. It opens at **1920×1080** (outer window 1942×1136), centred, above the taskbar, and the pixels are sharp. |
| App icon in the taskbar and in File Explorer | OK |
| Settings → Window sizes, Full screen, F11, Alt+Enter | OK. But when the window is **maximized**, nothing scales, on any screen (see request R1) |
| Keyboard, mouse, Settings, Controls | OK |
| Close with X, autosave off, after a finished conversation | **OK.** The "Quit without saving?" box appears and pauses the game, and "Keep playing" closes it. |
| Close with X during a conversation | **OK.** The box appears. |
| Pointer hides with the controller and comes back with the mouse or keyboard | **OK**, with no flicker |
| Xbox controller in the game | OK, with two problems (see requests R3 and R4) |

**Check 8 from the first run is solved.** A logger in a throwaway copy of the
project, outside the repo, shows the sequence:

```
STATE scene=Main autosave=false unsaved=true quit_box_visible=false paused=false
CLOSE_REQUEST before Audio: scene=Main autosave=false unsaved=true quit_box_visible=false paused=false
after close handling: scene=Main autosave=false unsaved=true quit_box_visible=true paused=true
```

One attempt seemed to fail, but autosave was **on**, so nothing was unsaved.
`settings.cfg` had switched to `autosave=true` while the tester was trying the
Window sizes. Autosave now sits next to the new Window button, so it's easy to
switch on by accident.

### Requests for the Mac session (both builds)

- **R1. The game doesn't scale when the window is maximized: on every
  screen, not just the title.** Full screen (F11 / Alt+Enter / Settings →
  Window) is fine. Maximizing with the title bar's maximize button leaves the title screen, the map, the HUD and the
  menus at their old size instead of filling the bigger window.
- **R2. Choosing a tab in Settings → Controls should switch to that page at once.**
  Today the page shown doesn't follow the tab selection. Selecting the Keyboard,
  Xbox, DualShock 4 or DualSense tab, by focus or by D-pad, should switch the page
  straight away.
- **R3. Answer buttons show keyboard numbers with a controller.** In dialogue,
  answers are labelled "1", "2", "3" even when a controller is in use. With a
  controller, hide the numbers, or show the controller's own hint.
- **R4. The game menu buttons have no controller icons.** The HUD's Talk
  button shows the **A** icon with a controller, but the game menu (Resume,
  Save, Settings, and so on) shows no button hints. Add the same icons there
  (for example A to choose, B to go back).
- **R5. The `resolutions` test uses the real save folder.** It should use its own
  folder, as `menus` does, so screenshots never show a player's real name.
- **R6. Make the controller and settings tests immune to the real mouse.** See
  "Automated tests" above.
- **Still to test on Windows:** SmartScreen on a downloaded copy, the controller
  without Steam (Steam was running again), Bluetooth controllers, DualShock 4,
  and DualSense, including the touchpad pointer.

---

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
