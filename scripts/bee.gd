extends Enemy
## Bee: flies side to side in a wavy pattern.

@export var range_x := 48.0
@export var range_y := 10.0
@export var speed := 1.2

@onready var sprite: AnimatedSprite2D = $Sprite

var _origin: Vector2
var _t := 0.0


func _ready() -> void:
	_origin = position
	_t = randf() * TAU
	sprite.play("fly")


func _physics_process(delta: float) -> void:
	_t += delta * speed
	var x := sin(_t) * range_x
	position = _origin + Vector2(x, sin(_t * 3.0) * range_y)
	sprite.flip_h = cos(_t) > 0.0
