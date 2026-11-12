extends Node2D

# Enemy template
const ENEMY_SCENE = preload("res://enemy.tscn")
# Tower template
const TOWER_SCENE = preload("res://tower.tscn")
# How many towers the player places each round
const TOWERS_PER_ROUND: int = 5
# Number of enemies in one wave
@export var enemies_per_wave: int = 5
# Extra enemy health added each wave
@export var health_per_wave: int = 10
# Number of waves to win
@export var max_waves: int = 10

# How many enemies have been spawned in this wave
var enemies_spawned: int = 0
# Cells that already have a tower
var busy_cells: Array = []
# Towers placed this round
var towers_current_round: Array = []
# Current wave
var current_wave: int = 1
# True while the player is placing towers
var is_build_time: bool = true
# True while the player is choosing a tower
var is_choose_time: bool = false
# How many tower were placed this round
var towers_placed: int = 0

# Wave label found once
@onready var wave_label: Label = $WaveLabel

# Announce victory if no enemies, last wave and current wave is last
func win() -> void:
	if current_wave == max_waves and enemies_spawned >= enemies_per_wave and $EnemyPath.get_child_count() == 0:
		print("Victory")
		get_tree().paused = true

# Shows the current wave on the screen
func update_wave_label() -> void:
	wave_label.text = "Wave: " + str(current_wave) + "/" + str(max_waves)
	
# Finds which tower of this round player clicked
func choose_tower(cell_position: Vector2) -> void:
	for tower in towers_current_round:
		if tower.position == cell_position:
			keep_tower(tower)
			return

# Keeps the chosen tower, removes the others and starts the wave
func keep_tower(chosen: Node2D) -> void:
	for tower in towers_current_round:
		if tower != chosen:
			busy_cells.erase(tower.position)
			tower.queue_free()
	towers_current_round.clear()
	towers_placed = 0
	is_choose_time = false
	$SpawnTimer.start()

# Spawns a new enemy at the start of the path
func _on_spawn_timer_timeout() -> void:
	var new_enemy = ENEMY_SCENE.instantiate()
	new_enemy.max_health += health_per_wave * (current_wave - 1)
	$EnemyPath.add_child(new_enemy)
	enemies_spawned += 1
	if enemies_spawned >= enemies_per_wave:
		$SpawnTimer.stop()
		if current_wave < max_waves:
			$WaveTimer.start()

# Starts the next wave after the pause
func _on_wave_timer_timeout() -> void:
	current_wave += 1
	enemies_spawned = 0
	update_wave_label()
	$SpawnTimer.start()

# Places a tower on the clicked cell
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT:
		var mouse_position = get_global_mouse_position()
		var cell_position = mouse_position.snapped(Vector2(16,16))
		if is_choose_time:
			choose_tower(cell_position)
			return
		if not is_build_time:
			return
		if cell_position in busy_cells:
			return
		var cell = Vector2i(cell_position / 16)
		if $Ground.get_cell_atlas_coords(cell) != Vector2i(0, 0):
			return
		var new_tower = TOWER_SCENE.instantiate()
		new_tower.position = cell_position
		towers_placed += 1
		if towers_placed == TOWERS_PER_ROUND:
			is_build_time = false
			is_choose_time = true
			print("Choose a tower")
		add_child(new_tower)
		busy_cells.append(cell_position)
		towers_current_round.append(new_tower)

# Checks every frame if the game is won.
func _process(_delta: float) -> void:
	win()

# Shows the starting wave when the game starts
func _ready() -> void:
	update_wave_label()
