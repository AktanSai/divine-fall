extends "res://tower.gd"

#Slows enemy
@export var slow_multipier: float = 0.5

func _on_shoot_timer_timeout() -> void:
	for enemy in enemies:
		enemy.slow(slow_multipier)
