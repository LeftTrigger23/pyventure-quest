class_name Controls
## Every key and controller button the game uses, in one place.
## Works with Xbox controllers and with PlayStation DualShock 4 and DualSense.
## Godot names controller buttons by position, so "A" is the bottom face button:
## A on Xbox, Cross on PlayStation.
## The button icons and controller pictures are from Kenney's Input Prompts
## (CC0); see CREDITS.md.

const DEADZONE := 0.4

## Keys that always work, whatever the player changes (physical keys, so they
## work on any keyboard layout). Esc also always opens the menu (ui_cancel).
const FIXED_KEYS := {
	"move_left": [KEY_LEFT],
	"move_right": [KEY_RIGHT],
	"move_up": [KEY_UP],
	"move_down": [KEY_DOWN],
	"interact": [KEY_SPACE, KEY_ENTER],
	"pause": [],
	"mute": [],
}
## The key the player can change for each action, and its default.
const DEFAULT_KEYS := {
	"move_up": KEY_W, "move_down": KEY_S, "move_left": KEY_A, "move_right": KEY_D,
	"interact": KEY_E, "pause": KEY_ESCAPE, "mute": KEY_M,
}
const KEY_ACTION_NAMES := {
	"move_up": "Walk up", "move_down": "Walk down", "move_left": "Walk left",
	"move_right": "Walk right", "interact": "Talk", "pause": "Game menu", "mute": "Sound",
}
## Keys that can't be chosen: they already do something fixed.
const RESERVED_KEYS := [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_SPACE, KEY_ENTER,
	KEY_KP_ENTER, KEY_1, KEY_2, KEY_3, KEY_KP_1, KEY_KP_2, KEY_KP_3, KEY_TAB, KEY_F11]
## How far the pointer moves for a full swipe across the touchpad, as a share
## of the window's width.
const TOUCHPAD_SPEED := 1.2
## Controller buttons for each action.
const PAD_BUTTONS := {
	"move_left": [JOY_BUTTON_DPAD_LEFT],
	"move_right": [JOY_BUTTON_DPAD_RIGHT],
	"move_up": [JOY_BUTTON_DPAD_UP],
	"move_down": [JOY_BUTTON_DPAD_DOWN],
	"interact": [JOY_BUTTON_A],
	"pause": [JOY_BUTTON_START],
	"mute": [JOY_BUTTON_BACK],
	"ui_accept": [JOY_BUTTON_A],
	"ui_cancel": [JOY_BUTTON_B],
}
## Left stick directions for walking.
const PAD_AXES := {
	"move_left": [JOY_AXIS_LEFT_X, -1.0],
	"move_right": [JOY_AXIS_LEFT_X, 1.0],
	"move_up": [JOY_AXIS_LEFT_Y, -1.0],
	"move_down": [JOY_AXIS_LEFT_Y, 1.0],
}

const KINDS := ["keyboard", "xbox", "ps4", "ps5"]
## Tab names. DualShock 4 (PS4) and DualSense (PS5) are separate controllers
## with their own pictures and icons: Share vs Create, and different Options.
const KIND_NAMES := {"keyboard": "Keyboard", "xbox": "Xbox", "ps4": "DualShock 4", "ps5": "DualSense"}
const KIND_TITLES := {"keyboard": "Keyboard and mouse", "xbox": "Xbox controller",
	"ps4": "DualShock 4 (PS4)", "ps5": "DualSense (PS5)"}
