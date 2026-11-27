extends "res://tower.gd"

# Frost template
const FROST_SCENE = preload("res://effect/frost_effect.tscn")

# How much the enemies in range are slowed
@export var slow_multiplier: float = 0.5

# Slows every enemy in range every timer tick
func _on_shoot_timer_timeout() -> void:
	for enemy in enemies:
		enemy.slow(slow_multiplier)
		var frost = FROST_SCENE.instantiate()
		enemy.add_child(frost)
