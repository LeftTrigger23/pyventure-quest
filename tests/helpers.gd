extends Node
## Shared helpers for the automated tests: key presses, touches, clicks,
## screenshots and PASS/FAIL checks. Keep the mouse off the test window.

var failures := 0
var shot_dir := ""


func setup_screens(folder: String) -> void:
	shot_dir = OS.get_user_data_dir() + "/" + folder
	DirAccess.make_dir_recursive_absolute(shot_dir)


func check(label: String, ok: bool, detail = "") -> void:
	if not ok:
		failures += 1
	print("%s  %s  %s" % ["PASS" if ok else "FAIL", label, str(detail)])


func finish() -> void:
	print("RESULT: %s (%d failures)" % ["PASS" if failures == 0 else "FAIL", failures])
	get_tree().quit(1 if failures > 0 else 0)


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
		if dialogue._choices.visible:
			if prefix != "":
				await snap("%s_q%02d" % [prefix, steps])
			await choose(dialogue, dialogue.current_question.get("correct", ""))
		else:
			await tap(KEY_ENTER)
	return steps
