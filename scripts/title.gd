extends Control
## Title screen: New game, Continue, Credits, Quit.

const CREDITS := """ART
Tiny 16: Basic by Lanea Zimmerman (Sharm), CC-BY 4.0.
Some characters are recoloured for this game.

MUSIC AND SOUND
Chiptune Adventures and The Essential Retro Video Game
Sound Effects Collection by Juhani Junkala (SubspaceAudio), CC0.

PYTHON MISSIONS
From Trail Station, the LibGDX version of this game.

Made with Godot Engine (godotengine.org), MIT licence."""

var _menu: VBoxContainer
var _credits: Label
var _continue_button: Button


func _ready() -> void:
	Audio.play_music("title")
	var bg := ColorRect.new()
	bg.color = Color("1d2b53")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var column := VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 4)
	add_child(column)

	var title := _label("Pyventure Quest", 20, Color("ffec27"))
	column.add_child(title)
	var tagline := _label("An adventure in learning Python", 8, Color("fff1e8"))
	column.add_child(tagline)
	column.add_child(_spacer(8))

	_menu = VBoxContainer.new()
	_menu.add_theme_constant_override("separation", 3)
	_menu.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(_menu)
	var new_button := _button("New game")
	new_button.pressed.connect(_on_new_game)
	_continue_button = _button("Continue")
	_continue_button.pressed.connect(_on_continue)
	_continue_button.disabled = not Game.has_save()
	var credits_button := _button("Credits")
	credits_button.pressed.connect(_show_credits.bind(true))
	_menu.add_child(new_button)
	_menu.add_child(_continue_button)
	_menu.add_child(credits_button)
	if OS.has_feature("pc"):
		var quit_button := _button("Quit")
		quit_button.pressed.connect(func(): get_tree().quit())
		_menu.add_child(quit_button)

	_credits = _label(CREDITS, 6, Color("fff1e8"))
	_credits.hide()
	column.add_child(_credits)
	(_continue_button if Game.has_save() else new_button).grab_focus.call_deferred()


func _unhandled_input(event: InputEvent) -> void:
	if _credits.visible and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("ui_accept")):
		get_viewport().set_input_as_handled()
		_show_credits(false)


func _on_new_game() -> void:
	Audio.play("select")
	Game.new_game()
	_start(true)


func _on_continue() -> void:
	Audio.play("select")
	if not Game.load_game():
		Game.new_game()
		_start(true)
		return
	_start(false)


func _start(is_new: bool) -> void:
	var main_script = load("res://scripts/main.gd")
	main_script.start_new_game = is_new
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func _show_credits(show: bool) -> void:
	Audio.play("select")
	_credits.visible = show
	_menu.visible = not show
	if not show:
		_menu.get_child(0).grab_focus()


func _label(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label


func _button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(90, 16)
	button.add_theme_font_size_override("font_size", 8)
	return button


func _spacer(height: int) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, height)
	return c
