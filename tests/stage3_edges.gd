extends "res://tests/helpers.gd"
## Edge cases for Stage 3: the locked final door, a wrong answer, saying no to
## each optional topic, failing then passing Kernel's test (which opens the
## final door without the lessons), and the ending's summary when badges and
## stars are missing.
## Run:  godot --path . --always-on-top res://tests/stage3_edges.tscn

var main: Node
var dialogue
var player
var level


func _ready() -> void:
	setup_screens("screenshots/edges3")
	Game.delete_save(0)
	Game.new_game(0, "Tester")
	Game.level_id = "citadel"
	main = load("res://scenes/main.tscn").instantiate()
	main.set_meta("test_no_exit", true)
	add_child(main)
	dialogue = main.get_node("Dialogue")
	player = main.get_node("Level/Player")
	level = main.get_node("Level")
	_run.call_deferred()


func _run() -> void:
	await wait(0.4)
	await open_with_e("final_door")
	check("final door locked message", dialogue._text.text.contains("locked"), dialogue._text.text)
	await run_conversation(dialogue)

	await open_with_e("elif")
	await pages_until_choices()
	await choose_wrong(dialogue, dialogue.current_question["correct"])
	check("wrong answer shows hint", dialogue._hint_box.visible and dialogue._hint_label.text.begins_with("Not quite"), dialogue._hint_label.text)
	check("question stays", dialogue._choices.visible)
	await run_conversation(dialogue)
	check("conditions lesson done", Game.is_done("conditions"))

	for who in ["tracey", "bugsy", "lambda"]:
		await open_with_e(who)
		check(who + " asks first", dialogue._choices.visible, dialogue._text.text)
		await choose(dialogue, "Not now")
		await run_conversation(dialogue)
	check("no stars after saying no", Game.count_done(Stage3.OPTIONALS.keys()) == 0)

	await open_with_e("kernel")
	await pages_until_choices()
	await choose(dialogue, "Yes, test me")
	for i in Stage3.TEST_LENGTH:
		await choose_wrong(dialogue, dialogue.current_question["correct"])
		await tap(KEY_ENTER)
	check("fail message lists lessons", dialogue._text.text.contains("You got 0") and dialogue._text.text.contains("lesson"), dialogue._text.text)
	await run_conversation(dialogue)
	check("no badge after failing", not Game.is_done(Stage3.TEST_ID))
	check("final door still locked", not Stage3.door_open())

	await open_with_e("kernel")
	await run_conversation(dialogue)
	check("badge after passing", Game.is_done(Stage3.TEST_ID))
	check("final door open by test with lessons %d/5" % Stage3.lessons_done(), Stage3.door_open())

	await open_with_e("final_door")
	var saw_summary := false
	var n := 0
	while dialogue.is_open() and n < 10:
		n += 1
		if dialogue._text.text.contains("1 of 3 badges and 0 of 6 stars") and dialogue._text.text.contains("go back"):
			saw_summary = true
		await tap(KEY_ENTER)
	check("ending counts badges and stars and suggests going back", saw_summary)
	check("game marked complete", Game.is_done("game_complete"))
	Game.delete_save(0)
	finish()


func stand_by(id: String) -> void:
	var thing = level.things[id]
	var cell := Vector2i(thing.position / 16.0)
	var target := cell + Vector2i(0, 1)
	if thing.is_door:
		target = cell + (Vector2i(1, 0) if cell.x == 0 else Vector2i(-1, 0))
	player.global_position = level.cell_to_feet(target)
	await wait(0.25)


func open_with_e(id: String) -> void:
	await stand_by(id)
	await tap(KEY_E)
	await wait(0.1)


func pages_until_choices() -> void:
	var n := 0
	while not dialogue._choices.visible and dialogue.is_open() and n < 20:
		n += 1
		await tap(KEY_ENTER)
