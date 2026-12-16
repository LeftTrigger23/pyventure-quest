extends "res://tests/helpers.gd"
## Checks the title menu, save slots and the in-game menu: New game with a
## name, Continue, Load game (name, stage, last played), the overwrite
## warning, Settings (autosave), manual Save with autosave off, and moving a
## v0.1 save into slot 1. Uses its own save folder; real saves are untouched.
## Run:  godot --path . --always-on-top res://tests/menus.tscn

const FOLDER := "user://test_saves/"
var title
var started_new = null
var was_autosave: bool
var was_text_size: int
var was_volumes: Array
## The player's settings file, put back when the test ends, even if it
## quits early.
var settings_backup := ""


func _ready() -> void:
	setup_screens("screenshots/menus")
	use_text_size_from_env()
	settings_backup = FileAccess.get_file_as_string("user://settings.cfg")
	was_autosave = Game.autosave
	# The test expects the default: autosave on.
	Game.set_autosave(true)
	was_text_size = Game.text_size
	was_volumes = [Audio.music_volume, Audio.sfx_volume]
	DirAccess.make_dir_recursive_absolute(FOLDER)
	Game.save_folder = FOLDER
	for n in range(0, Game.SLOTS + 1):
		Game.delete_save(n)
	_run.call_deferred()


func open_title() -> void:
	if title:
		title.queue_free()
		await wait(0.1)
	title = load("res://scenes/title.tscn").instantiate()
	title.change_scene = false
	title.started.connect(func(is_new): started_new = is_new)
	add_child(title)
	await wait(0.3)


