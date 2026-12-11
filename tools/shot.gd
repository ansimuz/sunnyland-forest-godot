extends Node
## Herramienta de prueba: toma capturas del nivel en varias posiciones.
## Uso: godot --path . res://tools/shot.tscn -- <carpeta_salida>

var out := "user://"


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	var player: CharacterBody2D = main.get_node("Player")
	var cam: Camera2D = player.get_node("Camera")
	cam.position_smoothing_enabled = false
	await _frames(40)
	_save("00_start")
	# Correr a la derecha 2.5 s y saltar
	Input.action_press("move_right")
	await get_tree().create_timer(1.0).timeout
	Input.action_press("jump")
	await get_tree().create_timer(0.3).timeout
	Input.action_release("jump")
	await get_tree().create_timer(0.8).timeout
	Input.action_release("move_right")
	_save("01_run")
	print("pos ", player.global_position, " lives ", Game.lives, " stars ", Game.stars, "/", Game.total_stars)
	for x in [400, 760, 1080, 1400, 1650, 1900]:
		player.global_position = Vector2(x, 100)
		player.velocity = Vector2.ZERO
		await get_tree().create_timer(1.0).timeout
		_save("x%d" % x)
		print("x ", x, " pos ", player.global_position, " lives ", Game.lives, " stars ", Game.stars)
	# Prueba de aplastar: caer sobre una babosa
	var slug: Node2D = null
	for e in get_tree().get_nodes_in_group("enemies"):
		if e.name.begins_with("Slug"):
			slug = e
			break
	var n_before := get_tree().get_nodes_in_group("enemies").size()
	player.global_position = slug.global_position + Vector2(0, -60)
	player.velocity = Vector2.ZERO
	await get_tree().create_timer(0.3).timeout
	_save("stomp")
	await get_tree().create_timer(0.5).timeout
	print("stomp: enemies ", n_before, " -> ", get_tree().get_nodes_in_group("enemies").size(), " lives ", Game.lives)
	# Prueba de daño: caminar hacia otra babosa
	var slug2: Node2D = get_tree().get_nodes_in_group("enemies")[0]
	player.global_position = slug2.global_position + Vector2(-40, -12)
	player.velocity = Vector2.ZERO
	await get_tree().create_timer(0.3).timeout
	Input.action_press("move_right")
	await get_tree().create_timer(0.6).timeout
	Input.action_release("move_right")
	_save("hurt")
	print("hurt: lives ", Game.lives)
	await get_tree().create_timer(0.5).timeout
	get_tree().quit()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _save(name: String) -> void:
	var img := get_viewport().get_texture().get_image()
	img.save_png(out.path_join(name + ".png"))
