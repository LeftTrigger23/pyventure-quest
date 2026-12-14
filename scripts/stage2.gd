class_name Stage2
## Stage 2: Trail Station. Basic Python from the 2023 design: starting Python,
## variables, data types, lists, strings and tuples, dictionaries; an optional
## knowledge test (Root); and two optional, harder topics: other data types
## (Nona) and files (Pickle).

const LESSONS := ["beacon", "names", "types", "lists", "strings", "dicts"]
const LESSON_NAMES := {
	"beacon": "Ada's lesson on starting Python",
	"names": "Var's lesson on variables",
	"types": "Flo's lesson on data types",
	"lists": "Indy's lesson on lists",
	"strings": "Charlie's lesson on strings and tuples",
	"dicts": "Dixie's lesson on dictionaries",
}
const TEST_ID := "stage2_test"
## Optional topics and the name shown on the HUD when finished.
const OPTIONALS := {"sets": "Sets", "files": "Files"}
const TEST_LENGTH := 5
const PASS_MARK := 4


static func lessons_done() -> int:
	return Game.count_done(LESSONS)


## The gate to Stage 3 opens when the lessons are done or the test is passed.
static func door_open() -> bool:
	return lessons_done() == LESSONS.size() or Game.is_done(TEST_ID)


## Whether a door in this stage's level is open.
static func is_door_open(id: String) -> bool:
	return door_open() if id == "gate" else true


static func talk(id: String, game) -> void:
	match id:
		"ada": await _ada(game)
		"var": await _var(game)
		"flo": await _flo(game)
		"indy": await _indy(game)
		"charlie": await _charlie(game)
		"dixie": await _dixie(game)
		"root": await _root(game)
		"grove_sign": await _sign(game)
		"nona": await _nona(game)
		"pickle": await _pickle(game)
		"terminal": await _terminal(game)
		"beacon": await _beacon(game)
		"gate": await _gate(game)
		"trail_door": await game.go_to_level("archive")


## Run a lesson: the pages (each [text] or [text, code]), then the checks.
## If it's already done, just say the reminder.
static func _lesson(game, speaker: String, id: String, reminder: String, pages: Array, checks: Array) -> bool:
	var d = game.dialogue
	d.begin(speaker)
	if Game.is_done(id):
		await d.say(reminder)
		d.end()
		return false
	for page in pages:
		await d.say(page[0], page[1] if page.size() > 1 else "")
	for q in checks:
		await d.teach(q)
	d.end()
	Game.mark_done(id)
	return true


# --- Main lessons -------------------------------------------------------------

static func _ada(game) -> void:
	var finished := await _lesson(game, "Ada", "beacon",
		"The beacon is shining again! Talk to the people along the road to learn more Python. Root guards the gate to Stage 3 at the far end.",
		[
			["You made it out of the Archive! I'm Ada. I'm named after Ada Lovelace, and so is the Ada programming language."],
			["Welcome to Trail Station, where we start writing real Python. A program is a list of lines, and Python runs them one at a time, from top to bottom."],
			["Lines that start with # are comments: notes for people. Python skips them.", "# This line is a comment\nprint('Hello, Trail Station!')"],
			["Python is case-sensitive: print and Print are different names. Python only knows print, all in lowercase."],
			["The station beacon went dark, and the terminal only takes Python. Can you light it?"],
		],
		[
			Missions.get_mission("beacon"),
			{
				"question": "One more: which line will Python run without an error?",
				"choices": ["print('hi')", "Print('hi')"], "correct": "print('hi')",
				"hint": "Names in Python are case-sensitive. The built-in function is print, all lowercase.",
				"concept": "Case matters",
				"explanation": "print, Print and PRINT are three different names to Python.",
				"example": "print('LIGHT')    # works\n# Print('LIGHT') gives a NameError",
			},
		])
	if finished:
		game.refresh_props()


