extends CanvasLayer
## Dialogue box for conversations, lessons and challenges. Each call waits for
## the player, so a conversation reads like a script:
##
##     dialogue.begin("Ram")
##     await dialogue.say("Welcome to the Archive.")
##     await dialogue.teach(question)                    # retries until right, then recap
##     var right: bool = await dialogue.quiz(question)   # one try
##     var yes: bool = await dialogue.confirm("Start?", "Yes", "Not now")
##     dialogue.end()
##
## Mouse/touch: tap buttons. Keyboard: 1-3 pick a choice, Enter/Space continue.
## A question is a Dictionary with "question", "choices" (2-3 strings),
## "correct", "hint" and optionally "code", "concept", "explanation", "example",
## and "plain": true for answers that are words rather than code.

const MOUSE_ICON := preload("res://assets/controls/mouse.svg")

signal closed
signal _picked(value)

const CODE_FONT_NAMES := ["Menlo", "Consolas", "DejaVu Sans Mono", "Courier New", "monospace"]

var _panel: PanelContainer
var _name_label: Label
var _text: Label
var _hint_box: PanelContainer
var _hint_label: Label
var _code_box: PanelContainer
var _code_label: Label
var _choices: BoxContainer
var _continue_button: Button
var _code_font: SystemFont
var _waiting_for_choice := false
## Shows the page's text letter by letter when Settings has a text speed.
var _reveal: Tween
## The question on screen (read by the automated tests).
var current_question: Dictionary = {}


func _ready() -> void:
	layer = 10
	_code_font = SystemFont.new()
	_code_font.font_names = PackedStringArray(CODE_FONT_NAMES)
	_build()
	_apply_text_size()
	_restyle()
	Game.text_size_changed.connect(_apply_text_size)
	Game.display_changed.connect(_restyle)
	Game.input_kind_changed.connect(_label_choices)
	# Moving between answers only moves the icon: no need to re-fit the box.
	get_viewport().gui_focus_changed.connect(func(_c): _label_choices(false))
	_panel.hide()


func is_open() -> bool:
	return _panel.visible


func begin(speaker: String) -> void:
	_name_label.text = speaker
	_name_label.visible = speaker != ""
	_panel.show()
	Audio.play("talk")


func end() -> void:
	_panel.hide()
	closed.emit()


## Show a page of text (and optional Python code); wait for Continue.
func say(text: String, code := "") -> void:
	_show_page(text, code)
	Audio.play("text")
	await _wait_continue()


## Ask until the player picks the right answer; a wrong pick shows the hint.
## Then show the recap with its Python example.
func teach(q: Dictionary) -> void:
	current_question = q
	_show_page(q["question"], q.get("code", ""))
	var answers := _shuffled(q)
	while true:
		var picked: String = await _ask(answers, not q.get("plain", false))
		if picked == q["correct"]:
			break
		Audio.play("wrong")
		_show_hint("Not quite! " + q["hint"])
	Audio.play("correct")
	var recap := "Correct!"
	if q.has("explanation"):
		recap += "\n%s: %s" % [q.get("concept", "Remember"), q["explanation"]]
	_show_page(recap, q.get("example", ""))
	await _wait_continue()


## One try: returns true if right. Shows the hint after a wrong answer.
func quiz(q: Dictionary, label := "") -> bool:
	current_question = q
	var prefix := label + "\n" if label != "" else ""
	_show_page(prefix + q["question"], q.get("code", ""))
	var picked: String = await _ask(_shuffled(q), not q.get("plain", false))
	var right: bool = picked == q["correct"]
	if right:
		Audio.play("correct")
		_show_page(prefix + "Correct!")
	else:
		Audio.play("wrong")
		_show_page(prefix + "The answer was: " + q["correct"])
		_show_hint(q["hint"])
	await _wait_continue()
	return right


## Yes/no question. Returns true for yes.
func confirm(text: String, yes_label := "Yes", no_label := "No") -> bool:
	current_question = {"correct": yes_label}
	_show_page(text)
	Audio.play("text")
	var picked: String = await _ask([yes_label, no_label], false)
	return picked == yes_label


# --- Internals ----------------------------------------------------------------

