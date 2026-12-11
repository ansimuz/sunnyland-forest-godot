extends Node2D
## Escena principal: cuenta las estrellas del nivel e inicia la partida.


func _ready() -> void:
	Game.start_level(get_tree().get_nodes_in_group("stars").size())
