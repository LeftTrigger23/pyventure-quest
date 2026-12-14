extends "res://tests/helpers.gd"
## Plays through all of Stage 1 from a new game (always answering right),
## walks through the door to Trail Station and lights the beacon. Saves
## screenshots to user://screenshots/tour.
## Run:  godot --path . res://tests/stage1_tour.tscn

var main: Node
var dialogue
var player
var level


func _ready() -> void:
	setup_screens("screenshots/tour")
	Game.delete_save(0)
	Game.new_game(0, "Tester")
	use_text_size_from_env()
	load("res://scripts/main.gd").start_new_game = true
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	dialogue = main.get_node("Dialogue")
	player = main.get_node("Level/Player")
	level = main.get_node("Level")
	_run.call_deferred()


func _run() -> void:
	await wait(0.4)
	await snap("01_intro")
	await run_conversation(dialogue)
	await wait(0.3)
	await snap("02_archive_start")

	for who in ["ram", "pip", "monty"]:
		await visit(who, "lesson_" + who)
	for e in Stage1.EXHIBITS:
		await visit("exhibit_" + e, "")
	await snap("03_after_exhibit")
	await visit("hex", "lesson_hex")
	check("all 4 lessons done", Stage1.lessons_done() == 4, Stage1.lessons_done())
	check("door open after lessons", Stage1.door_open())

	await visit("binary_sign", "binary_sign")
	await visit("byte", "binary")
	check("binary star earned", Game.is_done("binary"))

	await visit("sudo", "sudo_test")
	check("stage 1 badge earned", Game.is_done(Stage1.TEST_ID))
	await snap("04_hud_after_stage1")

	await stand_by("archive_door")
	await tap(KEY_E)
	await wait(0.8)
	check("went to Trail Station", Game.level_id == "trail_station", Game.level_id)
	await snap("05_trail_station")
	await visit("ada", "ada")
	check("beacon lit", Game.is_done("beacon"))
	await wait(0.3)
	await snap("06_beacon_lit")
	print("screenshots in ", shot_dir)
	finish()


func stand_by(id: String) -> void:
	var thing = level.things[id]
	var cell := Vector2i(thing.position / 16.0)
	var target := cell + (Vector2i(-1, 0) if thing.is_door else Vector2i(0, 1))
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