static func _var(game) -> void:
	await _lesson(game, "Var", "names",
		"Remember: = stores a value under a name. Good names say what they hold, like robot_score.",
		[
			["Hi, I'm Var! I keep track of things. In Python, a variable is a name that stores a value."],
			["You make one with =. Python works out the right side first, then stores the result under the name on the left.", "score = 10\nplayer = 'Sam'\nprint(player, score)"],
			["= doesn't mean 'equals' like in maths. It means 'store'. So score = score + 1 adds one to score."],
			["Names can use letters, digits and _, but can't start with a digit or contain spaces. Python's keywords, like if, for, class and True, are taken."],
		],
		[
			Missions.get_mission("score"),
			{
				"question": "What does this print?",
				"code": "x = 5\nx = x + 2\nprint(x)",
				"choices": ["7", "5", "x + 2"], "correct": "7",
				"hint": "The second line works out x + 2 (that's 5 + 2) and stores the answer back in x.",
				"concept": "Changing a variable",
				"explanation": "A variable holds its newest value.",
				"example": "lives = 3\nlives = lives - 1\nprint(lives)  # 2",
			},
		])


static func _flo(game) -> void:
	await _lesson(game, "Flo", "types",
		"int, float, str and bool: four types you'll use every day. type() tells them apart.",
		[
			["Hello, I'm Flo, short for float! Every value in Python has a type, and the type decides what you can do with it."],
			["int is a whole number, like 42. float has a decimal point, like 3.5. str is text in quotes, like 'hi'. bool is True or False."],
			["type() tells you a value's type.", "print(type(42))    # <class 'int'>\nprint(type('42'))  # <class 'str'>\nprint(type(3.5))   # <class 'float'>"],
			["Dividing with / always gives a float. // divides and drops what's after the decimal point. int() and str() convert between types.", "print(7 / 2)          # 3.5\nprint(7 // 2)         # 3\nprint(int('42') + 1)  # 43"],
		],
		[
			Missions.get_mission("vault"),
			{
				"question": "What does this print?",
				"code": "print(5 / 2)",
				"choices": ["2.5", "2"], "correct": "2.5",
				"hint": "In Python 3, / always gives a float. // would give 2.",
				"concept": "Division",
				"explanation": "/ gives a float; // gives a whole number.",
				"example": "print(5 / 2)   # 2.5\nprint(5 // 2)  # 2",
			},
		])


static func _indy(game) -> void:
	await _lesson(game, "Indy", "lists",
		"Lists keep things in order. Just remember: the first index is 0!",
		[
			["Hey, I'm Indy, short for index! A list holds many values in order, inside square brackets.", "snacks = ['apple', 'pear', 'plum']"],
			["Each item has a position called an index. Python counts from 0, so snacks[0] is 'apple'. snacks[-1] is the last item."],
			["Lists can change. append() adds an item to the end, len() counts the items, and you can replace an item by its index.", "snacks.append('fig')\nprint(len(snacks))  # 4\nsnacks[0] = 'kiwi'"],
		],
		[
			{
				"question": "What does this print?",
				"code": "snacks = ['apple', 'pear', 'plum']\nprint(snacks[1])",
				"choices": ["pear", "apple"], "correct": "pear",
				"hint": "Indexes start at 0, so [1] is the second item.",
				"concept": "Indexes start at 0",
				"explanation": "[0] is the first item, [1] the second, [-1] the last.",
				"example": "print(snacks[0])   # apple\nprint(snacks[-1])  # plum",
			},
			{
				"question": "What does this print?",
				"code": "bag = ['map', 'rope']\nbag.append('lamp')\nprint(len(bag))",
				"choices": ["3", "2"], "correct": "3",
				"hint": "append() added one more item to the two already there.",
				"concept": "append() and len()",
				"explanation": "append() adds to the end; len() counts the items.",
				"example": "bag.append('snack')\nprint(bag)",
			},
		])


