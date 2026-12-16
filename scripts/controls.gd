class_name Controls
## Every key and controller button the game uses, in one place.
## Works with Xbox controllers, PlayStation DualShock 4 and DualSense, and the
## Nintendo Switch Pro and Switch 2 Pro Controllers.
## Godot names controller buttons by position, so "A" is the bottom face button:
## A on Xbox, Cross on PlayStation, B on Nintendo. Nintendo controllers keep
## their own layout here, as on a Switch: A (the right button) confirms and B
## (the bottom one) goes back. See FACE_ACTIONS.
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
	"pause": [JOY_BUTTON_START],
	"mute": [JOY_BUTTON_BACK],
}
## Confirm and back: the bottom and right face buttons, swapped on Nintendo
## controllers. "confirm" is A on Xbox, Cross on PlayStation, A on Nintendo.
const FACE_ACTIONS := {"interact": "confirm", "ui_accept": "confirm", "ui_cancel": "back"}
## Nintendo's USB vendor ID, and the product IDs of the controllers it makes.
const NINTENDO_VENDOR := 0x057e
const SWITCH2_PRODUCTS := [0x2069, 0x2066, 0x2067, 0x2073]
const SWITCH_PRODUCTS := [0x2009, 0x2006, 0x2007, 0x200e]
## Left stick directions for walking.
const PAD_AXES := {
	"move_left": [JOY_AXIS_LEFT_X, -1.0],
	"move_right": [JOY_AXIS_LEFT_X, 1.0],
	"move_up": [JOY_AXIS_LEFT_Y, -1.0],
	"move_down": [JOY_AXIS_LEFT_Y, 1.0],
}

const KINDS := ["keyboard", "xbox", "ps4", "ps5", "switch", "switch2"]
## Tab names. DualShock 4 (PS4) and DualSense (PS5) are separate controllers
## with their own pictures and icons: Share vs Create, and different Options.
## So are the Switch Pro and Switch 2 Pro Controllers (the Switch 2's has a
## C button and GL/GR buttons on the back, which this game doesn't use).
const KIND_NAMES := {"keyboard": "Keyboard", "xbox": "Xbox", "ps4": "DualShock 4", "ps5": "DualSense",
	"switch": "Switch Pro", "switch2": "Switch 2 Pro"}
