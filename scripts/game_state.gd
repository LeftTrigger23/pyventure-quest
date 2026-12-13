extends Node
## Autoload "Game": the player's progress, saved to user://save.json after
## every change so "Continue" can pick up where the player left off.

signal progress_changed

const SAVE_PATH := "user://save.json"
const SAVE_VERSION := 1

## Completed things, by id: lessons ("computer"), optional topics ("binary"),
## stage tests ("stage1_test"), missions ("beacon").
var done: Dictionary = {}
var level_id := "archive"
## Where the player stands in the current level, in tiles.
var spawn_cell := Vector2i(-1, -1)


func is_done(id: String) -> bool:
	return done.has(id)


func mark_done(id: String) -> void:
	if not done.has(id):
		done[id] = true
		save_game()
		progress_changed.emit()


func count_done(ids: Array) -> int:
	var n := 0
	for id in ids:
		if done.has(id):
			n += 1
	return n


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func new_game() -> void:
	done = {}
	level_id = "archive"
	spawn_cell = Vector2i(-1, -1)
	save_game()
	progress_changed.emit()


func save_game() -> void:
	var data := {
		"version": SAVE_VERSION,
		"done": done.keys(),
		"level": level_id,
		"spawn": [spawn_cell.x, spawn_cell.y],
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("Could not save progress: %s" % error_string(FileAccess.get_open_error()))
		return
	file.store_string(JSON.stringify(data, "\t"))


## Returns false if there is no save or it cannot be read.
func load_game() -> bool:
	if not has_save():
		return false
	var text := FileAccess.get_file_as_string(SAVE_PATH)
	var data = JSON.parse_string(text)
	if typeof(data) != TYPE_DICTIONARY:
		push_warning("Save file is damaged; starting a new game.")
		return false
	done = {}
	for id in data.get("done", []):
		done[str(id)] = true
	level_id = str(data.get("level", "archive"))
	var spawn: Array = data.get("spawn", [-1, -1])
	spawn_cell = Vector2i(int(spawn[0]), int(spawn[1])) if spawn.size() == 2 else Vector2i(-1, -1)
	progress_changed.emit()
	return true


func delete_save() -> void:
	if has_save():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
