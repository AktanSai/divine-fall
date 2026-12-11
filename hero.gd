extends Node2D

# How fast the hero walks, in pixels per second
@export var move_speed: int = 60
# How close to a point counts as reached, in pixels (the mouse point shifts a tiny bit)
@export var arrive_distance: float = 1.0

# Sent once when the hero reaches the last point of his path
signal arrived
# Sent when the work animation has played to the end
signal work_finished

# True while the hero plays a work animation and must not walk
var is_working: bool = false
# The hero's picture: plays idle, run and build animations
@onready var sprite = $AnimatedSprite2D
# World points the hero still has to walk through, the next one first
var path: Array[Vector2] = []

# Starts the build animation; the hero stands still until it ends
func work() -> void:
	is_working = true
	sprite.play("build")

# Every frame: steps toward the next point and drops it once reached
func _process(delta: float) -> void:
	if is_working:
		return
	if not path.is_empty() and position.distance_to(path[0]) < arrive_distance:
		path.pop_front()
		if path.is_empty():
			arrived.emit()
			# The signal may have given the hero work, so don't play idle over it
			if is_working:
				return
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

# The work animation is over: the hero is free again
func _on_animated_sprite_2d_animation_finished() -> void:
	is_working = false
	work_finished.emit()
