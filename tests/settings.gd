extends "res://tests/helpers.gd"
## Checks the settings added for accessibility: text speed, high contrast, the
## OpenDyslexic font, changing keys (with swaps, refused keys, cancel and
## reset), the PlayStation touchpad click, and that both settings pages fit
## on screen in every look. The player's own settings file is put back after.
## Screenshots in user://screenshots/settings.
## Run:  godot --path . --always-on-top res://tests/settings.tscn

var main: Node
var dialogue
var player
var level
var saved_settings := ""
var had_settings := false


func _ready() -> void:
	setup_screens("screenshots/settings")
	had_settings = FileAccess.file_exists(Game.SETTINGS_PATH)
	if had_settings:
		saved_settings = FileAccess.get_file_as_string(Game.SETTINGS_PATH)
	Game.delete_save(0)
	Game.new_game(0, "Tester")
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	dialogue = main.get_node("Dialogue")
	player = main.get_node("Level/Player")
	level = main.get_node("Level")
	_run.call_deferred()


func _run() -> void:
	await wait(0.4)
	var before := [Game.text_speed, Game.font_choice, Game.high_contrast, Controls.keys.duplicate(), Game.text_size]

	# Text speed: the first press shows the whole page, the next one goes on.
	Game.set_display("text_speed", 2)
	await stand_by("ram")
	await tap(KEY_E)
	await wait(0.1)
	check("slow text starts part-way", dialogue._text.visible_ratio < 1.0, dialogue._text.visible_ratio)
	var page: String = dialogue._text.text
	await tap(KEY_ENTER)
	check("first press shows all the text", dialogue._text.visible_ratio == 1.0 and dialogue._text.text == page)
	await tap(KEY_ENTER)
	check("second press goes on", dialogue._text.text != page, dialogue._text.text)
	var waited := 0
	while dialogue.is_revealing() and waited < 100:
		waited += 1
		await wait(0.1)
	check("text finishes by itself", dialogue._text.visible_ratio == 1.0 and not dialogue.is_revealing())
	await run_conversation(dialogue)
	Game.set_display("text_speed", 0)

	# High contrast and the font restyle everything, live.
	Game.set_display("high_contrast", true)
	await stand_by("ram")
	await tap(KEY_E)
	await wait(0.2)
	var panel_style: StyleBoxFlat = dialogue._panel.get_theme_stylebox("panel")
	check("high contrast: black dialogue box", panel_style.bg_color == Color.BLACK)
	check("high contrast: window theme has outlined text", ThemeDB.get_project_theme().get_constant("outline_size", "Label") == 3)
	await snap("01_dialogue_contrast")
	Game.set_display("font", 1)
	await wait(0.2)
	var theme_font = ThemeDB.get_project_theme().default_font
	check("OpenDyslexic font in use", theme_font is FontVariation and theme_font.base_font.resource_path.ends_with("OpenDyslexic-Regular.otf"))
	await snap("02_dialogue_contrast_dyslexic")
	await run_conversation(dialogue)

	# Settings pages fit, in every combination of font, contrast and text size.
	for size in Game.TEXT_SIZES.size():
		Game.text_size = size
		Game.text_size_changed.emit()
		for font in [0, 1]:
			for hc in [false, true]:
				Game.font_choice = font
				Game.high_contrast = hc
				Look.apply(get_tree().root)
				Game.display_changed.emit()
				main._toggle_menu(true)
				main._show_menu_settings(true)
				await wait(0.15)
				var label := "size %d font %d contrast %s" % [size, font, hc]
				check("game menu settings fit: " + label, _fits(main._menu_settings))
				if size == 0 or size == 2:
					await snap("03_menu_settings_%d_%d_%s" % [size, font, hc])
				main._toggle_menu(false)
				await wait(0.05)
	Game.text_size = before[4]
	Game.text_size_changed.emit()
	Game.set_display("font", 0)
	Game.set_display("high_contrast", false)

	# M updates the Sound button while the settings are open.
	main._toggle_menu(true)
	main._show_menu_settings(true)
	await wait(0.1)
	var sound: Button = main._menu_settings.find_child("Sound", true, false)
	var label_before := sound.text
	await tap(KEY_M)
	check("M updates the Sound setting", sound.text != label_before, sound.text)
	await tap(KEY_M)

	# Changing keys on the controls page.
	var controls_button: Button = main._menu_settings.find_child("Controls", true, false)
	controls_button.grab_focus()
	await tap(KEY_ENTER)
	await wait(0.2)
	var cp = _find_page()
	check("controls page open", cp != null)
	cp.show_kind("keyboard")
	await wait(0.1)
	check("keyboard tab fits", _fits(cp._rows) and _fits(cp._back))
	await snap("04_controls_keys")
	(cp._rows.find_child("interact", true, false) as Button).pressed.emit()
	await wait(0.05)
	check("asks for a key", cp._waiting == "interact")
	await tap(KEY_Q)
	check("Talk is now Q", Controls.keys["interact"] == KEY_Q and _action_has_key("interact", KEY_Q) and not _action_has_key("interact", KEY_E))
	check("Space and Enter still talk", _action_has_key("interact", KEY_SPACE) and _action_has_key("interact", KEY_ENTER))
	var config := ConfigFile.new()
	config.load(Game.SETTINGS_PATH)
	check("new key saved", int(config.get_value("keys", "interact", 0)) == KEY_Q)
	(cp._rows.find_child("move_up", true, false) as Button).pressed.emit()
	await tap(KEY_Q)
	check("taking a used key swaps them", Controls.keys["move_up"] == KEY_Q and Controls.keys["interact"] == KEY_W, Controls.keys)
	(cp._rows.find_child("mute", true, false) as Button).pressed.emit()
	await tap(KEY_SPACE)
	check("Space is refused", Controls.keys["mute"] == KEY_M and cp._message.text.contains("always"), cp._message.text)
	(cp._rows.find_child("interact", true, false) as Button).pressed.emit()
	await tap(KEY_ESCAPE)
	check("Esc is only for the game menu", Controls.keys["interact"] == KEY_W and _find_page() != null, Controls.keys)
	(cp._rows.find_child("mute", true, false) as Button).pressed.emit()
	await tap(KEY_BACKSPACE)
	check("Backspace cancels", Controls.keys["mute"] == KEY_M and cp._waiting == "")
	check("page still open after keys", _find_page() != null)
	await snap("05_controls_keys_changed")
	cp._reset.pressed.emit()
	await wait(0.1)
	check("Reset keys", Controls.keys == Controls.DEFAULT_KEYS)
	await tap(KEY_ESCAPE)
	await wait(0.1)
	check("Esc closes the page", _find_page() == null)
	main._toggle_menu(false)
	await wait(0.1)

	# Touchpad press clicks where the pointer is: open the menu, point at Resume.
	main._toggle_menu(true)
	await wait(0.2)
	var resume: Button = main._resume_button
	var centre := resume.get_global_rect().get_center()
	var target := get_viewport().get_screen_transform() * resume.get_global_rect()
	# Moving the pointer can take a moment to land (seen on Windows at 150%
	# scaling), so wait until the game sees it over Resume.
	var landed := false
	for attempt in 10:
		Input.warp_mouse(get_viewport().get_screen_transform() * centre)
		await wait(0.1)
		if target.has_point(Controls._pointer_in_window(get_window())):
			landed = true
			break
	check("pointer moved over Resume", landed, [Controls._pointer_in_window(get_window()), target])
	var press := InputEventJoypadButton.new()
	press.button_index = JOY_BUTTON_TOUCHPAD
	press.pressed = true
	Input.parse_input_event(press)
	await wait(0.05)
	var release := press.duplicate()
	release.pressed = false
	Input.parse_input_event(release)
	await wait(0.3)
	check("touchpad press clicks Resume", not main._menu.visible)

	# Window size: cycle the button, pick a size, full screen with F11.
	var before_window := Game.window_choice
	Game.window_changes_in_tests = true
	main._toggle_menu(true)
	main._show_menu_settings(true)
	await wait(0.2)
	var window_button: Button = main._menu_settings.find_child("Window", true, false)
	check("Window button shown", window_button != null and window_button.is_visible_in_tree())
	var choices := Game.window_choices()
	check("choices: fit screen, sizes, full screen", choices[0] == "auto" and choices[-1] == "fullscreen" and choices.has("1280x720"), choices)
	Game.set_window("auto")
	await wait(0.2)
	# Pressed directly: a real mouse moving over the window can split a
	# simulated click between two places.
	window_button.pressed.emit()
	await wait(0.4)
	check("Window button moves to the next choice", Game.window_choice == choices[1] and window_button.text == "Window: " + Game.window_label(choices[1]), window_button.text)
	Game.set_window("1600x900")
	await wait(0.4)
	check("1600x900 sets the window size", DisplayServer.window_get_size() == Vector2i(1600, 900), DisplayServer.window_get_size())
	check("the choice is saved", ConfigFile.new().load(Game.SETTINGS_PATH) == OK and FileAccess.get_file_as_string(Game.SETTINGS_PATH).contains("window=\"1600x900\""))
	await tap(KEY_F11)
	await wait(1.5)
	check("F11 goes full screen", get_window().mode == Window.MODE_FULLSCREEN and window_button.text == "Window: Full screen", [get_window().mode, window_button.text])
	await snap("09_fullscreen")
	check("menu fits in full screen", Rect2(Vector2.ZERO, get_viewport().get_visible_rect().size).grow(0.5).encloses(main._menu_settings.get_global_rect()))
	await tap(KEY_F11)
	await wait(1.5)
	check("F11 again goes back to 1600x900", get_window().mode == Window.MODE_WINDOWED and DisplayServer.window_get_size() == Vector2i(1600, 900), [get_window().mode, DisplayServer.window_get_size()])
	Game.set_window(before_window)
	Game.window_changes_in_tests = false
	DisplayServer.window_set_size(Vector2i(1280, 720))
	main._toggle_menu(false)
	await wait(0.3)

	# Put the player's own settings back.
	Game.text_speed = before[0]
	Game.font_choice = before[1]
	Game.high_contrast = before[2]
	Controls.keys = before[3]
	Controls.setup()
	Look.apply(get_tree().root)
	if had_settings:
		var f := FileAccess.open(Game.SETTINGS_PATH, FileAccess.WRITE)
		f.store_string(saved_settings)
		f.close()
	else:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Game.SETTINGS_PATH))
	Game.delete_save(0)
	finish()


