extends Node2D

# Enemy template
const ENEMY_SCENE = preload("res://enemy.tscn")
# Tower template
const TOWER_SCENE = preload("res://tower.tscn")
# Number of enemies in one wave
@export var enemies_per_wave: int = 5
# How many enemies have been spawned in this wave
var enemies_spawned: int = 0
# Cells that already have a tower
var busy_cells: Array = []
# Spawns a new enemy at the start of the path.
func _on_spawn_timer_timeout() -> void:
	var new_enemy = ENEMY_SCENE.instantiate()
	$EnemyPath.add_child(new_enemy)
	enemies_spawned += 1
	if enemies_spawned >= enemies_per_wave:
		$SpawnTimer.stop()
# Places a tower on the clicked cell
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT:
		var mouse_position = get_global_mouse_position()
		var cell_position = mouse_position.snapped(Vector2(16,16))
		if cell_position in busy_cells:
			return
		var cell = Vector2i(cell_position / 16)
		if $Ground.get_cell_atlas_coords(cell) != Vector2i(0, 0):
			return
		var new_tower = TOWER_SCENE.instantiate()
		new_tower.position = cell_position
		add_child(new_tower)
		busy_cells.append(cell_position)