func _run() -> void:
	# Fresh: no saves.
	await open_title()
	check("no Continue without saves", not title._continue_button.visible)
	check("Load disabled without saves", title._load_button.disabled)
	await snap("01_title_empty")

	# Credits: everything on screen, including Back.
	title._show("credits")
	await wait(0.2)
	await snap("01b_credits")
	await check_page_fits("credits", "credits")
	title._show("main")

	# New game in slot 2 with a name.
	await click(title._pages["main"].get_child(1))
	check("slot page shows 3 empty slots", title._slot_list.get_child_count() == 3 and title._slot_list.get_child(0).text.ends_with("Empty"))
	await click(title._slot_list.get_child(1))
	check("name page shown", title._pages["name"].visible)
	title._name_edit.text = "Ada Tester"
	await tap(KEY_ENTER)
	check("new game started", started_new == true)
	check("slot 2 used with the name", Game.slot == 2 and Game.player_name == "Ada Tester" and Game.has_save(2), [Game.slot, Game.player_name])

	# Long and blank names.
	Game.new_game(3, "   ")
	check("blank name becomes Player", Game.player_name == "Player")
	Game.new_game(3, "ABCDEFGHIJKLMNOPQRST")
	check("long name is cut to 12", Game.player_name.length() == Game.NAME_MAX)
	Game.delete_save(3)

	# Continue and Load game.
	Game.load_game(2)
	Game.mark_done("computer")
	await open_title()
	await check_page_fits("main menu with Continue and Quit", "main")
	check("Continue shows the name", title._continue_button.visible and title._continue_button.text.contains("Ada Tester"), title._continue_button.text)
	await click(title._load_button)
	var text: String = title._slot_list.get_child(1).text
	check("slot shows name, stage and date", text.contains("Ada Tester") and text.contains("Stage 1 · The Archive") and text.contains("Last played") and text.contains(str(Time.get_datetime_dict_from_system()["year"])), text)
	check("empty slots can't be loaded", title._slot_list.get_child(0).disabled)
	await check_page_fits("load menu", "slots")
	await snap("02_load_menu")
	started_new = null
	await click(title._slot_list.get_child(1))
	check("loading slot 2 starts the game", started_new == false and Game.is_done("computer"))

	# Overwrite warning.
	await open_title()
	await click(title._pages["main"].get_child(1))
	await click(title._slot_list.get_child(1))
	check("overwrite warning", title._name_note.text.contains("Ada Tester"), title._name_note.text)
	await check_page_fits("name page", "name")
	await snap("03_overwrite")

	# Settings: autosave toggle is saved.
	await tap(KEY_ESCAPE)
	check("Esc on the name page goes back to the slots", title._pages["slots"].visible)
	await tap(KEY_ESCAPE)
	check("Esc on the slots goes back to the menu", title._pages["main"].visible)
	await click(title._pages["main"].get_child(3))
	check("Settings page shown", title._pages["settings"].visible)
	var toggle: Button = find_button(title._pages["settings"], "Autosave")
	var before: bool = Game.autosave
	await click(toggle)
	var config := ConfigFile.new()
	config.load(Game.SETTINGS_PATH)
	check("autosave toggled and stored", Game.autosave != before and config.get_value("game", "autosave") == Game.autosave)
	await snap("04_settings")

	# Text size cycles and is stored.
	var size_button: Button = find_button(title._pages["settings"], "Text size")
	var size_before: int = Game.text_size
	await click(size_button)
	config.load(Game.SETTINGS_PATH)
	check("text size changes and is stored", Game.text_size == (size_before + 1) % 3 and config.get_value("display", "text_size") == Game.text_size and size_button.text.ends_with(Game.TEXT_SIZES[Game.text_size]), size_button.text)

	# Volume sliders: change with the arrow keys, stored, applied.
	var music_slider: HSlider = title._pages["settings"].find_child("Music", true, false).get_child(1)
	music_slider.value = 100
	Audio.set_music_volume(100)
	music_slider.grab_focus()
	await tap(KEY_LEFT)
	await tap(KEY_LEFT)
	config.load(Game.SETTINGS_PATH)
	check("music slider lowers volume", Audio.music_volume == 80 and config.get_value("audio", "music_volume") == 80, Audio.music_volume)
	check("music volume applied", is_equal_approx(Audio._music_player.volume_db, Audio.MUSIC_DB + linear_to_db(0.8)), Audio._music_player.volume_db)
	Audio.set_sfx_volume(0)
	check("effects at 0% are silent", Audio._sfx_players[0].volume_db <= -80.0)
	check("settings page fits", Rect2(Vector2.ZERO, get_viewport().get_visible_rect().size).encloses(title._pages["settings"].get_global_rect()))
	title.queue_free()

	# In game with autosave off: progress waits for Save.
	Game.set_autosave(false)
	Game.load_game(2)
	var main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await wait(0.4)
	Game.mark_done("program")
	check("autosave off: not written yet", not FileAccess.get_file_as_string(Game.slot_path(2)).contains("program") and Game.unsaved)
	await tap(KEY_ESCAPE)
	check("Esc opens the game menu", main._menu.visible)
	check("Exit without saving offered", main._exit_unsaved_button.visible)
	await snap("05_game_menu")
	var save_button: Button = main._resume_button.get_parent().get_child(2)
	await click(save_button)
	check("Save writes the file", FileAccess.get_file_as_string(Game.slot_path(2)).contains("program") and not Game.unsaved)
	check("Saved! shown", main._menu_note.text == "Saved!")
	await click(find_button(main._menu_main, "Settings"))
	check("game menu Settings page", main._menu_settings.visible and not main._menu_main.visible)
	check("game menu settings fit", Rect2(Vector2.ZERO, get_viewport().get_visible_rect().size).encloses(main._menu_settings.get_global_rect()))
	await snap("06_game_settings")
	await tap(KEY_ESCAPE)
	check("Esc goes back to the game menu", main._menu_main.visible and main._menu.visible)
	await tap(KEY_ESCAPE)
	check("Esc closes the menu", not main._menu.visible and main.player.can_move)

	# Closing the window (X or Cmd+Q) with autosave off and unsaved progress.
	# This goes the real way: a close request to every node, which Audio
	# passes to the current scene.
	Game.mark_done("history")
	check("unsaved progress pending", Game.unsaved and not Game.autosave)
	var scene_before := get_tree().current_scene
	main.reparent(get_tree().root)
	get_tree().current_scene = main
	var quits := [0]
	main.quit_box.quit_game = func(): quits[0] += 1
	get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
	await wait(0.2)
	check("first close shows the quit box and pauses", main.quit_box.visible and get_tree().paused and quits[0] == 0)
	var box_panel: Control = main.quit_box.find_child("SaveQuit", true, false).get_parent().get_parent()
	check("quit box fits on screen", Rect2(Vector2.ZERO, get_viewport().get_visible_rect().size).encloses(box_panel.get_global_rect()))
	await snap("07_quit_box")
	await tap(KEY_ESCAPE)
	check("Esc keeps playing", not main.quit_box.visible and not get_tree().paused and quits[0] == 0)

	# Mid-conversation: still warns, above the dialogue box.
	main.dialogue.begin("Tester")
	get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
	await wait(0.2)
	check("close mid-conversation still warns", main.quit_box.visible and quits[0] == 0)
	check("quit box is above the dialogue", main.quit_box.layer > main.dialogue.layer)
	await snap("07b_quit_box_in_conversation")
	get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
	check("closing again quits", quits[0] == 1)
	main.quit_box.close()
	main.dialogue.end()

	# Save and quit saves first.
	Game.mark_done("variables")
	get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
	await wait(0.2)
	await click(main.quit_box.find_child("SaveQuit", true, false))
	check("Save and quit saves, then quits", quits[0] == 2 and not Game.unsaved and FileAccess.get_file_as_string(Game.slot_path(2)).contains("variables"))
	main.quit_box.close()
	main.reparent(self)
	get_tree().current_scene = scene_before

	# Autosave on: progress is written at once.
	Game.set_autosave(true)
	Game.mark_done("python")
	check("autosave on: written at once", FileAccess.get_file_as_string(Game.slot_path(2)).contains("python"))
	main.queue_free()
	await wait(0.2)

	# A v0.1 save moves into slot 1.
	Game.delete_save(1)
	var old := FileAccess.open(FOLDER + "save.json", FileAccess.WRITE)
	old.store_string(JSON.stringify({"version": 1, "done": ["computer"], "level": "trail_station", "spawn": [5, 7]}))
	old.close()
	Game._move_old_save()
	var info: Dictionary = Game.slot_info(1)
	check("v0.1 save moved to slot 1", not info.is_empty() and info["name"] == "Player" and info["level"] == "trail_station", info)

	for n in range(0, Game.SLOTS + 1):
		Game.delete_save(n)
	Game.set_autosave(was_autosave)
	Game.set_text_size(was_text_size)
	Audio.set_music_volume(was_volumes[0])
	Audio.set_sfx_volume(was_volumes[1])
	finish()


## Every button and label on a title page, and the title itself, is fully on
## screen, at the default size and at a wide phone size.
func check_page_fits(what: String, page: String) -> void:
	for size in [Vector2i(1280, 720), Vector2i(2400, 1080)]:
		DisplayServer.window_set_size(size)
		await wait(0.3)
		var rect := Rect2(Vector2.ZERO, get_viewport().get_visible_rect().size).grow(0.5)
		var ok := rect.encloses(title._header.get_global_rect())
		for node in title._pages[page].find_children("*", "Control", true, false):
			if node.is_visible_in_tree() and not rect.encloses(node.get_global_rect()):
				ok = false
		check("%s fits at %dx%d" % [what, size.x, size.y], ok)
		await snap("fit_%s_%d" % [page, size.x])
	DisplayServer.window_set_size(Vector2i(1280, 720))
	await wait(0.2)


func find_button(root: Node, prefix: String) -> Button:
	for node in root.find_children("*", "Button", true, false):
		if node.text.begins_with(prefix):
			return node
	return null


func _exit_tree() -> void:
	if settings_backup != "":
		var file := FileAccess.open("user://settings.cfg", FileAccess.WRITE)
		file.store_string(settings_backup)
