extends Node2D
## The game screen: loads a level, places the player, sends conversations to
## the stage content (Stage1, Stage2), and shows the HUD.
## Esc (or the Menu button) opens the game menu: Resume, Save, settings,
## Save and exit.

## Where the player arrives when walking through a door into a level.
const ARRIVALS := {
	"archive": Vector2i(28, 11),
	"trail_station": Vector2i(1, 11),
	"citadel": Vector2i(1, 10),
}
## Where the player arrives when coming back through a door from `key`.
const RETURNS := {
	"citadel": Vector2i(38, 11),
}

## Set by the title screen before the scene starts.
static var start_new_game := false

var _nearby: Array = []
var _busy := false
var _dialogue_closed_at := -1000

@onready var level = $Level
@onready var player = $Level/Player
@onready var dialogue = $Dialogue

var _talk_button: Button
var _title_label: Label
var _progress_label: Label
var _menu_button: Button
var _menu: Control
var _menu_note: Label
var _exit_unsaved_button: Button
var _resume_button: Button
var _menu_main: Control
var _menu_settings: Control
var _fade: ColorRect
var _beacon_light: PointLight2D
## Set after warning once about quitting with unsaved progress.
var quit_box: QuitBox


func _ready() -> void:
	Controls.setup()
	_build_hud()
	quit_box = QuitBox.new()
	quit_box.save_game = save_now
	add_child(quit_box)
	dialogue.closed.connect(func(): _dialogue_closed_at = Time.get_ticks_msec())
	Game.progress_changed.connect(_update_hud)
	_load_level(Game.level_id, Game.spawn_cell)
	if start_new_game:
		start_new_game = false
		_busy = true
		player.can_move = false
		await Stage1.intro(self)
		_finish_talk()


func _unhandled_input(event: InputEvent) -> void:
	var back := event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause")
	if back and (not _busy or _menu.visible):
		get_viewport().set_input_as_handled()
		if _menu.visible and _menu_settings.visible:
			_show_menu_settings(false)
		else:
			_toggle_menu(not _menu.visible)
	elif event.is_action_pressed("interact") and _can_talk():
		get_viewport().set_input_as_handled()
		_talk()


# --- Levels -------------------------------------------------------------------

func _load_level(id: String, cell: Vector2i) -> void:
	var data: Dictionary = Levels.ALL.get(id, Levels.ARCHIVE)
	_nearby.clear()
	level.build(data)
	for thing in level.things.values():
		thing.player_nearby_changed.connect(_on_nearby)
	if not _is_free(data, cell):
		cell = data["spawn"]
	player.global_position = level.cell_to_feet(cell)
	player.face("down")
	var camera: Camera2D = player.get_node("Camera")
	var size: Vector2i = level.pixel_size()
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = size.x
	camera.limit_bottom = size.y
	camera.reset_smoothing()
	Game.level_id = data["id"]
	Audio.play_music(data["music"])
	refresh_doors()
	refresh_props()
	_update_hud()


## Walk through a door: fade out, switch level, fade in, save.
func go_to_level(id: String) -> void:
	Audio.play("door")
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", 1.0, 0.25)
	await tween.finished
	var from := Game.level_id
	var cell: Vector2i = ARRIVALS[id]
	if id == "trail_station" and RETURNS.has(from):
		cell = RETURNS[from]
	_load_level(id, cell)
	_note_position()
	tween = create_tween()
	tween.tween_property(_fade, "color:a", 0.0, 0.25)
	await tween.finished


func refresh_doors() -> void:
	var stage = _stage()
	for thing in level.things.values():
		if thing.is_door:
			level.set_door_open(Vector2i(thing.position / 16.0), stage.is_door_open(thing.id))


## The stage script for the current level.
func _stage():
	match Game.level_id:
		"trail_station": return Stage2
		"citadel": return Stage3
	return Stage1


## True if the player can stand on `cell`: inside the map, not on a solid
## tile, and not on a thing. Saves from older versions can point elsewhere.
func _is_free(data: Dictionary, cell: Vector2i) -> bool:
	var rows: Array = data["layout"]
	if cell.y < 1 or cell.y >= rows.size() - 1 or cell.x < 1 or cell.x >= rows[0].length() - 1:
		return false
	var tiles: Array = Levels.LEGEND.get(rows[cell.y][cell.x], [null, null])
	if tiles[0] == null or tiles[0] in Levels.SOLID or (tiles[1] != null and tiles[1] in Levels.SOLID):
		return false
	for info in data["things"]:
		if info["cell"] == cell:
			return false
	return true


func refresh_props() -> void:
	if not level.things.has("beacon"):
		return
	var beacon = level.things["beacon"]
	var lit := Game.is_done("beacon")
	beacon.sprite.modulate = Color.WHITE if lit else Color(0.35, 0.35, 0.45)
	if _beacon_light == null or not is_instance_valid(_beacon_light):
		_beacon_light = PointLight2D.new()
		_beacon_light.texture = _glow_texture()
		_beacon_light.color = Color("ffa300")
		_beacon_light.energy = 0.6
		_beacon_light.texture_scale = 0.9
		_beacon_light.position = Vector2(0, -10)
		beacon.add_child(_beacon_light)
	_beacon_light.enabled = lit


