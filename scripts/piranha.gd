extends Enemy
## Piranha plant: stays in place and bites every now and then.

@onready var sprite: AnimatedSprite2D = $Sprite

var _timer := 0.0


func _ready() -> void:
	_timer = randf_range(1.0, 2.5)
	sprite.play("idle")
	sprite.animation_finished.connect(func(): sprite.play("idle"))


func _process(delta: float) -> void:
	_timer -= delta
	if _timer <= 0.0:
		_timer = randf_range(1.5, 3.0)
		sprite.play("attack")
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player:
		sprite.flip_h = player.global_position.x > global_position.x
