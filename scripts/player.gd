extends CharacterBody2D
## The bunny girl: runs, jumps and stomps enemies by landing on them.

const SPEED := 95.0
const ACCEL := 700.0
const FRICTION := 900.0
const GRAVITY := 720.0
const MAX_FALL := 300.0
const JUMP_VELOCITY := -245.0
const STOMP_BOUNCE := -200.0
const COYOTE_TIME := 0.1
const JUMP_BUFFER := 0.12
const INVINCIBLE_TIME := 1.5
const HURT_TIME := 0.4

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var hurtbox: Area2D = $Hurtbox

var _coyote := 0.0
var _jump_buffer := 0.0
var _invincible := 0.0
var _hurt := 0.0
var _dead := false


func _ready() -> void:
	Game.game_over.connect(_on_game_over)
	Game.level_won.connect(_on_level_won)


func _physics_process(delta: float) -> void:
	if _dead:
		velocity.y = min(velocity.y + GRAVITY * delta, MAX_FALL)
		position += velocity * delta
		return

	_invincible = max(_invincible - delta, 0.0)
	_hurt = max(_hurt - delta, 0.0)
	sprite.visible = _invincible <= 0.0 or int(_invincible * 20.0) % 2 == 0

	# Gravity
	if not is_on_floor():
		velocity.y = min(velocity.y + GRAVITY * delta, MAX_FALL)
		_coyote = max(_coyote - delta, 0.0)
	else:
		_coyote = COYOTE_TIME

	var dir := 0.0
	if _hurt <= 0.0 and not Game.finished:
		dir = Input.get_axis("move_left", "move_right")

	# Horizontal movement
	if dir != 0.0:
		velocity.x = move_toward(velocity.x, dir * SPEED, ACCEL * delta)
		sprite.flip_h = dir < 0.0
	elif _hurt <= 0.0:
		velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)

	# Jump with coyote time and input buffer
	_jump_buffer = max(_jump_buffer - delta, 0.0)
	if Input.is_action_just_pressed("jump") and not Game.finished:
		_jump_buffer = JUMP_BUFFER
	if _jump_buffer > 0.0 and _coyote > 0.0 and _hurt <= 0.0:
		velocity.y = JUMP_VELOCITY
		_jump_buffer = 0.0
		_coyote = 0.0
	# Variable jump: releasing the button cuts the jump short
	if Input.is_action_just_released("jump") and velocity.y < -80.0:
		velocity.y = -80.0

	move_and_slide()
	_check_stomps()
	_update_animation()

	# Falling into a pit
	if global_position.y > 300.0:
		_take_damage(true)


func _check_stomps() -> void:
	for area in hurtbox.get_overlapping_areas():
		_on_hurtbox_area_entered(area)


func _on_hurtbox_area_entered(area: Area2D) -> void:
	if _dead:
		return
	# Projectiles (fireballs) always hurt, you can't stomp them
	if area.is_in_group("hazards"):
		if _invincible <= 0.0:
			_take_damage(false, area.global_position.x)
			area.pop()
		return
	var enemy := area.owner
	if enemy == null or not enemy.is_in_group("enemies") or enemy.get("dead"):
		return
	# If we're falling and our feet are above the enemy's center: stomp!
	var feet_y := global_position.y + 10.0
	if velocity.y > 0.0 and feet_y < area.global_position.y + 2.0:
		enemy.stomp()
		velocity.y = STOMP_BOUNCE
		if Input.is_action_pressed("jump"):
			velocity.y = JUMP_VELOCITY * 1.1
	else:
		_take_damage(false, enemy.global_position.x)


func _take_damage(fell: bool, from_x: float = 0.0) -> void:
	if _dead:
		return
	if fell:
		Game.damage()
		if Game.lives > 0:
			global_position = _respawn_point()
			velocity = Vector2.ZERO
			_invincible = INVINCIBLE_TIME
		return
	if _invincible > 0.0:
		return
	Game.damage()
	_invincible = INVINCIBLE_TIME
	_hurt = HURT_TIME
	var push := signf(global_position.x - from_x)
	if push == 0.0:
		push = -1.0 if not sprite.flip_h else 1.0
	velocity = Vector2(push * 110.0, -150.0)


func _respawn_point() -> Vector2:
	var points := get_tree().get_nodes_in_group("checkpoints")
	var best := Vector2(40, 150)
	for p in points:
		if p.global_position.x <= global_position.x and p.global_position.x >= best.x:
			best = p.global_position
	return best


func _update_animation() -> void:
	var anim := "idle"
	if _hurt > 0.0 or _dead:
		anim = "hurt"
	elif not is_on_floor():
		anim = "jump" if velocity.y < 0.0 else "fall"
	elif absf(velocity.x) > 10.0:
		anim = "run"
	elif Input.is_action_pressed("ui_down") and not Game.finished:
		anim = "duck"
	if sprite.animation != anim:
		sprite.play(anim)


func _on_game_over() -> void:
	_dead = true
	sprite.visible = true
	sprite.play("hurt")
	velocity = Vector2(0, -220)
	set_collision_mask_value(1, false)
	z_index = 10


func _on_level_won() -> void:
	velocity.x = 0.0
