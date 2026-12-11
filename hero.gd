extends Node2D

# How fast the hero walks, in pixels per second
@export var move_speed: int = 60

# The hero's picture: plays idle, run and build animations
@onready var sprite = $AnimatedSprite2D
# World points the hero still has to walk through, the next one first
var path: Array[Vector2] = []

# Test route: a few steps right, then down (temporary, until right click works)
func _ready() -> void:
	path.append(position + Vector2(64, 0))
	path.append(position + Vector2(64, 48))

# Every frame: steps toward the next point and drops it once reached
func _process(delta: float) -> void:
	if path.is_empty():
		sprite.play("idle")
		return
	position = position.move_toward(path[0], move_speed * delta)
	sprite.play("run")
	# Face the next point; walking straight up or down keeps the old side
	var step_x = path[0].x - position.x
	if step_x < 0:
		sprite.flip_h = true
	elif step_x > 0:
		sprite.flip_h = false
	if position == path[0]:
		path.pop_front()
