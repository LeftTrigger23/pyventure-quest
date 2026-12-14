class_name StageTools
## Shared pieces for every stage: the optional knowledge test, and asking
## before an optional, harder topic starts.


## Run an optional knowledge test: `length` random questions from `pool`,
## one try each. Passing (at least `pass_mark` right) marks `test_id` done and
## plays the fanfare. A failed test lists the lessons to review, using each
## question's "lesson" id and `lesson_names`. Returns true if passed.
static func run_test(game, pool: Array, length: int, pass_mark: int, test_id: String,
		badge: String, lesson_names: Dictionary) -> bool:
	var d = game.dialogue
	var questions := pool.duplicate()
	questions.shuffle()
	questions = questions.slice(0, length)
	var right := 0
	var review := []
	for i in questions.size():
		var q: Dictionary = questions[i]
		if await d.quiz(q, "Question %d of %d" % [i + 1, questions.size()]):
			right += 1
		else:
			var lesson_name: String = lesson_names.get(q.get("lesson", ""), "")
			if lesson_name != "" and not lesson_name in review:
				review.append(lesson_name)
	if right >= pass_mark:
		Audio.play("fanfare")
		Game.mark_done(test_id)
		await d.say("You got %d of %d. You earned the %s! The way ahead is open for you." % [right, questions.size(), badge])
		game.refresh_doors()
		return true
	await d.say("You got %d of %d. You need %d. Have another look at: %s. Then try again any time!" % [right, questions.size(), pass_mark, ", ".join(review)])
	return false


## Run a lesson: the pages (each [text] or [text, code]), then the checks.
## If it's already done, just say the reminder. Returns true if finished now.
static func lesson(game, speaker: String, id: String, reminder: String, pages: Array, checks: Array) -> bool:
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


## Ask before an optional topic. On "Not now", say goodbye and return false.
static func offer_optional(d, text: String) -> bool:
	var go: bool = await d.confirm(text, "Yes, let's go", "Not now")
	if not go:
		await d.say("No problem. I'll be here whenever you want to try!")
	return go


## Finish an optional topic: fanfare, the star, and a last line.
static func award_star(d, id: String, text: String) -> void:
	Audio.play("fanfare")
	Game.mark_done(id)
	await d.say(text)