const PICTURES := {
	"xbox": "res://assets/controls/controller_xboxseries.svg",
	"ps4": "res://assets/controls/controller_playstation4.svg",
	"ps5": "res://assets/controls/controller_playstation5.svg",
	"keyboard": "res://assets/controls/keyboard.svg",
}
const MOUSE_PICTURE := "res://assets/controls/mouse.svg"
## The icon for each button on each controller.
const ICONS := {
	"xbox": {
		"stick": "xbox_stick_l", "dpad": "xbox_dpad", "a": "xbox_button_color_a",
		"b": "xbox_button_color_b", "start": "xbox_button_menu", "back": "xbox_button_view",
		"touchpad": "",
	},
	"ps4": {
		"stick": "playstation_stick_l", "dpad": "playstation_dpad", "a": "playstation_button_color_cross",
		"b": "playstation_button_color_circle", "start": "playstation4_button_options",
		"back": "playstation4_button_share", "touchpad": "playstation4_touchpad",
	},
	"ps5": {
		"stick": "playstation_stick_l", "dpad": "playstation_dpad", "a": "playstation_button_color_cross",
		"b": "playstation_button_color_circle", "start": "playstation5_button_options",
		"back": "playstation5_button_create", "touchpad": "playstation5_touchpad",
	},
}
## The controls page: [icons, what they do]. Keyboard rows use key names.
const PAD_ROWS := [
	[["stick", "dpad"], "Walk, and move between buttons"],
	[["a"], "Talk, open doors, continue, choose"],
	[["b"], "Back, close a menu"],
	[["start"], "Open the game menu"],
	[["back"], "Sound on or off"],
]
## PlayStation controllers only.
const TOUCHPAD_ROW := [["touchpad"], "Touchpad: slide to move the pointer, press to click"]
const KEY_NOTES := "Arrow keys, Space, Enter and Esc always work too. 1, 2, 3 pick an answer. Mouse: hold on the map to walk there, or click any button."

## The kind of controller used last: "keyboard", "xbox", "ps4" or "ps5".
static var last_kind := "keyboard"
## The player's chosen keys (see DEFAULT_KEYS).
static var keys := DEFAULT_KEYS.duplicate()
## Where each finger was on each touchpad last frame: {device: Vector2}.
static var _finger_at := {}
## When the touchpad was last pressed, so its own click isn't taken as the mouse.
static var _touchpad_pressed_at := -1000


## Add every key and button to Godot's input map. Safe to call again.
static func setup() -> void:
	for action in FIXED_KEYS:
		if not InputMap.has_action(action):
			InputMap.add_action(action, DEADZONE)
		for event in InputMap.action_get_events(action):
			if event is InputEventKey:
				InputMap.action_erase_event(action, event)
		for key in FIXED_KEYS[action] + [keys[action]]:
			var event := InputEventKey.new()
			event.physical_keycode = key
			InputMap.action_add_event(action, event)
	for action in PAD_BUTTONS:
		for button in PAD_BUTTONS[action]:
			var event := InputEventJoypadButton.new()
			event.button_index = button
			event.device = -1
			if not InputMap.action_has_event(action, event):
				InputMap.action_add_event(action, event)
	for action in PAD_AXES:
		var event := InputEventJoypadMotion.new()
		event.axis = PAD_AXES[action][0]
		event.axis_value = PAD_AXES[action][1]
		event.device = -1
		if not InputMap.action_has_event(action, event):
			InputMap.action_add_event(action, event)


# --- Changing keys ------------------------------------------------------------

static func load_keys(config: ConfigFile) -> void:
	keys = DEFAULT_KEYS.duplicate()
	for action in DEFAULT_KEYS:
		var key := int(config.get_value("keys", action, DEFAULT_KEYS[action]))
		if key > 0 and not key in RESERVED_KEYS and (key != KEY_ESCAPE or action == "pause"):
			keys[action] = key
	# A damaged file could give two actions the same key: go back to defaults.
	if keys.values().size() != _unique(keys.values()).size():
		keys = DEFAULT_KEYS.duplicate()


## Give `action` a new key. If another action had it, they swap. Returns an
## error message, or "" when it worked.
static func set_key(action: String, key: Key) -> String:
	if key in RESERVED_KEYS or (key == KEY_ESCAPE and action != "pause"):
		return "%s always does something else. Pick another key." % key_name(key)
	for other in keys:
		if other != action and keys[other] == key:
			keys[other] = keys[action]
	keys[action] = key
	setup()
	_save_keys()
	return ""


static func reset_keys() -> void:
	keys = DEFAULT_KEYS.duplicate()
	setup()
	_save_keys()


static func key_name(key: int) -> String:
	var short := {KEY_ESCAPE: "Esc", KEY_BACKSPACE: "Bksp", KEY_DELETE: "Del", KEY_SHIFT: "Shift",
		KEY_CTRL: "Ctrl", KEY_ALT: "Alt", KEY_META: "Cmd" if OS.get_name() == "macOS" else "Win",
		KEY_PAGEUP: "PgUp", KEY_PAGEDOWN: "PgDn", KEY_CAPSLOCK: "Caps"}
	return short.get(key, OS.get_keycode_string(key))


static func _save_keys() -> void:
	var config := ConfigFile.new()
	config.load(Game.SETTINGS_PATH)
	for action in keys:
		config.set_value("keys", action, keys[action])
	config.save(Game.SETTINGS_PATH)


