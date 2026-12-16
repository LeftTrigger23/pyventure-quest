extends "res://tests/helpers.gd"
## Plays through all of Stage 3 (always answering right), starting from a save
## with Stages 1 and 2 finished: the locked final door, every lesson, all three
## optional topics, Kernel's test, and the ending. Screenshots go to
## user://screenshots/tour3.
## Run:  godot --path . --always-on-top res://tests/stage3_tour.tscn

var main: Node
var dialogue
var player
var level
var finished := false


func _ready() -> void:
	setup_screens("screenshots/tour3")
	Game.delete_save(0)
	Game.new_game(0, "Tester")
	use_text_size_from_env()
	for id in Stage1.LESSONS + Stage2.LESSONS:
		Game.done[id] = true
	Game.level_id = "citadel"
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	dialogue = main.get_node("Dialogue")
	player = main.get_node("Level/Player")
	level = main.get_node("Level")
	_run.call_deferred()


func _run() -> void:
	await wait(0.4)
	check("starts in the Citadel", Game.level_id == "citadel")
	await snap("01_start")
	check("HUD shows 0/5", main._progress_label.text.begins_with("Lessons 0/5"), main._progress_label.text)

	await visit("final_door", "")
	check("final door locked at start", not Stage3.door_open())

	for who in ["elif", "whilma", "def", "imogen", "classy"]:
		await visit(who, "lesson_" + who)
	check("all 5 lessons done", Stage3.lessons_done() == 5, Stage3.lessons_done())
	check("final door open after lessons", Stage3.door_open())
	check("final door tile shows open", level.get_node("Ground").get_cell_atlas_coords(Vector2i(35, 10)) == Levels.DOORWAY)

	await visit("wing_sign", "wing_sign")
	for who in ["tracey", "bugsy", "lambda"]:
		await visit(who, who)
	for id in Stage3.OPTIONALS:
		check("star earned: " + id, Game.is_done(id))

	await visit("kernel", "kernel_test")
	check("stage 3 badge earned", Game.is_done(Stage3.TEST_ID))
	await snap("02_hud_after_stage3")
	check("HUD shows everything", main._progress_label.text == "Lessons 5/5   Badge ✓\n★ Errors  ★ Debugging  ★ Lambda", main._progress_label.text)
	check("HUD stays clear of the Menu button", not main._progress_label.get_global_rect().intersects(main._menu_button.get_global_rect()))

	# The ending: watch the pages, but stop before the scene changes.
	main.set_meta("test_no_exit", true)
	await visit("final_door", "ending")
	check("game marked complete", Game.is_done("game_complete"))
	check("ending saved the game", FileAccess.get_file_as_string(Game.slot_path(0)).contains("game_complete"))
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


func visit(id: String, shots: String) -> void:
	await stand_by(id)
	await tap(KEY_E)
	await wait(0.1)
	if shots != "":
		await snap(shots + "_start")
	var steps := await run_conversation(dialogue, shots)
	check("talked to " + id, steps > 0, "%d steps" % steps)
	await wait(0.3)
