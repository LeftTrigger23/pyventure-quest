extends Node2D
## Builds a level from Levels data: ground and object tile layers, plus the
## characters, exhibits, signs and doors in "things".

const TILE := 16
const TILES_TEXTURE := preload("res://assets/art/tiny16/basictiles.png")
const Thing := preload("res://scripts/thing.gd")

var data: Dictionary
var things := {}

@onready var ground: TileMapLayer = $Ground
@onready var objects: TileMapLayer = $Objects


func build(level: Dictionary) -> void:
	data = level
	var tile_set := _make_tile_set()
	ground.tile_set = tile_set
	objects.tile_set = tile_set
	ground.clear()
	objects.clear()
	for old in things.values():
		old.queue_free()
	things.clear()
	var layout: Array = level["layout"]
	var width: int = layout[0].length()
	for y in layout.size():
		var row: String = layout[y]
		if row.length() != width:
			push_error("Level %s: row %d is %d tiles wide, expected %d" % [level["id"], y, row.length(), width])
		for x in row.length():
			var cell: Array = Levels.LEGEND.get(row[x], Levels.LEGEND[level["floor"]])
			ground.set_cell(Vector2i(x, y), 0, cell[0])
			if cell[1] != null:
				objects.set_cell(Vector2i(x, y), 0, cell[1])
	for info in level["things"]:
		var thing := Thing.new()
		thing.setup(info)
		thing.position = cell_to_feet(info["cell"])
		add_child(thing)
		things[info["id"]] = thing


func cell_to_feet(cell: Vector2i) -> Vector2:
	return Vector2(cell * TILE) + Vector2(TILE / 2.0, TILE - 2)


func pixel_size() -> Vector2i:
	return Vector2i(data["layout"][0].length(), data["layout"].size()) * TILE


## Show a door as open (a dark doorway) and let the player through it.
func set_door_open(cell: Vector2i, open: bool) -> void:
	ground.set_cell(cell, 0, Levels.DOORWAY if open else Levels.DOOR)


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
	var used := []
	for entry in Levels.LEGEND.values():
		for coords in entry:
			if coords != null and not coords in used:
				used.append(coords)
	for coords in [Levels.DOORWAY]:
		if not coords in used:
			used.append(coords)
	for coords in used:
		atlas.create_tile(coords)
		if coords in Levels.SOLID:
			var tile := atlas.get_tile_data(coords, 0)
			tile.add_collision_polygon(0)
			tile.set_collision_polygon_points(0, 0, box)
	return tile_set
