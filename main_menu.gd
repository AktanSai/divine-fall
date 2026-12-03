extends Control

func _on_play_button_pressed() -> void:
	get_tree().change_scene_to_file("res://game.tscn")


func _on_quit_button_pressed() -> void:
	get_tree().quit()


# Hides the Quit button in the browser, where the game can't close the tab
func _ready() -> void:
	if OS.has_feature("web"):
		%QuitButton.visible = false
