class_name Stage3
## Stage 3: The Citadel. Advanced Python from the 2023 design: conditions,
## loops, functions, modules and classes; Kernel's optional test; three
## optional, harder topics (errors, debugging, advanced functions); and the
## ending through the final door.

const LESSONS := ["conditions", "loops", "functions", "modules", "classes"]
const LESSON_NAMES := {
	"conditions": "Elif's lesson on conditions",
	"loops": "Whilma's lesson on loops",
	"functions": "Def's lesson on functions",
	"modules": "Imogen's lesson on modules",
	"classes": "Classy's lesson on classes",
}
const TEST_ID := "stage3_test"
## Optional topics and the name shown on the HUD when finished.
const OPTIONALS := {"errors": "Errors", "debugging": "Debugging", "advanced_functions": "Lambda"}
const TEST_LENGTH := 5
const PASS_MARK := 4
## Every badge and star in the game, for the ending.
const ALL_BADGES := ["stage1_test", "stage2_test", "stage3_test"]
const ALL_STARS := ["binary", "sets", "files", "errors", "debugging", "advanced_functions"]


static func lessons_done() -> int:
	return Game.count_done(LESSONS)


## The final door opens when the lessons are done or the test is passed.
static func door_open() -> bool:
	return lessons_done() == LESSONS.size() or Game.is_done(TEST_ID)


static func is_door_open(id: String) -> bool:
	return door_open() if id == "final_door" else true


static func talk(id: String, game) -> void:
	match id:
		"elif": await _elif(game)
		"whilma": await _whilma(game)
		"def": await _def(game)
		"imogen": await _imogen(game)
		"classy": await _classy(game)
		"kernel": await _kernel(game)
		"wing_sign": await _sign(game)
		"tracey": await _tracey(game)
		"bugsy": await _bugsy(game)
		"lambda": await _lambda(game)
		"citadel_door": await game.go_to_level("trail_station")
		"final_door": await _final_door(game)


# --- Main lessons -------------------------------------------------------------

static func _elif(game) -> void:
	await StageTools.lesson(game, "Elif", "conditions",
		"if, elif, else: Python checks each condition in order and runs the first block that's True.",
		[
			["Welcome to the Citadel! I'm Elif. Programs make decisions with if. If a condition is True, the indented block under it runs."],
			["elif means 'else if': it's checked only when the conditions above it were False. else runs when nothing above matched.", "score = 72\nif score >= 90:\n    print('A')\nelif score >= 70:\n    print('B')\nelse:\n    print('Keep going')"],
			["Comparisons give True or False: == equal, != not equal, <, >, <= and >=. Combine them with and, or and not."],
			["The colon and the indent matter: the indented lines are the block that belongs to the if.", "if raining and not umbrella:\n    print('Run!')"],
		],
		[
			{
				"question": "What does this print?",
				"code": "temp = 30\nif temp > 25:\n    print('hot')\nelse:\n    print('cool')",
				"choices": ["hot", "cool"], "correct": "hot",
				"hint": "30 > 25 is True, so the first block runs.",
				"concept": "if and else",
				"explanation": "Only one block runs: the if block when the condition is True, otherwise the else block.",
				"example": "if age >= 16:\n    print('You can drive')",
			},
			{
				"question": "Which one checks whether x is equal to 5?",
				"choices": ["x == 5", "x = 5"], "correct": "x == 5",
				"hint": "One = stores a value. Two == compare.",
				"concept": "== vs =",
				"explanation": "= stores a value in a variable; == asks whether two values are equal.",
				"example": "x = 5\nprint(x == 5)  # True",
			},
		])