func _show_page(text: String, code := "") -> void:
	_text.text = text
	_start_reveal()
	_hint_box.hide()
	_code_label.text = code
	_code_box.visible = code != ""
	_clear_choices()
	_choices.hide()
	_continue_button.hide()
	_fit.call_deferred()


func _show_hint(text: String) -> void:
	_hint_label.text = text
	_hint_box.show()
	_fit.call_deferred()


## Keep the box on screen: if a page is too tall at the chosen text size,
## shrink the code first, then the text, one step at a time (never below 8;
## 7 for OpenDyslexic, whose letters are larger at the same size).
func _fit() -> void:
	var chosen := Game.font_size()
	var text_min := 7 if Game.font_choice == 1 else 8
	var text_size := chosen
	var code_size := chosen
	var limit := get_viewport().get_visible_rect().size.y - 8
	# Answers don't wrap, so a long one can also make the box too wide.
	var width_limit := get_viewport().get_visible_rect().size.x - 12
	while true:
		for control in [_name_label, _text, _hint_label, _continue_button]:
			control.add_theme_font_size_override("font_size", text_size)
		for button in _choices.get_children():
			button.add_theme_font_size_override("font_size", text_size)
		_code_label.add_theme_font_size_override("font_size", code_size)
		var needed := _panel.get_combined_minimum_size()
		if (needed.y <= limit and needed.x <= width_limit) or (text_size <= text_min and code_size <= 8):
			break
		if code_size > 8 and (code_size >= text_size or text_size <= text_min):
			code_size -= 1
		else:
			text_size -= 1


func _wait_continue() -> void:
	_continue_button.show()
	_fit.call_deferred()
	_continue_button.grab_focus.call_deferred()
	await _picked
	# The first press while the text is still appearing shows all of it.
	while is_revealing():
		finish_reveal()
		await _picked


## True while the page's text is still appearing letter by letter.
func is_revealing() -> bool:
	return _reveal != null and _reveal.is_running()


func finish_reveal() -> void:
	if _reveal:
		_reveal.kill()
		_reveal = null
	_text.visible_ratio = 1.0


func _start_reveal() -> void:
	finish_reveal()
	var rate: int = Game.TEXT_SPEED_RATES[Game.text_speed]
	if rate <= 0:
		return
	_text.visible_ratio = 0.0
	_reveal = create_tween()
	_reveal.tween_property(_text, "visible_ratio", 1.0, _text.text.length() / float(rate))


func _ask(answers: Array, code_style := true) -> String:
	_clear_choices()
	for i in answers.size():
		var answer: String = answers[i]
		var button := _make_button(answer, code_style)
		button.set_meta("answer", answer)
		button.pressed.connect(func(): _picked.emit(answer))
		_choices.add_child(button)
	_label_choices()
	_choices.show()
	_fit.call_deferred()
	_choices.get_child(0).grab_focus.call_deferred()
	_waiting_for_choice = true
	var picked = await _picked
	_waiting_for_choice = false
	Audio.play("select")
	return str(picked)


## Show how to press the box's buttons with what the player is using:
## - keys: answers numbered 1, 2, 3 and "Continue (Enter)";
## - mouse: a mouse icon on every answer and on Continue;
## - controller: its A button icon on the selected answer and on Continue.
func _label_choices(refit := true) -> void:
	var kind := Controls.last_kind
	var keys := kind == "keyboard" and not Controls.using_mouse
	var mouse := kind == "keyboard" and Controls.using_mouse
	var pad_icon := Controls.icon(kind, "a")
	var focused := get_viewport().gui_get_focus_owner()
	for i in _choices.get_child_count():
		var button: Button = _choices.get_child(i)
		if not button.has_meta("answer"):
			continue
		var answer: String = button.get_meta("answer")
		button.text = ("%d  %s" % [i + 1, answer]) if keys else answer
		if mouse:
			button.icon = MOUSE_ICON
		elif pad_icon and button == focused:
			button.icon = pad_icon
		else:
			button.icon = null
	_continue_button.text = "Continue (Enter)" if keys else "Continue"
	_continue_button.icon = MOUSE_ICON if mouse else pad_icon
	if refit and is_open() and (_choices.visible or _continue_button.visible):
		_fit.call_deferred()