static func _unique(values: Array) -> Array:
	var seen := []
	for v in values:
		if not v in seen:
			seen.append(v)
	return seen


# --- The PlayStation touchpad as a mouse ---------------------------------------

## Slide a finger on the touchpad to move the pointer, like a laptop's.
## Returns true if this made a different controller the one in use.
static func touchpad_move(window: Window) -> bool:
	var changed := false
	for device in Input.get_connected_joypads():
		if Input.get_joy_num_touchpads(device) < 1:
			continue
		var fingers := Input.get_joy_touchpad_fingers(device, 0)
		if fingers.is_empty():
			_finger_at.erase(device)
			continue
		var at := Input.get_joy_touchpad_finger_position(device, fingers[0], 0)
		if _finger_at.has(device):
			var moved: Vector2 = (at - _finger_at[device]) * TOUCHPAD_SPEED * window.size.x
			if moved.length() > 0.0:
				var size := Vector2(window.size)
				var pointer := (_pointer_in_window(window) + moved).clamp(Vector2.ZERO, size - Vector2.ONE)
				Input.warp_mouse(pointer)
				_touchpad_pressed_at = Time.get_ticks_msec()
				var kind := kind_of_device(device)
				changed = changed or kind != last_kind
				last_kind = kind
		_finger_at[device] = at
	return changed


## Pressing the touchpad clicks where the pointer is.
static func touchpad_click(event: InputEvent, viewport: Viewport) -> void:
	if not (event is InputEventJoypadButton and event.button_index == JOY_BUTTON_TOUCHPAD):
		return
	_touchpad_pressed_at = Time.get_ticks_msec()
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = event.pressed
	click.position = _pointer_in_window(viewport.get_window())
	click.global_position = click.position
	if event.pressed:
		click.button_mask = MOUSE_BUTTON_MASK_LEFT
	Input.parse_input_event(click)


## Where the pointer is, in the window's own pixels (what warp_mouse and
## system mouse events use, before the game's 320x180 scaling).
static func _pointer_in_window(window: Window) -> Vector2:
	return Vector2(DisplayServer.mouse_get_position() - window.position)


## The kind of controller for a connected device, from its name.
static func kind_of_device(device: int) -> String:
	return kind_of_name(Input.get_joy_name(device))


## The kind of controller from its name, such as "DualSense Wireless Controller".
static func kind_of_name(joy_name: String) -> String:
	var name := joy_name.to_lower()
	if name.contains("dualsense") or name.contains("ps5"):
		return "ps5"
	if name.contains("ps4") or name.contains("dualshock") or name.contains("playstation") \
			or name.contains("sony") or name.contains("ps3"):
		return "ps4"
	return "xbox"


## Note which kind of controller the player is using. Returns true if it changed.
static func note_event(event: InputEvent) -> bool:
	var kind := last_kind
	if event is InputEventKey:
		kind = "keyboard"
	elif event is InputEventMouseButton:
		# A click sent by the touchpad (touchpad_click) is still the controller.
		if Time.get_ticks_msec() - _touchpad_pressed_at > 300:
			kind = "keyboard"
	elif event is InputEventMouseMotion:
		# Moving the mouse brings the pointer back; the touchpad's own pointer
		# moves (touchpad_move) and tiny jitters don't count.
		if event.relative.length() > 2.0 and Time.get_ticks_msec() - _touchpad_pressed_at > 300:
			kind = "keyboard"
	elif event is InputEventJoypadButton:
		kind = kind_of_device(event.device)
	elif event is InputEventJoypadMotion and absf(event.axis_value) > 0.5:
		kind = kind_of_device(event.device)
	if kind == last_kind:
		return false
	last_kind = kind
	return true


## Hide the mouse pointer while a controller is in use (the touchpad too);
## show it again for the keyboard and mouse.
static func update_pointer() -> void:
	var mode := Input.MOUSE_MODE_VISIBLE if last_kind == "keyboard" else Input.MOUSE_MODE_HIDDEN
	if Input.mouse_mode != mode:
		Input.mouse_mode = mode


static func icon(kind: String, button: String) -> Texture2D:
	if not ICONS.has(kind) or ICONS[kind].get(button, "") == "":
		return null
	# load() reuses textures that are already loaded.
	return load("res://assets/controls/%s.svg" % ICONS[kind][button])
