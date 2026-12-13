extends Node
## Automated playthrough: walks to Ada with keyboard and touch input, answers
## the challenge wrong then right, and saves screenshots to user://screenshots.
## Run:  godot --path . res://tests/playthrough.tscn

var main: Node
var shot := 0


func _ready() -> void:
	main = preload("res://scenes/main.tscn").instantiate()
	add_child(main)
	DirAccess.make_dir_recursive_absolute(OS.get_user_data_dir() + "/screenshots")
	_run.call_deferred()


func _run() -> void:
	var player = main.get_node("World/Player")
	var dialogue = main.get_node("Dialogue")
	await _wait(0.5)
	await _snap("start")

	await _hold(KEY_UP, 0.3)
	# Touch-walk: hold a finger 40 px to the right of the player for one second.
	var screen_pos: Vector2 = player.get_global_transform_with_canvas().origin + Vector2(40, 0)
	_touch(screen_pos, true)
	await _wait(1.0)
	_touch(screen_pos, false)
	print("after touch walk: ", player.global_position)
	await _snap("touch_walk")

	Input.parse_input_event(_key(KEY_RIGHT, true))
	while player.global_position.x < 306:
		await get_tree().physics_frame
	Input.parse_input_event(_key(KEY_RIGHT, false))
	await _wait(0.3)
	print("near NPC: ", player.global_position, " talk button: ", main._talk_button.visible)
	await _snap("near_npc")

	await _tap(KEY_E)
	await _snap("greeting")
	await _tap(KEY_ENTER)   # Continue (focused button)
	await _snap("question")

	# Click the wrong answer with the mouse.
	var wrong: Button
	for b in dialogue._choices.get_children():
		if b.text.ends_with(dialogue._mission["wrong"]):
			wrong = b
	await _click(wrong)
	print("hint visible: ", dialogue._hint_box.visible, " text: ", dialogue._hint_label.text)
	await _snap("wrong_hint")

	# Pick the right answer with its number key.
	var right_index := 0
	for i in dialogue._choices.get_child_count():
		if dialogue._choices.get_child(i).text.ends_with(dialogue._mission["correct"]):
			right_index = i
	await _tap(KEY_1 + right_index)
	print("recap: ", dialogue._text.text, " | ", dialogue._code_label.text)
	await _snap("correct_recap")
	await _tap(KEY_SPACE)
	await _wait(0.4)
	print("dialogue open after close: ", dialogue.is_open(), " can move: ", player.can_move)
	await _snap("beacon_lit")
	await _tap(KEY_E)
	await _snap("thanks")
	print("screenshots in ", OS.get_user_data_dir() + "/screenshots")
	get_tree().quit()


func _key(code: int, pressed: bool) -> InputEventKey:
	var e := InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.pressed = pressed
	return e


func _tap(code: int) -> void:
	Input.parse_input_event(_key(code, true))
	await _wait(0.05)
	Input.parse_input_event(_key(code, false))
	await _wait(0.3)


func _hold(code: int, seconds: float) -> void:
	Input.parse_input_event(_key(code, true))
	await _wait(seconds)
	Input.parse_input_event(_key(code, false))


func _touch(pos: Vector2, pressed: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.position = get_viewport().get_screen_transform() * pos
	e.pressed = pressed
	Input.parse_input_event(e)


func _click(control: Control) -> void:
	var pos := get_viewport().get_screen_transform() * control.get_global_rect().get_center()
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = pos
		e.global_position = pos
		e.pressed = pressed
		Input.parse_input_event(e)
		await _wait(0.05)
	await _wait(0.3)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _snap(label: String) -> void:
	await RenderingServer.frame_post_draw
	shot += 1
	var path := OS.get_user_data_dir() + "/screenshots/%02d_%s.png" % [shot, label]
	get_viewport().get_texture().get_image().save_png(path)
