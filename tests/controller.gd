extends "res://tests/helpers.gd"
## Plays with controller events: walking with the stick and D-pad, talking and
## continuing with A, the game menu with Menu/Options and B, sound with
## View/Share, the button hints, and the controls page with its four tabs
## (screenshots in user://screenshots/controller). Also checks which
## controller names count as Xbox, PS4 and PS5.
## Run:  godot --path . --always-on-top res://tests/controller.tscn

var main: Node
var dialogue
var player
var level


func _ready() -> void:
	setup_screens("screenshots/controller")
	use_text_size_from_env()
	Game.delete_save(0)
	Game.new_game(0, "Tester")
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	dialogue = main.get_node("Dialogue")
	player = main.get_node("Level/Player")
	level = main.get_node("Level")
	_run.call_deferred()


func pad(button: JoyButton, pressed: bool, device := 0) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = pressed
	event.device = device
	Input.parse_input_event(event)


func pad_tap_on(device: int, button: JoyButton) -> void:
	pad(button, true, device)
	await wait(0.05)
	pad(button, false, device)
	await wait(0.2)


func pad_tap(button: JoyButton) -> void:
	pad(button, true)
	await wait(0.05)
	pad(button, false)
	await wait(0.2)


func stick(axis: JoyAxis, value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	event.device = 0
	Input.parse_input_event(event)


func _run() -> void:
	await wait(0.4)
	for pair in [["Xbox Series X Controller", "xbox"], ["XInput Gamepad", "xbox"],
			["PS4 Controller", "ps4"], ["Sony DualShock 4", "ps4"],
			["PS5 Controller", "ps5"], ["DualSense Wireless Controller", "ps5"],
			["Nintendo Switch Pro Controller", "switch"], ["Switch Pro Controller", "switch"],
			["Joy-Con (L/R)", "switch"], ["Nintendo Switch 2 Pro Controller", "switch2"],
			["Switch 2 Pro Controller", "switch2"]]:
		check("'%s' is %s" % pair, Controls.kind_of_name(pair[0]) == pair[1], Controls.kind_of_name(pair[0]))

	# Keyboard hints first.
	await tap(KEY_RIGHT)
	check("keyboard hint on Menu", main._menu_button.text == "Menu (Esc)" and main._menu_button.icon == null, main._menu_button.text)

	# Walk with the stick and the D-pad.
	player.global_position = level.cell_to_feet(Vector2i(20, 11))
	await wait(0.2)
	var start: Vector2 = player.global_position
	stick(JOY_AXIS_LEFT_X, 1.0)
	await wait(0.4)
	stick(JOY_AXIS_LEFT_X, 0.0)
	await wait(0.1)
	check("left stick walks right", player.global_position.x > start.x + 8, player.global_position - start)
	check("using a controller now", Controls.last_kind == "xbox", Controls.last_kind)
	check("controller hint on Menu", main._menu_button.text == "Menu" and main._menu_button.icon != null, main._menu_button.text)
	await wait(0.2)
	var menu_rect: Rect2 = main._menu_button.get_global_rect()
	check("Menu button shows with a controller", main._menu_button.is_visible_in_tree()
		and menu_rect.size.x > 10 and menu_rect.size.y > 5
		and get_viewport().get_visible_rect().encloses(menu_rect), menu_rect)
	await snap("01b_menu_button_controller")
	start = player.global_position
	pad(JOY_BUTTON_DPAD_LEFT, true)
	await wait(0.4)
	pad(JOY_BUTTON_DPAD_LEFT, false)
	await wait(0.1)
	check("D-pad walks left", player.global_position.x < start.x - 8, player.global_position - start)
	stick(JOY_AXIS_LEFT_X, 0.2)
	await wait(0.3)
	check("small stick drift doesn't walk", player.velocity.length() == 0.0, player.velocity)
	stick(JOY_AXIS_LEFT_X, 0.0)

	# Talk with A, and continue with A.
	var ram = level.things["ram"]
	player.global_position = level.cell_to_feet(Vector2i(ram.position / 16.0) + Vector2i(0, 1))
	await wait(0.3)
	check("talk hint shows the A icon", main._talk_button.visible and main._talk_button.text == "Talk" and main._talk_button.icon != null, main._talk_button.text)
	await snap("01_hud_controller")
	await pad_tap(JOY_BUTTON_A)
	check("A talks", dialogue.is_open())
	await wait(0.1)
	check("Continue shows the A icon", dialogue._continue_button.text == "Continue" and dialogue._continue_button.icon == Controls.icon("xbox", "a"), dialogue._continue_button.text)
	var first_page: String = dialogue._text.text
	await pad_tap(JOY_BUTTON_A)
	check("A continues", dialogue._text.text != first_page, dialogue._text.text)
	var n := 0
	var checked_answer_icons := false
	while dialogue.is_open() and n < 40:
		n += 1
		if dialogue._choices.visible:
			if not checked_answer_icons:
				checked_answer_icons = true
				await wait(0.1)
				check("the selected answer shows the A icon, the others none", _answer_icons_follow_focus(), _answer_texts())
				await snap("01c_answers_controller")
			# Move to the right answer with the D-pad, then press A.
			var want: String = dialogue.current_question["correct"]
			var m := 0
			while (get_viewport().gui_get_focus_owner() as Button).text.find(want) < 0 and m < 4:
				m += 1
				await pad_tap(JOY_BUTTON_DPAD_RIGHT if not dialogue._choices.vertical else JOY_BUTTON_DPAD_DOWN)
				check("the A icon moves with the selection", _answer_icons_follow_focus(), _answer_texts())
		await pad_tap(JOY_BUTTON_A)
	check("finished Ram's lesson with only the controller", Game.is_done("computer"), n)

	# Game menu with Menu/Options, close with B.
	await pad_tap(JOY_BUTTON_START)
	check("Menu button opens the game menu", main._menu.visible)
	await pad_tap(JOY_BUTTON_B)
	check("B closes the game menu", not main._menu.visible)

	# Sound with View/Share.
	var muted: bool = Audio.muted
	await pad_tap(JOY_BUTTON_BACK)
	check("View/Share toggles sound", Audio.muted != muted)
	await pad_tap(JOY_BUTTON_BACK)
	check("and back again", Audio.muted == muted)

	# The controls page, from Settings in the game menu.
	await pad_tap(JOY_BUTTON_START)
	main._show_menu_settings(true)
	await wait(0.2)
	var controls_button: Button = main._menu_settings.find_child("Controls", true, false)
	check("Settings has a Controls button", controls_button != null)
	controls_button.grab_focus()
	await pad_tap(JOY_BUTTON_A)
	await wait(0.2)
	var page = _find_page()
	check("A opens the controls page", page != null)
	if page:
		check("opens on the controller in use", page._kind == "xbox", page._kind)
		for kind in Controls.KINDS:
			page.show_kind(kind)
			await wait(0.15)
			check(kind + " page fits", _page_fits(page))
			await snap("02_controls_" + kind)
		# D-pad moves between tabs and A picks one.
		page._tabs[0].grab_focus()
		await pad_tap(JOY_BUTTON_DPAD_RIGHT)
		await pad_tap(JOY_BUTTON_A)
		check("D-pad and A pick the Xbox tab", page._kind == "xbox", page._kind)
		await pad_tap(JOY_BUTTON_DPAD_LEFT)
		await pad_tap(JOY_BUTTON_DPAD_LEFT)
		check("focus wraps around the tabs", get_viewport().gui_get_focus_owner() == page._tabs[page._tabs.size() - 1])
		check("moving onto a tab shows its page", page._kind == Controls.KINDS[page._tabs.size() - 1], page._kind)
		await pad_tap(JOY_BUTTON_DPAD_DOWN)
		check("down goes to Back", get_viewport().gui_get_focus_owner() == page._back)
		await pad_tap(JOY_BUTTON_B)
		await wait(0.1)
		check("B closes the controls page", _find_page() == null)
		check("game menu still open behind it", main._menu.visible and main._menu_settings.visible)
		check("focus back on Controls", get_viewport().gui_get_focus_owner() == controls_button)
	await pad_tap(JOY_BUTTON_B)
	await pad_tap(JOY_BUTTON_B)
	check("B backs out of settings and the menu", not main._menu.visible)

	# A touchpad press clicks, but the hints stay on the controller.
	main._toggle_menu(true)
	await wait(0.2)
	var press := InputEventJoypadButton.new()
	press.button_index = JOY_BUTTON_TOUCHPAD
	press.pressed = true
	press.device = 0
	Input.parse_input_event(press)
	await wait(0.05)
	var release := press.duplicate()
	release.pressed = false
	Input.parse_input_event(release)
	await wait(0.3)
	check("touchpad click keeps controller hints", Controls.last_kind == "xbox", Controls.last_kind)
	check("pointer hidden while the controller is used", Input.mouse_mode == Input.MOUSE_MODE_HIDDEN)
	main._toggle_menu(false)
	await wait(0.4)

	# Moving the mouse brings the pointer back.
	var motion := InputEventMouseMotion.new()
	motion.device = Controls.TEST_DEVICE
	motion.position = Vector2(100, 100)
	motion.relative = Vector2(12, 0)
	Input.parse_input_event(motion)
	await wait(0.1)
	check("mouse movement shows the pointer", Input.mouse_mode == Input.MOUSE_MODE_VISIBLE and Controls.last_kind == "keyboard", Controls.last_kind)
	await pad_tap(JOY_BUTTON_X)
	check("controller hides it again", Input.mouse_mode == Input.MOUSE_MODE_HIDDEN)

	# A Switch Pro Controller (pretend device 5) next to the Xbox pad (0):
	# on the Switch, A (the right button) confirms and B (the bottom) goes
	# back; the Xbox pad keeps A (bottom) to confirm.
	Controls.kind_overrides = {0: "xbox", 5: "switch"}
	Controls.bind_face_buttons()
	main._toggle_menu(true)
	await wait(0.2)
	await pad_tap_on(5, JOY_BUTTON_B)
	check("Switch: right button (A) picks Resume", not main._menu.visible)
	check("Switch hints in use", Controls.last_kind == "switch" and main._menu_button.icon == Controls.icon("switch", "start"), Controls.last_kind)
	main._toggle_menu(true)
	await wait(0.2)
	await pad_tap_on(5, JOY_BUTTON_A)
	check("Switch: bottom button (B) closes the menu", not main._menu.visible)
	main._toggle_menu(true)
	await wait(0.2)
	await pad_tap_on(0, JOY_BUTTON_A)
	check("Xbox pad alongside: its A still picks Resume", not main._menu.visible and Controls.last_kind == "xbox", Controls.last_kind)
	Controls.kind_overrides = {5: "switch2"}
	Controls.bind_face_buttons()
	main._toggle_menu(true)
	await wait(0.2)
	await pad_tap_on(5, JOY_BUTTON_B)
	check("Switch 2 Pro: right button (A) picks Resume", not main._menu.visible and Controls.last_kind == "switch2", Controls.last_kind)
	check("Switch 2 Pro menu icon is +", main._menu_button.icon == Controls.icon("switch2", "start"))
	await snap("04_switch2_hints")
	Controls.kind_overrides = {}
	Controls.bind_face_buttons()

	# Dialogue hints for each way of playing, on one question.
	await _check_dialogue_hints()

	# Back to the keyboard.
	await tap(KEY_LEFT)
	check("keyboard hint again", main._menu_button.text == "Menu (Esc)", main._menu_button.text)
	check("keyboard shows the pointer", Input.mouse_mode == Input.MOUSE_MODE_VISIBLE)
	Game.delete_save(0)
	finish()


## The A icon is on the focused answer only.
func _answer_icons_follow_focus() -> bool:
	var focused := get_viewport().gui_get_focus_owner()
	var pad_icon := Controls.icon(Controls.last_kind, "a")
	for button in dialogue._choices.get_children():
		if (button == focused) != (button.icon == pad_icon and pad_icon != null):
			return false
		if button.text.begins_with("1  ") or button.text.begins_with("2  "):
			return false
	return true


func _answer_texts() -> Array:
	return dialogue._choices.get_children().map(func(b): return [b.text, b.icon != null])


func _check_dialogue_hints() -> void:
	dialogue.begin("Tester")
	dialogue.quiz({"question": "Pick one.", "choices": ["alpha", "beta"], "correct": "alpha", "hint": "", "plain": true})
	await wait(0.3)
	# Keys: numbers on the answers, no icons; Continue names its key.
	await tap(KEY_SHIFT)
	await wait(0.1)
	var all_numbered := true
	var no_icons := true
	for i in dialogue._choices.get_child_count():
		var b: Button = dialogue._choices.get_child(i)
		all_numbered = all_numbered and b.text.begins_with("%d  " % (i + 1))
		no_icons = no_icons and b.icon == null
	check("keys: answers numbered, no icons", all_numbered and no_icons, _answer_texts())
	check("keys: Continue (Enter)", dialogue._continue_button.text == "Continue (Enter)" and dialogue._continue_button.icon == null, dialogue._continue_button.text)
	await snap("01d_answers_keys")
	# Mouse: a mouse icon on every answer and on Continue, no numbers.
	var motion := InputEventMouseMotion.new()
	motion.device = Controls.TEST_DEVICE
	motion.position = Vector2(100, 100)
	motion.relative = Vector2(12, 0)
	Input.parse_input_event(motion)
	await wait(0.2)
	var all_mouse := true
	for b in dialogue._choices.get_children():
		all_mouse = all_mouse and b.icon == dialogue.MOUSE_ICON and not b.text.begins_with("1  ")
	check("mouse: a mouse icon on every answer", Controls.using_mouse and all_mouse, _answer_texts())
	check("mouse: Continue has the mouse icon", dialogue._continue_button.icon == dialogue.MOUSE_ICON and dialogue._continue_button.text == "Continue")
	await snap("01e_answers_mouse")
	# Controller: back to the A icon on the selected answer.
	await pad_tap(JOY_BUTTON_DPAD_DOWN if dialogue._choices.vertical else JOY_BUTTON_DPAD_RIGHT)
	await wait(0.1)
	check("controller again: A icon on the selected answer", _answer_icons_follow_focus(), _answer_texts())
	# Answer and close.
	var n := 0
	while dialogue.is_open() and n < 10:
		n += 1
		if dialogue._choices.visible and dialogue._choices.get_child_count() > 0:
			(dialogue._choices.get_child(0) as Button).pressed.emit()
		else:
			dialogue._continue_button.pressed.emit()
		await wait(0.2)
		if not dialogue._choices.visible and not dialogue._continue_button.visible:
			break
	dialogue.end()
	await wait(0.2)


func _find_page():
	for child in get_children():
		if child is ControlsPage and not child.is_queued_for_deletion():
			return child
	return null


## Every row and the Back button are inside the screen.
func _page_fits(page) -> bool:
	var screen := get_viewport().get_visible_rect()
	for row in page._rows.get_children():
		var r: Rect2 = row.get_global_rect()
		if not screen.encloses(r):
			overflows.append("controls row: " + str(r))
			return false
	var b: Rect2 = page._back.get_global_rect()
	if b.end.y > screen.end.y - 4 or page._rows.get_global_rect().end.y > b.position.y:
		overflows.append("controls back: " + str(b))
		return false
	return true
