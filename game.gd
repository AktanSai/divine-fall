extends Node2D

# Enemy templates, from weakest to strongest
const ENEMY_SCENES: Array = [preload("res://enemy.tscn"), preload("res://enemies/skeleton_rogue.tscn"), preload("res://enemies/orc_warrior.tscn")]
# Templates of all gods that can appear as towers
const GOD_SCENES: Array = [preload("res://gods/loki.tscn"), preload("res://gods/skadi.tscn"), preload("res://gods/thor.tscn")]
# How many towers the player places each round
const TOWERS_PER_ROUND: int = 5
# Cells enemies pass in order: entrance, five checkpoints, heart
const CHECKPOINTS: Array[Vector2i] = [Vector2i(5, 4), Vector2i(5, 20), Vector2i(36, 20), Vector2i(36, 5), Vector2i(20, 5), Vector2i(20, 36), Vector2i(36, 36)]
# Cells where towers can be built and enemies can walk
const PLAY_AREA: Rect2i = Rect2i(1, 1, 40, 40)
# Whole world in pixels, playfield plus the forest border; the camera stays inside it
const MAP_RECT: Rect2 = Rect2(-192, -64, 1024, 768)
# Rock left in place of every tower the player didn't keep
const ROCK_SCENE: PackedScene = preload("res://rock.tscn")
# Number of enemies in one wave
@export var enemies_per_wave: int = 5
# Extra enemy health added each wave
@export var health_per_wave: int = 10
# Number of waves to win
@export var max_waves: int = 10
# First wave where skeleton rogues can appear
@export var rogue_start_wave: int = 2
# First wave where orc warrior can appear
@export var orc_start_wave: int = 4
# How fast the camera moves, in pixels per second
@export var camera_speed: int = 300
# Farthest camera zoom (whole map width on screen)
@export var min_zoom: int = 1
# Closest camera zoom
@export var max_zoom: int = 3
# How fast the camera slides to the new zoom
@export var zoom_speed: float = 8.0
# Width of the strip along the screen edges that scrolls the camera, in screen pixels
@export var edge_scroll_margin: int = 8

# True after the Build button: the next left click on the ground orders a tower
var is_build_mode: bool = false
# Zoom the camera is sliding to, changed by the mouse wheel
var camera_zoom: int = 1
# Finds the shortest path between cells
var astar: AStarGrid2D = AStarGrid2D.new()
# Enemy type in current wave
var wave_enemy_scene: PackedScene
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
# What the hero was told to do: "" for nothing, "build" a tower or "destroy" a rock
var order: String = ""
# Cell the hero is going to work on
var order_cell: Vector2i
# True while the player is choosing a tower
var is_choose_time: bool = false
# How many tower were placed this round
var towers_placed: int = 0

# Cell cursor found once
@onready var cell_cursor: Sprite2D = $CellCursor
# Wave label found once
@onready var wave_label: Label = %WaveLabel
# Hint label found once
@onready var hint_label: Label = %HintLabel
# End screen found once
@onready var end_screen: NinePatchRect = %EndScreen
# End label found once
@onready var end_label: Label = %EndLabel
# Tower label found once
@onready var tower_label: Label = %TowerLabel
# Hero node found once
@onready var hero: Node2D = $Hero
# Yellow frame around the Build button, shown while build mode is on
@onready var select_frame = %SelectFrame

# Removes the rock from the cell and lets enemies walk through it again
func break_rock(cell: Vector2i) -> void:
	var rock = get_rock_at(cell)
	if rock != null:
		rock.queue_free()
	astar.set_point_solid(cell, false)

# Sends the hero to break the rock on the cell, while building or choosing a tower
func order_destroy(cell: Vector2i) -> void:
	if hero.is_working:
		return
	if not (is_build_time or is_choose_time):
		return
	if get_rock_at(cell) == null:
		return
	order_cell = cell
	order = "destroy"
	hero.path.clear()
	hero.path.append(cell_to_world(cell))

# Returns the rock standing on the cell, or null if the cell has no rock
func get_rock_at(cell: Vector2i) -> Node2D:
	for rock in get_tree().get_nodes_in_group("rocks"):
		if rock.position == cell_to_world(cell):
			return rock
	return null

# Sends the hero to build on the cell if building there is allowed and keeps the path open
func order_build(cell: Vector2i) -> void:
	if hero.is_working:
		return
	if not is_build_time:
		return
	if not can_build(cell):
		return
	# Try the cell as a wall, remember the answer, then take the wall back
	astar.set_point_solid(cell, true)
	var path_stays_open = is_path_open()
	astar.set_point_solid(cell, false)
	if not path_stays_open:
		return
	order_cell = cell
	order = "build"
	hero.path.clear()
	hero.path.append(cell_to_world(cell))

