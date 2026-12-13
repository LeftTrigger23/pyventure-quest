extends StaticBody2D
## An NPC who gives the player one Python mission when talked to.

signal player_nearby_changed(npc, is_near: bool)

@export var npc_name := "Ada"
@export var mission_id := "beacon"
@export var greeting := "The station beacon went dark. The terminal only takes Python. Can you help?"
@export var thanks := "The beacon is shining again! More missions are coming soon."

var mission_done := false

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var talk_zone: Area2D = $TalkZone


func _ready() -> void:
	sprite.sprite_frames = CharacterFrames.build(CharacterFrames.GIRL)
	sprite.play("idle_down")
	talk_zone.body_entered.connect(func(body): if body.is_in_group("player"): player_nearby_changed.emit(self, true))
	talk_zone.body_exited.connect(func(body): if body.is_in_group("player"): player_nearby_changed.emit(self, false))


func face_toward(point: Vector2) -> void:
	var d := point - global_position
	if absf(d.x) > absf(d.y):
		sprite.play("idle_right" if d.x > 0 else "idle_left")
	else:
		sprite.play("idle_down" if d.y > 0 else "idle_up")
