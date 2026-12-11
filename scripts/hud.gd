extends CanvasLayer
## HUD: zanahorias = vidas, contador de estrellas y mensajes.

const CARROT_TEX := preload("res://assets/misc/carrot.png")
const STAR_TEX := preload("res://assets/misc/star.png")

var _carrots: Array[TextureRect] = []
var _star_label: Label
var _message: Label
var _sub: Label


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS

	var carrots_box := HBoxContainer.new()
	carrots_box.position = Vector2(6, 5)
	carrots_box.add_theme_constant_override("separation", 1)
	add_child(carrots_box)
	for i in Game.MAX_LIVES:
		var t := TextureRect.new()
		t.texture = _frame(CARROT_TEX, Rect2(0, 0, 17, 19))
		t.stretch_mode = TextureRect.STRETCH_KEEP
		carrots_box.add_child(t)
		_carrots.append(t)

	var star_box := HBoxContainer.new()
	star_box.position = Vector2(318, 7)
	star_box.add_theme_constant_override("separation", 3)
	add_child(star_box)
	var star := TextureRect.new()
	star.texture = _frame(STAR_TEX, Rect2(0, 0, 13, 13))
	star.stretch_mode = TextureRect.STRETCH_KEEP
	star_box.add_child(star)
	_star_label = _make_label(8)
	star_box.add_child(_star_label)

	_message = _make_label(16)
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message.size = Vector2(384, 24)
	_message.position = Vector2(0, 80)
	add_child(_message)
	_sub = _make_label(8)
	_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sub.size = Vector2(384, 12)
	_sub.position = Vector2(0, 108)
	add_child(_sub)

	Game.lives_changed.connect(_on_lives_changed)
	Game.stars_changed.connect(_on_stars_changed)
	Game.game_over.connect(_show.bind("GAME OVER", "Presiona R para reintentar"))
	Game.level_won.connect(_show.bind("¡GANASTE!", "Juntaste todas las estrellas - R para jugar otra vez"))
	_on_lives_changed(Game.lives)
	_on_stars_changed(Game.stars, Game.total_stars)


func _frame(tex: Texture2D, region: Rect2) -> AtlasTexture:
	var a := AtlasTexture.new()
	a.atlas = tex
	a.region = region
	return a


func _make_label(size: int) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", Color("fff6d3"))
	l.add_theme_color_override("font_outline_color", Color("2b1a12"))
	l.add_theme_constant_override("outline_size", 4)
	return l


func _on_lives_changed(lives: int) -> void:
	for i in _carrots.size():
		var on := i < lives
		_carrots[i].modulate = Color.WHITE if on else Color(0.15, 0.1, 0.1, 0.6)
		if on and i == lives - 1:
			var tw := create_tween()
			_carrots[i].pivot_offset = Vector2(8, 9)
			_carrots[i].scale = Vector2(1.4, 1.4)
			tw.tween_property(_carrots[i], "scale", Vector2.ONE, 0.2)


func _on_stars_changed(collected: int, total: int) -> void:
	_star_label.text = "%d/%d" % [collected, total]


func _show(title: String, sub: String) -> void:
	_message.text = title
	_sub.text = sub


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		Game.restart()
