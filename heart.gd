extends Sprite2D

# Maximum health of heart
const MAX_HEALTH: int = 100
# Gold per unit
@export var gold_per_unit: int = 10
# Current health of heart
var current_health: int = MAX_HEALTH
# Health label found once
@onready var health_label: Label = $"../HealthLabel"
# Stop the game when the heart is destroyed
func game_over() -> void:
	print("Game Over")
	get_tree().paused = true
# Reduces health by the given damage
func take_damage(damage: int) -> void:
	current_health -= damage
	health_label.text = "Health: " + str(current_health)
	if current_health <= 0:
		game_over()
