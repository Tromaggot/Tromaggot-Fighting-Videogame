extends Area2D

@export var sound_name: String = "bird"
@export var interval_min: float = 8.0    # Pause zwischen zwei Rufen
@export var interval_max: float = 18.0
@export var first_delay: float = 1.5     # so lange nach dem Betreten bis zum ersten Ruf
@export var volume_db: float = -8.0

var _timer: float = 0.0
var _was_occupied: bool = false


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1          # Layer, auf dem deine Charaktere liegen
	monitorable = false
	_timer = first_delay


func _process(delta: float) -> void:
	if not _player_inside():
		_was_occupied = false
		return

	if not _was_occupied:
		_was_occupied = true
		_timer = maxf(_timer, first_delay)   # kein Ruf im selben Moment, in dem man die Zone betritt

	_timer -= delta
	if _timer <= 0.0:
		_timer = randf_range(interval_min, interval_max)
		AudioManager.play_sfx(sound_name, 0.1, volume_db)


func _player_inside() -> bool:
	for body in get_overlapping_bodies():
		if body.is_in_group("players") and body.get("is_dead") != true:
			return true
	return false
