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
	var box := Look.panel(Color("1d2b53"), Color("fff1e8"))
	box.set_content_margin_all(5)
	return box


## Give a panel the menu style, and keep it up to date when high contrast
## is switched on or off.
static func style_panel(panel: Control) -> void:
	panel.add_theme_stylebox_override("panel", panel_style())
	var restyle := func(): panel.add_theme_stylebox_override("panel", panel_style())
	Game.display_changed.connect(restyle)
	panel.tree_exited.connect(func():
		if Game.display_changed.is_connected(restyle):
			Game.display_changed.disconnect(restyle))


## Add every setting to `box`, in two columns. Left: text size, text speed,
## font and contrast. Right: music and effects volume, sound on/off and
## autosave. Below: the Controls page. `compact` makes smaller rows for the
## game menu.
static func add_settings(box: Container, compact := false) -> void:
	var height := 12 if compact else 14
	var font := 7
	var width := 128
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 2)
	box.add_child(grid)
	var cycle := func(name: String) -> Button:
		var b := button("", width, height, font)
		b.name = name
		return b
	var text_size: Button = cycle.call("TextSize")
	var text_speed: Button = cycle.call("TextSpeed")
	var font_button: Button = cycle.call("Font")
	var contrast: Button = cycle.call("Contrast")
	var sound: Button = cycle.call("Sound")
	var autosave: Button = cycle.call("Autosave")
	var window: Button = cycle.call("Window")
	var refresh := func():
		text_size.text = "Text size: " + Game.TEXT_SIZES[Game.text_size]
		text_speed.text = "Text speed: " + Game.TEXT_SPEEDS[Game.text_speed]
		font_button.text = "Font: " + Game.FONTS[Game.font_choice]
		contrast.text = "High contrast: " + ("on" if Game.high_contrast else "off")
		sound.text = "Sound: " + ("off" if Audio.muted else "on")
		autosave.text = "Autosave: " + ("on" if Game.autosave else "off")
		window.text = "Window: " + Game.window_label(Game.window_choice)
	refresh.call()
	var on_press := func(b: Button, action: Callable):
		b.pressed.connect(func():
			Audio.play("select")
			action.call()
			refresh.call())
	on_press.call(text_size, func(): Game.set_text_size((Game.text_size + 1) % Game.TEXT_SIZES.size()))
	on_press.call(text_speed, func(): Game.set_display("text_speed", (Game.text_speed + 1) % Game.TEXT_SPEEDS.size()))
	on_press.call(font_button, func(): Game.set_display("font", (Game.font_choice + 1) % Game.FONTS.size()))
	on_press.call(contrast, func(): Game.set_display("high_contrast", not Game.high_contrast))
	on_press.call(sound, func(): Audio.toggle_mute())
	on_press.call(autosave, func(): Game.set_autosave(not Game.autosave))
	on_press.call(window, func():
		var choices := Game.window_choices()
		var at := choices.find(Game.window_choice)
		Game.set_window(choices[(at + 1) % choices.size()]))
	# F11 changes full screen; keep the button's text in step.
	var on_display := func(): refresh.call()
	Game.display_changed.connect(on_display)
	window.tree_exited.connect(func():
		if Game.display_changed.is_connected(on_display):
			Game.display_changed.disconnect(on_display))
	# Muting with M or the controller updates the Sound button too.
	var on_mute := func(_muted): refresh.call()
	Audio.mute_changed.connect(on_mute)
	sound.tree_exited.connect(func():
		if Audio.mute_changed.is_connected(on_mute):
			Audio.mute_changed.disconnect(on_mute))
	var music := slider_row("Music", Audio.music_volume, font, func(v): Audio.set_music_volume(v))
	var effects := slider_row("Effects", Audio.sfx_volume, font, func(v):
		Audio.set_sfx_volume(v)
		Audio.play("select"))
	for control in [text_size, music, text_speed, effects, font_button, sound, contrast, autosave]:
		grid.add_child(control)
	var controls := button("Controls: keys, controllers", width, height, font)
	controls.name = "Controls"
	controls.pressed.connect(func():
		Audio.play("select")
		ControlsPage.open(controls))
	# Window size only matters on a computer; on phones Controls spans the row.
	if OS.has_feature("pc"):
		grid.add_child(window)
		grid.add_child(controls)
	else:
		window.queue_free()
		controls.custom_minimum_size.x = width * 2 + 6
		controls.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		box.add_child(controls)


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
	slider.custom_minimum_size = Vector2(60, 12)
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
