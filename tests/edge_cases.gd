extends Node
## Edge-case checks: collisions, talking out of range, movement locked during
## dialogue, the touch Talk button, and different window sizes.
## Run:  godot --path . res://tests/edge_cases.tscn
## Prints PASS/FAIL per check and exits with code 1 if any check fails.
## Keep the mouse off the test window: real mouse movement mixes with the simulated taps.

var main: Node
var player
var dialogue
var failures := 0


func _ready() -> void:
	main = preload("res://scenes/main.tscn").instantiate()
	add_child(main)
	player = main.get_node("World/Player")
	dialogue = main.get_node("Dialogue")
	DirAccess.make_dir_recursive_absolute(OS.get_user_data_dir() + "/screenshots")
	_run.call_deferred()


func _run() -> void:
	await _wait(0.3)

	# Water blocks: start below the pond and walk up into it.
	await _place(Vector2(72, 104))
	await _hold(KEY_UP, 1.0)
	_check("pond blocks the player", player.global_position.y > 80.0, player.global_position)

	# Border trees block: walk left into the tree line.
	await _place(Vector2(40, 60))
	await _hold(KEY_LEFT, 1.0)
	_check("border trees block the player", player.global_position.x >= 16.0, player.global_position)

	# Map top edge: walk up into the top border.
	await _place(Vector2(100, 40))
	await _hold(KEY_W, 1.0)
	_check("top border blocks the player", player.global_position.y >= 16.0, player.global_position)

	# Ada blocks: walk right into her.
	await _place(Vector2(296, 122))
	await _hold(KEY_D, 1.0)
	_check("NPC blocks the player", player.global_position.x < 322.0, player.global_position)

	# Talking out of range does nothing.
	await _place(Vector2(72, 142))
	await _tap(KEY_E)
	_check("E far from Ada opens nothing", not dialogue.is_open(), "")
	_check("Talk button hidden far from Ada", not main._talk_button.visible, "")

	# Touch the Talk button: dialogue opens and the player does not walk toward the button.
	await _place(Vector2(306, 122))
	await _wait(0.2)
	_check("Talk button shown near Ada", main._talk_button.visible, "")
	var start: Vector2 = player.global_position
	var button_pos: Vector2 = get_viewport().get_screen_transform() * main._talk_button.get_global_rect().get_center()
	_touch(button_pos, true)
	await _wait(0.4)
	var moved_while_held: float = player.global_position.distance_to(start)
	_touch(button_pos, false)
	await _wait(0.3)
	_check("touching Talk opens the dialogue", dialogue.is_open(), "")
	_check("holding the Talk button does not walk the player", moved_while_held < 1.0, moved_while_held)

	# Movement is locked while the dialogue is open (keys and touch).
	start = player.global_position
	await _hold(KEY_LEFT, 0.5)
	_touch(Vector2(20, 20), true)
	await _wait(0.5)
	_touch(Vector2(20, 20), false)
	_check("player cannot move during dialogue", player.global_position.distance_to(start) < 0.5, player.global_position)

	# Wrong answer twice keeps the question open; Enter on Continue closes; no instant reopen.
	await _tap(KEY_ENTER)  # greeting -> question
	var wrong_index := 0
	for i in dialogue._choices.get_child_count():
		if dialogue._choices.get_child(i).text.ends_with(dialogue._mission["wrong"]):
			wrong_index = i
	await _tap(KEY_1 + wrong_index)
	await _tap(KEY_1 + wrong_index)
	_check("two wrong answers keep the question open", dialogue._choices.visible and dialogue._hint_box.visible, "")
	_check("beacon still dark after wrong answers", not main._beacon_light.enabled, "")
	await _tap(KEY_1 + (1 - wrong_index))
	_check("right answer shows the recap", dialogue._code_box.visible, dialogue._code_label.text)
	_check("beacon lit", main._beacon_light.enabled, "")
	await _tap(KEY_ENTER)
	await _wait(0.3)
	_check("Enter closes the recap without reopening", not dialogue.is_open(), "")
	_check("player can move again", player.can_move, "")
	await _tap(KEY_E)
	_check("talking again gives the thanks line", dialogue.is_open() and dialogue._text.text.begins_with("The beacon is shining"), dialogue._text.text)
	await _tap(KEY_SPACE)

	# Different screens: desktop, phone landscape, tablet. Screenshots with the dialogue open.
	for size in [Vector2i(1920, 1080), Vector2i(2400, 1080), Vector2i(1024, 768), Vector2i(800, 600)]:
		DisplayServer.window_set_size(size)
		await _wait(0.4)
		await _tap(KEY_E)
		await _snap("size_%dx%d" % [size.x, size.y])
		var panel: Control = dialogue._panel
		var visible_rect := Rect2(Vector2.ZERO, get_viewport().get_visible_rect().size)
		_check("dialogue fits the screen at %dx%d" % [size.x, size.y],
			visible_rect.encloses(panel.get_global_rect()), panel.get_global_rect())
		await _tap(KEY_SPACE)

	print("RESULT: %s (%d failures)" % ["PASS" if failures == 0 else "FAIL", failures])
	get_tree().quit(1 if failures > 0 else 0)


func _check(label: String, ok: bool, detail) -> void:
	if not ok:
		failures += 1
	print("%s  %s  %s" % ["PASS" if ok else "FAIL", label, str(detail)])


func _place(pos: Vector2) -> void:
	player.global_position = pos
	player.velocity = Vector2.ZERO
	# Give the talk zone time to notice the teleport.
	await _wait(0.2)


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
	await _wait(0.05)


func _touch(pos: Vector2, pressed: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.position = pos
	e.pressed = pressed
	Input.parse_input_event(e)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _snap(label: String) -> void:
	await RenderingServer.frame_post_draw
	var path := OS.get_user_data_dir() + "/screenshots/edge_%s.png" % label
	get_viewport().get_texture().get_image().save_png(path)
