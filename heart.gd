extends Sprite2D

# Maximum health of heart
const MAX_HEALTH: int = 100

# Current health of heart
var current_health: int = MAX_HEALTH

# Health label found once
@onready var health_label: Label = $"../HealthLabel"
# Game node found once
@onready var game: Node2D = $".."

# Stops the game when the heart is destroyed
func game_over() -> void:
	game.end_game("Game Over!")

# Reduces health by the given damage
func take_damage(damage: int) -> void:
	current_health -= damage
	health_label.text = "Health: " + str(current_health)
	if current_health <= 0:
		game_over()
