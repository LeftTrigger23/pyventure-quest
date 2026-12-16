class_name ControlsPage
extends CanvasLayer
## The controls page, opened from Settings on the title screen and in the game
## menu. Tabs for the keyboard, Xbox, PS4 and PS5 controllers; each controller
## tab shows its picture and what each button does. The keyboard tab lets the
## player change keys. B, Esc or Back closes it. While it's open, the focus
## can't wander to the menu behind it.

signal closed

var _tabs: Array[Button] = []
var _back: Button
var _picture: TextureRect
## The mouse, under the keyboard on the Keyboard tab.
var _mouse_picture: TextureRect
var _rows: VBoxContainer
var _kind := "keyboard"
## The action waiting for a new key, or "".
var _waiting := ""
var _message: Label
var _reset: Button
## Controls behind this page, with the focus turned off while it's open.
var _blocked := {}


## Open the page on top of the current screen. `return_focus` gets the focus
## back when it closes.
static func open(from: Control) -> ControlsPage:
	var page := ControlsPage.new()
	from.get_tree().current_scene.add_child(page)
	page.closed.connect(func():
		if is_instance_valid(from):
			from.grab_focus())
	return page


func _ready() -> void:
	layer = 40
	_block_focus_behind()
	_build()
	var kind := Controls.last_kind
	# With a controller plugged in but not used yet, start on its tab.
	if kind == "keyboard" and not Input.get_connected_joypads().is_empty():
		kind = Controls.kind_of_device(Input.get_connected_joypads()[0])
	show_kind(kind)
	_tabs[Controls.KINDS.find(kind)].grab_focus.call_deferred()


func _input(event: InputEvent) -> void:
	if _waiting != "":
		_take_key(event)
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		close()


func close() -> void:
	Audio.play("select")
	for control in _blocked:
		if is_instance_valid(control):
			control.focus_behavior_recursive = _blocked[control]
	_blocked.clear()
	closed.emit()
	queue_free()


## Turn off the focus for everything already on screen, so the D-pad and Tab
## stay on this page.
func _block_focus_behind() -> void:
	for node in get_parent().find_children("*", "Control", true, false):
		if node.get_parent() is Control:
			continue
		_blocked[node] = node.focus_behavior_recursive
		node.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED


# --- Changing keys ------------------------------------------------------------

func _ask_key(action: String, button: Button) -> void:
	Audio.play("select")
	_waiting = action
	button.text = "Press a key"
	_message.text = "Press the new key for %s. Backspace or B cancels." % Controls.KEY_ACTION_NAMES[action]
	_message.show()


func _take_key(event: InputEvent) -> void:
	var cancel: bool = (event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_B)
	if event is InputEventKey and event.pressed and not event.echo:
		get_viewport().set_input_as_handled()
		if event.physical_keycode == KEY_BACKSPACE:
			cancel = true
		else:
			var problem := Controls.set_key(_waiting, event.physical_keycode)
			_message.text = problem if problem != "" else "%s is now %s." % [
				Controls.KEY_ACTION_NAMES[_waiting], Controls.key_name(event.physical_keycode)]
			Audio.play("wrong" if problem != "" else "correct")
			_end_waiting()
			return
	if cancel:
		get_viewport().set_input_as_handled()
		_message.text = "No change."
		_end_waiting()
	elif event is InputEventJoypadButton or event is InputEventMouseButton:
		# Other buttons don't pick keys; keep waiting.
		get_viewport().set_input_as_handled()


func _end_waiting() -> void:
	var action := _waiting
	_waiting = ""
	var keep := _message.text
	show_kind("keyboard")
	_message.text = keep
	_message.show()
	var button := _rows.find_child(action, true, false)
	if button:
		button.grab_focus.call_deferred()


func show_kind(kind: String) -> void:
	_kind = kind
	for i in _tabs.size():
		_tabs[i].button_pressed = Controls.KINDS[i] == kind
	# If a tab has the focus, move it to the selected one, so only one tab
	# looks highlighted.
	var focused := get_viewport().gui_get_focus_owner()
	if focused in _tabs and focused != _tabs[Controls.KINDS.find(kind)]:
		_tabs[Controls.KINDS.find(kind)].grab_focus()
	for child in _rows.get_children():
		_rows.remove_child(child)
		child.queue_free()
	# Capped so every row fits, even with extra-large text.
	var font := mini(Game.font_size(), 9) - 1
	if Game.font_choice == 1:
		font = 7
	_waiting = ""
	_reset.visible = kind == "keyboard"
	_message.text = ""
	_message.hide()
	_picture.texture = load(Controls.PICTURES[kind])
	_picture.custom_minimum_size = Vector2(44, 44) if kind == "keyboard" else Vector2(88, 88)
	_mouse_picture.visible = kind == "keyboard"
	if kind == "keyboard":
		var grid := GridContainer.new()
		grid.columns = 2
		grid.add_theme_constant_override("h_separation", 4)
		grid.add_theme_constant_override("v_separation", 2)
		for action in Controls.KEY_ACTION_NAMES:
			var key_button := UI.button("%s: %s" % [Controls.KEY_ACTION_NAMES[action],
				Controls.key_name(Controls.keys[action])], 92, 12, 7)
			key_button.name = action
			key_button.pressed.connect(_ask_key.bind(action, key_button))
			grid.add_child(key_button)
		_rows.add_child(grid)
		var note := UI.label(Controls.KEY_NOTES, 6)
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		note.custom_minimum_size = Vector2(188, 0)
		_rows.add_child(note)
	else:
		var rows: Array = Controls.PAD_ROWS.duplicate()
		if kind in ["ps4", "ps5"]:
			rows.append(Controls.TOUCHPAD_ROW)
		if kind in Controls.NINTENDO_KINDS:
			rows.append(Controls.NINTENDO_ROW)
		for row in rows:
			var icons: Array = row[0].map(func(b): return Controls.icon(kind, b))
			_rows.add_child(_row(icons, "", row[1], font))


