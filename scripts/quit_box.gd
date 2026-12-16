class_name QuitBox
extends CanvasLayer
## "Quit without saving?" Shown when the window is closed (or Cmd+Q is
## pressed) with autosave off and unsaved progress. It sits above everything,
## including an open conversation or the Controls page, and pauses the game.
## Closing the window again while it shows quits.

## Tests replace this so choosing a quit button doesn't end the test.
var quit_game := func(): Audio.quit_game()
## Called to save before quitting (set by main.gd).
var save_game := func(): pass

var _focus_before: Control
var _buttons: Array[Button] = []


func _ready() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.6)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	UI.style_panel(panel)
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 3)
	panel.add_child(box)
	box.add_child(UI.label("Quit without saving?", 8, UI.ACCENT))
	var note := UI.label("Some of your progress isn't saved yet.", 7)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size = Vector2(150, 0)
	box.add_child(note)
	for entry in [["SaveQuit", "Save and quit"], ["Quit", "Quit without saving"], ["Keep", "Keep playing"]]:
		var button := UI.button(entry[1], 120, 14, 7)
		button.name = entry[0]
		button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		box.add_child(button)
		_buttons.append(button)
	box.add_child(HintBar.new())
	_buttons[0].pressed.connect(func():
		Audio.play("select")
		save_game.call()
		quit_game.call())
	_buttons[1].pressed.connect(func():
		Audio.play("select")
		quit_game.call())
	_buttons[2].pressed.connect(close)
	# Keep keyboard and controller focus inside the box.
	for i in _buttons.size():
		var b := _buttons[i]
		b.focus_neighbor_top = _buttons[(i - 1 + _buttons.size()) % _buttons.size()].get_path()
		b.focus_neighbor_bottom = _buttons[(i + 1) % _buttons.size()].get_path()
		b.focus_neighbor_left = b.get_path()
		b.focus_neighbor_right = b.get_path()
		b.focus_previous = b.focus_neighbor_top
		b.focus_next = b.focus_neighbor_bottom


func open() -> void:
	_focus_before = get_viewport().gui_get_focus_owner()
	show()
	get_tree().paused = true
	Audio.play("select")
	_buttons[0].grab_focus.call_deferred()


func close() -> void:
	if not visible:
		return
	Audio.play("select")
	hide()
	get_tree().paused = false
	if is_instance_valid(_focus_before) and _focus_before.is_visible_in_tree():
		_focus_before.grab_focus()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	# Esc, B or Circle: keep playing. Nothing else reaches the game behind.
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		close()


func _exit_tree() -> void:
	if visible:
		get_tree().paused = false
