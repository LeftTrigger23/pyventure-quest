extends Control
## Title screen: Continue, New game, Load game, Settings, Credits, Quit.
## New game picks a save slot and asks for the player's name; Load game lists
## the slots with name, stage and when each was last played.

## Credits as [heading, text] pairs, shown in two columns.
const CREDITS := [
	["Art", "Tiny 16: Basic by Lanea Zimmerman (Sharm), CC-BY 4.0. Some characters are recoloured for this game."],
	["Music and sound", "Chiptune Adventures and The Essential Retro Video Game Sound Effects Collection by Juhani Junkala (SubspaceAudio), CC0."],
	["Controller and input pictures", "Input Prompts by Kenney, CC0."],
	["Dyslexia-friendly font", "OpenDyslexic by Abbie Gonzalez, SIL Open Font License."],
	["Python missions", "From Trail Station, the LibGDX version of this game."],
	["Engine", "Made with Godot Engine (godotengine.org), MIT licence."],
]

## Emitted instead of changing scene when change_scene is false (for tests).
signal started(is_new: bool)

## Tests set this to false to stay on the title screen.
var change_scene := true
## The screens of the title menu; only one shows at a time.
var _pages := {}
var _slot_list: VBoxContainer
var _slot_heading: Label
var _name_edit: LineEdit
var _name_note: Label
## "new" or "load": what choosing a slot does.
var _slot_mode := "load"
var _chosen_slot := 1
## The big title and tagline, hidden on the taller pages.
var _header: VBoxContainer


func _ready() -> void:
	Audio.play_music("title")
	var bg := ColorRect.new()
	bg.color = Color("1d2b53")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var column := VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 4)
	add_child(column)
	_header = VBoxContainer.new()
	_header.add_theme_constant_override("separation", 4)
	column.add_child(_header)
	_header.add_child(UI.label("Pyventure Quest", 20, UI.ACCENT))
	_header.add_child(UI.label("An adventure in learning Python", 8))
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 2)
	_header.add_child(gap)

	_build_main(column)
	_build_slots(column)
	_build_name(column)
	_build_settings(column)
	_build_credits(column)
	column.add_child(HintBar.new())
	_show("main")


# _input, not _unhandled_input: the name box would swallow Esc otherwise.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not _pages["main"].visible:
		get_viewport().set_input_as_handled()
		Audio.play("select")
		if _pages["name"].visible:
			_open_slots("new")
		else:
			_show("main")


func _page(column: Container, id: String) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 3)
	box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(box)
	_pages[id] = box
	return box


func _show(id: String) -> void:
	for key in _pages:
		_pages[key].visible = key == id
	_header.visible = not id in ["settings", "credits"]
	if id == "main":
		_refresh_main()
	var first := _first_button(_pages[id])
	if first:
		first.grab_focus.call_deferred()


func _first_button(node: Node) -> Control:
	for child in node.get_children():
		if (child is Button and not child.disabled) or child is LineEdit:
			return child
		var inner := _first_button(child)
		if inner:
			return inner
	return null


# --- Main menu ----------------------------------------------------------------

var _continue_button: Button
var _load_button: Button


func _build_main(column: Container) -> void:
	# Six buttons plus the title must fit the 180-pixel-high screen, so these
	# are a little smaller than the other pages' buttons.
	var box := _page(column, "main")
	box.add_theme_constant_override("separation", 2)
	_continue_button = UI.button("Continue")
	_continue_button.pressed.connect(_on_continue)
	var new_button := UI.button("New game")
	new_button.pressed.connect(_open_slots.bind("new"))
	_load_button = UI.button("Load game")
	_load_button.pressed.connect(_open_slots.bind("load"))
	var settings_button := UI.button("Settings")
	settings_button.pressed.connect(func(): Audio.play("select"); _show("settings"))
	var credits_button := UI.button("Credits")
	credits_button.pressed.connect(func(): Audio.play("select"); _show("credits"))
	for b in [_continue_button, new_button, _load_button, settings_button, credits_button]:
		box.add_child(b)
	if OS.has_feature("pc"):
		var quit_button := UI.button("Quit")
		quit_button.pressed.connect(Audio.quit_game)
		box.add_child(quit_button)
	for b in box.get_children():
		b.custom_minimum_size.y = 13
		b.add_theme_font_size_override("font_size", 7)


