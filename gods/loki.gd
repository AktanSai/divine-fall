extends "res://tower.gd"

# Fire template
const FIRE_SCENE = preload("res://effect/fire_effect.tscn")

# Burns every enemy in range every timer tick
func _on_shoot_timer_timeout() -> void:
	for enemy in enemies:
		enemy.take_damage(tower_damage)
		var fire = FIRE_SCENE.instantiate()
		enemy.add_child(fire)
