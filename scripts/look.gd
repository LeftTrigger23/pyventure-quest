class_name Look
## The game's look from Settings: the font (Standard or OpenDyslexic) and high
## contrast. Applied to the project theme (assets/ui_theme.tres, set in
## Project Settings), which every screen uses. A theme on the window wouldn't
## reach controls inside a CanvasLayer, and most of the game's are.
## Colours set directly in code (the dialogue box, panels) ask `panel()` and
## `colour()` so they follow high contrast too.

## Preloaded so it stays loaded: freeing it while text drawn with it is still
## on screen causes errors when switching back to the standard font.
const DYSLEXIC_FONT := preload("res://assets/fonts/OpenDyslexic-Regular.otf")
## OpenDyslexic's lines are much taller than the standard font's; trimming
## its extra space above and below keeps every page on screen.
static var _dyslexic: FontVariation
const YELLOW := Color("ffec27")


static func apply(_window: Window = null) -> void:
	var theme := ThemeDB.get_project_theme()
	if theme == null:
		return
	theme.clear()
	theme.default_font = null
	if Game.font_choice == 1:
		if _dyslexic == null:
			_dyslexic = FontVariation.new()
			_dyslexic.base_font = DYSLEXIC_FONT
			_dyslexic.spacing_top = -3
			_dyslexic.spacing_bottom = -2
		theme.default_font = _dyslexic
	if Game.high_contrast:
		# Black buttons with white edges; a thick yellow edge shows the focus.
		theme.set_stylebox("normal", "Button", _box(Color.BLACK, Color.WHITE, 1))
		theme.set_stylebox("hover", "Button", _box(Color("222222"), Color.WHITE, 1))
		theme.set_stylebox("pressed", "Button", _box(Color("333333"), YELLOW, 1))
		theme.set_stylebox("hover_pressed", "Button", _box(Color("333333"), YELLOW, 1))
		theme.set_stylebox("disabled", "Button", _box(Color.BLACK, Color("777777"), 1))
		theme.set_stylebox("focus", "Button", _box(Color(0, 0, 0, 0), YELLOW, 2))
		for kind in ["Button", "Label"]:
			theme.set_color("font_color", kind, Color.WHITE)
			theme.set_color("font_outline_color", kind, Color.BLACK)
			theme.set_constant("outline_size", kind, 3)
		theme.set_color("font_disabled_color", "Button", Color("aaaaaa"))
		theme.set_stylebox("slider", "HSlider", _box(Color.BLACK, Color.WHITE, 1))
	theme.emit_changed()


## A panel's style: dark blue normally, black with a white edge in high contrast.
static func panel(fill: Color, border: Color) -> StyleBoxFlat:
	if Game.high_contrast:
		return _box(Color.BLACK, Color.WHITE if border != YELLOW else YELLOW, 1)
	return _box(fill, border, 1)


## A text colour: in high contrast, everything but yellow highlights is white.
static func colour(normal: Color) -> Color:
	if not Game.high_contrast or normal == YELLOW:
		return normal
	return Color.WHITE


static func _box(fill: Color, border: Color, width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(width)
	style.set_corner_radius_all(2)
	style.set_content_margin_all(4)
	return style
