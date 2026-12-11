extends AnimatedSprite2D
## Effect that plays once and then frees itself.


func _ready() -> void:
	animation_finished.connect(queue_free)
	play("default")
