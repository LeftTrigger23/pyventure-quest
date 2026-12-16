extends Node
## Autoload "Game": the player's progress and the save slots.
##
## There are SLOTS save slots (user://save_1.json ...). Each holds the
## player's name, progress, level and position, and when it was last played.
## With autosave on (the default, changed in Settings), progress is saved after
## every lesson and door; with it off, only Save in the menu writes the file.

signal progress_changed
signal text_size_changed

## Text size choices for dialogue and their font sizes (the screen is 320x180).
const TEXT_SIZES := ["Normal", "Large", "Extra large"]
const TEXT_FONT_SIZES := [8, 10, 12]

const SLOTS := 3
const SAVE_VERSION := 2
const SETTINGS_PATH := "user://settings.cfg"
## The single save file of v0.1 (in save_folder), moved into slot 1 the first time.
const OLD_SAVE_NAME := "save.json"
const NAME_MAX := 12

## Completed things, by id: lessons ("computer"), optional topics ("binary"),
## stage tests ("stage1_test"), missions ("beacon").
var done: Dictionary = {}
var level_id := "archive"
## Where the player stands in the current level, in tiles.
var spawn_cell := Vector2i(-1, -1)
var player_name := "Player"
## The save slot in use: 1 to SLOTS. Tests use slot 0, which menus never show.
var slot := 1
var autosave := true
## Index into TEXT_SIZES.
var text_size := 0
## Where save files live. Tests point this at their own folder.
var save_folder := "user://"
## True when there is progress that hasn't been written to the save file.
var unsaved := false

## The player switched between the keyboard and a controller (see Controls).
signal input_kind_changed
## Text speed, font or contrast changed in Settings.
signal display_changed

const TEXT_SPEEDS := ["Instant", "Fast", "Slow"]
## Letters per second for each text speed (0 = all at once).
const TEXT_SPEED_RATES := [0, 60, 25]
const FONTS := ["Standard", "OpenDyslexic"]
## Index into TEXT_SPEEDS.
var text_speed := 0
## Index into FONTS.
var font_choice := 0
var high_contrast := false


func _ready() -> void:
	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)
	autosave = bool(config.get_value("game", "autosave", true))
	text_size = clampi(int(config.get_value("display", "text_size", 0)), 0, TEXT_SIZES.size() - 1)
	text_speed = clampi(int(config.get_value("display", "text_speed", 0)), 0, TEXT_SPEEDS.size() - 1)
	font_choice = clampi(int(config.get_value("display", "font", 0)), 0, FONTS.size() - 1)
	high_contrast = bool(config.get_value("display", "high_contrast", false))
	window_choice = str(config.get_value("display", "window", "auto"))
	if window_choice != "fullscreen":
		_windowed_choice = window_choice
	Controls.load_keys(config)
	Controls.setup()
	# A Switch controller plugged in mid-game gets its A/B layout at once.
	Input.joy_connection_changed.connect(func(_device, _connected): Controls.bind_face_buttons())
	Look.apply(get_tree().root)
	apply_window.call_deferred()
	_move_old_save()


## Common window sizes, all whole-number scales of the game's 320x180, so the
## pixels stay sharp: 3x, 4x (720p), 5x (900p), 6x (1080p), 8x (1440p) and
## 12x (4K). Other screens (1366x768, 16:10, 4:3, ultrawide) work too: the
## game shows a little more of the map instead of stretching.
const WINDOW_SIZES := [Vector2i(960, 540), Vector2i(1280, 720), Vector2i(1600, 900),
	Vector2i(1920, 1080), Vector2i(2560, 1440), Vector2i(3840, 2160)]
## Room left for the title bar when checking that a window fits.
const TITLE_BAR := 40

## "auto" (fit the screen), a size such as "1920x1080", or "fullscreen".
var window_choice := "auto"
## The last windowed choice, for leaving full screen with F11.
var _windowed_choice := "auto"
## Tests leave the window alone unless they set this.
var window_changes_in_tests := false


## The window choices this screen can show: auto, the sizes that fit, and
## full screen.
func window_choices() -> Array:
	var usable := DisplayServer.screen_get_usable_rect(get_window().current_screen).size
	var choices := ["auto"]
	for size in WINDOW_SIZES:
		if size.x <= usable.x and size.y + TITLE_BAR <= usable.y:
			choices.append("%dx%d" % [size.x, size.y])
	choices.append("fullscreen")
	return choices


func window_label(choice: String) -> String:
	match choice:
		"auto": return "Fit screen"
		"fullscreen": return "Full screen"
	return choice.replace("x", "×")


