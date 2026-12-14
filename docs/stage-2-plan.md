# Stage 2 plan: Trail Station (Basic Python)

Stage 2 follows the 2023 design's second stage, "Basic Python": starting
Python, data types, sequence types (lists, strings, tuples), dictionaries,
and two harder side topics, "other data types" and files. In the 2023
flowchart, the player could skip "other data types" and "files", so those two
become this stage's **2 optional, harder topics**. Everything uses Python 3
(the 2023 outline still listed Python 2's `long` and `unicode` types).

Same methods as Stage 1: short talks of a few pages, a check question after
each (wrong answer → hint and retry; right answer → recap with real Python),
automatic saving, an optional knowledge test at the end, and a warning before
each optional topic.

## The area
**Trail Station**, the village outside the Archive, now twice as big
(40 × 24 tiles). A sand road runs west to east, from the Archive door to the
gate on the far side. Lesson-givers stand along the road. A grove in the
north, behind a line of trees and a warning sign, holds the two optional
topics. The station beacon and its terminal stand in the plaza by the Archive
door.

## Lessons (main path, any order)
Each lesson has two check questions; Stage 2 is a step harder than Stage 1.

1. **Starting Python** (Ada, at the beacon; Ada is also a programming
   language). One instruction per line, run top to bottom; `print()`;
   `#` comments; Python is case-sensitive.
   *Checks:* light the beacon with `print('LIGHT')` (the LibGDX mission);
   `print('hi')` vs `Print('hi')`.
2. **Variables and names** (Var). `=` stores a value under a name; names use
   letters, digits and `_`, can't start with a digit or contain spaces;
   keywords such as `if`, `for`, `class` and `True` are taken.
   *Checks:* which name Python can use (`robot_score` vs `class`, from the
   LibGDX game); what `x = 5`, `x = x + 2`, `print(x)` shows.
3. **Data types** (Flo, short for float). `int`, `float`, `str`, `bool`;
   `type()`; `/` always gives a float, `//` gives a whole number;
   `int('42')` converts.
   *Checks:* which value is text (`'42'` vs `42`, from LibGDX); what
   `print(5 / 2)` shows (the LibGDX game's division mission).
4. **Lists** (Indy, short for index). A list holds items in order, in `[ ]`;
   indexes start at 0, `-1` is the last; `append()` adds; `len()` counts;
   lists can change.
   *Checks:* `snacks[1]`; `len()` after an `append()`.
5. **Strings and tuples** (Charlie, after char). Strings are sequences of
   characters: indexes, slices, `len()`, `.upper()`; strings and tuples
   can't be changed after they're made (immutable).
   *Checks:* `'trail'.upper()`; `word[0:2]`; which can be changed, a list or
   a tuple.
6. **Dictionaries** (Dixie, after dict). Key → value pairs in `{ }`; look up
   by key; add or change with `d[key] = value`; `in` checks keys.
   *Checks:* `ages['Ben']`; how to add a new key.

## Knowledge test (optional, end of the stage)
**Root**, the gatekeeper at the east gate. Five questions drawn from twelve
covering all six lessons; four right earns the Stage 2 badge. Passing it also
opens the gate, so a player who knows the material can skip lessons. A failed
test lists the lessons to review; it can be retaken any time.

## Optional, harder topics (2)
A sign at the grove: *"Optional challenges: harder than the main lessons. You
can skip them and come back any time. They do not block your way."* Each
guide asks first: Yes / Not now. Each one earns a star.
- **Other data types** (Nona, after None): `None` means "no value"; a
  function with no `return` gives `None`; sets keep only unique items and
  have no order; `|` (union) and `&` (intersection); `frozenset` can't change.
  *Checks:* `len({1, 1, 2})`; `{1, 2} & {2, 3}`.
- **Files** (Pickle, after Python's `pickle` module): `open()` and the
  modes `'r'`, `'w'` (erases first) and `'a'` (adds to the end);
  `with open(...)` closes the file for you; `read()`, `write()`, looping over
  lines.
  *Checks:* which mode adds to the end; why `with` is used.

## The gate to Stage 3
The east gate opens when all six lessons are done or Root's test is passed.
Stage 3 (Advanced Python) is not built yet, so for now the open gate says
Stage 3 is coming soon.

## Characters
New recolours of the Tiny 16 sprites (noted in CREDITS.md): Var, Flo, Indy,
Charlie, Dixie and Root are recoloured people; Nona is a blue ghost; Pickle is
a dark green slime. Names are programming puns, as in Stage 1.

## Saves from v0.1
Ada's beacon lesson keeps its id (`beacon`), so a player who lit the beacon in
v0.1 keeps that lesson. A saved position that lands on a tree or wall in the
new, bigger map moves to the level's start point.

## Checking
Same as Stage 1: a tour test that plays all of Stage 2 (lessons, optional
topics, test, gate), an edge-case test (wrong answers, the locked gate, saying
no to the optional topics, failing and then passing the test, an old v0.1 save,
text fitting on different screen sizes), screenshots, a code audit, and a run
of the built Mac app.
