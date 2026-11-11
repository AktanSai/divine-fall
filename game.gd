extends Node2D

# Enemy template
const ENEMY_SCENE = preload("res://enemy.tscn")
# Tower template
const TOWER_SCENE = preload("res://tower.tscn")
# Number of enemies in one wave
@export var enemies_per_wave: int = 5
# How many enemies have been spawned in this wave
var enemies_spawned: int = 0
# Spawns a new enemy at the start of the path.
func _on_spawn_timer_timeout() -> void:
	var new_enemy = ENEMY_SCENE.instantiate()
	$EnemyPath.add_child(new_enemy)
	enemies_spawned += 1
	if enemies_spawned >= enemies_per_wave:
		$SpawnTimer.stop()
# Places a tower on the clicked cell
func _unhandled_input(event: InputEvent) -> void:
	print("event: ", event)
	if event is InputEventMouseButton and event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT:
		var new_tower = TOWER_SCENE.instantiate()
		var mouse_position = get_global_mouse_position()
		print("left click!")
		new_tower.position = mouse_position.snapped(Vector2(16,16))
		add_child(new_tower)
