class_name Enemy
extends Node2D
## Base de los enemigos. Se aplastan saltando encima.

const DEATH_FX := preload("res://scenes/enemy_death.tscn")

var dead := false


func stomp() -> void:
	if dead:
		return
	dead = true
	var fx := DEATH_FX.instantiate()
	fx.global_position = global_position + Vector2(0, -6)
	get_parent().add_child(fx)
	queue_free()
