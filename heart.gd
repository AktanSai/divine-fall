extends Sprite2D

# Maximum health of heart
const MAX_HEALTH: int = 100
# Current health of heart
var current_health: int = MAX_HEALTH
# Reduces health by the given damage
func take_damage(damage: int) -> void:
	current_health -= damage
	print("Health: ", current_health)
