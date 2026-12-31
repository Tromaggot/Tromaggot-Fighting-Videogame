extends Node

var _music_player: AudioStreamPlayer
var _current_music: AudioStream

const POOL_SIZE := 12   # so viele Sounds können gleichzeitig laufen
var _last_variant: Dictionary = {}   # Name -> zuletzt gespielte Variante


var sfx_volume_db: Dictionary = {
	"hit": -6.0,
	"mouth_open": -1.0,
	"bigjump": -10.0,
	"death_pool": -10.0,
	"deadbodyhit": -10.0,
	"fall": -4.0,
	"splat": -12.0,
	"bubbling": -10,
	"blob": -10
}

# Name -> Liste von Varianten. Zufällig wird eine davon gewählt.
var sfx: Dictionary = {
	"jump": [
		preload("res://assets/audio/sfx/little_white_jump_01.wav"),
		preload("res://assets/audio/sfx/little_white_jump_02.wav"),
	],
	"bigjump": [
		preload("res://assets/audio/sfx/little_white_bigjump_01.wav"),
		preload("res://assets/audio/sfx/little_white_bigjump_02.wav"),
		preload("res://assets/audio/sfx/little_white_bigjump_03.wav"),
		preload("res://assets/audio/sfx/little_white_bigjump_04.wav"),
	],
	"hurtedjump": [
		preload("res://assets/audio/sfx/little_white_hurtedjump_01.wav"),
		preload("res://assets/audio/sfx/little_white_hurtedjump_02.wav"),
	],
	"almostdeadjump": [
		preload("res://assets/audio/sfx/little_white_almostdeadjump_01.wav"),
	],
	"mouth_open": [
		preload("res://assets/audio/sfx/little_white_mouth_open_01.wav"),
		preload("res://assets/audio/sfx/little_white_mouth_open_02.wav"),
		preload("res://assets/audio/sfx/little_white_mouth_open_03.wav"),
		preload("res://assets/audio/sfx/little_white_mouth_open_04.wav"),
		preload("res://assets/audio/sfx/little_white_mouth_open_05.wav"),
		preload("res://assets/audio/sfx/little_white_mouth_open_06.wav"),
		preload("res://assets/audio/sfx/little_white_mouth_open_07.wav"),
		preload("res://assets/audio/sfx/little_white_mouth_open_08.wav"),
		preload("res://assets/audio/sfx/little_white_mouth_open_09.wav"),
	],
	"bite": [
		preload("res://assets/audio/sfx/little_white_bite_01.wav"),
		preload("res://assets/audio/sfx/little_white_bite_02.wav"),
		preload("res://assets/audio/sfx/little_white_bite_03.wav"),
		preload("res://assets/audio/sfx/little_white_bite_04.wav"),
		preload("res://assets/audio/sfx/little_white_bite_05.wav"),
		preload("res://assets/audio/sfx/little_white_bite_06.wav"),
	],
	"hit": [
		preload("res://assets/audio/sfx/little_white_hit_01.wav"),
		preload("res://assets/audio/sfx/little_white_hit_02.wav"),
		preload("res://assets/audio/sfx/little_white_hit_03.wav"),
		preload("res://assets/audio/sfx/little_white_hit_04.wav"),
		preload("res://assets/audio/sfx/little_white_hit_05.wav"),
		preload("res://assets/audio/sfx/little_white_hit_06.wav"),
		preload("res://assets/audio/sfx/little_white_hit_07.wav"),
		preload("res://assets/audio/sfx/little_white_hit_08.wav"),
		preload("res://assets/audio/sfx/little_white_hit_09.wav"),
		preload("res://assets/audio/sfx/little_white_hit_10.wav"),
		preload("res://assets/audio/sfx/little_white_hit_11.wav"),
		preload("res://assets/audio/sfx/little_white_hit_12.wav"),
		preload("res://assets/audio/sfx/little_white_hit_13.wav"),
	],
	"death_pool": [
		preload("res://assets/audio/sfx/splatter_hit.mp3"),
	],
	"hitfloor": [
		preload("res://assets/audio/sfx/little_white_hitfloor_01.wav"),
	],
	"deadbodyhit": [
		preload("res://assets/audio/sfx/little_white_deadbodyhit_01.wav"),
		preload("res://assets/audio/sfx/little_white_deadbodyhit_02.wav"),
		preload("res://assets/audio/sfx/little_white_deadbodyhit_03.wav"),
		preload("res://assets/audio/sfx/little_white_deadbodyhit_04.wav"),
		preload("res://assets/audio/sfx/little_white_deadbodyhit_05.wav"),
	],
	"fall": [
		preload("res://assets/audio/sfx/little_white_fall_01.wav"),
	],
	"tail_pool": [
		preload("res://assets/audio/sfx/little_white_tailpool_01.wav"),
	],
	"splat": [
		preload("res://assets/audio/sfx/splat01.wav"),
		preload("res://assets/audio/sfx/splat02.wav"),
		preload("res://assets/audio/sfx/splat03.wav"),
		preload("res://assets/audio/sfx/splat04.wav"),
	],	
	"bubbling": [
		preload("res://assets/audio/sfx/bubbling01.wav"),
		preload("res://assets/audio/sfx/bubbling02.wav"),
	],
	"swim": [
		preload("res://assets/audio/sfx/swim01.wav"),
		preload("res://assets/audio/sfx/swim02.wav"),
		preload("res://assets/audio/sfx/swim03.wav"),
	],
	"water": [
		preload("res://assets/audio/sfx/water01.wav"),
		preload("res://assets/audio/sfx/water02.wav"),
		preload("res://assets/audio/sfx/water03.wav"),
	],
	"blob": [
		preload("res://assets/audio/sfx/blob01.wav"),
		preload("res://assets/audio/sfx/blob02.wav"),
		preload("res://assets/audio/sfx/blob03.wav"),
		preload("res://assets/audio/sfx/blob04.wav"),
		preload("res://assets/audio/sfx/blob05.wav"),
		preload("res://assets/audio/sfx/blob06.wav"),
		preload("res://assets/audio/sfx/blob07.wav"),
	],
	"bird": [
		preload("res://assets/audio/sfx/bird01.wav"),
		preload("res://assets/audio/sfx/bird02.wav"),
		preload("res://assets/audio/sfx/bird03.wav"),
	],
	"hand_enter": [
		preload("res://assets/audio/enemies/hand_enter.mp3"),
	],
}

