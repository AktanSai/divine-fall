extends NinePatchRect

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		toggle_pause()

# Shows or hides the pause screen; ignored while the end screen holds the pause
func toggle_pause() -> void:
	if get_tree().paused and not visible:
		return
	visible = not visible
	get_tree().paused = visible

func _on_resume_button_pressed() -> void:
	toggle_pause()
