extends Node
## Generates the demo resources and scenes from the spritesheets.
## Usage:  godot --headless --path . res://tools/build.tscn
##
## Creates: resources/*.tres (SpriteFrames, TileSet), scenes/*.tscn and icon.png.
## The level is described below in build_level() using tile coordinates (16px).

const T := 16
const W := 128
const H := 15

const L_WORLD := 1
const L_PLAYER := 2
const L_ENEMY := 4
const L_HITBOX := 8
const L_PICKUP := 16

# Coordinates in tileset.png
const GRASS_L := Vector2i(7, 3)
const GRASS_M := [Vector2i(8, 3), Vector2i(9, 3)]
const GRASS_R := Vector2i(10, 3)
const WALL_L := [Vector2i(7, 4), Vector2i(7, 5)]
const WALL_R := [Vector2i(10, 4), Vector2i(10, 5)]
const FILL := [Vector2i(9, 4), Vector2i(8, 5), Vector2i(9, 5), Vector2i(9, 5), Vector2i(8, 4)]
const CRATE := Vector2i(8, 7)
const LOG := [Vector2i(4, 0), Vector2i(5, 0)]
const DECOR := [Vector2i(8, 2), Vector2i(9, 2)]

# Pixel adjustments to props, tweaked by hand in the editor
const PROP_NUDGE := {
	"tree_9": Vector2(-25, 17),
	"tree_64": Vector2(19, 17),
	"tree_97": Vector2(-37, 31),
}


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("res://resources")
	DirAccess.make_dir_recursive_absolute("res://scenes")
	build_frames()
	build_tileset()
	build_actor_scenes()
	build_level()
	build_icon()
	print("Build OK")
	get_tree().quit()


# ---------------------------------------------------------------- SpriteFrames

func _add_anim(sf: SpriteFrames, anim: String, path: String, count: int, fps: float, loop: bool) -> void:
	var tex: Texture2D = load(path)
	var fw := tex.get_width() / count
	var fh := tex.get_height()
	if not sf.has_animation(anim):
		sf.add_animation(anim)
	sf.set_animation_speed(anim, fps)
	sf.set_animation_loop(anim, loop)
	for i in count:
		var a := AtlasTexture.new()
		a.atlas = tex
		a.region = Rect2(i * fw, 0, fw, fh)
		sf.add_frame(anim, a)


func _new_frames() -> SpriteFrames:
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	return sf


func build_frames() -> void:
	var p := _new_frames()
	_add_anim(p, "idle", "res://assets/player/idle.png", 9, 8, true)
	_add_anim(p, "run", "res://assets/player/skip.png", 8, 12, true)
	_add_anim(p, "jump", "res://assets/player/jump.png", 4, 10, false)
	_add_anim(p, "fall", "res://assets/player/fall.png", 4, 10, false)
	_add_anim(p, "hurt", "res://assets/player/hurt.png", 2, 8, true)
	_add_anim(p, "duck", "res://assets/player/duck.png", 4, 12, false)
	_add_anim(p, "climb", "res://assets/player/climb.png", 4, 8, true)
	ResourceSaver.save(p, "res://resources/player_frames.tres")

	var s := _new_frames()
	_add_anim(s, "walk", "res://assets/enemies/slug.png", 4, 8, true)
	ResourceSaver.save(s, "res://resources/slug_frames.tres")

	var b := _new_frames()
	_add_anim(b, "fly", "res://assets/enemies/bee.png", 8, 14, true)
	ResourceSaver.save(b, "res://resources/bee_frames.tres")

	var pp := _new_frames()
	_add_anim(pp, "idle", "res://assets/enemies/piranha-plant.png", 5, 8, true)
	_add_anim(pp, "attack", "res://assets/enemies/piranha-plant-attack.png", 4, 10, false)
	ResourceSaver.save(pp, "res://resources/piranha_frames.tres")

	var st := _new_frames()
	_add_anim(st, "default", "res://assets/misc/star.png", 6, 10, true)
	ResourceSaver.save(st, "res://resources/star_frames.tres")

	var c := _new_frames()
	_add_anim(c, "default", "res://assets/misc/carrot.png", 4, 8, true)
	ResourceSaver.save(c, "res://resources/carrot_frames.tres")

	var d := _new_frames()
	_add_anim(d, "default", "res://assets/misc/enemy-death.png", 6, 15, false)
	ResourceSaver.save(d, "res://resources/enemy_death_frames.tres")


