extends Node2D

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