func _shuffled(q: Dictionary) -> Array:
	var answers: Array = q["choices"].duplicate()
	answers.shuffle()
	return answers


func _unhandled_input(event: InputEvent) -> void:
	if not is_open() or not _waiting_for_choice:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var index := -1
		match event.physical_keycode:
			KEY_1, KEY_KP_1: index = 0
			KEY_2, KEY_KP_2: index = 1
			KEY_3, KEY_KP_3: index = 2
		if index >= 0 and index < _choices.get_child_count():
			get_viewport().set_input_as_handled()
			(_choices.get_child(index) as Button).pressed.emit()


func _clear_choices() -> void:
	for child in _choices.get_children():
		_choices.remove_child(child)
		child.queue_free()


# --- Building the box ---------------------------------------------------------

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
	_code_label.add_theme_color_override("font_color", Color("00e436"))
	_code_box.add_child(_code_label)
	column.add_child(_code_box)

	_choices = BoxContainer.new()
	_choices.add_theme_constant_override("separation", 6)
	_choices.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(_choices)

	_continue_button = _make_button("Continue", false)
	_continue_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	_continue_button.pressed.connect(func(): _picked.emit(""))
	column.add_child(_continue_button)
	_label_choices()


## Use the text size from Settings for everything in the box. Larger sizes
## stack answers in a column so long answers still fit.
func _apply_text_size() -> void:
	var size := Game.font_size()
	for control in [_name_label, _text, _hint_label, _code_label, _continue_button]:
		control.add_theme_font_size_override("font_size", size)
	for button in _choices.get_children():
		button.add_theme_font_size_override("font_size", size)
	_choices.vertical = Game.text_size > 0
	if is_open():
		_fit.call_deferred()


func _make_label(color: Color) -> Label:
	var label := Label.new()
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", color)
	return label


func _make_button(text: String, code: bool) -> Button:
	var button := Button.new()
	button.text = text
	# Hint icons (controller button or mouse) at text height, sharp enough.
	button.add_theme_constant_override("icon_max_width", 10)
	button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	button.custom_minimum_size = Vector2(0, 16)
	button.add_theme_font_size_override("font_size", Game.font_size())
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if code:
		button.add_theme_font_override("font", _code_font)
	_style_button(button)
	return button


func _style_button(button: Button) -> void:
	var hc := Game.high_contrast
	button.add_theme_stylebox_override("normal", _box(Color.BLACK, Color.WHITE) if hc else _box(Color("29366f"), Color("c2c3c7")))
	button.add_theme_stylebox_override("hover", _box(Color("222222"), Color.WHITE) if hc else _box(Color("3b5dc9"), Color("fff1e8")))
	button.add_theme_stylebox_override("pressed", _box(Color("333333"), Color("ffec27")) if hc else _box(Color("1d2b53"), Color("ffec27")))
	var focus := _box(Color(0, 0, 0, 0), Color("ffec27"))
	focus.set_border_width_all(2 if hc else 1)
	button.add_theme_stylebox_override("focus", focus)


## Colours for normal or high-contrast mode (Settings).
func _restyle() -> void:
	var hc := Game.high_contrast
	_panel.add_theme_stylebox_override("panel", _box(Color.BLACK, Color.WHITE) if hc else _box(Color("1d2b53"), Color("fff1e8")))
	_hint_box.add_theme_stylebox_override("panel", _box(Color.BLACK, Color("ffec27")) if hc else _box(Color("7e2553"), Color("ffa300")))
	_code_box.add_theme_stylebox_override("panel", _box(Color.BLACK, Color.WHITE) if hc else _box(Color("000000"), Color("00e436")))
	_code_label.add_theme_color_override("font_color", Color.WHITE if hc else Color("00e436"))
	_hint_label.add_theme_color_override("font_color", Color("ffec27") if hc else Color("fff1e8"))
	_text.add_theme_color_override("font_color", Color.WHITE if hc else Color("fff1e8"))
	for button in _choices.get_children() + [_continue_button]:
		_style_button(button)


func _box(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1)
	style.set_content_margin_all(4)
	return style
