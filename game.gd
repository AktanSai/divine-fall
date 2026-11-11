extends Node2D

# Enemy template
const ENEMY_SCENE = preload("res://enemy.tscn")

# Spawns a new enemy at the start of the path.
func _on_spawn_timer_timeout() -> void:
	var new_enemy = ENEMY_SCENE.instantiate()
	$EnemyPath.add_child(new_enemy)
