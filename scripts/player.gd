extends CharacterBody2D
## The player: walks with arrows/WASD, or toward a finger held on the screen
## (on desktop a held mouse button acts as a finger).

const SPEED := 64.0
const ARRIVE_DISTANCE := 2.0

## When false the player stands still (for example while a dialogue is open).
var can_move := true

var _touch_active := false
var _touch_screen_pos := Vector2.ZERO
var _facing := "down"

@onready var sprite: AnimatedSprite2D = $Sprite


func _ready() -> void:
	sprite.sprite_frames = CharacterFrames.build(CharacterFrames.BOY)
	sprite.play("idle_down")


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_touch_active = event.pressed and can_move
		_touch_screen_pos = event.position
	elif event is InputEventScreenDrag and _touch_active:
		_touch_screen_pos = event.position


func _physics_process(_delta: float) -> void:
	var direction := Vector2.ZERO
	if can_move:
		direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
		if direction == Vector2.ZERO and _touch_active:
			var target := get_canvas_transform().affine_inverse() * _touch_screen_pos
			var offset := target - global_position
			if offset.length() > ARRIVE_DISTANCE:
				direction = offset.normalized()
	else:
		_touch_active = false
	velocity = direction * SPEED
	move_and_slide()
	_animate(direction)


func _animate(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		sprite.play("idle_" + _facing)
		return
	if absf(direction.x) > absf(direction.y):
		_facing = "right" if direction.x > 0 else "left"
	else:
		_facing = "down" if direction.y > 0 else "up"
	sprite.play("walk_" + _facing)


func face(dir_name: String) -> void:
	_facing = dir_name
	sprite.play("idle_" + _facing)
