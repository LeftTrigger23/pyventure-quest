class_name UI
## Small helpers shared by the title screen and the in-game menu: buttons,
## labels, panels and the settings toggles.

const TEXT := Color("fff1e8")
const ACCENT := Color("ffec27")


static func button(text: String, width := 110, height := 16, font := 8) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(width, height)
	b.add_theme_font_size_override("font_size", font)
	return b


static func label(text: String, size := 8, color := TEXT) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


static func panel_style() -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color("1d2b53")
	box.border_color = Color("fff1e8")
	box.set_border_width_all(1)
	box.set_corner_radius_all(2)
	box.set_content_margin_all(5)
	return box


## Add the settings toggles (autosave, sound) to `box`. Each button shows its
## current state and flips it when pressed.
## `compact` makes smaller buttons for the in-game menu.
static func add_settings(box: Container, compact := false) -> void:
	var autosave := button("", 110, 12 if compact else 16, 7 if compact else 8)
	var sound := button("", 110, 12 if compact else 16, 7 if compact else 8)
	var refresh := func():
		autosave.text = "Autosave: " + ("on" if Game.autosave else "off")
		sound.text = "Sound: " + ("off" if Audio.muted else "on")
	refresh.call()
	autosave.pressed.connect(func():
		Audio.play("select")
		Game.set_autosave(not Game.autosave)
		refresh.call())
	sound.pressed.connect(func():
		Audio.toggle_mute()
		Audio.play("select")
		refresh.call())
	box.add_child(autosave)
	box.add_child(sound)
