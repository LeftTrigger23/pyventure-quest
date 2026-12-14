class_name CharacterFrames
## Cuts walking animations out of characters.png (Tiny 16: Basic by
## Lanea Zimmerman, CC-BY 4.0). Each character is a block of 3 columns
## (walk frames) by 4 rows (facing down, left, right, up), 16x16 pixels each.
## Some characters are recoloured by swapping palette colours (see LOOKS).

const TEXTURE := preload("res://assets/art/tiny16/characters.png")
const SIZE := 16
const ROWS := ["down", "left", "right", "up"]

## Top-left cell (column, row) of each character's block in characters.png.
const BOY := Vector2i(3, 0)
const GIRL := Vector2i(6, 0)
const SLIME := Vector2i(0, 4)
const GHOST := Vector2i(6, 4)
const BAT := Vector2i(3, 4)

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
	# Stage 2 cast.
	# Var: brown hair, orange shirt.
	"var": {"block": BOY, "swap": {"d27d2c": "854c30", "854c30": "442434", "dad45e": "d27d2c",
		"597dce": "dad45e", "30346d": "d27d2c", "d04648": "deeed6"}},
	# Flo: red hair, teal dress.
	"flo": {"block": GIRL, "swap": {"d27d2c": "d04648", "854c30": "442434", "dad45e": "d27d2c",
		"597dce": "6dc2ca", "30346d": "597dce", "6dc2ca": "deeed6"}},
	# Indy: blond hair, green shirt.
	"indy": {"block": BOY, "swap": {"d27d2c": "dad45e", "854c30": "d27d2c", "dad45e": "deeed6",
		"597dce": "6daa2c", "30346d": "346524", "d04648": "30346d"}},
	# Charlie: brown hair, yellow dress.
	"charlie": {"block": GIRL, "swap": {"d27d2c": "854c30", "854c30": "442434", "dad45e": "d27d2c",
		"597dce": "dad45e", "30346d": "d27d2c", "6dc2ca": "deeed6"}},
	# Dixie: blond hair, red dress.
	"dixie": {"block": GIRL, "swap": {"d27d2c": "dad45e", "854c30": "d27d2c", "dad45e": "deeed6",
		"597dce": "d04648", "30346d": "442434", "6dc2ca": "d2aa99"}},
	# Root, the gatekeeper: grey hair, teal coat.
	"root": {"block": BOY, "swap": {"d27d2c": "8595a1", "854c30": "4e4a4e", "dad45e": "deeed6",
		"597dce": "6dc2ca", "30346d": "597dce", "d04648": "30346d"}},
	# Nona: a blue ghost.
	"nona": {"block": GHOST, "swap": {"deeed6": "6dc2ca", "8595a1": "597dce", "30346d": "140c1c"}},
	# Pickle: a dark green slime.
	"pickle": {"block": SLIME, "swap": {"dad45e": "6daa2c", "6daa2c": "346524"}},
	# Stage 3 cast.
	# Elif: black hair, purple top.
	"elif": {"block": GIRL, "swap": {"d27d2c": "4e4a4e", "854c30": "140c1c", "dad45e": "8595a1",
		"597dce": "854c30", "30346d": "442434", "6dc2ca": "d2aa99"}},
	# Whilma: blond hair, green dress.
	"whilma": {"block": GIRL, "swap": {"d27d2c": "dad45e", "854c30": "d27d2c", "dad45e": "deeed6",
		"597dce": "6daa2c", "30346d": "346524", "6dc2ca": "deeed6"}},
	# Def: red hair, white shirt.
	"def": {"block": BOY, "swap": {"d27d2c": "d04648", "854c30": "442434", "dad45e": "d27d2c",
		"597dce": "deeed6", "30346d": "8595a1", "d04648": "30346d"}},
	# Imogen: brown hair, blue-teal dress.
	"imogen": {"block": GIRL, "swap": {"d27d2c": "854c30", "854c30": "442434", "dad45e": "d27d2c",
		"597dce": "30346d", "30346d": "140c1c", "6dc2ca": "6dc2ca"}},
	# Classy: black hair, red jacket.
	"classy": {"block": BOY, "swap": {"d27d2c": "4e4a4e", "854c30": "140c1c", "dad45e": "8595a1",
		"597dce": "d04648", "30346d": "442434", "d04648": "140c1c"}},
	# Tracey: red hair, yellow dress.
	"tracey": {"block": GIRL, "swap": {"d27d2c": "d04648", "854c30": "442434", "dad45e": "d27d2c",
		"597dce": "dad45e", "30346d": "d27d2c", "6dc2ca": "deeed6"}},
	# Lambda: white hair, teal dress.
	"lambda": {"block": GIRL, "swap": {"d27d2c": "deeed6", "854c30": "8595a1", "dad45e": "deeed6",
		"597dce": "6dc2ca", "30346d": "597dce", "6dc2ca": "deeed6"}},
	# Kernel, the last keeper: white hair, dark green robe.
	"kernel": {"block": BOY, "swap": {"d27d2c": "deeed6", "854c30": "8595a1", "dad45e": "deeed6",
		"597dce": "346524", "30346d": "140c1c", "d04648": "dad45e"}},
	"bugsy": {"block": BAT, "swap": {}},
	"pip": {"block": GHOST, "swap": {}},
	"byte": {"block": SLIME, "swap": {}},
}


## The look's 3x4 block of frames as its own texture, with colours swapped.
## Done on the CPU, so the colours are exact on every renderer. Not cached:
## a cache held until exit makes Godot warn about resources still in use.
static func _sheet(look: String) -> Texture2D:
	var info: Dictionary = LOOKS[look]
	var origin: Vector2i = info["block"]
	var image := TEXTURE.get_image().get_region(Rect2i(origin * SIZE, Vector2i(3, 4) * SIZE))
	image.convert(Image.FORMAT_RGBA8)
	var swap := {}
	for key in info["swap"]:
		swap[key] = Color(info["swap"][key])
	if not swap.is_empty():
		for y in image.get_height():
			for x in image.get_width():
				var c := image.get_pixel(x, y)
				var key := c.to_html(false)
				if c.a > 0.0 and swap.has(key):
					var to: Color = swap[key]
					image.set_pixel(x, y, Color(to.r, to.g, to.b, c.a))
	return ImageTexture.create_from_image(image)


static func build(look: String) -> SpriteFrames:
	var sheet := _sheet(look)
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	for row in ROWS.size():
		var dir_name: String = ROWS[row]
		var cells: Array[AtlasTexture] = []
		for col in 3:
			var tex := AtlasTexture.new()
			tex.atlas = sheet
			tex.region = Rect2(col * SIZE, row * SIZE, SIZE, SIZE)
			cells.append(tex)
		frames.add_animation("idle_" + dir_name)
		frames.add_frame("idle_" + dir_name, cells[1])
		frames.add_animation("walk_" + dir_name)
		frames.set_animation_speed("walk_" + dir_name, 8.0)
		for i in [0, 1, 2, 1]:
			frames.add_frame("walk_" + dir_name, cells[i])
	return frames


## Set up a sprite with a look from LOOKS.
static func apply_look(sprite: AnimatedSprite2D, look: String) -> void:
	sprite.sprite_frames = build(look)
	sprite.material = null
