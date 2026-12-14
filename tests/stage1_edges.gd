extends "res://tests/helpers.gd"
## Edge cases for Stage 1: the locked door, wrong answers, Hex before the
## exhibits, saying no to Byte, failing and passing the optional test (and
## skipping lessons by passing it), saving and loading, a damaged save,
## mute, the touch Talk button, movement lock, and screen sizes.
## Run:  godot --path . res://tests/stage1_edges.tscn   (uses its own test save slot)

var main: Node
var dialogue
var player
var level


func _ready() -> void:
	setup_screens("screenshots/edges")
	Game.delete_save(0)
	Game.new_game(0, "Tester")
	load("res://scripts/main.gd").start_new_game = true
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	dialogue = main.get_node("Dialogue")
	player = main.get_node("Level/Player")
	level = main.get_node("Level")
	_run.call_deferred()


func _run() -> void:
	await wait(0.4)
	await run_conversation(dialogue)

	# Locked door.
	await open_with_e("archive_door")
	check("door locked at start", dialogue._text.text.contains("locked"), dialogue._text.text)
	await run_conversation(dialogue)
	check("still in the Archive", Game.level_id == "archive")

	# Wrong answer, hint, then right answer at Ram.
	await open_with_e("ram")
	await pages_until_choices()
	var q: Dictionary = dialogue.current_question
	await choose_wrong(dialogue, q["correct"])
	check("wrong answer shows hint", dialogue._hint_box.visible and dialogue._hint_label.text.begins_with("Not quite"), dialogue._hint_label.text)
	check("wrong answer keeps the question", dialogue._choices.visible)
	check("wrong sound played", Audio.played.has("wrong"))
	await snap("wrong_hint")
	await choose(dialogue, q["correct"])
	check("right answer shows recap code", dialogue._code_box.visible, dialogue._code_label.text)
	await run_conversation(dialogue)
	check("computer lesson done", Game.is_done("computer"))

	# Hex before reading the exhibits.
	await open_with_e("hex")
	check("Hex asks to read exhibits first", dialogue._text.text.contains("Hex"), dialogue._text.text)
	await run_conversation(dialogue)
	check("history not done before exhibits", not Game.is_done("history"))

	# Saying no to Byte.
	await open_with_e("byte")
	check("Byte asks first", dialogue._choices.visible, dialogue._text.text)
	await choose(dialogue, "Not now")
	await run_conversation(dialogue)
	check("binary not started after no", not Game.is_done("binary"))

	# Failing the optional test.
	await open_with_e("sudo")
	await pages_until_choices()
	await choose(dialogue, "Yes, test me")
	for i in Stage1.TEST_LENGTH:
		await choose_wrong(dialogue, dialogue.current_question["correct"])
		await tap(KEY_ENTER)
	check("fail message", dialogue._text.text.contains("You got 0"), dialogue._text.text)
	await snap("test_failed")
	await run_conversation(dialogue)
	check("no badge after failing", not Game.is_done(Stage1.TEST_ID))
	check("door still locked after failing", not Stage1.door_open())

	# Passing the test opens the door without the lessons.
	await open_with_e("sudo")
	await run_conversation(dialogue)
	check("badge after passing", Game.is_done(Stage1.TEST_ID))
	check("door open by test with lessons %d/4" % Stage1.lessons_done(), Stage1.door_open())

	# Save and load.
	var before := Game.done.duplicate()
	Game.save_game()
	Game.done = {}
	check("load works", Game.load_game(0) and Game.done.keys() == before.keys(), Game.done.keys())
	var f := FileAccess.open(Game.slot_path(0), FileAccess.WRITE)
	f.store_string("not json {")
	f.close()
	check("damaged save is rejected", not Game.load_game(0))
	Game.done = before
	Game.save_game()

	# Mute toggle.
	var was_muted: bool = Audio.muted
	await tap(KEY_M)
	check("M toggles mute", Audio.muted != was_muted and AudioServer.is_bus_mute(0) == Audio.muted)
	await tap(KEY_M)
	check("M toggles back", Audio.muted == was_muted)

	# Touch the Talk button; movement locked while talking.
	await stand_by("pip")
	var button: Button = main._talk_button
	check("Talk button shown", button.visible, button.text)
	var pos: Vector2 = get_viewport().get_screen_transform() * button.get_global_rect().get_center()
	touch(pos, true)
	await wait(0.1)
	touch(pos, false)
	await wait(0.3)
	check("touching Talk opens dialogue", dialogue.is_open())
	var start: Vector2 = player.global_position
	await hold(KEY_LEFT, 0.4)
	check("no walking during dialogue", player.global_position.distance_to(start) < 0.5)
	await run_conversation(dialogue)

	# Longest text fits on different screens.
	for size in [Vector2i(1280, 720), Vector2i(2400, 1080), Vector2i(800, 600)]:
		DisplayServer.window_set_size(size)
		await wait(0.3)
		await open_with_e("exhibit_hopper")
		var rect := Rect2(Vector2.ZERO, get_viewport().get_visible_rect().size)
		check("long text fits at %dx%d" % [size.x, size.y], rect.encloses(dialogue._panel.get_global_rect()), dialogue._panel.get_global_rect())
		await snap("fit_%dx%d" % [size.x, size.y])
		await run_conversation(dialogue)
	finish()


func stand_by(id: String) -> void:
	var thing = level.things[id]
	var cell := Vector2i(thing.position / 16.0)
	player.global_position = level.cell_to_feet(cell + (Vector2i(-1, 0) if thing.is_door else Vector2i(0, 1)))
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