# Turns on build mode during the build phase: the cell cursor shows and left clicks order towers
func start_build_mode() -> void:
	if not is_build_time:
		return
	is_build_mode = true

# Returns the center of the cell in world pixels
func cell_to_world(cell: Vector2i) -> Vector2:
	return $Ground.to_global($Ground.map_to_local(cell))

# Called when the hero ends his work animation: carries out the order and clears it
func _on_hero_work_finished() -> void:
	if order == "":
		return
	if order == "build":
		place_tower(order_cell)
	if order == "destroy":
		break_rock(order_cell)
	order = ""

# Called when the hero stops at the end of his path
func _on_hero_arrived() -> void:
	if order == "":
		return
	hero.work()

# Puts a random god tower on the cell, removes a rock under it and counts it
func place_tower(cell: Vector2i) -> void:
	astar.set_point_solid(cell, true)
	var cell_position = cell_to_world(cell)
	var new_tower = GOD_SCENES.pick_random().instantiate()
	new_tower.clicked.connect(choose_tower)
	new_tower.position = cell_position
	towers_placed += 1
	update_tower_label()
	var rock = get_rock_at(cell)
	if rock != null:
		rock.queue_free()
	if towers_placed == TOWERS_PER_ROUND:
		is_build_time = false
		is_build_mode = false
		is_choose_time = true
		show_hint("Choose a tower to keep")
	add_child(new_tower)
	busy_cells.append(cell_position)
	towers_current_round.append(new_tower)

# Darkens every second cell so the player can see the grid
func draw_checker() -> void:
	for cell in $Ground.get_used_cells():
		if PLAY_AREA.has_point(cell) and (cell.x + cell.y) % 2 == 0:
			$Checker.set_cell(cell, 0, Vector2i(1, 10))

# Returns true if enemies can still reach every checkpoint
func is_path_open() -> bool:
	for i in range(CHECKPOINTS.size() - 1):
		if astar.get_id_path(CHECKPOINTS[i], CHECKPOINTS[i + 1]).is_empty():
			return false
	return true

# Redraws the enemy route line along the found path
func build_enemy_path() -> void:
	$EnemyPath.curve.clear_points()
	for cell in get_full_path():
		$EnemyPath.curve.add_point(cell_to_world(cell))

# Returns the whole enemy route through all checkpoints, cell by cell
func get_full_path() -> Array[Vector2i]:
	var full_path: Array[Vector2i] = []
	for i in range(CHECKPOINTS.size() - 1):
		var part = astar.get_id_path(CHECKPOINTS[i], CHECKPOINTS[i + 1])
		full_path.append_array(part)
	return full_path
	
# Returns enemy scenes allowed in the current wave
func get_available_enemies() -> Array:
	var available = [ENEMY_SCENES[0]]
	if current_wave >= rogue_start_wave:
		available.append(ENEMY_SCENES[1])
	if current_wave >= orc_start_wave:
		available.append(ENEMY_SCENES[2])
	return available

# Returns true if a tower can be placed on the cell
func can_build(cell: Vector2i) -> bool:
	if not PLAY_AREA.has_point(cell):
		return false
	if cell in CHECKPOINTS:
		return false
	if cell_to_world(cell) in busy_cells:
		return false
	var tile = $Grass.get_cell_tile_data(cell)
	if tile == null or not tile.get_custom_data("buildable"):
		return false
	return true

# Returns the cell under the mouse
func get_mouse_cell() -> Vector2i:
	return $Ground.local_to_map($Ground.to_local(get_global_mouse_position()))

# Returns the center of the cell under the mouse
func get_mouse_cell_position() -> Vector2:
	return cell_to_world(get_mouse_cell())

# Shows the end screen with a message and stops the game
func end_game(message: String) -> void:
	end_label.text = message
	end_screen.visible = true
	get_tree().paused = true
	
# Shows a hint to the player at the bottom of the screen
func show_hint(hint: String) -> void:
	hint_label.text = hint

# Updates the tower counter label
func update_tower_label() -> void:
	tower_label.text = str(towers_placed) + "/" + str(TOWERS_PER_ROUND)

# Checks if the wave is over: wins on the last wave, otherwise starts building
func check_wave_end() -> void:
	if enemies_spawned >= enemies_per_wave and $EnemyPath.get_child_count() == 0:
		if current_wave == max_waves:
			end_game("Victory!")
		else:
			start_build_phase()

# Shows the current wave on the screen
func update_wave_label() -> void:
	wave_label.text = str(current_wave) + "/" + str(max_waves)

# Keeps the clicked tower if it was placed this round
func choose_tower(tower: Node2D) -> void:
	if not is_choose_time:
		return
	if tower in towers_current_round:
		keep_tower(tower)

