extends Node
## Estado global de la partida: vidas (zanahorias) y estrellas.

signal lives_changed(lives: int)
signal stars_changed(collected: int, total: int)
signal game_over
signal level_won

const MAX_LIVES := 3

var lives := MAX_LIVES
var stars := 0
var total_stars := 0
var finished := false

var _music: AudioStreamPlayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_music = AudioStreamPlayer.new()
	var stream: AudioStreamOggVorbis = load("res://assets/music/walkyandtalky.ogg")
	stream.loop = true
	_music.stream = stream
	_music.volume_db = -6.0
	add_child(_music)
	_music.play()


func start_level(star_count: int) -> void:
	lives = MAX_LIVES
	stars = 0
	total_stars = star_count
	finished = false
	lives_changed.emit(lives)
	stars_changed.emit(stars, total_stars)


func collect_star() -> void:
	if finished:
		return
	stars += 1
	stars_changed.emit(stars, total_stars)
	if stars >= total_stars:
		finished = true
		level_won.emit()


func heal() -> bool:
	if lives >= MAX_LIVES:
		return false
	lives += 1
	lives_changed.emit(lives)
	return true


func damage() -> void:
	if finished:
		return
	lives = max(lives - 1, 0)
	lives_changed.emit(lives)
	if lives == 0:
		finished = true
		game_over.emit()


func restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
