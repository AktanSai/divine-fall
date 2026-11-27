extends PathFollow2D

# Enemy speed in pixels per second
@export var move_speed: int = 40
# Damage dealt to the heart on arrival
@export var damage: int = 10
# Enemy start max health
@export var max_health: int = 30
# Sprite offset used during the death animation
@export var death_offset: Vector2 = Vector2(0, -32)

# Enemy current health
var current_health: int
# 1.0 is normal speed, smaller values slow the enemy down
var speed_multiplier: float = 1.0
# Is enemy dead?
var is_dead: bool = false

# Heart node, found once when the scene starts
@onready var heart: Sprite2D = $"../../Heart"

# Marks the enemy as dead, plays the death animation and turns off its hitbox
func die() -> void:
	is_dead = true
	$AnimatedSprite2D.offset = death_offset
	$AnimatedSprite2D.play("death")
	$HitBox/CollisionShape2D.set_deferred("disabled", true)

# Moves the enemy along the path and turns it to face the movement
func move_along_path(delta: float) -> void:
	var old_x = position.x
	progress += move_speed * speed_multiplier * delta
	if position.x < old_x:
		$AnimatedSprite2D.flip_h = true
	elif position.x > old_x:
		$AnimatedSprite2D.flip_h = false

# Slows the enemy down for a short time
func slow(multiplier: float) -> void:
	speed_multiplier = multiplier
	$SlowTimer.start()

# Damages the heart and removes the enemy when it reaches the end of the path
func deal_damage() -> void:
	if progress_ratio >= 1.0:
		heart.take_damage(damage)
		queue_free()

# Reduces health by the given damage and kills the enemy at zero
func take_damage(damage_hit: int) -> void:
	if is_dead:
		return
	current_health -= damage_hit
	if current_health <= 0:
		die()

# Every frame moves the enemy along the path
func _process(delta: float) -> void:
	if is_dead:
		return
	move_along_path(delta)
	deal_damage()

# Starts with full health when the enemy enters the game
func _ready() -> void:
	current_health = max_health

# Return normal speed
func _on_slow_timer_timeout() -> void:
	speed_multiplier = 1.0

# Removes the enemy after the death animation
func _on_animated_sprite_2d_animation_finished() -> void:
	queue_free()