static func _whilma(game) -> void:
	await StageTools.lesson(game, "Whilma", "loops",
		"for goes through things one at a time; while keeps going as long as its condition is True.",
		[
			["Hi, I'm Whilma, after while! Loops repeat code, so you don't have to write it again and again."],
			["A for loop runs its block once for each item in a list, or anything else you can loop over.", "for snack in ['apple', 'pear']:\n    print(snack)"],
			["range() makes a run of numbers to loop over. range(3) gives 0, 1, 2: it starts at 0 and stops before 3.", "for i in range(3):\n    print(i)"],
			["A while loop repeats as long as its condition is True. break leaves a loop early. Make sure the condition becomes False, or the loop never ends!", "n = 3\nwhile n > 0:\n    print(n)\n    n = n - 1"],
		],
		[
			{
				"question": "What does this print?",
				"code": "for i in range(3):\n    print(i)",
				"choices": ["0 1 2", "1 2 3"], "correct": "0 1 2", "plain": true,
				"hint": "range(3) starts at 0 and stops before 3.",
				"concept": "range()",
				"explanation": "range(n) counts from 0 up to n - 1.",
				"example": "for i in range(1, 4):\n    print(i)  # 1, 2, 3",
			},
			{
				"question": "What does this print?",
				"code": "n = 3\nwhile n > 0:\n    n = n - 1\nprint(n)",
				"choices": ["0", "1", "-1"], "correct": "0",
				"hint": "The loop stops as soon as n > 0 is False.",
				"concept": "while",
				"explanation": "The loop runs while n is 3, 2 and 1, and stops when n reaches 0.",
				"example": "tries = 0\nwhile tries < 3:\n    tries = tries + 1",
			},
		])


static func _def(game) -> void:
	await StageTools.lesson(game, "Def", "functions",
		"def names a block of code; return hands a value back to whoever called it.",
		[
			["I'm Def! A function is a named block of code you can run again and again. You make one with def.", "def say_hi():\n    print('Hi!')\n\nsay_hi()\nsay_hi()"],
			["Functions can take parameters: values passed in when you call them.", "def greet(name):\n    print('Hi', name)\n\ngreet('Ada')"],
			["return sends a value back, so you can use it later. print only shows it on screen.", "def double(x):\n    return x * 2\n\nresult = double(5)\nprint(result)  # 10"],
		],
		[
			{
				"question": "What does this print?",
				"code": "def double(x):\n    return x * 2\nprint(double(4))",
				"choices": ["8", "4"], "correct": "8",
				"hint": "double(4) returns 4 * 2.",
				"concept": "return",
				"explanation": "The call double(4) becomes the value the function returns.",
				"example": "def square(n):\n    return n * n",
			},
			{
				"question": "What does this print?",
				"code": "def greet(name):\n    return 'Hi ' + name\nprint(greet('Ada'))",
				"choices": ["Hi Ada", "Hi name"], "correct": "Hi Ada", "plain": true,
				"hint": "name holds the value passed in: 'Ada'.",
				"concept": "Parameters",
				"explanation": "A parameter is a name for the value given when the function is called.",
				"example": "print(greet('Sam'))  # Hi Sam",
			},
		])


static func _imogen(game) -> void:
	await StageTools.lesson(game, "Imogen", "modules",
		"import brings in a module; Python's standard library has hundreds of them, ready to use.",
		[
			["Hello, I'm Imogen, after import! A module is a file of Python code you can use in your own program."],
			["Python comes with a big standard library. import loads a module; then you use a dot to reach what's inside.", "import math\nprint(math.sqrt(16))  # 4.0\nprint(math.pi)"],
			["random picks random things. from ... import ... brings in just the parts you need.", "import random\nprint(random.randint(1, 6))\n\nfrom random import choice\nprint(choice(['rock', 'paper']))"],
		],
		[
			{
				"question": "What does this print?",
				"code": "import math\nprint(math.sqrt(16))",
				"choices": ["4.0", "16"], "correct": "4.0",
				"hint": "sqrt is the square root. math.sqrt gives a float.",
				"concept": "import",
				"explanation": "import math loads the module; math.sqrt reaches the function inside it.",
				"example": "import math\nprint(math.floor(2.7))  # 2",
			},
			{
				"question": "Which line brings in just choice from random?",
				"choices": ["from random import choice", "import choice from random"], "correct": "from random import choice",
				"hint": "The module comes first: from module import name.",
				"concept": "from ... import",
				"explanation": "from random import choice lets you write choice(...) without random. in front.",
				"example": "from math import pi\nprint(pi)",
			},
		])


