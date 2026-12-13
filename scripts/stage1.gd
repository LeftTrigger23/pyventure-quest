class_name Stage1
## Stage 1: The Archive. The prologue from the 2023 design: what a computer
## is, what a program is, why Python, a little history, an optional knowledge
## test, and one optional, harder topic (binary).
##
## Each talk function takes the game (main.gd) and uses game.dialogue to run
## the conversation. Progress ids are saved by Game.mark_done().

const LESSONS := ["computer", "program", "python", "history"]
const LESSON_NAMES := {
	"computer": "Ram's lesson on computers",
	"program": "Pip's lesson on programs",
	"python": "Monty's lesson on Python",
	"history": "Hex's history hall",
}
const EXHIBITS := ["abacus", "engine", "eniac", "hopper", "pc", "python"]
const TEST_ID := "stage1_test"
const OPTIONAL_ID := "binary"
const TEST_LENGTH := 5
const PASS_MARK := 4


static func lessons_done() -> int:
	return Game.count_done(LESSONS)


## The door to Stage 2 opens when the lessons are done or the test is passed.
static func door_open() -> bool:
	return lessons_done() == LESSONS.size() or Game.is_done(TEST_ID)


static func intro(game) -> void:
	var d = game.dialogue
	d.begin("")
	await d.say("You wake up in a quiet hall full of old machines and dusty books: the Archive.")
	await d.say("Outside, the lights of Trail Station have gone dark. To help, you'll need to learn how computers and Python work.")
	await d.say("Walk with the arrow keys or WASD, or hold the screen where you want to go. Next to someone, press E or tap Talk.")
	d.end()


static func talk(id: String, game) -> void:
	match id:
		"ram": await _ram(game)
		"pip": await _pip(game)
		"monty": await _monty(game)
		"hex": await _hex(game)
		"sudo": await _sudo(game)
		"binary_sign": await _binary_sign(game)
		"byte": await _byte(game)
		"archive_door": await _door(game)
		_:
			if id.begins_with("exhibit_"):
				await _exhibit(game, id.trim_prefix("exhibit_"))


# --- Main lessons -------------------------------------------------------------

static func _ram(game) -> void:
	var d = game.dialogue
	d.begin("Ram")
	if Game.is_done("computer"):
		await d.say("Remember: input goes in, the computer processes it, output comes out. Memory (RAM) is fast but forgets when the power goes off.")
		d.end()
		return
	await d.say("Welcome to the Archive! I'm Ram, the archivist. Before you write any Python, let's see what a computer actually does.")
	await d.say("Every computer follows the same loop: it takes INPUT, PROCESSES it, and gives OUTPUT.")
	await d.say("Input comes in through a keyboard, mouse, touchscreen or microphone. Output goes out through a screen, speakers or a printer.")
	await d.say("While it works, a computer keeps things in memory, called RAM: very fast, but cleared when the power goes off. Storage, like an SSD, keeps your files when it's off.")
	await d.teach({
		"question": "Which of these is an INPUT device?",
		"choices": ["keyboard", "speaker"], "correct": "keyboard", "plain": true,
		"hint": "A speaker sends sound out to you. Input is what you put into the computer.",
		"concept": "Input and output",
		"explanation": "Input goes into the computer; output comes out. Python can do both:",
		"example": "name = input('Your name? ')\nprint('Hi', name)",
	})
	d.end()
	Game.mark_done("computer")


static func _pip(game) -> void:
	var d = game.dialogue
	d.begin("Pip")
	if Game.is_done("program"):
		await d.say("Boo! Still here. Remember: a program runs its lines in order, and a mistake in it is a bug.")
		d.end()
		return
	await d.say("Boo! Don't worry, I'm a friendly ghost. I'm Pip, and I haunt the program shelves.")
	await d.say("A program is a list of exact instructions. The computer runs them in order, from top to bottom.")
	await d.say("Computers don't guess. They do exactly what the program says, even when the program is wrong.")
	await d.say("A mistake in a program is called a bug. Finding and fixing bugs is called debugging, and every programmer does it, every day.")
	await d.teach({
		"question": "My toast program is mixed up. Which order of steps works?",
		"choices": ["bread in, lever, wait, toast out", "lever, wait, bread in, toast out"],
		"correct": "bread in, lever, wait, toast out", "plain": true,
		"hint": "Order matters: the second one presses the lever before there's any bread.",
		"concept": "Programs run in order",
		"explanation": "Each line runs after the one above it.",
		"example": "print('1. Put bread in')\nprint('2. Press the lever')",
	})
	d.end()
	Game.mark_done("program")


