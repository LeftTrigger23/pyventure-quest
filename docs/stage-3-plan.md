# Stage 3 plan: The Citadel (Advanced Python)

Stage 3 follows the 2023 design's third stage, "Advanced Python": statements,
functions, commonly used modules and classes, with error handling and the
Python debugger as optional topics. The 2023 game ended when the required
topics were done; here the last door leads to the ending.

Same methods as Stages 1 and 2: short talks, two check questions per lesson
(wrong answer → hint and retry; right → recap with real Python 3), automatic
or manual saving, an optional knowledge test at the end, and a warning before
each optional topic. Stage 3 has **3 optional, harder topics**.

## The area
**The Citadel**, a brick fortress east of Trail Station, reached through
Root's gate (it opens once Stage 2's lessons are done or Root's test is
passed). Wooden floors, a carpet hall, side rooms for each lesson, and a
locked east wing for the optional topics behind a warning sign. The final door
is at the far east end.

## Lessons (main path, any order)
1. **Conditions** (Elif): `if`, `elif`, `else`; comparisons `==`, `!=`,
   `<`, `>`; `and`, `or`, `not`; indentation marks the block.
   *Checks:* what an if/else prints; `==` vs `=`.
2. **Loops** (Whilma, after while): `for` over a list, `range()`, `while`,
   `break`.
   *Checks:* `for i in range(3)`; a countdown `while` loop.
3. **Functions** (Def): `def`, parameters, `return`, calling a function;
   return vs print.
   *Checks:* `double(4)`; `greet('Ada')`.
4. **Modules** (Imogen, after import): `import math`, `random`,
   `from ... import ...`, the standard library.
   *Checks:* `math.sqrt(16)`; importing `choice` from `random`.
5. **Classes** (Classy): a class is a blueprint, objects, `__init__`,
   `self`, attributes and methods.
   *Checks:* what `Dog('Rex').speak()` returns; what `self` is.

## Knowledge test (optional)
**Kernel**, the keeper of the final door. Five questions from twelve; four
right earns the Stage 3 badge and also opens the final door.

## Optional, harder topics (3)
A sign at the east wing: *"Optional challenges: harder than the main
lessons. You can skip them and come back any time. They don't block your
way."* Each guide asks first and gives a star.
- **Errors** (Tracey, after traceback): exceptions such as `ValueError`,
  `ZeroDivisionError`, `NameError`, `TypeError`; `try` / `except` /
  `finally`. *Checks:* the error from `10 / 0`; a `try`/`except` result.
- **Debugging** (Bugsy, a bat): read a traceback from the last line up,
  print-debugging, `breakpoint()` and pdb commands `n`, `s`, `p`, `c`, `q`.
  *Checks:* the pdb command for the next line; where a traceback shows the
  error.
- **Advanced functions** (Lambda): default arguments, keyword arguments,
  `*args`, `lambda`, functions as values with `sorted(key=...)`.
  *Checks:* `power(3)` with a default; a `lambda` call.

## The ending
The final door opens when all five lessons are done or Kernel's test is
passed. Walking through shows the ending: congratulations with the player's
name, the badges and stars earned, and a goodbye from the cast; then the game
saves and returns to the title screen. The save is marked complete, and the
player can keep exploring all three stages afterwards.

## Characters
Recoloured Tiny 16 people for Elif, Whilma, Def, Imogen, Classy, Tracey,
Lambda and Kernel; Bugsy is the pack's bat (unchanged). Noted in CREDITS.md.

## Checking
A Stage 3 tour (all lessons, optional topics, test, ending), an edge-case test
(locked final door, wrong answers, saying no to each optional topic, failing
then passing the test), the fit check at all three text sizes, a code audit,
and a run of the built Mac app.