const NINTENDO_KINDS := ["switch", "switch2"]
const PICTURES := {
	"xbox": "res://assets/controls/controller_xboxseries.svg",
	"ps4": "res://assets/controls/controller_playstation4.svg",
	"ps5": "res://assets/controls/controller_playstation5.svg",
	"switch": "res://assets/controls/controller_switch_pro.svg",
	"switch2": "res://assets/controls/controller_switch2_pro.svg",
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
	"switch": {
		"stick": "switch_stick_l", "dpad": "switch_dpad", "a": "switch_button_a",
		"b": "switch_button_b", "start": "switch_button_plus", "back": "switch_button_minus",
		"touchpad": "",
	},
	"switch2": {
		"stick": "switch_stick_l", "dpad": "switch_dpad", "a": "switch_button_a",
		"b": "switch_button_b", "start": "switch_button_plus", "back": "switch_button_minus",
		"touchpad": "",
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
## Nintendo controllers only: their A and B are the other way round.
# By letter only: some third-party pads in Switch mode report the same IDs as
# a real Switch Pro Controller but put A at the bottom.
const NINTENDO_ROW := [[], "A and B work by their printed letters."]
## PlayStation controllers only.
const TOUCHPAD_ROW := [["touchpad"], "Touchpad: slide to move the pointer, press to click"]
const KEY_NOTES := "Arrow keys, Space, Enter and Esc always work too. 1, 2, 3 pick an answer. Mouse: hold on the map to walk there, or click any button."

## Tests set this so the real mouse (moved by a person or the system during a
## test) can't switch hints; the tests' own mouse events use TEST_DEVICE.
static var ignore_real_mouse := false
const TEST_DEVICE := 77

## Tests pretend a device is a given kind: {device: kind}.
static var kind_overrides := {}

## The kind of controller used last: "keyboard", "xbox", "ps4", "ps5",
## "switch" or "switch2".
static var last_kind := "keyboard"
## Within "keyboard": true when the mouse was used last, so hints can show
## a click instead of a key.
static var using_mouse := false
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
	bind_face_buttons()
	for action in PAD_AXES:
		var event := InputEventJoypadMotion.new()
		event.axis = PAD_AXES[action][0]
		event.axis_value = PAD_AXES[action][1]
		event.device = -1
		if not InputMap.action_has_event(action, event):
			InputMap.action_add_event(action, event)


## Bind confirm and back. With only Xbox and PlayStation controllers, one
## binding covers every device. With a Nintendo controller connected, each
## controller gets its own, so the Switch's A (right) confirms while an Xbox
## pad's A (bottom) still does too. Called again when controllers connect.
static func bind_face_buttons() -> void:
	for action in FACE_ACTIONS:
		if not InputMap.has_action(action):
			InputMap.add_action(action, DEADZONE)
		for event in InputMap.action_get_events(action):
			if event is InputEventJoypadButton and event.button_index in [JOY_BUTTON_A, JOY_BUTTON_B]:
				InputMap.action_erase_event(action, event)
	var devices: Array = Input.get_connected_joypads()
	for device in kind_overrides:
		if not device in devices:
			devices.append(device)
	var any_nintendo := devices.any(func(d): return kind_of_device(d) in NINTENDO_KINDS)
	if not any_nintendo:
		devices = [-1]
	for device in devices:
		var nintendo: bool = device != -1 and kind_of_device(device) in NINTENDO_KINDS
		for action in FACE_ACTIONS:
			var confirm: bool = FACE_ACTIONS[action] == "confirm"
			var event := InputEventJoypadButton.new()
			event.device = device
			# Positional names: JOY_BUTTON_A is the bottom button, B the right.
			event.button_index = JOY_BUTTON_A if confirm != nintendo else JOY_BUTTON_B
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
	if kind_overrides.has(device):
		return kind_overrides[device]
	var info := Input.get_joy_info(device)
	if int(info.get("vendor_id", 0)) == NINTENDO_VENDOR:
		var product := int(info.get("product_id", 0))
		if product in SWITCH2_PRODUCTS:
			return "switch2"
		if product in SWITCH_PRODUCTS:
			return "switch"
	return kind_of_name(Input.get_joy_name(device))


## The kind of controller from its name, such as "DualSense Wireless Controller".
static func kind_of_name(joy_name: String) -> String:
	var name := joy_name.to_lower()
	if name.contains("switch 2") or name.contains("switch2"):
		return "switch2"
	if name.contains("switch") or name.contains("nintendo") or name.contains("joy-con"):
		return "switch"
	if name.contains("dualsense") or name.contains("ps5"):
		return "ps5"
	if name.contains("ps4") or name.contains("dualshock") or name.contains("playstation") \
			or name.contains("sony") or name.contains("ps3"):
		return "ps4"
	return "xbox"


## Note which kind of controller the player is using, and whether the mouse
## or the keys were used last. Returns true if either changed.
static func note_event(event: InputEvent) -> bool:
	var kind := last_kind
	var mouse := using_mouse
	if ignore_real_mouse and (event is InputEventMouse) and event.device != TEST_DEVICE:
		return false
	if event is InputEventKey:
		kind = "keyboard"
		mouse = false
	elif event is InputEventMouseButton:
		# A click sent by the touchpad (touchpad_click) is still the controller.
		if Time.get_ticks_msec() - _touchpad_pressed_at > 300:
			kind = "keyboard"
			mouse = true
	elif event is InputEventMouseMotion:
		# Moving the mouse brings the pointer back; the touchpad's own pointer
		# moves (touchpad_move) and tiny jitters don't count.
		if event.relative.length() > 2.0 and Time.get_ticks_msec() - _touchpad_pressed_at > 300:
			kind = "keyboard"
			mouse = true
	elif event is InputEventJoypadButton:
		kind = kind_of_device(event.device)
	elif event is InputEventJoypadMotion and absf(event.axis_value) > 0.5:
		kind = kind_of_device(event.device)
	if kind == last_kind and mouse == using_mouse:
		return false
	last_kind = kind
	using_mouse = mouse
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