static func _classy(game) -> void:
	await StageTools.lesson(game, "Classy", "classes",
		"A class is the blueprint; each object made from it keeps its own data in self.",
		[
			["Good day! I'm Classy. A class is a blueprint for making objects. Each object has its own data (attributes) and actions (methods)."],
			["__init__ runs when an object is made. self is the object itself, so self.name stores a name inside that object.", "class Dog:\n    def __init__(self, name):\n        self.name = name"],
			["Methods are functions inside a class. You call them on an object with a dot.", "    def speak(self):\n        return self.name + ' says woof'\n\nrex = Dog('Rex')\nprint(rex.speak())"],
		],
		[
			{
				"question": "Using the Dog class, what does this print?",
				"code": "rex = Dog('Rex')\nprint(rex.speak())",
				"choices": ["Rex says woof", "name says woof"], "correct": "Rex says woof", "plain": true,
				"hint": "self.name was set to 'Rex' when the object was made.",
				"concept": "Objects",
				"explanation": "Dog('Rex') makes an object whose name is 'Rex'; speak() uses it.",
				"example": "fido = Dog('Fido')\nprint(fido.name)  # Fido",
			},
			{
				"question": "In a method, what is self?",
				"choices": ["the object itself", "the name of the class"], "correct": "the object itself", "plain": true,
				"hint": "Each object gets its own self, holding its own data.",
				"concept": "self",
				"explanation": "self is the object the method was called on.",
				"example": "class Cat:\n    def __init__(self, name):\n        self.name = name",
			},
		])


# --- Optional knowledge test --------------------------------------------------

const TEST_QUESTIONS := [
	{"question": "What does this print?", "code": "x = 3\nif x > 5:\n    print('big')\nelse:\n    print('small')",
		"choices": ["small", "big"], "correct": "small", "hint": "3 > 5 is False, so else runs.", "lesson": "conditions"},
	{"question": "Which operator means 'not equal'?", "choices": ["!=", "=!"], "correct": "!=",
		"hint": "The ! comes first.", "lesson": "conditions"},
	{"question": "How many times does this print?", "code": "for i in range(4):\n    print('hi')",
		"choices": ["4", "3"], "correct": "4", "hint": "range(4) is 0, 1, 2, 3.", "lesson": "loops"},
	{"question": "What does break do?", "choices": ["leaves the loop", "skips one line"], "correct": "leaves the loop",
		"hint": "break stops the loop early.", "lesson": "loops", "plain": true},
	{"question": "Which word starts a function?", "choices": ["def", "func"], "correct": "def",
		"hint": "Short for define.", "lesson": "functions"},
	{"question": "What does this print?", "code": "def add(a, b):\n    return a + b\nprint(add(2, 3))",
		"choices": ["5", "23"], "correct": "5", "hint": "2 and 3 are numbers, so + adds them.", "lesson": "functions"},
	{"question": "Which line loads the math module?", "choices": ["import math", "load math"], "correct": "import math",
		"hint": "Modules are brought in with import.", "lesson": "modules"},
	{"question": "Which module picks random numbers?", "choices": ["random", "math"], "correct": "random",
		"hint": "random.randint(1, 6) rolls a die.", "lesson": "modules"},
	{"question": "What is a class?", "choices": ["a blueprint for objects", "a kind of loop"],
		"correct": "a blueprint for objects", "hint": "Objects are made from it.", "lesson": "classes", "plain": true},
	{"question": "Which method runs when an object is made?", "choices": ["__init__", "__start__"], "correct": "__init__",
		"hint": "init is short for initialise.", "lesson": "classes"},
	{"question": "What does this print?", "code": "for c in 'hi':\n    print(c)",
		"choices": ["h then i", "hi then hi"], "correct": "h then i", "hint": "A for loop goes through a string one character at a time.", "lesson": "loops", "plain": true},
	{"question": "What does this print?", "code": "print(5 > 3 and 2 > 4)",
		"choices": ["False", "True"], "correct": "False", "hint": "and needs both sides to be True.", "lesson": "conditions"},
]