func _make_picture() -> TextureRect:
	var picture := TextureRect.new()
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	return picture


func _row(icons: Array, keys: String, text: String, font: int) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 3)
	var left := HBoxContainer.new()
	left.add_theme_constant_override("separation", 1)
	left.custom_minimum_size = Vector2(90 if keys != "" else 26, 0)
	for tex in icons:
		var icon := TextureRect.new()
		icon.texture = tex
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.custom_minimum_size = Vector2(12, 12)
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		left.add_child(icon)
	if keys != "":
		var key_label := UI.label(keys, font)
		key_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		key_label.add_theme_color_override("font_color", Color("ffec27"))
		left.add_child(key_label)
	row.add_child(left)
	var what := UI.label(text, font)
	what.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	what.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	what.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(what)
	return row


func _build() -> void:
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.6)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var panel := PanelContainer.new()
	UI.style_panel(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.offset_left = 8
	panel.offset_right = -8
	panel.offset_top = 4
	panel.offset_bottom = -4
	add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 3)
	panel.add_child(column)

	# Six tabs, two rows of three (one row is too wide with OpenDyslexic).
	# The selected tab names the controller, so there's no title line.
	var tab_center := CenterContainer.new()
	column.add_child(tab_center)
	var tab_row := GridContainer.new()
	tab_row.columns = 3
	tab_row.add_theme_constant_override("h_separation", 2)
	tab_row.add_theme_constant_override("v_separation", 1)
	tab_center.add_child(tab_row)
	for kind in Controls.KINDS:
		var tab := UI.button(Controls.KIND_NAMES[kind], 88, 11, 6)
		tab.toggle_mode = true
		# The selected tab has yellow text; the white outline is the focus.
		tab.add_theme_color_override("font_pressed_color", Color("ffec27"))
		tab.add_theme_color_override("font_hover_pressed_color", Color("ffec27"))
		tab.add_theme_color_override("font_focus_color", Color("fff1e8"))
		tab.name = kind
		tab.pressed.connect(func():
			Audio.play("select")
			show_kind(kind))
		# Moving onto a tab (D-pad, arrows, Tab) shows its page at once.
		tab.focus_entered.connect(func():
			if _kind != kind:
				Audio.play("select")
				show_kind(kind))
		tab_row.add_child(tab)
		_tabs.append(tab)

	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 6)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(body)
	var pictures := VBoxContainer.new()
	pictures.alignment = BoxContainer.ALIGNMENT_CENTER
	pictures.add_theme_constant_override("separation", 2)
	body.add_child(pictures)
	_picture = _make_picture()
	pictures.add_child(_picture)
	_mouse_picture = _make_picture()
	_mouse_picture.texture = load(Controls.MOUSE_PICTURE)
	_mouse_picture.custom_minimum_size = Vector2(44, 44)
	pictures.add_child(_mouse_picture)
	_rows = VBoxContainer.new()
	_rows.add_theme_constant_override("separation", 2)
	_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rows.alignment = BoxContainer.ALIGNMENT_CENTER
	body.add_child(_rows)

	_message = UI.label("", 6, Color("ffec27"))
	column.add_child(_message)
	var bottom := HBoxContainer.new()
	bottom.alignment = BoxContainer.ALIGNMENT_CENTER
	bottom.add_theme_constant_override("separation", 6)
	column.add_child(bottom)
	_reset = UI.button("Reset keys", 80, 13, 7)
	_reset.pressed.connect(func():
		Audio.play("select")
		Controls.reset_keys()
		show_kind("keyboard")
		_message.text = "Keys are back to the defaults."
		_message.show()
		_reset.grab_focus.call_deferred())
	bottom.add_child(_reset)
	_back = UI.button("Back", 80, 13, 7)
	_back.pressed.connect(close)
	bottom.add_child(_back)

	# Left and right wrap around the tabs.
	for i in _tabs.size():
		var tab := _tabs[i]
		tab.focus_neighbor_left = tab.get_path_to(_tabs[(i - 1 + _tabs.size()) % _tabs.size()])
		tab.focus_neighbor_right = tab.get_path_to(_tabs[(i + 1) % _tabs.size()])
		# Up and down move between the two rows.
		if i < 3:
			tab.focus_neighbor_bottom = tab.get_path_to(_tabs[i + 3])
		else:
			tab.focus_neighbor_top = tab.get_path_to(_tabs[i - 3])