static func _monty(game) -> void:
	var d = game.dialogue
	d.begin("Monty")
	if Game.is_done("python"):
		await d.say("Happy reading! print() shows whatever is inside its brackets. The quotes only mark where text starts and ends.")
		d.end()
		return
	await d.say("Hello! I'm Monty, the librarian. Computers only understand very simple instructions, so people write programs in programming languages.")
	await d.say("This adventure teaches Python. Guido van Rossum created it and released it in 1991. He named it after the comedy show Monty Python's Flying Circus, not the snake. That's where my name comes from too!")
	await d.say("Python is popular because it reads almost like English. It's free, and people use it for websites, science, data, games and AI.")
	await d.say("Python runs your code one line at a time. Here is a whole Python program. It shows a message on the screen:", "print('Hello!')")
	await d.teach({
		"question": "What will this line show on the screen?",
		"code": "print('Hi')",
		"choices": ["Hi", "'Hi'"], "correct": "Hi",
		"hint": "print() shows the text inside the quotes, without the quotes themselves.",
		"concept": "print()",
		"explanation": "print() displays a value. Quotes only mark where text starts and ends.",
		"example": "print('Welcome to Pyventure!')",
	})
	d.end()
	Game.mark_done("python")


const EXHIBIT_TEXT := {
	"abacus": "THE ABACUS\nPeople have counted with beads on rods for thousands of years. It helps you calculate, but you still do all the thinking.",
	"engine": "THE ANALYTICAL ENGINE (1837)\nCharles Babbage designed a mechanical computer run by punched cards. In 1843 Ada Lovelace published a step-by-step method for it: the first published algorithm meant for a computer.",
	"eniac": "ENIAC (1945)\nOne of the first electronic, general-purpose computers. It filled a large room and was programmed by plugging in cables and setting switches.",
	"hopper": "GRACE HOPPER (1950s)\nShe built one of the first compilers, so people could write programs in words instead of numbers. In 1947 her team taped a real moth from a computer into their logbook: the 'first actual case of bug being found'.",
	"pc": "PERSONAL COMPUTERS (1970s-1980s)\nComputers became small and cheap enough for homes and schools. Today a phone is far more powerful than ENIAC.",
	"python": "PYTHON (1991)\nGuido van Rossum released the first version of Python. Today it is one of the most popular programming languages in the world.",
}


static func _exhibit(game, which: String) -> void:
	var d = game.dialogue
	d.begin("Exhibit")
	await d.say(EXHIBIT_TEXT[which])
	d.end()
	Game.mark_done("seen_" + which)


static func _hex(game) -> void:
	var d = game.dialogue
	d.begin("Hex")
	if Game.is_done("history"):
		await d.say("Thanks for visiting the history hall! From beads to Python, every step made computers easier to use.")
		d.end()
		return
	var seen := Game.count_done(EXHIBITS.map(func(e): return "seen_" + e))
	if seen < EXHIBITS.size():
		await d.say("I'm Hex, the curator. This hall tells the story of computers, from the abacus to Python.")
		await d.say("Read all six exhibits (you've read %d), then come back for my question." % seen)
		d.end()
		return
	await d.say("You've read every exhibit. Here's my question!")
	await d.teach({
		"question": "Who wrote the first published algorithm meant for a computer?",
		"choices": ["Ada Lovelace", "Grace Hopper", "Guido van Rossum"], "correct": "Ada Lovelace", "plain": true,
		"hint": "It was in 1843, for Charles Babbage's Analytical Engine.",
		"concept": "Computing history",
		"explanation": "Ada Lovelace's 1843 notes held the first published algorithm. Lines starting with # are comments: notes Python skips.",
		"example": "# Ada Lovelace, 1843\nprint('Thank you, Ada!')",
	})
	d.end()
	Game.mark_done("history")


# --- Optional knowledge test --------------------------------------------------

const TEST_QUESTIONS := [
	{"question": "Which of these is an OUTPUT device?", "choices": ["screen", "microphone"], "correct": "screen",
		"hint": "Output comes out of the computer to you; a microphone puts sound in.", "lesson": "computer", "plain": true},
	{"question": "What happens to RAM when the power goes off?", "choices": ["it is cleared", "it keeps everything"],
		"correct": "it is cleared", "hint": "RAM is fast but temporary. Storage keeps your files.", "lesson": "computer", "plain": true},
	{"question": "What is a bug?", "choices": ["a mistake in a program", "a very fast computer"],
		"correct": "a mistake in a program", "hint": "Fixing bugs is called debugging.", "lesson": "program", "plain": true},
	{"question": "In what order does Python run the lines of a program?", "choices": ["top to bottom", "bottom to top"],
		"correct": "top to bottom", "hint": "Each line runs after the one above it.", "lesson": "program", "plain": true},
	{"question": "What will this show?", "code": "print('Hi')", "choices": ["Hi", "'Hi'"], "correct": "Hi",
		"hint": "print() shows the text without its quotes.", "lesson": "python"},
	{"question": "Who created Python?", "choices": ["Guido van Rossum", "Charles Babbage"], "correct": "Guido van Rossum",
		"hint": "He released it in 1991.", "lesson": "python", "plain": true},
	{"question": "What was ENIAC?", "choices": ["an early electronic computer", "a programming language"],
		"correct": "an early electronic computer", "hint": "It filled a whole room in 1945.", "lesson": "history", "plain": true},
	{"question": "What did Grace Hopper's compilers let people do?", "choices": ["write code in words", "build smaller computers"],
		"correct": "write code in words", "hint": "Before compilers, programs were written as numbers.", "lesson": "history", "plain": true},
]


