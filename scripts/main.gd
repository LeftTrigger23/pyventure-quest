extends Node2D
## The game screen: loads a level, places the player, sends conversations to
## the stage content (Stage1, TrailStation), and shows the HUD.
## Esc saves and goes back to the title screen.

const KEYS := {
	"move_left": [KEY_LEFT, KEY_A],
	"move_right": [KEY_RIGHT, KEY_D],
	"move_up": [KEY_UP, KEY_W],
	"move_down": [KEY_DOWN, KEY_S],
	"interact": [KEY_E, KEY_SPACE, KEY_ENTER],
}
## Where the player arrives when walking through a door into a level.
const ARRIVALS := {
	"archive": Vector2i(28, 11),
	"trail_station": Vector2i(1, 7),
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
var _mute_button: Button
var _fade: ColorRect
var _beacon_light: PointLight2D


func _ready() -> void:
	_add_input_actions()
	_build_hud()
	dialogue.closed.connect(func(): _dialogue_closed_at = Time.get_ticks_msec())
	Game.progress_changed.connect(_update_hud)
	Audio.mute_changed.connect(func(_m): _update_hud())
	_load_level(Game.level_id, Game.spawn_cell)
	if start_new_game:
		start_new_game = false
		_busy = true
		player.can_move = false
		await Stage1.intro(self)
		_finish_talk()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not _busy:
		get_viewport().set_input_as_handled()
		_save_position()
		get_tree().change_scene_to_file("res://scenes/title.tscn")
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
	var bounds := Rect2i(Vector2i(1, 1), Vector2i(data["layout"][0].length() - 2, data["layout"].size() - 2))
	if not bounds.has_point(cell):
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
	_load_level(id, ARRIVALS[id])
	_save_position()
	tween = create_tween()
	tween.tween_property(_fade, "color:a", 0.0, 0.25)
	await tween.finished


func refresh_doors() -> void:
	if Game.level_id == "archive":
		level.set_door_open(Vector2i(29, 11), Stage1.door_open())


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


func _save_position() -> void:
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
	if Game.level_id == "archive":
		await Stage1.talk(thing.id, self)
	else:
		await TrailStation.talk(thing.id, self)
	refresh_doors()
	_finish_talk()


func _finish_talk() -> void:
	_busy = false
	player.can_move = true
	_dialogue_closed_at = Time.get_ticks_msec()
	_save_position()
	_update_talk_button()


func _update_talk_button() -> void:
	var thing = _closest()
	_talk_button.visible = thing != null and not _busy
	if thing != null:
		var verb := "Open" if thing.is_door else ("Read" if thing.sprite is Sprite2D else "Talk")
		_talk_button.text = verb + " (E)"


# --- HUD ----------------------------------------------------------------------

func _update_hud() -> void:
	var data: Dictionary = Levels.ALL.get(Game.level_id, Levels.ARCHIVE)
	_title_label.text = data["title"]
	var parts := []
	if Game.level_id == "archive":
		parts.append("Lessons %d/4" % Stage1.lessons_done())
	if Game.is_done(Stage1.TEST_ID):
		parts.append("Badge ✓")
	if Game.is_done(Stage1.OPTIONAL_ID):
		parts.append("★ Binary")
	_progress_label.text = "   ".join(parts)
	_mute_button.text = "Sound: off" if Audio.muted else "Sound: on"


func _build_hud() -> void:
	var hud := CanvasLayer.new()
	hud.layer = 5
	add_child(hud)

	_title_label = _hud_label(7)
	_title_label.position = Vector2(4, 2)
	hud.add_child(_title_label)

	_progress_label = _hud_label(7)
	_progress_label.position = Vector2(4, 12)
	hud.add_child(_progress_label)

	_mute_button = _hud_button("Sound: on")
	_mute_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_mute_button.offset_left = -50
	_mute_button.offset_right = -4
	_mute_button.offset_top = 2
	_mute_button.offset_bottom = 12
	_mute_button.add_theme_font_size_override("font_size", 6)
	_mute_button.pressed.connect(Audio.toggle_mute)
	hud.add_child(_mute_button)

	_talk_button = _hud_button("Talk (E)")
	_talk_button.custom_minimum_size = Vector2(44, 18)
	_talk_button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_talk_button.offset_left = -52
	_talk_button.offset_top = -24
	_talk_button.offset_right = -6
	_talk_button.offset_bottom = -6
	_talk_button.pressed.connect(func(): if _can_talk(): _talk())
	_talk_button.hide()
	hud.add_child(_talk_button)

	var fade_layer := CanvasLayer.new()
	fade_layer.layer = 20
	add_child(fade_layer)
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade_layer.add_child(_fade)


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
	return button


func _add_input_actions() -> void:
	for action in KEYS:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
			for key in KEYS[action]:
				var event := InputEventKey.new()
				event.physical_keycode = key
				InputMap.action_add_event(action, event)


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
