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


## Add every setting to `box`: text size, music and effects volume sliders,
## sound on/off and autosave. `compact` makes smaller rows for the game menu.
static func add_settings(box: Container, compact := false) -> void:
	var height := 12 if compact else 16
	var font := 7 if compact else 8
	var text_size := button("", 150, height, font)
	var sound := button("", 150, height, font)
	var autosave := button("", 150, height, font)
	var refresh := func():
		text_size.text = "Text size: " + Game.TEXT_SIZES[Game.text_size]
		sound.text = "Sound: " + ("off" if Audio.muted else "on")
		autosave.text = "Autosave: " + ("on" if Game.autosave else "off")
	refresh.call()
	text_size.pressed.connect(func():
		Audio.play("select")
		Game.set_text_size((Game.text_size + 1) % Game.TEXT_SIZES.size())
		refresh.call())
	box.add_child(text_size)
	box.add_child(slider_row("Music", Audio.music_volume, font, func(v): Audio.set_music_volume(v)))
	box.add_child(slider_row("Effects", Audio.sfx_volume, font, func(v):
		Audio.set_sfx_volume(v)
		Audio.play("select")))
	sound.pressed.connect(func():
		Audio.toggle_mute()
		Audio.play("select")
		refresh.call())
	box.add_child(sound)
	autosave.pressed.connect(func():
		Audio.play("select")
		Game.set_autosave(not Game.autosave)
		refresh.call())
	box.add_child(autosave)


## A labelled 0-100% slider in steps of 10. `changed` gets the new value
## when the player lets go, clicks the bar or presses an arrow key.
static func slider_row(title: String, value: int, font: int, changed: Callable) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = title
	row.add_theme_constant_override("separation", 4)
	var name_label := label(title, font)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	name_label.custom_minimum_size = Vector2(36, 0)
	var slider := HSlider.new()
	slider.min_value = 0
	slider.max_value = 100
	slider.step = 10
	slider.value = value
	slider.custom_minimum_size = Vector2(76, 12)
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var amount := label("%d%%" % value, font)
	amount.custom_minimum_size = Vector2(26, 0)
	amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	# While dragging, only the label follows; the setting changes on release.
	var state := {"dragging": false}
	slider.drag_started.connect(func(): state["dragging"] = true)
	slider.drag_ended.connect(func(_moved):
		state["dragging"] = false
		changed.call(int(slider.value)))
	slider.value_changed.connect(func(v):
		amount.text = "%d%%" % int(v)
		if not state["dragging"]:
			changed.call(int(v)))
	row.add_child(name_label)
	row.add_child(slider)
	row.add_child(amount)
	return row
