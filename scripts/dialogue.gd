extends CanvasLayer
## Dialogue box for NPC conversations and Python challenges.
## Flow: greeting -> question with two choices -> (wrong: hint, try again)
## -> correct: concept recap with a Python example -> close.
## Works with mouse/touch (buttons) and keyboard (1/2 to choose, Enter/Space to go on).

signal closed
signal mission_completed(mission_id: String)

const TEXT_SIZE := 8
const CODE_FONT_NAMES := ["Menlo", "Consolas", "DejaVu Sans Mono", "Courier New", "monospace"]

var _mission: Dictionary = {}
var _after_continue: Callable

var _panel: PanelContainer
var _name_label: Label
var _text: Label
var _hint_box: PanelContainer
var _hint_label: Label
var _code_box: PanelContainer
var _code_label: Label
var _choices: HBoxContainer
var _continue_button: Button
var _code_font: SystemFont


func _ready() -> void:
	layer = 10
	_code_font = SystemFont.new()
	_code_font.font_names = PackedStringArray(CODE_FONT_NAMES)
	_build()
	_panel.hide()


func is_open() -> bool:
	return _panel.visible


## Talk to an NPC. If the NPC's mission is already done, just show the thanks line.
func open_for(npc) -> void:
	_name_label.text = npc.npc_name
	if npc.mission_done:
		_show_text(npc.thanks, _close)
		return
	_mission = Missions.get_mission(npc.mission_id)
	_show_text(npc.greeting, _show_question)


func _show_text(text: String, next: Callable) -> void:
	_panel.show()
	_text.text = text
	_hint_box.hide()
	_code_box.hide()
	_clear_choices()
	_choices.hide()
	_after_continue = next
	_continue_button.show()
	_continue_button.grab_focus.call_deferred()


func _show_question() -> void:
	_text.text = _mission["question"]
	_hint_box.hide()
	_code_box.hide()
	_continue_button.hide()
	_clear_choices()
	var answers := [_mission["correct"], _mission["wrong"]]
	answers.shuffle()
	for i in answers.size():
		var answer: String = answers[i]
		var button := _make_button("%d  %s" % [i + 1, answer], true)
		button.pressed.connect(_on_answer.bind(answer))
		_choices.add_child(button)
	_choices.show()
	_choices.get_child(0).grab_focus.call_deferred()


func _on_answer(answer: String) -> void:
	if answer == _mission["correct"]:
		_show_recap()
	else:
		_hint_label.text = "Not quite! " + _mission["hint"]
		_hint_box.show()


func _show_recap() -> void:
	_text.text = "Correct! %s\n%s: %s" % [_mission.get("success", ""), _mission["concept"], _mission["explanation"]]
	_hint_box.hide()
	_clear_choices()
	_choices.hide()
	_code_label.text = ">>> " + _mission["example"]
	_code_box.show()
	_after_continue = _close
	_continue_button.show()
	_continue_button.grab_focus.call_deferred()
	mission_completed.emit(_mission["id"])


func _close() -> void:
	_panel.hide()
	closed.emit()


func _on_continue() -> void:
	_after_continue.call()


func _unhandled_input(event: InputEvent) -> void:
	if not is_open() or not _choices.visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var index := -1
		if event.keycode == KEY_1 or event.keycode == KEY_KP_1:
			index = 0
		elif event.keycode == KEY_2 or event.keycode == KEY_KP_2:
			index = 1
		if index >= 0 and index < _choices.get_child_count():
			get_viewport().set_input_as_handled()
			(_choices.get_child(index) as Button).pressed.emit()


func _clear_choices() -> void:
	for child in _choices.get_children():
		_choices.remove_child(child)
		child.queue_free()


# --- Building the box --------------------------------------------------------

func _build() -> void:
	_panel = PanelContainer.new()
	_panel.add_theme_stylebox_override("panel", _box(Color("1d2b53"), Color("fff1e8")))
	_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_panel.offset_left = 6
	_panel.offset_right = -6
	_panel.offset_bottom = -6
	_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	add_child(_panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 3)
	_panel.add_child(column)

	_name_label = _make_label(Color("ffec27"))
	column.add_child(_name_label)

	_text = _make_label(Color("fff1e8"))
	column.add_child(_text)

	_hint_box = PanelContainer.new()
	_hint_box.add_theme_stylebox_override("panel", _box(Color("7e2553"), Color("ffa300")))
	_hint_label = _make_label(Color("fff1e8"))
	_hint_box.add_child(_hint_label)
	column.add_child(_hint_box)

	_code_box = PanelContainer.new()
	_code_box.add_theme_stylebox_override("panel", _box(Color("000000"), Color("00e436")))
	_code_label = Label.new()
	_code_label.add_theme_font_override("font", _code_font)
	_code_label.add_theme_font_size_override("font_size", TEXT_SIZE)
	_code_label.add_theme_color_override("font_color", Color("00e436"))
	_code_box.add_child(_code_label)
	column.add_child(_code_box)

	_choices = HBoxContainer.new()
	_choices.add_theme_constant_override("separation", 6)
	_choices.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(_choices)

	_continue_button = _make_button("Continue", false)
	_continue_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	_continue_button.pressed.connect(_on_continue)
	column.add_child(_continue_button)


func _make_label(color: Color) -> Label:
	var label := Label.new()
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", TEXT_SIZE)
	label.add_theme_color_override("font_color", color)
	return label


func _make_button(text: String, code: bool) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, 16)
	button.add_theme_font_size_override("font_size", TEXT_SIZE)
	if code:
		button.add_theme_font_override("font", _code_font)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_stylebox_override("normal", _box(Color("29366f"), Color("c2c3c7")))
	button.add_theme_stylebox_override("hover", _box(Color("3b5dc9"), Color("fff1e8")))
	button.add_theme_stylebox_override("pressed", _box(Color("1d2b53"), Color("ffec27")))
	button.add_theme_stylebox_override("focus", _box(Color(0, 0, 0, 0), Color("ffec27")))
	return button


func _box(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1)
	style.set_content_margin_all(4)
	return style