static func _kernel(game) -> void:
	var d = game.dialogue
	d.begin("Kernel")
	if not Game.is_done("met_kernel"):
		await d.say("Ah, a visitor. I'm Kernel, the oldest keeper of the Citadel. Beyond this last door, your journey ends.")
		await d.say("Finish the five lessons in the Citadel (%d of 5 done) and the door will open." % lessons_done())
		Game.mark_done("met_kernel")
	elif door_open():
		await d.say("The final door is open. Step through when you're ready.")
	else:
		await d.say("Lessons done: %d of 5. You're nearly there!" % lessons_done())
	if Game.is_done(TEST_ID):
		await d.say("You already hold the Stage 3 badge. Remarkable!")
		d.end()
		return
	await d.say("I also give an optional knowledge test: %d questions on this stage. Get %d right to earn the Stage 3 badge. Passing it also opens the final door." % [TEST_LENGTH, PASS_MARK])
	if await d.confirm("Take the knowledge test now?", "Yes, test me", "Not now"):
		await StageTools.run_test(game, TEST_QUESTIONS, TEST_LENGTH, PASS_MARK, TEST_ID, "Stage 3 badge", LESSON_NAMES)
	d.end()


# --- Optional, harder topics --------------------------------------------------

static func _sign(game) -> void:
	var d = game.dialogue
	d.begin("Sign")
	await d.say("OPTIONAL CHALLENGES: Tracey (errors), Bugsy (debugging) and Lambda (advanced functions)\nThese are harder than the main lessons. You can skip them and come back any time. They don't block your way.")
	d.end()


static func _tracey(game) -> void:
	var d = game.dialogue
	d.begin("Tracey")
	if Game.is_done("errors"):
		await d.say("Errors aren't failures, they're clues. Read them, then catch the ones you expect!")
		d.end()
		return
	if not await StageTools.offer_optional(d, "Hi, I'm Tracey, after traceback! Want to try the optional challenge on errors? It's harder than the main lessons."):
		d.end()
		return
	await d.say("When something goes wrong, Python raises an exception and shows a traceback. The last line names the error.", "print(10 / 0)\n# ZeroDivisionError: division by zero")
	await d.say("Common ones: ValueError (a bad value, like int('abc')), TypeError (wrong type, like '2' + 2), NameError (a name that doesn't exist).")
	await d.say("try runs code that might fail. If it raises the error named in except, that block runs instead of crashing.", "try:\n    age = int(input('Age? '))\nexcept ValueError:\n    print('Please type a number')")
	await d.say("finally runs at the end whether there was an error or not, which is handy for cleaning up.")
	await d.teach({
		"question": "Which error does this raise?",
		"code": "print(10 / 0)",
		"choices": ["ZeroDivisionError", "ValueError"], "correct": "ZeroDivisionError",
		"hint": "You can't divide by zero.",
		"concept": "Exceptions", "explanation": "Each kind of problem has its own exception name.",
		"example": "int('abc')  # ValueError",
	})
	await d.teach({
		"question": "What does this print?",
		"code": "try:\n    n = int('abc')\nexcept ValueError:\n    n = 0\nprint(n)",
		"choices": ["0", "an error"], "correct": "0",
		"hint": "int('abc') raises ValueError, so the except block runs.",
		"concept": "try and except", "explanation": "except catches the error, so the program keeps going.",
		"example": "try:\n    x = 1 / 0\nexcept ZeroDivisionError:\n    x = 0",
	})
	await StageTools.award_star(d, "errors", "Exception-al work! You earned the errors star. ★")
	d.end()


static func _bugsy(game) -> void:
	var d = game.dialogue
	d.begin("Bugsy")
	if Game.is_done("debugging"):
		await d.say("Squeak! Remember: read from the bottom of the traceback, then step through with n.")
		d.end()
		return
	if not await StageTools.offer_optional(d, "Squeak! I'm Bugsy, a bat who loves bugs. Want to try the optional debugging challenge? It's harder than the main lessons."):
		d.end()
		return
	await d.say("Debugging means finding out why code doesn't do what you expect. Start with the traceback: read it from the last line up.")
	await d.say("The simplest tool is print: show values while the program runs, to see where they go wrong.", "total = 0\nfor n in [1, 2, 3]:\n    total = total + n\n    print('total is', total)")
	await d.say("breakpoint() pauses the program and opens pdb, Python's debugger. There you can run one line at a time and look at values.", "x = 5\nbreakpoint()\nprint(x * 2)")
	await d.say("pdb commands: n runs the next line, s steps into a function, p x prints x, c continues, q quits.")
	await d.teach({
		"question": "In pdb, which command runs the next line?",
		"choices": ["n", "c", "q"], "correct": "n",
		"hint": "n is for next. c continues to the end or the next breakpoint.",
		"concept": "pdb", "explanation": "n runs one line, s steps into a call, c continues.",
		"example": "(Pdb) n\n(Pdb) p total",
	})
	await d.teach({
		"question": "Where in a traceback is the name of the error?",
		"choices": ["on the last line", "on the first line"], "correct": "on the last line", "plain": true,
		"hint": "Read a traceback from the bottom up.",
		"concept": "Tracebacks", "explanation": "The last line names the error; the lines above show where it happened.",
		"example": "Traceback (most recent call last):\n  ...\nNameError: name 'scroe' is not defined",
	})
	await StageTools.award_star(d, "debugging", "Squeak squeak! You earned the debugging star. ★")
	d.end()