static func _charlie(game) -> void:
	await _lesson(game, "Charlie", "strings",
		"Strings and tuples are sequences you can read but not change. Slices like word[0:2] work on lists too.",
		[
			["Hi! I'm Charlie, after char, short for character. A string is a sequence of characters, so it works a bit like a list."],
			["Strings have indexes and slices too. word[0:2] means from index 0 up to, but not including, index 2.", "word = 'python'\nprint(word[0])    # p\nprint(word[0:2])  # py\nprint(len(word))  # 6"],
			["Strings have methods: tools you call with a dot. upper() gives a capital copy; lower() gives a lowercase one.", "print('trail'.upper())  # TRAIL"],
			["Strings can't be changed once made: they're immutable. A tuple is like a list in round brackets, and it's immutable too.", "point = (3, 4)\nprint(point[0])  # 3\n# point[0] = 5 gives a TypeError"],
		],
		[
			{
				"question": "What does this print?",
				"code": "print('trail'.upper())",
				"choices": ["TRAIL", "Trail"], "correct": "TRAIL",
				"hint": "upper() turns every letter into a capital, not just the first.",
				"concept": "String methods",
				"explanation": "upper() and lower() give a new string; the old one doesn't change.",
				"example": "name = 'ada'\nprint(name.upper())  # ADA",
			},
			{
				"question": "What does this print?",
				"code": "word = 'python'\nprint(word[0:2])",
				"choices": ["py", "pyt"], "correct": "py",
				"hint": "A slice stops before its end index, so [0:2] takes index 0 and 1.",
				"concept": "Slices",
				"explanation": "[start:end] takes items from start up to, but not including, end.",
				"example": "print('station'[0:4])  # stat",
			},
			{
				"question": "Which one can you change after it's made?",
				"choices": ["a list", "a tuple"], "correct": "a list", "plain": true,
				"hint": "Tuples, like strings, are immutable.",
				"concept": "Mutable and immutable",
				"explanation": "Lists can change. Strings and tuples can't; you make a new one instead.",
				"example": "colors = ['red']\ncolors.append('blue')  # fine\nrgb = (255, 0, 0)      # fixed",
			},
		])


static func _dixie(game) -> void:
	await _lesson(game, "Dixie", "dicts",
		"Keys open values, like a real dictionary: look up the word, get its meaning.",
		[
			["Howdy! I'm Dixie, after dict. A dictionary stores pairs: a key and its value, inside curly brackets.", "ages = {'Ana': 15, 'Ben': 16}"],
			["You look up a value by its key, not by its position.", "print(ages['Ana'])  # 15"],
			["To add a pair or change one, assign to a key. The in keyword checks whether a key is there.", "ages['Cy'] = 17\nprint('Cy' in ages)  # True"],
		],
		[
			{
				"question": "What does this print?",
				"code": "ages = {'Ana': 15, 'Ben': 16}\nprint(ages['Ben'])",
				"choices": ["16", "15"], "correct": "16",
				"hint": "Look up the value stored under the key 'Ben'.",
				"concept": "Looking up a key",
				"explanation": "dictionary[key] gives the value stored under that key.",
				"example": "print(ages['Ana'])  # 15",
			},
			{
				"question": "Which line adds Cy, who is 17?",
				"choices": ["ages['Cy'] = 17", "ages.append('Cy', 17)"], "correct": "ages['Cy'] = 17",
				"hint": "Dictionaries don't have append(). Assign to the new key instead.",
				"concept": "Adding a key",
				"explanation": "Assigning to a new key adds it; assigning to an old key changes its value.",
				"example": "ages['Cy'] = 17\nages['Ana'] = 16  # Ana had a birthday",
			},
		])


# --- Optional knowledge test --------------------------------------------------

