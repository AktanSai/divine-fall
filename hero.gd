extends Node2D

# How fast the hero walks, in pixels per second
@export var move_speed: int = 60

# World points the hero still has to walk through, the next one first
var path: Array[Vector2] = []

# Test route: a few steps right, then down (temporary, until right click works)
func _ready() -> void:
	path.append(position + Vector2(64, 0))
	path.append(position + Vector2(64, 48))

# Every frame: steps toward the next point and drops it once reached
func _process(delta: float) -> void:
	if path.is_empty():
		return
	position = position.move_toward(path[0], move_speed * delta)
	if position == path[0]:
		path.pop_front()
