extends "res://tower.gd"

# Thunder template
const THUNDER_SCENE = preload("res://effect/thunder_effect.tscn")
# How much weaker each next hit of the chain is
@export var damage_drop: int = 3

# Hits enemies in range one by one, each hit weaker than the last
func _on_shoot_timer_timeout() -> void:
	var chain_damage = tower_damage
	for enemy in enemies:
		enemy.take_damage(chain_damage)
		var thunder = THUNDER_SCENE.instantiate()
		enemy.add_child(thunder)
		chain_damage -= damage_drop
		if chain_damage <= 0:
			break
