extends SceneTree
## Builds the app icon (assets/icon.png). Run:
##   godot --headless --path . -s tools/make_icon.gd
## Builds it from Tiny 16: Basic (CC-BY 4.0, Lanea Zimmerman):
## the player and the beacon torch on grass, in the game's dark blue frame.
## Only existing pixels are copied and scaled; nothing is drawn by hand
## except the flat frame colours.
const T := 16
func _init():
	var tiles := Image.load_from_file(ProjectSettings.globalize_path("res://assets/art/tiny16/basictiles.png"))
	var chars := Image.load_from_file(ProjectSettings.globalize_path("res://assets/art/tiny16/characters.png"))
	tiles.convert(Image.FORMAT_RGBA8)
	chars.convert(Image.FORMAT_RGBA8)
	const N := 24
	var c := Image.create(N, N, false, Image.FORMAT_RGBA8)
	var navy := Color("1d2b53")
	var gold := Color("ffec27")
	var night := Color("29366f")
	c.fill(navy)
	# Grass along the bottom (the grass tile, cut to fit).
	for x in [0, 16]:
		c.blit_rect(tiles, Rect2i(3 * T, 1 * T, T, 6), Vector2i(x, 18))
	# A darker band of sky behind the figures.
	c.fill_rect(Rect2i(0, 0, N, 5), night)
	# The beacon torch (left) and the player facing out (right).
	c.blend_rect(tiles, Rect2i(4 * T, 7 * T, T, T), Vector2i(-2, 4))
	c.blend_rect(chars, Rect2i(4 * T, 0, T, T), Vector2i(9, 5))
	# Gold frame with rounded corners.
	for i in N:
		for p in [Vector2i(i, 0), Vector2i(i, N - 1), Vector2i(0, i), Vector2i(N - 1, i)]:
			c.set_pixelv(p, gold)
	for corner in [Vector2i(0, 0), Vector2i(N - 1, 0), Vector2i(0, N - 1), Vector2i(N - 1, N - 1)]:
		var dx := 1 if corner.x == 0 else -1
		var dy := 1 if corner.y == 0 else -1
		c.set_pixelv(corner, Color(0, 0, 0, 0))
		c.set_pixelv(corner + Vector2i(dx, 0), Color(0, 0, 0, 0))
		c.set_pixelv(corner + Vector2i(0, dy), Color(0, 0, 0, 0))
		c.set_pixelv(corner + Vector2i(dx, dy), gold)
	# 1024 with a margin (macOS icons leave room around the badge): 24 x 36 = 864.
	var big := c.duplicate()
	big.resize(864, 864, Image.INTERPOLATE_NEAREST)
	var full := Image.create(1024, 1024, false, Image.FORMAT_RGBA8)
	full.blit_rect(big, Rect2i(0, 0, 864, 864), Vector2i(80, 80))
	full.save_png(ProjectSettings.globalize_path("res://assets/icon.png"))
	print("Saved assets/icon.png")
	quit()