func _refresh_main() -> void:
	var latest := Game.latest_slot()
	_continue_button.visible = latest != 0
	_load_button.disabled = latest == 0
	if latest != 0:
		_continue_button.text = "Continue (%s)" % Game.slot_info(latest)["name"]


func _on_continue() -> void:
	Audio.play("select")
	if Game.load_game(Game.latest_slot()):
		_start(false)


# --- Save slots ---------------------------------------------------------------

func _build_slots(column: Container) -> void:
	var box := _page(column, "slots")
	_slot_heading = UI.label("", 8, UI.ACCENT)
	box.add_child(_slot_heading)
	_slot_list = VBoxContainer.new()
	_slot_list.add_theme_constant_override("separation", 3)
	box.add_child(_slot_list)
	var back := UI.button("Back")
	back.pressed.connect(func(): Audio.play("select"); _show("main"))
	box.add_child(back)


func _open_slots(mode: String) -> void:
	Audio.play("select")
	_slot_mode = mode
	_slot_heading.text = "Choose a slot for your new game" if mode == "new" else "Load which game?"
	for child in _slot_list.get_children():
		child.queue_free()
	for n in range(1, Game.SLOTS + 1):
		var info := Game.slot_info(n)
		var b := UI.button(_slot_text(n, info), 250)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", 7)
		b.disabled = mode == "load" and info.is_empty()
		b.pressed.connect(_on_slot.bind(n, info))
		_slot_list.add_child(b)
	_show("slots")


func _slot_text(n: int, info: Dictionary) -> String:
	if info.is_empty():
		return "%d   Empty" % n
	return "%d   %s  ·  %s\n     Last played %s" % [n, info["name"], info["title"], Game.format_time(info["played_at"])]


func _on_slot(n: int, info: Dictionary) -> void:
	Audio.play("select")
	_chosen_slot = n
	if _slot_mode == "load":
		if Game.load_game(n):
			_start(false)
		return
	_name_note.text = "This replaces %s's game in slot %d." % [info["name"], n] if not info.is_empty() else ""
	_name_edit.text = ""
	_show("name")


# --- Name entry ---------------------------------------------------------------

func _build_name(column: Container) -> void:
	var box := _page(column, "name")
	box.add_child(UI.label("What's your name?", 8, UI.ACCENT))
	_name_edit = LineEdit.new()
	_name_edit.max_length = Game.NAME_MAX
	_name_edit.placeholder_text = "Player"
	_name_edit.custom_minimum_size = Vector2(110, 16)
	_name_edit.add_theme_font_size_override("font_size", 8)
	_name_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_edit.text_submitted.connect(func(_t): _on_start_new())
	box.add_child(_name_edit)
	_name_note = UI.label("", 7, Color("ff77a8"))
	box.add_child(_name_note)
	var start := UI.button("Start")
	start.pressed.connect(_on_start_new)
	box.add_child(start)
	var back := UI.button("Back")
	back.pressed.connect(_open_slots.bind("new"))
	box.add_child(back)


func _on_start_new() -> void:
	Audio.play("select")
	Game.new_game(_chosen_slot, _name_edit.text)
	_start(true)


# --- Settings and credits -----------------------------------------------------

func _build_settings(column: Container) -> void:
	var box := _page(column, "settings")
	box.add_child(UI.label("Settings", 8, UI.ACCENT))
	UI.add_settings(box)
	box.add_child(UI.label("With autosave off, use Save in the game menu (Esc).", 6))
	var back := UI.button("Back")
	back.pressed.connect(func(): Audio.play("select"); _show("main"))
	box.add_child(back)


func _build_credits(column: Container) -> void:
	var box := _page(column, "credits")
	box.add_child(UI.label("Credits", 8, UI.ACCENT))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 5)
	box.add_child(grid)
	for entry in CREDITS:
		var cell := VBoxContainer.new()
		cell.add_theme_constant_override("separation", 0)
		cell.add_child(UI.label(entry[0], 6, UI.ACCENT))
		var text := UI.label(entry[1], 6)
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text.custom_minimum_size = Vector2(140, 0)
		cell.add_child(text)
		grid.add_child(cell)
	var back := UI.button("Back")
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back.pressed.connect(func(): Audio.play("select"); _show("main"))
	box.add_child(back)


func _start(is_new: bool) -> void:
	if not change_scene:
		started.emit(is_new)
		return
	var main_script = load("res://scripts/main.gd")
	main_script.start_new_game = is_new
	get_tree().change_scene_to_file("res://scenes/main.tscn")
