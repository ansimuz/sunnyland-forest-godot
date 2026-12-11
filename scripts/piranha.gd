extends Enemy
## Piranha plant: stays in place and spits fireballs at the player when nearby.

const FIREBALL := preload("res://scenes/fireball.tscn")
const SIGHT_X := 190.0  # roughly one screen width away
const SIGHT_Y := 70.0
const SPIT_FRAME := 3   # attack frame where the head lunges forward
const MOUTH := Vector2(26, -16)  # relative to the feet, facing right

@onready var sprite: AnimatedSprite2D = $Sprite

var _timer := 0.0


func _ready() -> void:
	_timer = randf_range(1.0, 2.0)
	sprite.play("idle")
	sprite.animation_finished.connect(func(): sprite.play("idle"))
	sprite.frame_changed.connect(_on_frame_changed)


func _process(delta: float) -> void:
	var player := _player()
	if player:
		# The sprite faces left by default
		sprite.flip_h = player.global_position.x > global_position.x
	if sprite.animation == "attack":
		return
	_timer -= delta
	if _timer <= 0.0 and player and _can_see(player):
		_timer = randf_range(1.6, 2.6)
		sprite.play("attack")


func _on_frame_changed() -> void:
	if dead or sprite.animation != "attack" or sprite.frame != SPIT_FRAME:
		return
	var dir := 1.0 if sprite.flip_h else -1.0
	var ball := FIREBALL.instantiate()
	ball.direction = dir
	ball.global_position = global_position + Vector2(MOUTH.x * dir, MOUTH.y)
	get_parent().add_child(ball)


func _can_see(player: Node2D) -> bool:
	var d := player.global_position - global_position
	return absf(d.x) < SIGHT_X and absf(d.y + 20.0) < SIGHT_Y


func _player() -> Node2D:
	return get_tree().get_first_node_in_group("player") as Node2D