static func _lambda(game) -> void:
	var d = game.dialogue
	d.begin("Lambda")
	if Game.is_done("advanced_functions"):
		await d.say("Short, sharp and nameless: that's my style. Keep your functions flexible!")
		d.end()
		return
	if not await StageTools.offer_optional(d, "Greetings, I'm Lambda. Want to try the optional challenge on advanced functions? It's harder than the main lessons."):
		d.end()
		return
	await d.say("Parameters can have default values, used when the caller leaves them out.", "def power(x, n=2):\n    return x ** n\n\nprint(power(3))     # 9\nprint(power(3, 3))  # 27")
	await d.say("You can name arguments when you call, in any order. *args collects any number of extra arguments into a tuple.", "def total(*args):\n    return sum(args)\n\nprint(total(1, 2, 3))  # 6")
	await d.say("lambda makes a small function without a name. It's handy for short jobs.", "add = lambda a, b: a + b\nprint(add(2, 3))  # 5")
	await d.say("Functions are values too, so you can pass one in, for example to tell sorted() how to sort.", "words = ['pear', 'fig', 'apple']\nprint(sorted(words, key=len))")
	await d.teach({
		"question": "What does this print?",
		"code": "def power(x, n=2):\n    return x ** n\nprint(power(3))",
		"choices": ["9", "6"], "correct": "9",
		"hint": "n defaults to 2, and ** means 'to the power of': 3 ** 2.",
		"concept": "Default arguments", "explanation": "A default is used when the caller leaves that argument out.",
		"example": "def hello(name='friend'):\n    print('Hi', name)",
	})
	await d.teach({
		"question": "What does this print?",
		"code": "add = lambda a, b: a + b\nprint(add(2, 3))",
		"choices": ["5", "a + b"], "correct": "5",
		"hint": "add is a function; calling it works out a + b.",
		"concept": "lambda", "explanation": "lambda a, b: a + b is a function that returns a + b.",
		"example": "square = lambda x: x * x\nprint(square(4))  # 16",
	})
	await StageTools.award_star(d, "advanced_functions", "Elegant! You earned the advanced functions star. ★")
	d.end()


# --- The ending ---------------------------------------------------------------

static func _final_door(game) -> void:
	var d = game.dialogue
	d.begin("")
	if not door_open():
		await d.say("The final door is locked. Finish the lessons (%d of 5 done), or pass Kernel's knowledge test." % lessons_done())
		d.end()
		return
	Audio.play("fanfare")
	await d.say("You step through the last door into the morning light. Behind you, the Citadel glows, powered by your Python.")
	await d.say("Congratulations, %s! You've finished Pyventure Quest." % Game.player_name)
	var badges := Game.count_done(ALL_BADGES)
	var stars := Game.count_done(ALL_STARS)
	var summary := "You earned %d of %d badges and %d of %d stars." % [badges, ALL_BADGES.size(), stars, ALL_STARS.size()]
	if badges < ALL_BADGES.size() or stars < ALL_STARS.size():
		summary += " You can go back to any stage to earn the rest."
	await d.say(summary)
	await d.say("Ram, Pip, Monty, Hex, Sudo, Byte, Ada, Var, Flo, Indy, Charlie, Dixie, Root, Nona, Pickle, Elif, Whilma, Def, Imogen, Classy, Tracey, Bugsy, Lambda and Kernel all say: thanks for playing!")
	await d.say("Keep coding. Every program you write is a new adventure.", "print('Goodbye, and see you soon!')")
	d.end()
	Game.mark_done("game_complete")
	game.finish_game()
