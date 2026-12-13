# Stage 1 plan: The Archive (prologue)

Stage 1 follows the 2023 design's first stage: an intro to computers and
programming, the history of computers, and a knowledge test that can be taken
right away to skip the lessons. Trail Station (Ada and the beacon) becomes the
start of Stage 2, reached through the Archive's door once the lessons are done.

Each stage gets optional, harder topics: **1 in Stage 1**, 2 in Stage 2,
3 in Stage 3. They never block progress, and the game warns before starting one.

## The area
**The Archive**, an old hall of exhibits (wooden floor, stone walls, shelves),
built from the same Tiny 16 tiles. The player wakes up here at the start of a
new game. A locked door at the far end leads outside to Trail Station.

## Lessons (main path)
Each lesson is a short talk of 3 to 5 pages, then one check question. A wrong
answer gives a hint and a retry; the right answer gives a recap.

1. **What is a computer?** (Orin, the archivist)
   Input → processing → output; memory vs. storage.
   *Check:* "Which of these is an input device?" keyboard / speaker.
2. **What is a program?** (Pip, a small helper robot)
   A program is a list of exact instructions run in order; a computer does
   exactly what it is told; a mistake in a program is a bug.
   *Check:* putting the steps of a tiny "make toast" program in the right order.
3. **Why Python?** (Mae, the librarian)
   Python is readable, free, used in science, websites, games and AI, and
   runs your code line by line. First look at code: `print('Hello!')`.
   *Check:* "What will `print('Hi')` show?"
4. **History hall** (six exhibits to walk past, then the curator's question)
   - The abacus: counting with beads, thousands of years ago
   - 1830s–1840s: Charles Babbage's Analytical Engine; Ada Lovelace writes
     the first published algorithm (Ada at Trail Station is named after her)
   - 1945: ENIAC, an early electronic computer that filled a room
   - 1950s: Grace Hopper's work on compilers, so people could write code in
     words instead of numbers
   - 1970s–80s: personal computers come into homes and schools
   - 1991: Guido van Rossum releases Python
   *Check:* "Who wrote the first published computer algorithm?"

## Knowledge test (optional, at the end of every stage)
Every stage ends with an optional knowledge test from the Warden by the door:
five multiple-choice questions mixed from that stage's lessons. A wrong answer
shows a hint, then moves on. Four or more right earns the stage's badge; fewer
suggests which lessons to review and offers a retake with the questions
shuffled.

The door to the next stage opens when the main lessons are done. The test is
not required, but passing it early also opens the door, so a player who
already knows the material can skip the lessons (as in the 2023 plan).

## Optional, harder topic: Binary
A side room behind a sign: *"Optional challenge: a bit harder. You can skip it
and come back any time. It does not block your way."* Talking to its guide asks
"Start the optional challenge?" Yes / Not now.
- Computers store everything as bits (0 or 1); 8 bits make a byte.
- Counting in binary: 0, 1, 10, 11, 100…
- Python: `bin(6)` gives `'0b110'`; `int('110', 2)` gives `6`.
- Two challenges: "What is 5 in binary?" and "What does `int('11', 2)` give?"
Finishing it earns a star shown on screen.

## New systems needed
- **Title screen:** New game, Continue, Credits, Quit.
- **Saving:** progress saves automatically after each lesson; Continue resumes.
- **More than one map**, with doors between them.
- **Longer conversations:** pages before the question, yes/no prompts, the quiz.
- **On-screen progress:** stage name, lessons done (e.g. 2/4), optional star.
- **Audio** (free, made by people, license recorded in CREDITS.md):
  - Music: "4 Chiptunes (Adventure)" by Juhani Junkala / SubspaceAudio,
    CC0, looping (8.1 MB, OGG).
  - Sound effects: "512 Sound Effects (8-bit style)" by Juhani Junkala /
    SubspaceAudio, CC0 (20.6 MB): talk blips, right and wrong answers, door,
    menu clicks.
  - A mute button and M key.
- **Characters:** the Tiny 16 sheet has only two people, so the extra NPCs need
  a matching CC-BY or CC0 sprite pack (license checked first) or recolours of
  the existing sprites (noted in CREDITS.md as changes).

## macOS build
- Godot's export templates (1.35 GB, from Godot's GitHub releases) are needed
  to build the Mac app.
- The build is a `.app` in a zip. It is not notarized (that needs a paid Apple
  developer account), so the first launch needs right-click → Open.
- The README and the GitHub page will say *Coming soon: Windows, Android
  and iOS.*

## Checking (after it is built)
Automated tests like the existing ones: every lesson, the optional test's
pass and fail paths, skipping the lessons by passing the test, the optional topic's warning and star, saving
and continuing, the door, and audio and mute. Plus screenshots, and a run of
the built Mac app.