const TEST_QUESTIONS := [
	{"question": "Which line is a comment?", "choices": ["# light the beacon", "print('light')"],
		"correct": "# light the beacon", "hint": "Comments start with #.", "lesson": "beacon"},
	{"question": "Which line works?", "choices": ["print('go')", "PRINT('go')"], "correct": "print('go')",
		"hint": "Python is case-sensitive; print is lowercase.", "lesson": "beacon"},
	{"question": "Which is a valid variable name?", "choices": ["player_2", "2player"], "correct": "player_2",
		"hint": "Names can't start with a digit.", "lesson": "names"},
	{"question": "What does = do in Python?", "choices": ["stores a value", "checks if two things are equal"],
		"correct": "stores a value", "hint": "x = 5 stores 5 under the name x.", "lesson": "names", "plain": true},
	{"question": "What type is 3.5?", "choices": ["float", "int"], "correct": "float",
		"hint": "Numbers with a decimal point are floats.", "lesson": "types"},
	{"question": "What does this print?", "code": "print(7 // 2)", "choices": ["3", "3.5"], "correct": "3",
		"hint": "// drops what's after the decimal point.", "lesson": "types"},
	{"question": "What does this print?", "code": "nums = [4, 8, 15]\nprint(nums[-1])", "choices": ["15", "4"],
		"correct": "15", "hint": "-1 is the last item.", "lesson": "lists"},
	{"question": "Which adds 'fig' to the end of the list fruit?", "choices": ["fruit.append('fig')", "fruit.add('fig')"],
		"correct": "fruit.append('fig')", "hint": "Lists use append().", "lesson": "lists"},
	{"question": "What does this print?", "code": "print('hi'.upper())", "choices": ["HI", "hi"], "correct": "HI",
		"hint": "upper() gives a capital copy.", "lesson": "strings"},
	{"question": "Which one is a tuple?", "choices": ["(1, 2)", "[1, 2]"], "correct": "(1, 2)",
		"hint": "Tuples use round brackets; lists use square ones.", "lesson": "strings"},
	{"question": "What does this print?", "code": "pets = {'cat': 2, 'dog': 1}\nprint(pets['dog'])",
		"choices": ["1", "2"], "correct": "1", "hint": "Look up the value under the key 'dog'.", "lesson": "dicts"},
	{"question": "What does a dictionary store?", "choices": ["key-value pairs", "only numbers"],
		"correct": "key-value pairs", "hint": "Each key has a value.", "lesson": "dicts", "plain": true},
]


static func _root(game) -> void:
	var d = game.dialogue
	d.begin("Root")
	if not Game.is_done("met_root"):
		await d.say("Halt, traveller. I'm Root, keeper of the east gate. Beyond it lies Stage 3: Advanced Python.")
		await d.say("Finish the six lessons along the road (%d of 6 done) and the gate is yours." % lessons_done())
		Game.mark_done("met_root")
	elif door_open():
		await d.say("The gate is open. Stage 3 is still being built, so the road ends here for now.")
	else:
		await d.say("Lessons done: %d of 6. Keep going!" % lessons_done())
	if Game.is_done(TEST_ID):
		await d.say("You already hold the Stage 2 badge. Well done!")
		d.end()
		return
	await d.say("I also give an optional knowledge test: %d questions on this stage. Get %d right to earn the Stage 2 badge. Passing it also opens the gate." % [TEST_LENGTH, PASS_MARK])
	if await d.confirm("Take the knowledge test now?", "Yes, test me", "Not now"):
		await StageTools.run_test(game, TEST_QUESTIONS, TEST_LENGTH, PASS_MARK, TEST_ID, "Stage 2 badge", LESSON_NAMES)
	d.end()


# --- Optional, harder topics --------------------------------------------------

static func _sign(game) -> void:
	var d = game.dialogue
	d.begin("Sign")
	await d.say("OPTIONAL CHALLENGES: Nona (other data types) and Pickle (files)\nThese are harder than the main lessons. You can skip them and come back any time. They don't block your way.")
	d.end()