func stand_by(id: String) -> void:
	var thing = level.things[id]
	player.global_position = level.cell_to_feet(Vector2i(thing.position / 16.0) + Vector2i(0, 1))
	await wait(0.25)


func _find_page():
	for child in get_children():
		if child is ControlsPage and not child.is_queued_for_deletion():
			return child
	return null


func _action_has_key(action: String, key: Key) -> bool:
	for event in InputMap.action_get_events(action):
		if event is InputEventKey and event.physical_keycode == key:
			return true
	return false


## Everything visible inside `root` is on screen, and no button text is cut off.
func _fits(root: Control) -> bool:
	var screen := get_viewport().get_visible_rect()
	for node in [root] + root.find_children("*", "Control", true, false):
		var c := node as Control
		if not c.is_visible_in_tree():
			continue
		if not screen.encloses(c.get_global_rect()):
			overflows.append("%s at %s" % [c.name, c.get_global_rect()])
			return false
		if c is Button and c.text != "":
			var font := c.get_theme_font("font")
			var width := font.get_string_size(c.text, HORIZONTAL_ALIGNMENT_LEFT, -1, c.get_theme_font_size("font_size")).x
			if width > c.size.x - 2:
				overflows.append("%s text cut off: %s" % [c.name, c.text])
				return false
	return true