# ---------------------------------------------------------------- TileSet

func build_tileset() -> void:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(T, T)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, L_WORLD)
	ts.set_physics_layer_collision_mask(0, 0)

	var src := TileSetAtlasSource.new()
	src.texture = load("res://assets/environment/tileset.png")
	src.texture_region_size = Vector2i(T, T)
	ts.add_source(src, 0)

	var solid := PackedVector2Array([Vector2(-8, -8), Vector2(8, -8), Vector2(8, 8), Vector2(-8, 8)])
	var solid_tiles: Array = [GRASS_L, GRASS_R, CRATE]
	solid_tiles.append_array(GRASS_M)
	solid_tiles.append_array(WALL_L)
	solid_tiles.append_array(WALL_R)
	solid_tiles.append_array(FILL)
	for c in solid_tiles:
		if src.has_tile(c):
			continue
		src.create_tile(c)
		var td := src.get_tile_data(c, 0)
		td.add_collision_polygon(0)
		td.set_collision_polygon_points(0, 0, solid)

	var top := PackedVector2Array([Vector2(-8, -8), Vector2(8, -8), Vector2(8, -2), Vector2(-8, -2)])
	for c in LOG:
		src.create_tile(c)
		var td := src.get_tile_data(c, 0)
		td.add_collision_polygon(0)
		td.set_collision_polygon_points(0, 0, top)
		td.set_collision_polygon_one_way(0, 0, true)

	for c in DECOR:
		src.create_tile(c)

	ResourceSaver.save(ts, "res://resources/tileset.tres")


# ---------------------------------------------------------------- Actor scenes

func _rect(size: Vector2) -> CollisionShape2D:
	var cs := CollisionShape2D.new()
	cs.name = "Collision"
	var r := RectangleShape2D.new()
	r.size = size
	cs.shape = r
	return cs


func _circle(radius: float) -> CollisionShape2D:
	var cs := CollisionShape2D.new()
	cs.name = "Collision"
	var c := CircleShape2D.new()
	c.radius = radius
	cs.shape = c
	return cs


func _sprite(frames_path: String, anim: String) -> AnimatedSprite2D:
	var s := AnimatedSprite2D.new()
	s.name = "Sprite"
	s.sprite_frames = load(frames_path)
	s.animation = anim
	s.autoplay = anim
	return s


func _hitbox(pos: Vector2, size: Vector2) -> Area2D:
	var a := Area2D.new()
	a.name = "Hitbox"
	a.position = pos
	a.collision_layer = L_HITBOX
	a.collision_mask = 0
	a.monitoring = false
	a.add_child(_rect(size))
	return a


func _own(node: Node, owner_node: Node) -> void:
	for child in node.get_children():
		child.owner = owner_node
		if child.scene_file_path == "":
			_own(child, owner_node)


func _save_scene(root: Node, path: String) -> void:
	_own(root, root)
	var ps := PackedScene.new()
	var err := ps.pack(root)
	assert(err == OK)
	ResourceSaver.save(ps, path)
	root.free()


