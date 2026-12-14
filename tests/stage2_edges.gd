extends "res://tests/helpers.gd"
## Edge cases for Stage 2: the locked gate, wrong answers, saying no to the
## optional topics, failing and then passing Root's test (which opens the gate
## without the lessons), a v0.1 save position that is now inside a tree, and
## the longest code and answers on several screen sizes.
## Run:  godot --path . --always-on-top res://tests/stage2_edges.tscn

var main: Node
var dialogue
var player
var level


func _ready() -> void:
	setup_screens("screenshots/edges2")
	Game.delete_save(0)
	Game.new_game(0, "Tester")
	for id in Stage1.LESSONS:
		Game.done[id] = true
	Game.level_id = "trail_station"
	Game.spawn_cell = Vector2i(13, 5)  # a tree in the new map
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	dialogue = main.get_node("Dialogue")
	player = main.get_node("Level/Player")
	level = main.get_node("Level")
	_run.call_deferred()


func _run() -> void:
	await wait(0.4)
	check("blocked saved position moves to spawn", Vector2i(player.global_position / 16.0) == Levels.TRAIL_STATION["spawn"], player.global_position)

	await open_with_e("gate")
	check("gate locked message", dialogue._text.text.contains("locked"), dialogue._text.text)
	await run_conversation(dialogue)
	check("still at Trail Station", Game.level_id == "trail_station")

	# Wrong answer, hint, retry at Var.
	await open_with_e("var")
	await pages_until_choices()
	var q: Dictionary = dialogue.current_question
	await choose_wrong(dialogue, q["correct"])
	check("wrong answer shows hint", dialogue._hint_box.visible and dialogue._hint_label.text.begins_with("Not quite"), dialogue._hint_label.text)
	check("question stays", dialogue._choices.visible)
	await run_conversation(dialogue)
	check("names lesson done", Game.is_done("names"))

	# Saying no to the optional topics.
	for who in ["nona", "pickle"]:
		await open_with_e(who)
		check(who + " asks first", dialogue._choices.visible, dialogue._text.text)
		await choose(dialogue, "Not now")
		await run_conversation(dialogue)
	check("no stars after saying no", not Game.is_done("sets") and not Game.is_done("files"))

	# Failing Root's test.
	await open_with_e("root")
	await pages_until_choices()
	await choose(dialogue, "Yes, test me")
	for i in Stage2.TEST_LENGTH:
		await choose_wrong(dialogue, dialogue.current_question["correct"])
		await tap(KEY_ENTER)
	check("fail message lists lessons", dialogue._text.text.contains("You got 0") and dialogue._text.text.contains("lesson"), dialogue._text.text)
	await snap("test_failed")
	await run_conversation(dialogue)
	check("no badge after failing", not Game.is_done(Stage2.TEST_ID))
	check("gate still locked", not Stage2.door_open())

	# Passing opens the gate without the lessons.
	await open_with_e("root")
	await run_conversation(dialogue)
	check("badge after passing", Game.is_done(Stage2.TEST_ID))
	check("gate open by test with lessons %d/6" % Stage2.lessons_done(), Stage2.door_open())
	check("gate tile shows open", level.get_node("Ground").get_cell_atlas_coords(Vector2i(39, 11)) == Levels.DOORWAY)

	# Longest code (Nona's sets page) and longest answers (Dixie) fit.
	for size in [Vector2i(1280, 720), Vector2i(2400, 1080), Vector2i(800, 600)]:
		DisplayServer.window_set_size(size)
		await wait(0.3)
		var rect := Rect2(Vector2.ZERO, get_viewport().get_visible_rect().size)
		Game.done.erase("sets")
		await open_with_e("nona")
		await choose(dialogue, "Yes, let's go")
		var n := 0
		while not dialogue._code_label.text.contains("a & b") and n < 10:
			n += 1
			await tap(KEY_ENTER)
		check("4-line code fits at %dx%d" % [size.x, size.y], rect.encloses(dialogue._panel.get_global_rect()), dialogue._panel.get_global_rect())
		await snap("code_%dx%d" % [size.x, size.y])
		await close_dialogue()
		Game.done.erase("dicts")
		await open_with_e("dixie")
		await pages_until_choices()
		await pages_past_first_check()
		var fits := true
		for b in dialogue._choices.get_children():
			if b.get_combined_minimum_size().x > b.size.x + 0.5 or not rect.encloses(b.get_global_rect()):
				fits = false
		check("long answers fit at %dx%d" % [size.x, size.y], fits)
		await snap("answers_%dx%d" % [size.x, size.y])
		await close_dialogue()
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


## Answer the first check right and go on to the second one.
func pages_past_first_check() -> void:
	await choose(dialogue, dialogue.current_question["correct"])
	await pages_until_choices()


## Finish the conversation, answering right.
func close_dialogue() -> void:
	await run_conversation(dialogue)
	await wait(0.3)
