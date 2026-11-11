extends PathFollow2D

# Enemy speed in pixels per second
const MOVE_SPEED: int = 40
# Damage dealt to the heart on arrival
const DAMAGE: int = 10
# Heart node, found once when the scene starts
@onready var heart: Sprite2D = $"../../Heart"
# Moves the enemy forward along the path
func move_along_path(delta: float) -> void:
	progress += MOVE_SPEED * delta
# Damages the heart and removes the enemy when it reaches the end of the path
func deal_damage() -> void:
	if progress_ratio >= 1.0:
		heart.take_damage(DAMAGE)
		queue_free()
# Every frame moves the enemy along the path
func _process(delta: float) -> void:
	move_along_path(delta)
	deal_damage()