# Keeps the chosen tower, removes the others and starts the wave
func keep_tower(chosen: Node2D) -> void:
	for tower in towers_current_round:
		if tower != chosen:
			var rock = ROCK_SCENE.instantiate()
			rock.position = tower.position
			add_child(rock)
			busy_cells.erase(tower.position)
			tower.queue_free()
	towers_current_round.clear()
	towers_placed = 0
	update_tower_label()
	is_choose_time = false
	show_hint("Defend the heart!")
	wave_enemy_scene = get_available_enemies().pick_random()
	build_enemy_path()
	$SpawnTimer.start()

# Moves to the next round and lets the player build
func start_build_phase() -> void:
	current_wave += 1
	enemies_spawned = 0
	update_wave_label()
	update_tower_label()
	is_build_time = true
	show_hint("Place your towers")

# Spawns a new enemy at the start of the path
func _on_spawn_timer_timeout() -> void:
	var new_enemy = wave_enemy_scene.instantiate()
	new_enemy.max_health += health_per_wave * (current_wave - 1)
	$EnemyPath.add_child(new_enemy)
	enemies_spawned += 1
	if enemies_spawned >= enemies_per_wave:
		$SpawnTimer.stop()

# Handles the build key, the camera zoom and build clicks
func _unhandled_input(event: InputEvent) -> void:
	# The build key orders a tower right under the mouse and turns on build mode for the next clicks
	if event.is_action_pressed("build"):
		order_build(get_mouse_cell())
		start_build_mode()
	# The destroy key sends the hero to break the rock under the mouse
	if event.is_action_pressed("destroy"):
		order_destroy(get_mouse_cell())
	# Mouse wheel changes the camera zoom
	if event is InputEventMouseButton and event.is_pressed():
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			camera_zoom += 1
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			camera_zoom -= 1
		camera_zoom = clamp(camera_zoom, min_zoom, max_zoom)
	if event is InputEventMouseButton and event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT:
		if not is_build_mode:
			return
		order_build(get_mouse_cell())
		# Stop this click from also choosing the new tower
		get_viewport().set_input_as_handled()

# Every frame: checks the wave end, updates the cell cursor and moves the camera
func _process(delta: float) -> void:
	check_wave_end()
	cell_cursor.position = get_mouse_cell_position()
	cell_cursor.visible = is_build_time and is_build_mode
	select_frame.visible = is_build_time and is_build_mode
	if can_build(get_mouse_cell()):
		cell_cursor.frame = 0
	else:
		cell_cursor.frame = 1
	# Move the camera with the arrows or with the mouse at a screen edge
	var direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var mouse_screen = get_viewport().get_mouse_position()
	var screen_size = get_viewport_rect().size
	if mouse_screen.x < edge_scroll_margin:
		direction.x = -1
	if mouse_screen.y < edge_scroll_margin:
		direction.y = -1
	if mouse_screen.x > screen_size.x - edge_scroll_margin:
		direction.x = 1
	if mouse_screen.y > screen_size.y - edge_scroll_margin:
		direction.y = 1
	$Camera.position += direction * camera_speed * delta
	# Zoom toward the cursor: keep the same map point under the mouse
	var mouse_world = $Camera.position + mouse_screen / $Camera.zoom
	var target = Vector2(camera_zoom, camera_zoom)
	$Camera.zoom = $Camera.zoom.lerp(target, zoom_speed * delta)
	$Camera.position = mouse_world - mouse_screen / $Camera.zoom
	# Keep the camera inside the map, with the bottom row above the panel
	var view_size = screen_size / $Camera.zoom
	var map_end = MAP_RECT.end + Vector2(0, 56 / $Camera.zoom.y)
	$Camera.position = $Camera.position.clamp(MAP_RECT.position, map_end - view_size)
	# Holding the right button walks the hero to the mouse and cancels his order
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and not hero.is_working:
		hero.path.clear()
		hero.path.append(get_global_mouse_position())
		order = ""

# Sets up the navigator and the HUD when the game starts
func _ready() -> void:
	$Camera.position = MAP_RECT.get_center() - get_viewport_rect().size / $Camera.zoom / 2
	astar.region = PLAY_AREA
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	astar.update()
	build_enemy_path()
	update_tower_label()
	update_wave_label()
	show_hint("Place your towers")
	draw_checker()
	hero.arrived.connect(_on_hero_arrived)
	hero.work_finished.connect(_on_hero_work_finished)

func _on_restart_button_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_main_menu_button_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://main_menu.tscn")

# Called when the Build button in the panel is pressed
func _on_build_button_pressed() -> void:
	start_build_mode()
