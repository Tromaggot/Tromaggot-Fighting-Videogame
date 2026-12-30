extends Area2D

@export var streams: Array[AudioStream] = []
@export var volume_db: float = -10.0
@export var fade_in_time: float = 0.6
@export var fade_out_time: float = 0.8
@export var crossfade_time: float = 0.8   # Überlappung zwischen zwei Dateien
@export var trim_start: float = 0.0       # Sekunden Stille am Anfang überspringen
@export var trim_end: float = 0.0         # Sekunden Stille am Ende abschneiden

var _players: Array[AudioStreamPlayer] = []
var _levels: Array[float] = [0.0, 0.0]    # Pegel pro Player, 0 bis 1
var _current: int = 0
var _next: int = -1                       # -1 = keine Überblendung aktiv
var _zone_gain: float = 0.0
var _active: bool = false
var _last_stream: AudioStream = null


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1          # Layer, auf dem deine Charaktere liegen
	monitorable = false

	for i in 2:
		var p := AudioStreamPlayer.new()
		p.volume_db = -80.0
		add_child(p)
		_players.append(p)

	if streams.is_empty():
		push_warning("AmbientLoopZone: keine Sounds eingetragen")
		set_process(false)


func _process(delta: float) -> void:
	var inside: bool = _player_inside()
	var fade_time: float = fade_in_time if inside else fade_out_time
	_zone_gain = move_toward(_zone_gain, 1.0 if inside else 0.0, delta / maxf(fade_time, 0.01))

	if inside and not _active:
		_start()
	if _active:
		_update_crossfade(delta)
		_apply_volumes()
		if not inside and _zone_gain <= 0.0:
			_stop_all()


func _start() -> void:
	_active = true
	_current = 0
	_next = -1
	_levels[0] = 1.0
	_levels[1] = 0.0
	_play_on(_current)


func _stop_all() -> void:
	_active = false
	_next = -1
	for p in _players:
		p.stop()


func _play_on(index: int) -> void:
	_players[index].stream = _pick_stream()
	_players[index].play(trim_start)


func _pick_stream() -> AudioStream:
	var choice: AudioStream = streams.pick_random()
	if streams.size() > 1:
		var attempts := 0
		while choice == _last_stream and attempts < 5:
			choice = streams.pick_random()
			attempts += 1
	_last_stream = choice
	return choice


func _effective_fade(stream: AudioStream) -> float:
	var usable: float = stream.get_length() - trim_start - trim_end
	return clampf(crossfade_time, 0.0, maxf(usable * 0.5, 0.0))


func _update_crossfade(delta: float) -> void:
	var cur: AudioStreamPlayer = _players[_current]
	if cur.stream == null:
		return
	var fade: float = _effective_fade(cur.stream)

	if _next == -1:
		var remaining: float = cur.stream.get_length() - trim_end - cur.get_playback_position()
		if remaining <= fade or not cur.playing:
			_next = 1 - _current
			_levels[_next] = 0.0
			_play_on(_next)
	else:
		var step: float = delta / maxf(fade, 0.01)
		_levels[_current] = maxf(_levels[_current] - step, 0.0)
		_levels[_next] = minf(_levels[_next] + step, 1.0)
		if _levels[_current] <= 0.0:
			_players[_current].stop()
			_current = _next
			_next = -1


func _apply_volumes() -> void:
	for i in 2:
		var gain: float = sqrt(_levels[i]) * _zone_gain   # gleichbleibende Gesamtlautstärke beim Überblenden
		_players[i].volume_db = volume_db + (linear_to_db(gain) if gain > 0.0 else -80.0)


func _player_inside() -> bool:
	for body in get_overlapping_bodies():
		if body.is_in_group("players") and body.get("is_dead") != true:
			return true
	return false