var _players: Array[AudioStreamPlayer] = []
var _next_player: int = 0


func _ready() -> void:
	for i in POOL_SIZE:
		var player := AudioStreamPlayer.new()
		add_child(player)
		_players.append(player)
	_music_player = AudioStreamPlayer.new()
	add_child(_music_player)

func play_music(stream: AudioStream, volume_db: float = 0.0) -> void:
	if _current_music == stream and _music_player.playing:
		return   # läuft schon, nicht neu starten
	_current_music = stream
	_music_player.stream = stream
	_music_player.volume_db = volume_db
	_music_player.play()


func stop_music() -> void:
	_music_player.stop()
	_current_music = null

func play_sfx(sfx_name: String, pitch_variation: float = 0.08, volume_db: float = 0.0) -> AudioStreamPlayer:
	if not sfx.has(sfx_name):
		push_warning("Unbekannter Sound: " + sfx_name)
		return null

	var variants: Array = sfx[sfx_name]
	if variants.is_empty():
		return null

	var stream: AudioStream = variants.pick_random()
	if variants.size() > 1:
		var attempts := 0
		while stream == _last_variant.get(sfx_name) and attempts < 5:
			stream = variants.pick_random()
			attempts += 1
	_last_variant[sfx_name] = stream

	var player: AudioStreamPlayer = _get_free_player()
	player.stream = stream
	player.pitch_scale = 1.0 + randf_range(-pitch_variation, pitch_variation)
	player.volume_db = volume_db + sfx_volume_db.get(sfx_name, 0.0)
	player.play()
	return player

func stop_sfx(player: AudioStreamPlayer, sfx_name: String) -> void:
	if player == null or not player.playing:
		return
	if not sfx.has(sfx_name):
		return
	# Nur stoppen, wenn der Player noch diesen Sound spielt und nicht schon für einen anderen benutzt wird
	if (sfx[sfx_name] as Array).has(player.stream):
		player.stop()

func _get_free_player() -> AudioStreamPlayer:
	for candidate in _players:
		if not candidate.playing:
			return candidate
	# Alle belegt: reihum den ältesten überschreiben
	var chosen: AudioStreamPlayer = _players[_next_player]
	_next_player = (_next_player + 1) % _players.size()
	return chosen

func fade_out_sfx(player: AudioStreamPlayer, duration: float, delay: float = 0.0) -> void:
	if player == null or not player.playing:
		return
	var original_stream: AudioStream = player.stream
	var start_db: float = player.volume_db

	var tween := create_tween()
	if delay > 0.0:
		tween.tween_interval(delay)
	tween.tween_method(func(t: float) -> void:
		# Player wurde inzwischen für einen anderen Sound benutzt: nichts mehr anfassen
		if player.stream != original_stream or not player.playing:
			return
		player.volume_db = lerpf(start_db, -60.0, t),
		0.0, 1.0, maxf(duration, 0.01))
	tween.tween_callback(func() -> void:
		if player.stream == original_stream and player.playing:
			player.stop())
			
