extends PathFollow2D

# Enemy speed in pixels per second
const MOVE_SPEED: int = 40
# Damage dealt to the heart on arrival
const DAMAGE: int = 10
# Enemy start max health
@export var max_health: int = 30
# Enemy gold reward per unit
@export var gold_reward: int = 5
# Enemy current health
var current_health: int
# Heart node, found once when the scene starts
@onready var heart: Sprite2D = $"../../Heart"
# Game node, found once
@onready var game: Node2D = $"../.."
# Moves the enemy forward along the path
func move_along_path(delta: float) -> void:
	progress += MOVE_SPEED * delta
# Damages the heart and removes the enemy when it reaches the end of the path
func deal_damage() -> void:
	if progress_ratio >= 1.0:
		heart.take_damage(DAMAGE)
		queue_free()
# Reduces health by the given damage and removes the enemy at zero
func take_damage(damage: int) -> void:
	current_health -= damage
	if current_health <= 0:
		game.add_gold(gold_reward)
		queue_free()
# Every frame moves the enemy along the path
func _process(delta: float) -> void:
	move_along_path(delta)
	deal_damage()
# Starts with full health when the enemy enters the game
func _ready() -> void:
	current_health = max_health
