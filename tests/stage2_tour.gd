extends "res://tests/helpers.gd"
## Plays through all of Stage 2 (always answering right), starting from a save
## with Stage 1 finished: every lesson, both optional topics, Root's test, the
## gate, and the door back to the Archive. Saves screenshots to
## user://screenshots/tour2.
## Run:  godot --path . res://tests/stage2_tour.tscn   (uses its own test save slot)

var main: Node
var dialogue
var player
var level


func _ready() -> void:
	setup_screens("screenshots/tour2")
	Game.delete_save(0)
	Game.new_game(0, "Tester")
	use_text_size_from_env()
	for id in Stage1.LESSONS:
		Game.done[id] = true
	Game.level_id = "trail_station"
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	dialogue = main.get_node("Dialogue")
	player = main.get_node("Level/Player")
	level = main.get_node("Level")
	_run.call_deferred()


func _run() -> void:
	await wait(0.4)
	check("starts at Trail Station", Game.level_id == "trail_station")
	check("starts at the spawn point", Vector2i(player.global_position / 16.0) == Levels.TRAIL_STATION["spawn"], player.global_position)
	await snap("01_start")
	check("HUD shows 0/6", main._progress_label.text.begins_with("Lessons 0/6"), main._progress_label.text)

	await visit("gate", "")
	check("gate locked at start", not Stage2.door_open())

	for who in ["ada", "var", "flo", "indy", "charlie", "dixie"]:
		await visit(who, "lesson_" + who)
	check("all 6 lessons done", Stage2.lessons_done() == 6, Stage2.lessons_done())
	check("beacon lit", Game.is_done("beacon") and main._beacon_light.enabled)
	check("gate open after lessons", Stage2.door_open())
	check("gate tile shows open", level.get_node("Ground").get_cell_atlas_coords(Vector2i(39, 11)) == Levels.DOORWAY)

	await visit("grove_sign", "grove_sign")
	await visit("nona", "nona")
	check("sets star earned", Game.is_done("sets"))
	await visit("pickle", "pickle")
	check("files star earned", Game.is_done("files"))

	await visit("root", "root_test")
	check("stage 2 badge earned", Game.is_done(Stage2.TEST_ID))
	await snap("02_hud_after_stage2")
	check("HUD shows everything", main._progress_label.text == "Lessons 6/6   Badge ✓\n★ Sets  ★ Files", main._progress_label.text)
	check("HUD stays clear of the Menu button", not main._progress_label.get_global_rect().intersects(main._menu_button.get_global_rect()))

	for prop in ["terminal", "beacon"]:
		await visit(prop, "")
	await stand_by("gate")
	await tap(KEY_E)
	await wait(0.8)
	check("open gate leads to the Citadel", Game.level_id == "citadel", Game.level_id)
	await stand_by("citadel_door")
	await tap(KEY_E)
	await wait(0.8)
	check("back at Trail Station by the gate", Game.level_id == "trail_station" and Vector2i(player.global_position / 16.0) == Vector2i(38, 11), player.global_position)

	await stand_by("trail_door")
	await tap(KEY_E)
	await wait(0.8)
	check("back in the Archive", Game.level_id == "archive", Game.level_id)
	await stand_by("archive_door")
	await tap(KEY_E)
	await wait(0.8)
	check("back at Trail Station by the door", Game.level_id == "trail_station" and Vector2i(player.global_position / 16.0) == Vector2i(1, 11), player.global_position)
	await snap("03_back")
	print("screenshots in ", shot_dir)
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
