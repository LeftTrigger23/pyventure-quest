extends "res://tests/helpers.gd"
## Checks that every screen fits at common window sizes and shapes: 16:9
## (720p to 4K), 1366x768 laptops, 16:10 (Steam Deck, MacBooks), 4:3 and
## ultrawide. For each size: the title screen (main menu, settings, credits),
## the game's HUD, game menu, settings, Controls page (every tab), the quit
## box and a dialogue page with code. Sizes larger than this screen are
## shrunk by the system; the test says so and checks the size it got.
## Run:  godot --path . --always-on-top res://tests/resolutions.tscn

const SIZES := [
	Vector2i(1280, 720), Vector2i(1366, 768), Vector2i(1600, 900),
	Vector2i(1920, 1080), Vector2i(2560, 1440), Vector2i(3840, 2160),
	Vector2i(1280, 800), Vector2i(1920, 1200), Vector2i(2560, 1600),
	Vector2i(1024, 768), Vector2i(2560, 1080), Vector2i(960, 540),
]

const FOLDER := "user://test_saves_resolutions/"
var settings_backup := ""


func _ready() -> void:
	setup_screens("screenshots/resolutions")
	use_text_size_from_env()
	settings_backup = FileAccess.get_file_as_string("user://settings.cfg")
	# Its own save folder, so the title screen never shows a real save.
	DirAccess.make_dir_recursive_absolute(FOLDER)
	Game.save_folder = FOLDER
	_run.call_deferred()


func _run() -> void:
	await wait(0.3)
	for wanted in SIZES:
		DisplayServer.window_set_size(wanted)
		await wait(0.4)
		var got := DisplayServer.window_get_size()
		var label := "%dx%d" % [wanted.x, wanted.y]
		if got != wanted:
			label += " (screen too small: got %dx%d)" % [got.x, got.y]
		await _check_title(label, "%dx%d" % [wanted.x, wanted.y])
		await _check_game(label, "%dx%d" % [wanted.x, wanted.y])
	await _check_maximized()
	DisplayServer.window_set_size(Vector2i(1280, 720))
	Game.delete_save(0)
	finish()


## Maximized, the game fills the window (fractional scale), and the title
## screen still fits; back in a normal window, whole-number scaling returns.
func _check_maximized() -> void:
	DisplayServer.window_set_size(Vector2i(1280, 720))
	await wait(0.3)
	get_window().mode = Window.MODE_MAXIMIZED
	await wait(1.5)
	var size := Vector2(get_window().size)
	var scale := get_viewport().get_final_transform().get_scale().x
	var filled := maxf(320.0 * scale / size.x, 180.0 * scale / size.y)
	check("maximized: the game fills the window", get_window().content_scale_stretch == Window.CONTENT_SCALE_STRETCH_FRACTIONAL and filled > 0.99, [size, scale])
	await _check_title("maximized", "maximized")
	get_window().mode = Window.MODE_WINDOWED
	await wait(1.5)
	check("windowed again: whole-number scale", get_window().content_scale_stretch == Window.CONTENT_SCALE_STRETCH_INTEGER)


## True if every visible Control under `root` is fully on screen.
func all_inside(root: Node) -> bool:
	var rect := Rect2(Vector2.ZERO, get_viewport().get_visible_rect().size).grow(0.5)
	for node in root.find_children("*", "Control", true, false):
		if node.is_visible_in_tree() and not rect.encloses(node.get_global_rect()):
			print("  off screen: ", node.get_path(), " ", node.get_global_rect(), " in ", rect)
			return false
	return true


func _check_title(label: String, shot: String) -> void:
	var title = load("res://scenes/title.tscn").instantiate()
	title.change_scene = false
	add_child(title)
	await wait(0.3)
	for page in ["main", "settings", "credits"]:
		title._show(page)
		await wait(0.15)
		check("%s: title %s fits" % [label, page], all_inside(title))
	title._show("main")
	await wait(0.1)
	await snap("title_" + shot)
	title.queue_free()
	await wait(0.1)


func _check_game(label: String, shot: String) -> void:
	Game.delete_save(0)
	Game.new_game(0, "Tester")
	Game.mark_done("computer")
	Game.mark_done(Stage1.TEST_ID)
	for id in Stage1.OPTIONALS:
		Game.mark_done(id)
	var main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await wait(0.4)
	check("%s: HUD fits" % label, all_inside(main._title_label.get_parent()))
	check("%s: HUD clear of the Menu button" % label,
		not main._progress_label.get_global_rect().intersects(main._menu_button.get_global_rect()))
	await snap("game_" + shot)

	main._toggle_menu(true)
	await wait(0.15)
	check("%s: game menu fits" % label, all_inside(main._menu))
	main._show_menu_settings(true)
	await wait(0.15)
	check("%s: game settings fit" % label, all_inside(main._menu))

	var page := ControlsPage.open(main._resume_button)
	await wait(0.2)
	for kind in Controls.KINDS:
		page.show_kind(kind)
		await wait(0.15)
		check("%s: Controls %s tab fits" % [label, kind], all_inside(page))
	await snap("controls_" + shot)
	page.close()
	await wait(0.15)
	main._toggle_menu(false)
	await wait(0.1)

	main.quit_box.quit_game = func(): pass
	main.quit_box.open()
	await wait(0.15)
	check("%s: quit box fits" % label, all_inside(main.quit_box))
	main.quit_box.close()

	var dialogue = main.get_node("Dialogue")
	dialogue.begin("Tester")
	dialogue._show_page("A list keeps several values in order. You can add to it, read any item by its position, and loop over all of them.",
		"scores = [3, 7, 10]\nscores.append(12)\nfor s in scores:\n    print(s * 2)")
	await wait(0.3)
	check("%s: dialogue page with code fits" % label, dialogue_fits(dialogue))
	await snap("dialogue_" + shot)
	dialogue.end()
	main.queue_free()
	await wait(0.2)


func _exit_tree() -> void:
	if settings_backup != "":
		var file := FileAccess.open("user://settings.cfg", FileAccess.WRITE)
		file.store_string(settings_backup)
