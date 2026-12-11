extends Node2D
## Main scene: counts the level stars and starts the game.


func _ready() -> void:
	Game.start_level(get_tree().get_nodes_in_group("stars").size())