## Remember where the player stands; saved now only if autosave is on.
func _note_position() -> void:
	Game.spawn_cell = Vector2i(player.global_position / 16.0)
	Game.changed()


func save_now() -> void:
	Game.spawn_cell = Vector2i(player.global_position / 16.0)
	Game.save_game()


# --- Talking ------------------------------------------------------------------

func _on_nearby(thing, is_near: bool) -> void:
	if is_near and not thing in _nearby:
		_nearby.append(thing)
	elif not is_near:
		_nearby.erase(thing)
	_update_talk_button()


func _closest():
	var best = null
	for thing in _nearby:
		if is_instance_valid(thing) and (best == null or
				thing.global_position.distance_to(player.global_position) < best.global_position.distance_to(player.global_position)):
			best = thing
	return best


func _can_talk() -> bool:
	return not _busy and _closest() != null and Time.get_ticks_msec() - _dialogue_closed_at > 250


func _talk() -> void:
	var thing = _closest()
	_busy = true
	player.can_move = false
	_talk_button.hide()
	thing.face_toward(player.global_position)
	await _stage().talk(thing.id, self)
	refresh_doors()
	_finish_talk()


func _finish_talk() -> void:
	_busy = false
	player.can_move = true
	_dialogue_closed_at = Time.get_ticks_msec()
	_note_position()
	_update_talk_button()


func _update_talk_button() -> void:
	var thing = _closest()
	_talk_button.visible = thing != null and not _busy
	if thing != null:
		var verb := "Open" if thing.is_door else ("Read" if thing.sprite is Sprite2D else "Talk")
		_set_hint(_talk_button, verb, "a", Controls.key_name(Controls.keys["interact"]))


## Show a button's hint: "Talk (E)" on the keyboard, or "Talk" and the
## controller's button icon.
func _set_hint(button: Button, verb: String, pad_button: String, key: String) -> void:
	var pad_icon := Controls.icon(Controls.last_kind, pad_button)
	button.icon = pad_icon
	button.text = verb if pad_icon else "%s (%s)" % [verb, key]


func _on_input_kind_changed() -> void:
	_set_hint(_menu_button, "Menu", "start", Controls.key_name(Controls.keys["pause"]))
	_update_talk_button()


# --- HUD ----------------------------------------------------------------------

func _update_hud() -> void:
	var data: Dictionary = Levels.ALL.get(Game.level_id, Levels.ARCHIVE)
	_title_label.text = data["title"]
	var stage = _stage()
	var parts := ["Lessons %d/%d" % [stage.lessons_done(), stage.LESSONS.size()]]
	if Game.is_done(stage.TEST_ID):
		parts.append("Badge ✓")
	var stars := []
	for id in stage.OPTIONALS:
		if Game.is_done(id):
			stars.append("★ " + stage.OPTIONALS[id])
	# Stars go on their own line so the row stays clear of the Menu button.
	_progress_label.text = "   ".join(parts)
	if not stars.is_empty():
		_progress_label.text += "\n" + "  ".join(stars)


func _build_hud() -> void:
	var hud := CanvasLayer.new()
	hud.layer = 5
	add_child(hud)

	_title_label = _hud_label(7)
	_title_label.position = Vector2(4, 2)
	hud.add_child(_title_label)

	_progress_label = _hud_label(7)
	_progress_label.position = Vector2(4, 12)
	# Wraps rather than running under the Menu button.
	_progress_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_progress_label.custom_minimum_size = Vector2(200, 0)
	hud.add_child(_progress_label)

	_menu_button = _hud_button("Menu (Esc)")
	_menu_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	# Grows to the left to fit its text (keys and fonts can make it longer).
	_menu_button.offset_left = -4
	_menu_button.offset_right = -4
	_menu_button.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_menu_button.offset_top = 2
	_menu_button.offset_bottom = 12
	_menu_button.add_theme_font_size_override("font_size", 6)
	_menu_button.pressed.connect(func(): if not _busy: _toggle_menu(true))
	hud.add_child(_menu_button)
	_build_menu()

	_talk_button = _hud_button("Talk (E)")
	_talk_button.custom_minimum_size = Vector2(44, 18)
	_talk_button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_talk_button.offset_left = -6
	_talk_button.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_talk_button.offset_top = -24
	_talk_button.offset_right = -6
	_talk_button.offset_bottom = -6
	_talk_button.pressed.connect(func(): if _can_talk(): _talk())
	_talk_button.hide()
	hud.add_child(_talk_button)
	Game.input_kind_changed.connect(_on_input_kind_changed)
	_on_input_kind_changed.call_deferred()

	var fade_layer := CanvasLayer.new()
	fade_layer.layer = 20
	add_child(fade_layer)
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade_layer.add_child(_fade)


