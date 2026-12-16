class_name HintBar
extends HBoxContainer
## "(A) Choose  (B) Back" under a menu, with the icons of the controller in
## use. Hidden while the keyboard and mouse are in use (the buttons show
## their keys there).

const ICON_SIZE := 9


func _ready() -> void:
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 2)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Game.input_kind_changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	var kind := Controls.last_kind
	visible = kind != "keyboard"
	if not visible:
		return
	_add(Controls.icon(kind, "a"), "Choose")
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(6, 0)
	add_child(gap)
	_add(Controls.icon(kind, "b"), "Back")


func _add(texture: Texture2D, text: String) -> void:
	var icon := TextureRect.new()
	icon.texture = texture
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(ICON_SIZE, ICON_SIZE)
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(icon)
	var label := UI.label(text, 6)
	add_child(label)
