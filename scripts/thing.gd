extends StaticBody2D
## Something the player can walk up to and use: a character, an exhibit,
## a sign or a door. Shows a character sprite (look) or a tile (tile).

signal player_nearby_changed(thing, is_near: bool)

const TILES_TEXTURE := preload("res://assets/art/tiny16/basictiles.png")

var id := ""
var display_name := ""
var is_door := false
var sprite: Node2D


func setup(info: Dictionary) -> void:
	id = info["id"]
	name = id
	display_name = info.get("name", "")
	is_door = info.get("door", false)
	if info.has("look"):
		var animated := AnimatedSprite2D.new()
		CharacterFrames.apply_look(animated, info["look"])
		animated.play("idle_down")
		sprite = animated
	elif info.has("tile"):
		var still := Sprite2D.new()
		still.texture = TILES_TEXTURE
		still.region_enabled = true
		still.region_rect = Rect2(Vector2(info["tile"] * 16), Vector2(16, 16))
		sprite = still
	if sprite:
		sprite.position = Vector2(0, -6)
		add_child(sprite)
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(12, 8)
		shape.shape = rect
		shape.position = Vector2(0, -2)
		add_child(shape)
	var zone := Area2D.new()
	zone.position = Vector2(0, -4)
	var zone_shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 22.0 if not is_door else 20.0
	zone_shape.shape = circle
	zone.add_child(zone_shape)
	add_child(zone)
	zone.body_entered.connect(func(body): if body.is_in_group("player"): player_nearby_changed.emit(self, true))
	zone.body_exited.connect(func(body): if body.is_in_group("player"): player_nearby_changed.emit(self, false))


## Turn a character toward a point (only characters can turn).
func face_toward(point: Vector2) -> void:
	if not sprite is AnimatedSprite2D:
		return
	var d := point - global_position
	if absf(d.x) > absf(d.y):
		sprite.play("idle_right" if d.x > 0 else "idle_left")
	else:
		sprite.play("idle_down" if d.y > 0 else "idle_up")
