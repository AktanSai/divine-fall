extends Node2D

# Enemy template
const ENEMY_SCENE = preload("res://enemy.tscn")
# Number of enemies in one wave
@export var enemies_per_wave: int = 5
# How many enemies have been spawned in this wave
var enemies_spawned: int = 0
# Spawns a new enemy at the start of the path.
func _on_spawn_timer_timeout() -> void:
	var new_enemy = ENEMY_SCENE.instantiate()
	$EnemyPath.add_child(new_enemy)
	enemies_spawned += 1
	if enemies_spawned >= 5:
		$SpawnTimer.stop()
