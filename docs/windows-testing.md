# Windows test prompt

**Re-testing after an update?** Test only what changed; don't repeat the
whole run. This time: **the v0.5 release download and SmartScreen.** No
tests, no build. Pull (`git pull`) only to get these instructions.

1. Ask me before downloading. Then, in a browser (not Git, not `curl`: only a
   browser download gets the "came from the internet" mark SmartScreen
   checks), download `PyventureQuest-v0.5-Windows.zip` (about 43 MB) from
   https://github.com/LeftTrigger23/pyventure-quest/releases/tag/v0.5
2. Check its SHA-256 matches the one in the release notes:
   `Get-FileHash .\PyventureQuest-v0.5-Windows.zip`. Check it carries the
   internet mark: `Get-Content .\PyventureQuest-v0.5-Windows.zip -Stream Zone.Identifier`
   should show `ZoneId=3`.
3. Right-click the zip → **Extract All** into a new folder in Downloads.
   Don't unblock it.
4. I open `PyventureQuest.exe` by double-clicking it. Record exactly what
   happens, with a screenshot of each window:
   - Does SmartScreen ("Windows protected your PC") appear?
   - Does **More info** show "Unknown publisher" and the app name?
   - After **Run anyway**, does the game start (title screen, music)?
   - Open it a second time: does the warning come back or not?
   - Anything from Defender or another antivirus.
5. Check the release notes' Windows install steps match what you saw. If the
   wording differs (button names, extra steps), quote the real wording.
6. Add a short "Release check (v0.5)" section to the report and push it.
7. Clean up, asking first: delete the downloaded zip and the extracted
   folder. Keep `Documents\PyventureQuest.exe`, the saves and
   `settings.cfg`. Don't change any SmartScreen or Defender setting.

Paste everything below the line into a new Claude Code session on the Windows
PC. It assumes the PC has nothing set up yet except the Claude desktop app.

---

You're testing **Pyventure Quest** on Windows for the first time. It's a 2D
pixel-art adventure that teaches Python to high school students, made with
Godot 4.8 (GDScript). So far it has only been tested on a Mac. This PC starts
from scratch: no Git, no Godot, no copy of the project. Your job is to set it
up, run the game and its automated tests on Windows, try it by hand with me,
and write a report. Don't change the game's code. If you find a bug, describe
it in the report with the exact error; the Mac session will fix it.

**Rules**
- Ask me before every download or install: name the file, where it comes from
  and its size. Use only official sources (git-scm.com or winget for Git,
  godotengine.org for Godot).
- Don't sign in to anything, enter passwords, or change Windows security
  settings. If Windows SmartScreen or Defender blocks something, tell me and
  let me decide.
- Keep my personal details (name, email, user folder name) out of anything
  you send outside this PC and out of the report.
- Don't commit or push anything unless I say so.

**1. Set up**
1. Check what's there: `git --version`, `godot --version`, Windows version,
   CPU, graphics card (`Get-CimInstance Win32_VideoController`), screen size
   and display scaling.
2. Install Git if it's missing (ask first; `winget install Git.Git` is fine).
3. Clone the project into a folder in my user directory:
   `git clone https://github.com/LeftTrigger23/pyventure-quest.git`
4. Install **Godot 4.8 stable, standard build (not .NET), Windows 64-bit**
   from https://godotengine.org/download/windows/ (ask first). It's a zip with
   one `.exe`; unzip it somewhere and call it by its full path, or add it to
   PATH for this session.
5. Import the project once: `godot --headless --editor --quit --path <project>`.
   It should print no `SCRIPT ERROR` or `Parse Error` lines.

**2. Automated tests**
Run each test from PowerShell and note PASS/FAIL. Tests open a game window:
keep the mouse off it, and run them one at a time.