## Choose a window size or full screen, save it and apply it.
func set_window(choice: String) -> void:
	window_choice = choice
	if choice != "fullscreen":
		_windowed_choice = choice
	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)
	config.set_value("display", "window", choice)
	config.save(SETTINGS_PATH)
	apply_window()


## Apply window_choice. "auto" picks the largest sharp size that fills at
## most 85% of the screen (a 1366x768 laptop gets 960x540, a 2560x1440
## screen 1920x1080). A saved size that no longer fits (another screen)
## falls back to auto. Tests keep their 1280x720 window.
func apply_window() -> void:
	if not OS.has_feature("pc"):
		return
	var scene := get_tree().current_scene
	if scene and scene.scene_file_path.begins_with("res://tests/") and not window_changes_in_tests:
		return
	var window := get_window()
	if window_choice == "fullscreen":
		window.mode = Window.MODE_FULLSCREEN
		return
	if window.mode != Window.MODE_WINDOWED:
		window.mode = Window.MODE_WINDOWED
	var usable := DisplayServer.screen_get_usable_rect(window.current_screen)
	var wanted := Vector2i.ZERO
	if window_choice in window_choices():
		var parts := window_choice.split("x")
		if parts.size() == 2:
			wanted = Vector2i(int(parts[0]), int(parts[1]))
	if wanted == Vector2i.ZERO:
		var scale := mini(int(usable.size.x * 0.85 / 320), int((usable.size.y - TITLE_BAR) * 0.85 / 180))
		scale = clampi(scale, 1, 8)
		wanted = Vector2i(320 * scale, 180 * scale)
	if window.size != wanted:
		window.size = wanted
		window.position = usable.position + (usable.size - wanted) / 2 + Vector2i(0, TITLE_BAR / 2)


## Whole-number scaling keeps pixels even in a normal window. Maximized or
## full screen, scale to fill the screen instead: a whole number can leave
## wide empty borders (a maximized 2560x1337 window would stay at 7x).
func _update_stretch() -> void:
	var window := get_window()
	var big := window.mode in [Window.MODE_MAXIMIZED, Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN]
	var stretch := Window.CONTENT_SCALE_STRETCH_FRACTIONAL if big else Window.CONTENT_SCALE_STRETCH_INTEGER
	if window.content_scale_stretch != stretch:
		window.content_scale_stretch = stretch


## Notice whether the keyboard or a controller is in use, for button hints.
func _input(event: InputEvent) -> void:
	# F11 (or Alt+Enter) switches full screen on and off.
	if event is InputEventKey and event.pressed and not event.echo and OS.has_feature("pc"):
		if event.keycode == KEY_F11 or (event.keycode == KEY_ENTER and event.alt_pressed):
			get_viewport().set_input_as_handled()
			set_window(_windowed_choice if window_choice == "fullscreen" else "fullscreen")
			display_changed.emit()
			return
	if Controls.note_event(event):
		Controls.update_pointer()
		input_kind_changed.emit()
	Controls.touchpad_click(event, get_viewport())


func _process(_delta: float) -> void:
	# The window's mode can change after its size_changed signal (maximizing
	# on macOS), so check each frame; it's only a comparison.
	_update_stretch()
	if Controls.touchpad_move(get_window()):
		Controls.update_pointer()
		input_kind_changed.emit()


func is_done(id: String) -> bool:
	return done.has(id)


func mark_done(id: String) -> void:
	if not done.has(id):
		done[id] = true
		changed()
		progress_changed.emit()


## Call after progress or position changes: saves now if autosave is on.
func changed() -> void:
	unsaved = true
	if autosave:
		save_game()


func count_done(ids: Array) -> int:
	var n := 0
	for id in ids:
		if done.has(id):
			n += 1
	return n


func font_size() -> int:
	return TEXT_FONT_SIZES[text_size]


## Change a display setting ("text_speed", "font" or "high_contrast"), save it
## and restyle the screens.
func set_display(setting: String, value) -> void:
	match setting:
		"text_speed": text_speed = clampi(int(value), 0, TEXT_SPEEDS.size() - 1)
		"font": font_choice = clampi(int(value), 0, FONTS.size() - 1)
		"high_contrast": high_contrast = bool(value)
		_: return
	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)
	config.set_value("display", setting, value if setting == "high_contrast" else int(value))
	config.save(SETTINGS_PATH)
	Look.apply(get_tree().root)
	display_changed.emit()


func set_text_size(index: int) -> void:
	text_size = clampi(index, 0, TEXT_SIZES.size() - 1)
	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)
	config.set_value("display", "text_size", text_size)
	config.save(SETTINGS_PATH)
	text_size_changed.emit()


func set_autosave(on: bool) -> void:
	autosave = on
	if on and unsaved:
		save_game()
	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)
	config.set_value("game", "autosave", on)
	config.save(SETTINGS_PATH)


