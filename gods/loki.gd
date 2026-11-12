extends "res://tower.gd"

# Burns every enemy in range every timer tick
func _on_shoot_timer_timeout() -> void:
	for enemy in enemies:
		enemy.take_damage(tower_damage)