static func _sudo(game) -> void:
	var d = game.dialogue
	d.begin("Sudo")
	if not Game.is_done("met_sudo"):
		await d.say("Halt! I'm Sudo, warden of the Archive door. Only those with the right permissions may pass.")
		await d.say("Finish the lessons from Ram, Pip, Monty and Hex (%d of 4 done) and the door is yours." % lessons_done())
		Game.mark_done("met_sudo")
	elif door_open():
		await d.say("The door is open. Trail Station is waiting for you!")
	else:
		await d.say("Lessons done: %d of 4. Keep going!" % lessons_done())
	if Game.is_done(TEST_ID):
		await d.say("You already hold the Stage 1 badge. Well done!")
		d.end()
		return
	await d.say("I also give an optional knowledge test: %d questions on this stage. Get %d right to earn the Stage 1 badge. Passing it also opens the door, so you can skip lessons you already know." % [TEST_LENGTH, PASS_MARK])
	var take: bool = await d.confirm("Take the knowledge test now?", "Yes, test me", "Not now")
	if take:
		await run_test(game)
	d.end()


static func run_test(game) -> void:
	var d = game.dialogue
	var questions := TEST_QUESTIONS.duplicate()
	questions.shuffle()
	questions = questions.slice(0, TEST_LENGTH)
	var right := 0
	var review := []
	for i in questions.size():
		var q: Dictionary = questions[i]
		if await d.quiz(q, "Question %d of %d" % [i + 1, questions.size()]):
			right += 1
		elif not LESSON_NAMES[q["lesson"]] in review:
			review.append(LESSON_NAMES[q["lesson"]])
	if right >= PASS_MARK:
		Audio.play("fanfare")
		Game.mark_done(TEST_ID)
		await d.say("You got %d of %d. You earned the Stage 1 badge! The door is open for you." % [right, questions.size()])
		game.refresh_doors()
	else:
		await d.say("You got %d of %d. You need %d. Have another look at: %s. Then try again any time!" % [right, questions.size(), PASS_MARK, ", ".join(review)])


# --- Optional, harder topic: binary -----------------------------------------

static func _binary_sign(game) -> void:
	var d = game.dialogue
	d.begin("Sign")
	await d.say("OPTIONAL CHALLENGE: Binary\nThis one is a bit harder than the main lessons. You can skip it and come back any time. It does not block your way.")
	d.end()


static func _byte(game) -> void:
	var d = game.dialogue
	d.begin("Byte")
	if Game.is_done(OPTIONAL_ID):
		await d.say("Bloop! You're a binary pro now. 101 high-fives!")
		d.end()
		return
	var go: bool = await d.confirm("Bloop! I'm Byte. Want to try the optional binary challenge? It's a bit harder than the main lessons.", "Yes, let's go", "Not now")
	if not go:
		await d.say("No problem. I'll be here whenever you want to try!")
		d.end()
		return
	await d.say("Deep down, computers store everything as bits. A bit is a 0 or a 1, like a switch that's off or on.")
	await d.say("8 bits make a byte. That's me! One byte can hold 256 different patterns, from 00000000 to 11111111.")
	await d.say("Binary counts with only 0 and 1. Each place is worth double the one to its right: 1, 2, 4, 8... So 101 means 4 + 0 + 1 = 5.")
	await d.say("Counting up in binary: 0, 1, 10, 11, 100, 101, 110, 111. That's 0 to 7.")
	await d.say("Python can convert for you. bin() turns a number into binary text; int(text, 2) reads binary text back.", "print(bin(6))         # 0b110\nprint(int('110', 2))  # 6")
	await d.teach({
		"question": "What is 5 in binary?",
		"choices": ["101", "110", "111"], "correct": "101",
		"hint": "The places are worth 4, 2 and 1. Which ones add up to 5?",
		"concept": "Binary", "explanation": "101 = 4 + 0 + 1 = 5.",
		"example": "print(bin(5))  # 0b101",
	})
	await d.teach({
		"question": "What does this print?",
		"code": "print(int('11', 2))",
		"choices": ["3", "11", "2"], "correct": "3",
		"hint": "int(text, 2) reads the text as binary. In binary, 11 is 2 + 1.",
		"concept": "int(text, 2)", "explanation": "The 2 tells Python the text is in base 2 (binary).",
		"example": "print(int('1010', 2))  # 10",
	})
	Audio.play("fanfare")
	Game.mark_done(OPTIONAL_ID)
	await d.say("You did it! You earned the binary star. ★")
	d.end()


# --- The door to Stage 2 ------------------------------------------------------

static func _door(game) -> void:
	if door_open():
		await game.go_to_level("trail_station")
		return
	var d = game.dialogue
	d.begin("Door")
	await d.say("The door is locked. Finish the lessons (%d of 4 done), or pass Sudo's knowledge test." % lessons_done())
	d.end()
