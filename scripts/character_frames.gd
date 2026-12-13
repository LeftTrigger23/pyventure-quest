class_name CharacterFrames
## Cuts walking animations out of characters.png (Tiny 16: Basic by
## Lanea Zimmerman, CC-BY 4.0). Each character is a block of 3 columns
## (walk frames) by 4 rows (facing down, left, right, up), 16x16 pixels each.
## Some characters are recoloured with a palette swap (see LOOKS).

const TEXTURE := preload("res://assets/art/tiny16/characters.png")
const PALETTE_SHADER := preload("res://shaders/palette_swap.gdshader")
const SIZE := 16
const ROWS := ["down", "left", "right", "up"]

## Top-left cell (column, row) of each character's block in characters.png.
const BOY := Vector2i(3, 0)
const GIRL := Vector2i(6, 0)
const SLIME := Vector2i(0, 4)
const GHOST := Vector2i(6, 4)

# Original colours (DawnBringer 16 palette) used for hair and clothes.
const HAIR := ["d27d2c", "854c30", "dad45e"]
const CLOTHES := ["597dce", "30346d", "d04648", "6dc2ca"]

## Each look: a sprite block plus colour swaps {from: to}.
const LOOKS := {
	"player": {"block": BOY, "swap": {}},
	"ada": {"block": GIRL, "swap": {}},
	# Ram, the archivist: grey hair, green coat.
	"ram": {"block": BOY, "swap": {"d27d2c": "8595a1", "854c30": "4e4a4e", "dad45e": "deeed6",
		"597dce": "346524", "30346d": "140c1c", "d04648": "dad45e"}},
	# Monty, the librarian: dark hair, red jumper.
	"monty": {"block": BOY, "swap": {"d27d2c": "442434", "854c30": "140c1c", "dad45e": "4e4a4e",
		"597dce": "d04648", "30346d": "442434", "d04648": "dad45e"}},
	# Hex, the curator: dark hair, green dress.
	"hex": {"block": GIRL, "swap": {"d27d2c": "4e4a4e", "854c30": "140c1c", "dad45e": "8595a1",
		"597dce": "6daa2c", "30346d": "346524", "6dc2ca": "deeed6"}},
	# Sudo, the warden: white hair, purple robe.
	"sudo": {"block": GIRL, "swap": {"d27d2c": "deeed6", "854c30": "8595a1", "dad45e": "deeed6",
		"597dce": "442434", "30346d": "140c1c", "6dc2ca": "d04648"}},
	"pip": {"block": GHOST, "swap": {}},
	"byte": {"block": SLIME, "swap": {}},
}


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


## Set up a sprite with a look from LOOKS (frames plus recolouring).
static func apply_look(sprite: AnimatedSprite2D, look: String) -> void:
	var info: Dictionary = LOOKS[look]
	sprite.sprite_frames = build(info["block"])
	var swap: Dictionary = info["swap"]
	if swap.is_empty():
		sprite.material = null
		return
	var mat := ShaderMaterial.new()
	mat.shader = PALETTE_SHADER
	var from: Array[Color] = []
	var to: Array[Color] = []
	for key in swap:
		from.append(Color(key))
		to.append(Color(swap[key]))
	var count := from.size()
	while from.size() < 8:
		from.append(Color(0, 0, 0, 0))
		to.append(Color(0, 0, 0, 0))
	mat.set_shader_parameter("count", count)
	mat.set_shader_parameter("from_colors", from)
	mat.set_shader_parameter("to_colors", to)
	sprite.material = mat
