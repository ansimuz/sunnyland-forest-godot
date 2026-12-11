extends Enemy
## Slug: walks and turns around at walls and ledges.

@export var speed := 22.0
@export var start_left := true

@onready var body: CharacterBody2D = $Body
@onready var sprite: AnimatedSprite2D = $Body/Sprite
@onready var floor_ray: RayCast2D = $Body/FloorRay

var _dir := -1.0


func _ready() -> void:
	_dir = -1.0 if start_left else 1.0
	sprite.play("walk")


func _physics_process(delta: float) -> void:
	body.velocity.y = min(body.velocity.y + 720.0 * delta, 300.0)
	body.velocity.x = _dir * speed
	floor_ray.position.x = 9.0 * _dir
	body.move_and_slide()
	if body.is_on_wall() or (body.is_on_floor() and not floor_ray.is_colliding()):
		_dir = -_dir
	sprite.flip_h = _dir > 0.0
	# Keep the root node on top of the physics body
	global_position += body.position
	body.position = Vector2.ZERO
