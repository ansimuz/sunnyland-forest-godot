extends AnimatedSprite2D
## Efecto que se reproduce una vez y desaparece.


func _ready() -> void:
	animation_finished.connect(queue_free)
	play("default")