func build_actor_scenes() -> void:
	# Enemy death effect
	var fx := _sprite("res://resources/enemy_death_frames.tres", "default")
	fx.name = "EnemyDeath"
	fx.autoplay = ""
	fx.set_script(load("res://scripts/oneshot_fx.gd"))
	_save_scene(fx, "res://scenes/enemy_death.tscn")

	# Player (origin = body center, feet at y=+10)
	var p := CharacterBody2D.new()
	p.name = "Player"
	p.set_script(load("res://scripts/player.gd"))
	p.add_to_group("player", true)
	p.collision_layer = L_PLAYER
	p.collision_mask = L_WORLD
	p.floor_snap_length = 4.0
	var ps := _sprite("res://resources/player_frames.tres", "idle")
	ps.position = Vector2(0, -6)
	p.add_child(ps)
	p.add_child(_rect(Vector2(10, 20)))
	var hb := Area2D.new()
	hb.name = "Hurtbox"
	hb.collision_layer = 0
	hb.collision_mask = L_HITBOX
	hb.add_child(_rect(Vector2(12, 20)))
	p.add_child(hb)
	var cam := Camera2D.new()
	cam.name = "Camera"
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = W * T
	cam.limit_bottom = H * T
	cam.position_smoothing_enabled = true
	cam.position_smoothing_speed = 7.0
	cam.drag_horizontal_enabled = true
	cam.drag_left_margin = 0.1
	cam.drag_right_margin = 0.1
	p.add_child(cam)
	_save_scene(p, "res://scenes/player.tscn")

	# Slug (origin = feet)
	var s := Node2D.new()
	s.name = "Slug"
	s.set_script(load("res://scripts/slug.gd"))
	s.add_to_group("enemies", true)
	var body := CharacterBody2D.new()
	body.name = "Body"
	body.collision_layer = L_ENEMY
	body.collision_mask = L_WORLD
	s.add_child(body)
	var ss := _sprite("res://resources/slug_frames.tres", "walk")
	ss.centered = false
	ss.offset = Vector2(-16, -21)
	body.add_child(ss)
	var bc := _rect(Vector2(18, 10))
	bc.position = Vector2(0, -5)
	body.add_child(bc)
	var ray := RayCast2D.new()
	ray.name = "FloorRay"
	ray.position = Vector2(-9, -2)
	ray.target_position = Vector2(0, 8)
	ray.collision_mask = L_WORLD
	body.add_child(ray)
	body.add_child(_hitbox(Vector2(0, -7), Vector2(18, 12)))
	_save_scene(s, "res://scenes/slug.tscn")

	# Bee (origin = center)
	var b := Node2D.new()
	b.name = "Bee"
	b.set_script(load("res://scripts/bee.gd"))
	b.add_to_group("enemies", true)
	b.add_child(_sprite("res://resources/bee_frames.tres", "fly"))
	b.add_child(_hitbox(Vector2(0, 0), Vector2(18, 16)))
	_save_scene(b, "res://scenes/bee.tscn")

	# Fireball (spit by the piranha plant; drawn in code)
	var fb := Area2D.new()
	fb.name = "Fireball"
	fb.set_script(load("res://scripts/fireball.gd"))
	fb.collision_layer = L_HITBOX
	fb.collision_mask = L_WORLD
	fb.z_index = 2
	fb.add_child(_circle(4.0))
	_save_scene(fb, "res://scenes/fireball.tscn")

	# Piranha plant (origin = feet)
	var pl := Node2D.new()
	pl.name = "Piranha"
	pl.set_script(load("res://scripts/piranha.gd"))
	pl.add_to_group("enemies", true)
	var pls := _sprite("res://resources/piranha_frames.tres", "idle")
	pls.centered = false
	pls.offset = Vector2(-30, -45)
	pl.add_child(pls)
	pl.add_child(_hitbox(Vector2(0, -16), Vector2(18, 30)))
	_save_scene(pl, "res://scenes/piranha.tscn")

	# Star and carrot
	for info in [["Star", "star_frames", 6.0, 0], ["Carrot", "carrot_frames", 7.0, 1]]:
		var a := Area2D.new()
		a.name = info[0]
		a.set_script(load("res://scripts/pickup.gd"))
		a.set("kind", info[3])
		a.collision_layer = L_PICKUP
		a.collision_mask = L_PLAYER
		a.add_child(_sprite("res://resources/%s.tres" % info[1], "default"))
		a.add_child(_circle(info[2]))
		_save_scene(a, "res://scenes/%s.tscn" % String(info[0]).to_lower())


# ---------------------------------------------------------------- Level

var grid := []  # grid[y][x] -> "" empty, "#" ground, "B" crate, "=" log


func _fill(x0: int, x1: int, top: int, ch := "#") -> void:
	for y in range(top, H):
		for x in range(x0, x1 + 1):
			grid[y][x] = ch


func _put(x: int, y: int, ch: String) -> void:
	grid[y][x] = ch


func _platform(x0: int, x1: int, y: int) -> void:
	for x in range(x0, x1 + 1):
		grid[y][x] = "="


