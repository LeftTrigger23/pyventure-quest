extends Node
## Shared helpers for the automated tests: key presses, touches, clicks,
## screenshots and PASS/FAIL checks. Keep the mouse off the test window.

var failures := 0
var shot_dir := ""
## Pages or questions that didn't fit on screen, found by run_conversation.
var overflows: Array[String] = []


## Use the text size from the PQ_TEXT_SIZE environment variable (0, 1 or 2),
## for this run only (not saved to settings).
func use_text_size_from_env() -> void:
	var value := OS.get_environment("PQ_TEXT_SIZE")
	if value != "":
		Game.text_size = clampi(int(value), 0, Game.TEXT_SIZES.size() - 1)
		Game.text_size_changed.emit()
		print("text size: ", Game.TEXT_SIZES[Game.text_size])
	# PQ_FONT=1 tries OpenDyslexic, PQ_CONTRAST=1 high contrast (not saved).
	if OS.get_environment("PQ_FONT") == "1":
		Game.font_choice = 1
		print("font: OpenDyslexic")
	if OS.get_environment("PQ_CONTRAST") == "1":
		Game.high_contrast = true
		print("high contrast")
	Look.apply(get_tree().root)
	Game.display_changed.emit()


## True if the dialogue box and every answer button are fully on screen and
## no answer text is cut off.
func dialogue_fits(dialogue) -> bool:
	var rect := Rect2(Vector2.ZERO, get_viewport().get_visible_rect().size).grow(0.5)
	if not rect.encloses(dialogue._panel.get_global_rect()):
		return false
	for b in dialogue._choices.get_children():
		if b.get_combined_minimum_size().x > b.size.x + 0.5:
			return false
	return true


func setup_screens(folder: String) -> void:
	Controls.ignore_real_mouse = true
	shot_dir = OS.get_user_data_dir() + "/" + folder
	DirAccess.make_dir_recursive_absolute(shot_dir)


func check(label: String, ok: bool, detail = "") -> void:
	if not ok:
		failures += 1
	print("%s  %s  %s" % ["PASS" if ok else "FAIL", label, str(detail)])


func finish() -> void:
	check("every page fits on screen", overflows.is_empty(), overflows)
	print("RESULT: %s (%d failures)" % ["PASS" if failures == 0 else "FAIL", failures])
	# Quit the way the game does, releasing audio first (no leak warnings).
	get_tree().paused = false
	Audio.quit_game(1 if failures > 0 else 0)


func key(code: int, pressed: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.pressed = pressed
	Input.parse_input_event(e)


func tap(code: int) -> void:
	key(code, true)
	await wait(0.05)
	key(code, false)
	await wait(0.2)


func hold(code: int, seconds: float) -> void:
	key(code, true)
	await wait(seconds)
	key(code, false)
	await wait(0.05)


func touch(pos: Vector2, pressed: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.position = pos
	e.pressed = pressed
	Input.parse_input_event(e)


func click(control: Control) -> void:
	var pos: Vector2 = get_viewport().get_screen_transform() * control.get_global_rect().get_center()
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.device = Controls.TEST_DEVICE
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = pos
		e.global_position = pos
		e.pressed = pressed
		Input.parse_input_event(e)
		await wait(0.05)
	await wait(0.2)


func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func snap(label: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(shot_dir + "/%s.png" % label)


## Press the number key of the choice whose text ends with `answer`.
func choose(dialogue, answer: String) -> bool:
	for i in dialogue._choices.get_child_count():
		if dialogue._choices.get_child(i).text.ends_with(answer):
			await tap(KEY_1 + i)
			return true
	return false


## Press the number key of an answer that is NOT `answer`.
func choose_wrong(dialogue, answer: String) -> bool:
	for i in dialogue._choices.get_child_count():
		if not dialogue._choices.get_child(i).text.ends_with(answer):
			await tap(KEY_1 + i)
			return true
	return false


## Click through a whole conversation, always answering right and saying yes.
## Saves a screenshot of each new question if `prefix` is set. Returns pages seen.
func run_conversation(dialogue, prefix := "", max_steps := 60) -> int:
	var steps := 0
	while dialogue.is_open() and steps < max_steps:
		steps += 1
		await get_tree().process_frame
		await get_tree().process_frame
		if not dialogue_fits(dialogue):
			overflows.append("%s: %s" % [dialogue._name_label.text, dialogue._text.text.left(50)])
		if dialogue._choices.visible:
			if prefix != "":
				await snap("%s_q%02d" % [prefix, steps])
			await choose(dialogue, dialogue.current_question.get("correct", ""))
		else:
			await tap(KEY_ENTER)
	return steps
