extends PathFollow2D

# Enemy speed in pixels per second
const MOVE_SPEED: int = 40

# Moves the enemy forward along the path
func move_along_path(delta: float) -> void:
	progress += MOVE_SPEED * delta
# Every frame moves the enemy along the path
func _process(delta: float) -> void:
	move_along_path(delta)