```powershell
$godot = "<full path to the Godot .exe>"
$proj = "<project folder>"
foreach ($t in "stage1_tour","stage1_edges","stage2_tour","stage2_edges","stage3_tour","stage3_edges","menus","controller","settings","resolutions") {
  & $godot --path $proj --always-on-top --position 0,0 "res://tests/$t.tscn" 2>&1 | Select-String -Pattern "^FAIL|^RESULT|SCRIPT ERROR"
}
& $godot --path $proj --always-on-top "res://tests/quit_check.tscn" 2>&1 | Select-String -Pattern "leak|still in use|ERROR"
```

Then run the three tours and the controller test again with the hardest look:

```powershell
$env:PQ_TEXT_SIZE = "2"; $env:PQ_FONT = "1"; $env:PQ_CONTRAST = "1"
# ...same loop for stage1_tour, stage2_tour, stage3_tour, controller...
Remove-Item Env:PQ_TEXT_SIZE, Env:PQ_FONT, Env:PQ_CONTRAST
```

The tests use their own save slot and folder and put my settings back, so
they don't touch real saves. Screenshots go to
`%APPDATA%\Godot\app_userdata\Pyventure Quest\screenshots\`. Look at a few,
especially `controller\02_controls_*.png` and `settings\03_menu_settings_*.png`,
and say whether anything is cut off or wrong.

**3. Build the Windows game**
Exporting needs Godot's export templates (about 1 GB; ask first). Install
them from the editor (**Editor → Manage Export Templates → Download and
Install**) or from the official templates file for 4.8. Then:

```powershell
& $godot --headless --path $proj --export-release Windows build/windows/PyventureQuest.exe
```

Check the file exists, its size (about 110 MB), and its Properties → Details
(product name Pyventure Quest, version 0.5.0.0). Then copy it to the
Documents folder, replacing any older copy, so it's easy to find and play:

```powershell
Copy-Item build/windows/PyventureQuest.exe ([Environment]::GetFolderPath("MyDocuments")) -Force
```

After every rebuild, copy it there again.

**4. Play it by hand with me**
Run `Documents\PyventureQuest.exe` (or the game from source if the export
failed). Ask me to do each check and tell you what I see:
1. SmartScreen: what it shows on first run.
2. The window: does it fit the screen with the title bar and taskbar
   visible? Is the pixel art sharp? What size is it?
3. Title screen: New game with a name, Settings, Credits, Quit.
4. Keyboard: walk (arrows and WASD), talk (E), answer (1, 2, 3), Esc menu,
   M for sound.
5. Mouse: click buttons, hold on the map to walk.
6. Settings: each option (text size, text speed, font, high contrast, music
   and effects sliders, sound, autosave) and Controls → change a key, then
   Reset keys.
7. Saving: Save, Save and exit, then Continue and Load game show the save
   with name, stage and date. Confirm the save files are in
   `%APPDATA%\Godot\app_userdata\Pyventure Quest\`.
8. With autosave off and unsaved progress, close the window with the X:
   the menu should warn first; closing again quits.
9. Controllers, if I have them (Xbox, DualShock 4, DualSense; USB and
   Bluetooth): walk, A/Cross to talk and continue, B/Circle back,
   Menu/Options for the game menu, View/Share/Create for sound. On-screen
   hints should switch to the right controller's icons. Settings → Controls
   should open on the matching tab. On a DualShock 4 or DualSense: sliding a
   finger on the touchpad moves the pointer, pressing it clicks. Note what
   Godot reports as the controller's name; if Steam is running, try with it
   closed too.

**5. Report**
Write `docs/windows-test-report.md` in the project with:
- the PC (Windows version, CPU, graphics, screen size and scaling) and the
  Godot version;
- a table of every automated test with PASS/FAIL and any FAIL lines;
- the export result and the `.exe` details;
- each hand check: what happened, OK or a problem;
- every error message, copied exactly;
- anything that looked wrong in the screenshots.

Then show me the report and ask whether to commit it on a branch named
`windows-test-report` and push it, so the Mac session can read it.
