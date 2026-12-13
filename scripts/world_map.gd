extends Node2D
## Builds the walkable map from the text layout below, using tiles from
## basictiles.png (Tiny 16: Basic by Lanea Zimmerman, CC-BY 4.0).
## Edit LAYOUT to change the map: one character is one 16x16 tile.

const TILE := 16
const TILES_TEXTURE := preload("res://assets/art/tiny16/basictiles.png")

# Atlas coordinates (column, row) in basictiles.png.
const GRASS := Vector2i(3, 1)
const FLOWERS := Vector2i(4, 1)
const SAND := Vector2i(2, 1)
const WATER := Vector2i(5, 1)
const ROUND_TREE := Vector2i(6, 4)
const PINE_TREE := Vector2i(6, 3)
const BUSH := Vector2i(3, 2)
const ROCKS := Vector2i(2, 7)

# Ground tile and optional object tile for each map character.
#   .  grass        ,  flowers      =  sand path     ~  water
#   T  round tree   P  pine tree    b  bush          r  rocks
const LEGEND := {
	".": [GRASS, null],
	",": [FLOWERS, null],
	"=": [SAND, null],
	"~": [WATER, null],
	"T": [GRASS, ROUND_TREE],
	"P": [GRASS, PINE_TREE],
	"b": [GRASS, BUSH],
	"r": [GRASS, ROCKS],
}

const LAYOUT := [
	"TPTPTPTPTPTPTPTPTPTPTPTPTP",
	"P..,.....b.........,....rT",
	"T........====............P",
	"P..~~~...=..=....,.......T",
	"T..~~~...=..=............P",
	"P........=..=.......b....T",
	"T.,......====............P",
	"P...........=............T",
	"T....b......========.....P",
	"P...........,......=.....T",
	"T.....r............=..,..P",
	"P......,...........=.....T",
	"T.......b..........=.....P",
	"P..,...............=.....T",
	"T.............,..........P",
	"PTPTPTPTPTPTPTPTPTPTPTPTPT",
]

## Tiles that block movement (water and every object).
const SOLID := [WATER, ROUND_TREE, PINE_TREE, BUSH, ROCKS]

@onready var ground: TileMapLayer = $Ground
@onready var objects: TileMapLayer = $Objects


func _ready() -> void:
	var tile_set := _make_tile_set()
	ground.tile_set = tile_set
	objects.tile_set = tile_set
	for y in LAYOUT.size():
		var row: String = LAYOUT[y]
		for x in row.length():
			var cell: Array = LEGEND.get(row[x], LEGEND["."])
			ground.set_cell(Vector2i(x, y), 0, cell[0])
			if cell[1] != null:
				objects.set_cell(Vector2i(x, y), 0, cell[1])


## Size of the map in pixels, for the camera limits.
func pixel_size() -> Vector2i:
	return Vector2i(LAYOUT[0].length(), LAYOUT.size()) * TILE


func _make_tile_set() -> TileSet:
	var tile_set := TileSet.new()
	tile_set.tile_size = Vector2i(TILE, TILE)
	tile_set.add_physics_layer()
	var atlas := TileSetAtlasSource.new()
	atlas.texture = TILES_TEXTURE
	atlas.texture_region_size = Vector2i(TILE, TILE)
	tile_set.add_source(atlas, 0)
	var half := TILE / 2.0
	var box := PackedVector2Array([
		Vector2(-half, -half), Vector2(half, -half), Vector2(half, half), Vector2(-half, half)])
	for coords in [GRASS, FLOWERS, SAND, WATER, ROUND_TREE, PINE_TREE, BUSH, ROCKS]:
		atlas.create_tile(coords)
		if coords in SOLID:
			var data := atlas.get_tile_data(coords, 0)
			data.add_collision_polygon(0)
			data.set_collision_polygon_points(0, 0, box)
	return tile_set
