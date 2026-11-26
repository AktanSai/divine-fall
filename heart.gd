extends Sprite2D

# Maximum health of heart
const MAX_HEALTH: int = 100

# Health values at which the tree changes to the next stage
@export var stages_thresholds: Array[int] = [75, 50, 25, 0]
# Color the heart flashes when it takes damage
@export var flash_color: Color = Color(1, 0.4, 0.4)
# Duration of the flash
@export var flash_duration: float = 0.3

# Current health of heart
var current_health: int = MAX_HEALTH

# Health label found once
@onready var health_label: Label = $"../BottomPanel/HealthLabel"
# Game node found once
@onready var game: Node2D = $".."

# Flashes the heart when it takes damage
func flash() -> void:
	modulate = flash_color
	var tween = create_tween()
	tween.tween_property(self, "modulate", Color.WHITE, flash_duration)

# Updates the tree frame to match current health
func update_stage() -> void:
	var stage: int = 0
	for threshold in stages_thresholds:
		if threshold >= current_health:
			stage += 1
	frame = stage

# Stops the game when the heart is destroyed
func game_over() -> void:
	game.end_game("Game Over!")

# Reduces health by the given damage
func take_damage(damage: int) -> void:
	current_health -= damage
	health_label.text = "Health: " + str(current_health)
	update_stage()
	flash()
	if current_health <= 0:
		game_over()