func _solid(x: int, y: int) -> bool:
	if x < 0 or x >= W:
		return true
	if y < 0 or y >= H:
		return y >= H
	return grid[y][x] == "#"


func _pick(arr: Array, x: int, y: int):
	return arr[(x * 7 + y * 13) % arr.size()]


func build_level() -> void:
	grid = []
	for y in H:
		var row := []
		row.resize(W)
		row.fill("")
		grid.append(row)

	# --- Terrain (x0, x1, top row). Base ground is at row 12.
	_fill(0, 21, 12)
	_fill(14, 18, 10)
	_fill(25, 41, 12)
	_platform(30, 34, 10)
	_fill(42, 56, 10)
	_fill(45, 55, 8)
	_fill(61, 81, 12)
	_put(66, 11, "B"); _put(67, 11, "B"); _put(67, 10, "B")
	_put(74, 11, "B"); _put(75, 11, "B"); _put(74, 10, "B"); _put(75, 10, "B"); _put(75, 9, "B")
	_fill(85, 100, 12)
	_platform(87, 89, 10)
	_platform(91, 94, 8)
	_fill(101, 112, 10)
	_fill(113, 127, 12)

	var root := Node2D.new()
	root.name = "Main"
	root.set_script(load("res://scripts/main.gd"))

	# --- Parallax background
	for info in [["Background", "background.png", 192, 0.15, 4], ["Middleground", "middleground.png", 384, 0.45, 3]]:
		var px := Parallax2D.new()
		px.name = info[0]
		px.scroll_scale = Vector2(info[3], 1.0)
		px.repeat_size = Vector2(info[2], 0)
		px.repeat_times = info[4]
		px.z_index = -10
		var spr := Sprite2D.new()
		spr.name = "Sprite"
		spr.centered = false
		spr.texture = load("res://assets/environment/" + info[1])
		px.add_child(spr)
		root.add_child(px)

	# --- Decoration (behind the terrain)
	var decor := Node2D.new()
	decor.name = "Decor"
	decor.z_index = -1
	root.add_child(decor)
	var props := [
		["tree", 9, 12], ["tree", 64, 12], ["tree", 97, 12],
		["house", 119, 12],
		["rock", 4, 12], ["mushroom-red", 19, 12], ["plant", 27, 12], ["mushroom-brown", 39, 12],
		["plant", 47, 8], ["rock", 63, 12], ["mushroom-red", 79, 12], ["plant", 87, 12],
		["mushroom-brown", 103, 10], ["rock", 111, 10], ["mushroom-red", 115, 12], ["plant", 125, 12],
	]
	for pr in props:
		var spr := Sprite2D.new()
		spr.name = "%s_%d" % [pr[0], pr[1]]
		spr.texture = load("res://assets/props/%s.png" % pr[0])
		spr.centered = false
		var sz: Vector2 = spr.texture.get_size()
		spr.position = Vector2(pr[1] * T + 8 - floor(sz.x / 2), pr[2] * T + 3 - sz.y)
		spr.position += PROP_NUDGE.get(spr.name, Vector2.ZERO)
		decor.add_child(spr)

	# --- Tiles
	var ts: TileSet = load("res://resources/tileset.tres")
	var tiles := TileMapLayer.new()
	tiles.name = "Tiles"
	tiles.tile_set = ts
	var grass := TileMapLayer.new()
	grass.name = "Grass"
	grass.tile_set = ts
	grass.collision_enabled = false
	for y in H:
		for x in W:
			var ch: String = grid[y][x]
			if ch == "#":
				var top_open: bool = not _solid(x, y - 1) and (y == 0 or grid[y - 1][x] != "B")
				var l: bool = _solid(x - 1, y)
				var r: bool = _solid(x + 1, y)
				var c: Vector2i
				if top_open:
					c = GRASS_L if not l else (GRASS_R if not r else _pick(GRASS_M, x, y))
					if l and r and (x * 31 + y) % 5 == 0 and y > 0 and grid[y - 1][x] == "":
						grass.set_cell(Vector2i(x, y - 1), 0, _pick(DECOR, x, y))
				elif not l:
					c = _pick(WALL_L, x, y)
				elif not r:
					c = _pick(WALL_R, x, y)
				else:
					c = _pick(FILL, x, y)
				tiles.set_cell(Vector2i(x, y), 0, c)
			elif ch == "B":
				tiles.set_cell(Vector2i(x, y), 0, CRATE)
			elif ch == "=":
				tiles.set_cell(Vector2i(x, y), 0, _pick(LOG, x, y))
	root.add_child(tiles)
	root.add_child(grass)

	# --- Invisible walls at both ends
	var bounds := StaticBody2D.new()
	bounds.name = "Bounds"
	bounds.collision_layer = L_WORLD
	for xpos in [-8.0, W * T + 8.0]:
		var cs := _rect(Vector2(16, H * T * 2))
		cs.position = Vector2(xpos, 0)
		bounds.add_child(cs)
	root.add_child(bounds)

	# --- Checkpoints (respawn after falling)
	var cps := Node2D.new()
	cps.name = "Checkpoints"
	root.add_child(cps)
	for cp in [[3, 12], [27, 12], [44, 10], [62, 12], [86, 12], [102, 10], [114, 12]]:
		var m := Marker2D.new()
		m.name = "Checkpoint_%d" % cp[0]
		m.position = Vector2(cp[0] * T + 8, cp[1] * T - 16)
		m.add_to_group("checkpoints", true)
		cps.add_child(m)

	# --- Stars and carrots (tile center)
	var pickups := Node2D.new()
	pickups.name = "Pickups"
	root.add_child(pickups)
	var star_scene: PackedScene = load("res://scenes/star.tscn")
	var carrot_scene: PackedScene = load("res://scenes/carrot.tscn")
	var stars := [[8, 10], [16, 8], [23, 9], [32, 8], [38, 10], [50, 6], [58, 8], [67, 8],
		[75, 7], [88, 8], [91, 6], [104, 8], [109, 8], [122, 10]]
	for st in stars:
		var n := star_scene.instantiate()
		n.position = Vector2(st[0] * T + 8, st[1] * T + 8)
		pickups.add_child(n)
	for ca in [[70, 10], [94, 6], [107, 8]]:
		var n := carrot_scene.instantiate()
		n.position = Vector2(ca[0] * T + 8, ca[1] * T + 8)
		pickups.add_child(n)

	# --- Enemies
	var enemies := Node2D.new()
	enemies.name = "Enemies"
	root.add_child(enemies)
	var slug_scene: PackedScene = load("res://scenes/slug.tscn")
	var bee_scene: PackedScene = load("res://scenes/bee.tscn")
	var piranha_scene: PackedScene = load("res://scenes/piranha.tscn")
	for sl in [[30, 12], [37, 12], [71, 12], [79, 12], [92, 12], [106, 10]]:
		var n := slug_scene.instantiate()
		n.position = Vector2(sl[0] * T + 8, sl[1] * T)
		enemies.add_child(n)
	for be in [[58, 7], [84, 8], [98, 7]]:
		var n := bee_scene.instantiate()
		n.position = Vector2(be[0] * T + 8, be[1] * T + 8)
		enemies.add_child(n)
	for pi in [[52, 8], [110, 10]]:
		var n := piranha_scene.instantiate()
		n.position = Vector2(pi[0] * T + 8, pi[1] * T)
		enemies.add_child(n)

	# --- Player
	var player: Node2D = load("res://scenes/player.tscn").instantiate()
	player.position = Vector2(3 * T + 8, 12 * T - 10)
	root.add_child(player)

	# --- HUD
	var hud := CanvasLayer.new()
	hud.name = "HUD"
	hud.set_script(load("res://scripts/hud.gd"))
	root.add_child(hud)

	_save_scene(root, "res://scenes/main.tscn")


func build_icon() -> void:
	var img := (load("res://assets/player/idle.png") as Texture2D).get_image()
	var frame := img.get_region(Rect2i(3, 0, 32, 32))
	var icon := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	icon.fill(Color("f2c14e"))
	icon.blend_rect(frame, Rect2i(0, 0, 32, 32), Vector2i.ZERO)
	icon.resize(128, 128, Image.INTERPOLATE_NEAREST)
	icon.save_png("res://icon.png")