static func _nona(game) -> void:
	var d = game.dialogue
	d.begin("Nona")
	if Game.is_done("sets"):
		await d.say("Nothing to see here... just None, and a set of happy memories.")
		d.end()
		return
	if not await StageTools.offer_optional(d, "Oooh... I'm Nona, after None. Want to try the optional challenge on other data types? It's harder than the main lessons."):
		d.end()
		return
	await d.say("None is Python's way of saying 'no value here'. A function that doesn't return anything gives back None.", "result = print('hi')\nprint(result)  # None")
	await d.say("A set holds values with no order and no repeats. Duplicates just vanish.", "colors = {'red', 'blue', 'red'}\nprint(len(colors))  # 2")
	await d.say("Sets can be combined. | gives everything in either set (union); & gives only what's in both (intersection).", "a = {1, 2}\nb = {2, 3}\nprint(a | b)  # {1, 2, 3}\nprint(a & b)  # {2}")
	await d.say("A frozenset is a set that can't be changed, the way a tuple is a list that can't be changed.")
	await d.teach({
		"question": "What does this print?",
		"code": "print(len({1, 1, 2}))",
		"choices": ["2", "3"], "correct": "2",
		"hint": "A set keeps only one of each value.",
		"concept": "Sets", "explanation": "{1, 1, 2} is the same set as {1, 2}.",
		"example": "print(set([3, 3, 3]))  # {3}",
	})
	await d.teach({
		"question": "What does this print?",
		"code": "print({1, 2} & {2, 3})",
		"choices": ["{2}", "{1, 2, 3}"], "correct": "{2}",
		"hint": "& keeps only the values found in both sets.",
		"concept": "Intersection", "explanation": "& gives what's in both sets; | gives what's in either.",
		"example": "print({1, 2} | {2, 3})  # {1, 2, 3}",
	})
	await StageTools.award_star(d, "sets", "Boo-yah! You earned the sets star. ★")
	d.end()


static func _pickle(game) -> void:
	var d = game.dialogue
	d.begin("Pickle")
	if Game.is_done("files"):
		await d.say("Keep your notes in files and they'll still be there tomorrow. Blorp!")
		d.end()
		return
	if not await StageTools.offer_optional(d, "Blorp! I'm Pickle, named after Python's pickle module, which saves data to files. Want to try the optional files challenge? It's harder than the main lessons."):
		d.end()
		return
	await d.say("Programs forget everything when they stop, unless they save to a file. open() opens a file, and a mode says what you'll do with it.")
	await d.say("'r' reads (the default). 'w' writes, but erases the file first! 'a' appends: it adds to the end and keeps what's there.")
	await d.say("Use with open(...). When the indented block ends, Python closes the file for you, even if something goes wrong.", "with open('notes.txt', 'w') as f:\n    f.write('Beacon lit!\\n')")
	await d.say("Reading works the same way. read() gives the whole file as one string, or you can loop over it line by line.", "with open('notes.txt') as f:\n    for line in f:\n        print(line.strip())")
	await d.teach({
		"question": "Which mode adds to the end of a file and keeps what's already there?",
		"choices": ["'a'", "'w'", "'r'"], "correct": "'a'",
		"hint": "'w' erases the file first, and 'r' only reads. a is for append.",
		"concept": "File modes", "explanation": "'r' reads, 'w' starts the file fresh, 'a' adds to the end.",
		"example": "with open('log.txt', 'a') as f:\n    f.write('one more line\\n')",
	})
	await d.teach({
		"question": "Why use with open(...) instead of just open()?",
		"choices": ["it closes the file for you", "it reads faster"], "correct": "it closes the file for you", "plain": true,
		"hint": "Think about what happens when the indented block ends.",
		"concept": "with", "explanation": "with closes the file at the end of the block, so nothing is lost.",
		"example": "with open('notes.txt') as f:\n    text = f.read()",
	})
	await StageTools.award_star(d, "files", "Blorp blorp! You earned the files star. ★")
	d.end()


# --- Props and the gate -------------------------------------------------------

static func _terminal(game) -> void:
	var d = game.dialogue
	d.begin("Terminal")
	await d.say("> LIGHT" if Game.is_done("beacon") else "> Waiting for a Python command...")
	d.end()


static func _beacon(game) -> void:
	var d = game.dialogue
	d.begin("Beacon")
	await d.say("The beacon is shining brightly." if Game.is_done("beacon") else "The beacon is dark and cold. Ada might know how to light it.")
	d.end()


static func _gate(game) -> void:
	var d = game.dialogue
	d.begin("Gate")
	if door_open():
		await d.say("The gate is open, but the road to Stage 3 · Advanced Python isn't built yet. Coming soon!")
	else:
		await d.say("The gate is locked. Finish the lessons (%d of 6 done), or pass Root's knowledge test." % lessons_done())
	d.end()
