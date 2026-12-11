extends Area2D
## Estrella o zanahoria que se recoge al tocarla.

enum Kind { STAR, CARROT }

@export var kind: Kind = Kind.STAR

@onready var sprite: AnimatedSprite2D = $Sprite

var _base_y := 0.0
var _t := 0.0


func _ready() -> void:
	if kind == Kind.STAR:
		add_to_group("stars")
	_base_y = position.y
	_t = position.x * 0.05
	sprite.play("default")
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	_t += delta * 3.0
	position.y = _base_y + sin(_t) * 2.0


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	if kind == Kind.STAR:
		Game.collect_star()
	elif not Game.heal():
		return
	set_deferred("monitoring", false)
	var tw := create_tween()
	tw.tween_property(self, "position:y", position.y - 14.0, 0.25)
	tw.parallel().tween_property(self, "modulate:a", 0.0, 0.25)
	tw.tween_callback(queue_free)
