extends Node2D
## Sets up controls, the camera, the on-screen "Talk" button, the terminal and
## the beacon, and connects the NPC to the dialogue box.

const TILES_TEXTURE := preload("res://assets/art/tiny16/basictiles.png")
const TERMINAL_TILE := Vector2i(3, 8)   # wooden sign used as the station terminal
const BEACON_TILE := Vector2i(4, 7)     # torch used as the beacon
const TERMINAL_CELL := Vector2i(21, 7)
const BEACON_CELL := Vector2i(22, 7)

const KEYS := {
	"move_left": [KEY_LEFT, KEY_A],
	"move_right": [KEY_RIGHT, KEY_D],
	"move_up": [KEY_UP, KEY_W],
	"move_down": [KEY_DOWN, KEY_S],
	"interact": [KEY_E, KEY_SPACE, KEY_ENTER],
}

var _nearby_npc = null
var _dialogue_closed_at := -1000

@onready var world = $World
@onready var player = $World/Player
@onready var dialogue = $Dialogue

var _talk_button: Button
var _beacon: Sprite2D
var _beacon_light: PointLight2D


func _ready() -> void:
	_add_input_actions()
	_setup_camera()
	_add_prop(TERMINAL_TILE, TERMINAL_CELL, "Terminal")
	_beacon = _add_prop(BEACON_TILE, BEACON_CELL, "Beacon")
	_beacon.modulate = Color(0.35, 0.35, 0.45)
	_build_hud()
	$World/Ada.player_nearby_changed.connect(_on_npc_nearby)
	dialogue.closed.connect(_on_dialogue_closed)
	dialogue.mission_completed.connect(_on_mission_completed)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and _can_talk():
		get_viewport().set_input_as_handled()
		_start_talk()


func _can_talk() -> bool:
	# Ignore the key press that just closed the dialogue.
	return _nearby_npc != null and not dialogue.is_open() \
		and Time.get_ticks_msec() - _dialogue_closed_at > 250


func _start_talk() -> void:
	player.can_move = false
	_nearby_npc.face_toward(player.global_position)
	_talk_button.hide()
	dialogue.open_for(_nearby_npc)


func _on_npc_nearby(npc, is_near: bool) -> void:
	_nearby_npc = npc if is_near else null
	_talk_button.visible = is_near and not dialogue.is_open()


func _on_dialogue_closed() -> void:
	_dialogue_closed_at = Time.get_ticks_msec()
	player.can_move = true
	_talk_button.visible = _nearby_npc != null


func _on_mission_completed(mission_id: String) -> void:
	if _nearby_npc != null and _nearby_npc.mission_id == mission_id:
		_nearby_npc.mission_done = true
	if mission_id == "beacon":
		_beacon.modulate = Color.WHITE
		_beacon_light.enabled = true


func _add_input_actions() -> void:
	for action in KEYS:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for key in KEYS[action]:
			var event := InputEventKey.new()
			event.physical_keycode = key
			InputMap.action_add_event(action, event)


func _setup_camera() -> void:
	var camera: Camera2D = player.get_node("Camera")
	var size: Vector2i = world.pixel_size()
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = size.x
	camera.limit_bottom = size.y


## A one-tile prop that blocks movement, cut from basictiles.png.
func _add_prop(tile: Vector2i, cell: Vector2i, prop_name: String) -> Sprite2D:
	var body := StaticBody2D.new()
	body.name = prop_name
	body.position = Vector2(cell * 16) + Vector2(8, 14)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(12, 6)
	shape.shape = rect
	shape.position = Vector2(0, -2)
	body.add_child(shape)
	var sprite := Sprite2D.new()
	sprite.texture = TILES_TEXTURE
	sprite.region_enabled = true
	sprite.region_rect = Rect2(Vector2(tile * 16), Vector2(16, 16))
	sprite.position = Vector2(0, -6)
	body.add_child(sprite)
	if prop_name == "Beacon":
		_beacon_light = PointLight2D.new()
		_beacon_light.texture = _glow_texture()
		_beacon_light.color = Color("ffa300")
		_beacon_light.energy = 0.6
		_beacon_light.texture_scale = 0.9
		_beacon_light.position = Vector2(0, -10)
		_beacon_light.enabled = false
		body.add_child(_beacon_light)
	world.add_child(body)
	return sprite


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


func _build_hud() -> void:
	var hud := CanvasLayer.new()
	hud.layer = 5
	add_child(hud)

	var help := Label.new()
	help.text = "Move: arrows / WASD / hold screen    Talk: E"
	help.add_theme_font_size_override("font_size", 6)
	help.add_theme_color_override("font_color", Color("fff1e8"))
	help.add_theme_color_override("font_outline_color", Color("000000"))
	help.add_theme_constant_override("outline_size", 2)
	help.position = Vector2(4, 2)
	hud.add_child(help)

	# Visible credit required by the art license (CC-BY 4.0). See CREDITS.md.
	var credit := help.duplicate() as Label
	credit.text = "Art: Lanea Zimmerman, CC-BY 4.0"
	credit.add_theme_font_size_override("font_size", 5)
	credit.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	credit.offset_left = 4
	credit.offset_top = -10
	credit.offset_bottom = -2
	credit.grow_vertical = Control.GROW_DIRECTION_BEGIN
	hud.add_child(credit)

	_talk_button = Button.new()
	_talk_button.text = "Talk (E)"
	_talk_button.add_theme_font_size_override("font_size", 8)
	_talk_button.custom_minimum_size = Vector2(44, 18)
	_talk_button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_talk_button.offset_left = -50
	_talk_button.offset_top = -24
	_talk_button.offset_right = -6
	_talk_button.offset_bottom = -6
	_talk_button.focus_mode = Control.FOCUS_NONE
	_talk_button.pressed.connect(func(): if _can_talk(): _start_talk())
	_talk_button.hide()
	hud.add_child(_talk_button)
