extends AnimatedSprite2D

# Removes the effect when the animation ends
func _on_animation_finished() -> void:
	queue_free()
