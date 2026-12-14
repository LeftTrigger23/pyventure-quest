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


func _ready() -> void:
	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)
	autosave = bool(config.get_value("game", "autosave", true))
	text_size = clampi(int(config.get_value("display", "text_size", 0)), 0, TEXT_SIZES.size() - 1)
	_move_old_save()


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


## True if any visible slot has a save.
func any_save() -> bool:
	return latest_slot() != 0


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
