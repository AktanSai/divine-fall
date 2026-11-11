extends Node2D

# Damage dealt by one shot
@export var tower_damage: int = 10
# Enemies currently inside the tower range
var enemies: Array = []

# Adds an enemy to the list when it enters the range
func _on_range_area_entered(area: Area2D) -> void:
	var touched = area.get_parent()
	if touched.is_in_group("enemies"):
		enemies.append(touched)
		print(enemies.size())

# Removes an enemy from the list when it leaves the range
func _on_range_area_exited(area: Area2D) -> void:
	var touched = area.get_parent()
	if touched.is_in_group("enemies"):
		enemies.erase(touched)
		print(enemies.size())

# Shoots the first enemy in range every timer tick
func _on_shoot_timer_timeout() -> void:
	if enemies.size() > 0:
		enemies[0].take_damage(tower_damage)
