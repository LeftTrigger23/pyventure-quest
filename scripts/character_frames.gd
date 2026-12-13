class_name CharacterFrames
## Cuts walking animations out of characters.png (Tiny 16: Basic by
## Lanea Zimmerman, CC-BY 4.0). Each character is a block of 3 columns
## (walk frames) by 4 rows (facing down, left, right, up), 16x16 pixels each.

const TEXTURE := preload("res://assets/art/tiny16/characters.png")
const SIZE := 16
const ROWS := ["down", "left", "right", "up"]

## Top-left cell (column, row) of each character's block in characters.png.
const BOY := Vector2i(3, 0)
const GIRL := Vector2i(6, 0)


static func build(origin: Vector2i) -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	for row in ROWS.size():
		var dir_name: String = ROWS[row]
		var cells: Array[AtlasTexture] = []
		for col in 3:
			var tex := AtlasTexture.new()
			tex.atlas = TEXTURE
			tex.region = Rect2((origin.x + col) * SIZE, (origin.y + row) * SIZE, SIZE, SIZE)
			cells.append(tex)
		frames.add_animation("idle_" + dir_name)
		frames.add_frame("idle_" + dir_name, cells[1])
		frames.add_animation("walk_" + dir_name)
		frames.set_animation_speed("walk_" + dir_name, 8.0)
		for i in [0, 1, 2, 1]:
			frames.add_frame("walk_" + dir_name, cells[i])
	return frames
