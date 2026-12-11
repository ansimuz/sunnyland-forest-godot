extends Area2D
## Fireball spit by the piranha plant. Flies straight, hurts the player
## and pops when it hits a wall or the player, or after a few seconds.

const SPEED := 85.0
const LIFETIME := 3.0

# Pixel palette, outer to inner
const C_DARK := Color("8c2a1c")
const C_RED := Color("d9482b")
const C_ORANGE := Color("f59a2c")
const C_CORE := Color("ffe58a")

var direction := -1.0

var _life := LIFETIME
var _t := 0.0
var _popping := false


func _ready() -> void:
	add_to_group("hazards")
	body_entered.connect(func(_body: Node) -> void: pop())


func _physics_process(delta: float) -> void:
	_t += delta
	if _popping:
		queue_redraw()
		return
	position.x += direction * SPEED * delta
	_life -= delta
	if _life <= 0.0:
		pop()
	queue_redraw()


## Called by the player when it gets hit, or when hitting a wall.
func pop() -> void:
	if _popping:
		return
	_popping = true
	_t = 0.0
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector2(1.8, 1.8), 0.15)
	tw.parallel().tween_property(self, "modulate:a", 0.0, 0.15)
	tw.tween_callback(queue_free)


func _draw() -> void:
	var d := direction
	var flick := int(_t * 14.0) % 2 == 0
	# Tail behind the ball (flickers between two shapes)
	_tail(0, -2, 3, 3, C_RED)
	if flick:
		_tail(3, -1, 2, 2, C_ORANGE)
		_tail(5, -3, 1, 1, C_RED)
	else:
		_tail(3, -3, 2, 2, C_ORANGE)
		_tail(5, 0, 1, 1, C_RED)
	# Ball, 8x8
	_px(Vector2(-4, -3), Vector2(8, 6), C_DARK)
	_px(Vector2(-3, -4), Vector2(6, 8), C_DARK)
	_px(Vector2(-3, -3), Vector2(6, 6), C_RED)
	_px(Vector2(-2 + d, -2), Vector2(4, 4), C_ORANGE)
	_px(Vector2(-1 + d, -1), Vector2(2, 2) if flick else Vector2(2, 1), C_CORE)


## Draws a tail piece `gap` pixels behind the ball's back edge.
func _tail(gap: int, y: int, w: int, h: int, color: Color) -> void:
	var x := 4 + gap if direction < 0.0 else -4 - gap - w
	_px(Vector2(x, y), Vector2(w, h), color)


func _px(pos: Vector2, size: Vector2, color: Color) -> void:
	draw_rect(Rect2(pos.round(), size), color)