# --- Game menu ----------------------------------------------------------------

func _build_menu() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	_menu = Control.new()
	_menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_menu.hide()
	layer.add_child(_menu)
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.5)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_menu.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_menu.add_child(center)
	var panel := PanelContainer.new()
	UI.style_panel(panel)
	center.add_child(panel)
	var pages := VBoxContainer.new()
	panel.add_child(pages)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	pages.add_child(box)
	_menu_main = box
	box.add_child(UI.label("Game menu", 8, UI.ACCENT))
	var resume := UI.button("Resume", 110, 12, 7)
	resume.pressed.connect(_toggle_menu.bind(false))
	_resume_button = resume
	var save := UI.button("Save", 110, 12, 7)
	save.pressed.connect(func():
		save_now()
		Audio.play("correct")
		_menu_note.add_theme_color_override("font_color", Color("00e436"))
		_menu_note.text = "Saved!"
		_refresh_menu())
	var settings := UI.button("Settings", 110, 12, 7)
	settings.pressed.connect(_show_menu_settings.bind(true))
	box.add_child(resume)
	box.add_child(save)
	box.add_child(settings)
	var save_exit := UI.button("Save and exit", 110, 12, 7)
	save_exit.pressed.connect(func():
		save_now()
		_exit_to_title())
	box.add_child(save_exit)
	_exit_unsaved_button = UI.button("Exit without saving", 110, 12, 7)
	_exit_unsaved_button.pressed.connect(_exit_to_title)
	box.add_child(_exit_unsaved_button)
	_menu_note = UI.label("", 7, Color("00e436"))
	# Wrap long notes (the unsaved warning) instead of widening the menu.
	_menu_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_menu_note.custom_minimum_size = Vector2(140, 0)
	box.add_child(_menu_note)

	_menu_settings = VBoxContainer.new()
	_menu_settings.add_theme_constant_override("separation", 2)
	_menu_settings.hide()
	pages.add_child(_menu_settings)
	_menu_settings.add_child(UI.label("Settings", 8, UI.ACCENT))
	UI.add_settings(_menu_settings, true)
	var back := UI.button("Back", 150, 12, 7)
	back.pressed.connect(_show_menu_settings.bind(false))
	_menu_settings.add_child(back)
	pages.add_child(HintBar.new())


## Switch the game menu between its main page and the settings page.
func _show_menu_settings(on: bool) -> void:
	Audio.play("select")
	_menu_main.visible = not on
	_menu_settings.visible = on
	if on:
		_menu_settings.find_child("TextSize", true, false).grab_focus.call_deferred()
	else:
		_resume_button.grab_focus.call_deferred()
		_refresh_menu()


func _toggle_menu(open: bool) -> void:
	Audio.play("select")
	_menu.visible = open
	_busy = open
	# The menu panel would cover part of the stage name and progress.
	_title_label.visible = not open
	_progress_label.visible = not open
	player.can_move = not open
	_menu_button.visible = not open
	_update_talk_button()
	if open:
		_menu_main.show()
		_menu_settings.hide()
		_menu_note.text = ""
		_refresh_menu()
		_resume_button.grab_focus.call_deferred()
	else:
		_dialogue_closed_at = Time.get_ticks_msec()


func _refresh_menu() -> void:
	# Only offered when there is something to lose: autosave off and unsaved progress.
	_exit_unsaved_button.visible = not Game.autosave and Game.unsaved


## After the ending: save (always) and go back to the title screen.
func finish_game() -> void:
	save_now()
	_exit_to_title()


## Called by Audio when the window is closed or Cmd+Q is pressed. With
## autosave off and unsaved progress, the first try opens the game menu with
## a warning instead; closing again quits without saving.
## With autosave off and unsaved progress, the first close shows the quit box
## (even mid-conversation); closing again while it shows quits.
func allow_quit() -> bool:
	if Game.autosave or not Game.unsaved:
		return true
	if quit_box.visible:
		quit_box.quit_game.call()
	else:
		quit_box.open()
	return false


func _exit_to_title() -> void:
	# Tests set this so the game stays on screen after the ending.
	if has_meta("test_no_exit"):
		return
	Audio.play("select")
	get_tree().change_scene_to_file("res://scenes/title.tscn")


func _hud_label(size: int) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", Color("fff1e8"))
	label.add_theme_color_override("font_outline_color", Color("000000"))
	label.add_theme_constant_override("outline_size", 2)
	return label


func _hud_button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 8)
	button.add_theme_constant_override("icon_max_width", 10)
	button.expand_icon = false
	button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	return button


func _glow_texture() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1, 1, 1, 1))
	gradient.set_color(1, Color(1, 1, 1, 0))
	var tex := GradientTexture2D.new()
	tex.gradient = gradient
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.width = 64
	tex.height = 64
	return tex