# --- Slots --------------------------------------------------------------------

func slot_path(n: int) -> String:
	return save_folder + ("save_test.json" if n == 0 else "save_%d.json" % n)


func has_save(n := -1) -> bool:
	return FileAccess.file_exists(slot_path(slot if n == -1 else n))


## The visible slot played most recently, or 0 if there are none.
func latest_slot() -> int:
	var best := 0
	var best_time := -1.0
	for n in range(1, SLOTS + 1):
		var info := slot_info(n)
		if not info.is_empty() and float(info["played_at"]) > best_time:
			best = n
			best_time = float(info["played_at"])
	return best


## A short summary of a slot for the load menu: name, level, stage title,
## lessons done and played_at (Unix time). Empty if the slot is empty or damaged.
func slot_info(n: int) -> Dictionary:
	var data := _read(n)
	if data.is_empty():
		return {}
	var level: String = str(data.get("level", "archive"))
	var level_data: Dictionary = Levels.ALL.get(level, Levels.ARCHIVE)
	var played = data.get("played_at", 0)
	return {
		"name": _clean_name(data.get("name", "Player")),
		"level": level,
		"title": level_data["title"],
		"played_at": float(played) if typeof(played) in [TYPE_FLOAT, TYPE_INT] else 0.0,
	}


func new_game(n: int, name: String) -> void:
	slot = n
	player_name = _clean_name(name)
	done = {}
	level_id = "archive"
	spawn_cell = Vector2i(-1, -1)
	save_game()
	progress_changed.emit()


func save_game() -> void:
	var data := {
		"version": SAVE_VERSION,
		"name": player_name,
		"done": done.keys(),
		"level": level_id,
		"spawn": [spawn_cell.x, spawn_cell.y],
		"played_at": Time.get_unix_time_from_system(),
	}
	# Write a temporary file, then swap it in, so a crash mid-write can't
	# damage the existing save.
	var path := slot_path(slot)
	var temp := path + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		push_warning("Could not save progress: %s" % error_string(FileAccess.get_open_error()))
		return
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	var err := DirAccess.rename_absolute(ProjectSettings.globalize_path(temp), ProjectSettings.globalize_path(path))
	if err != OK:
		push_warning("Could not save progress: %s" % error_string(err))
		return
	unsaved = false


## Load slot `n`. Returns false if it is empty or can't be read.
func load_game(n: int) -> bool:
	var data := _read(n)
	if data.is_empty():
		return false
	slot = n
	player_name = _clean_name(data.get("name", "Player"))
	level_id = str(data.get("level", "archive"))
	if not Levels.ALL.has(level_id):
		level_id = "archive"
	var spawn = data.get("spawn", [])
	spawn_cell = Vector2i(-1, -1)
	if typeof(spawn) == TYPE_ARRAY and spawn.size() == 2 \
			and typeof(spawn[0]) == TYPE_FLOAT and typeof(spawn[1]) == TYPE_FLOAT:
		spawn_cell = Vector2i(int(spawn[0]), int(spawn[1]))
	var raw_done = data.get("done", [])
	done = {}
	if typeof(raw_done) == TYPE_ARRAY:
		for id in raw_done:
			done[str(id)] = true
	# Opening a save counts as playing it, so it moves to the top of the list.
	save_game()
	progress_changed.emit()
	return true


func delete_save(n := -1) -> void:
	var path := slot_path(slot if n == -1 else n)
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


## Format a Unix time as "14 Dec 2026, 18:05" in local time.
static func format_time(unix: float) -> String:
	if unix <= 0:
		return "unknown"
	var offset: int = Time.get_time_zone_from_system().get("bias", 0) * 60
	var t := Time.get_datetime_dict_from_unix_time(int(unix) + offset)
	const MONTHS := ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
	return "%d %s %d, %02d:%02d" % [t["day"], MONTHS[t["month"] - 1], t["year"], t["hour"], t["minute"]]


func _read(n: int) -> Dictionary:
	var path := slot_path(n)
	if not FileAccess.file_exists(path):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or typeof(json.data) != TYPE_DICTIONARY:
		push_warning("Save slot %d is damaged." % n)
		return {}
	return json.data


func _clean_name(value) -> String:
	var text := str(value).strip_edges().left(NAME_MAX)
	return text if text != "" else "Player"


func _move_old_save() -> void:
	var old := save_folder + OLD_SAVE_NAME
	if FileAccess.file_exists(old) and not FileAccess.file_exists(slot_path(1)):
		DirAccess.rename_absolute(ProjectSettings.globalize_path(old), ProjectSettings.globalize_path(slot_path(1)))
