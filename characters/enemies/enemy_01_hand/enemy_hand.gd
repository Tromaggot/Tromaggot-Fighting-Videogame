extends Node2D

signal entered   # später: Angriff starten, Musik wechseln usw.

enum State { WAITING, COUNTDOWN, ENTERING, PRESENT }

@export var master: Node2D                       # leer lassen: der erste Spieler der Gruppe "players"
@export var trigger_marker: Node2D               # optional: Marker2D, ab dessen X-Position die Hand erscheint
@export var trigger_distance: float = 120.0      # ohne Marker: so nah an der Zielposition löst der Master aus
@export var delay_after_trigger: float = 2.0     # Wartezeit zwischen Auslösen und Auftritt
@export var enter_offset: Vector2 = Vector2(200, 0)   # so weit rechts außerhalb startet die Hand
@export var enter_duration: float = 1.4

@export var enter_sound: String = "hand_enter"   # beginnt, wenn die Hand ins Bild fährt
@export var arrive_sound: String = ""            # optional, zum Beispiel ein dumpfer Aufprall bei der Ankunft
@export var sound_volume_db: float = -4.0
@export var enter_sound_fade_start: float = 2.8    # Sekunden nach dem Start des Sounds, ab denen er ausblendet (2.8 = ab Ankunft)
@export var enter_sound_fade_time: float = 12.0    # Dauer des Ausfadens, 0 = bis zum Ende der Datei

@export var push_players_while_entering: bool = true
@export var push_margin: float = 3.0              # Abstand, den der Wurm zur vordersten Fingerspitze behält
@export var push_vertical_above: float = 24.0     # so weit über der Hand wird ein Spieler noch mitgeschoben

var _enter_sound_player: AudioStreamPlayer = null

var _state: State = State.WAITING
var _rest_position: Vector2
var _timer: float = 0.0

@export var hitbox_solid_layer: int = 1   # Ebene, die auch Boden und Wurm nutzen (Layer 1 = Wert 1)

@onready var hand_body: StaticBody2D = get_node_or_null("HandBody") as StaticBody2D

func _ready() -> void:
	# So, wie du die Hand im Editor platzierst, soll sie am Ende stehen
	_rest_position = global_position
	global_position = _rest_position + enter_offset
	visible = false
	add_to_group("enemies")
	if hand_body != null:
		hand_body.set_deferred("monitorable", false)


func _process(delta: float) -> void:
	match _state:
		State.WAITING:
			var m: Node2D = _get_master()
			if m != null and m.get("is_dead") != true and m.global_position.x >= _trigger_x():
				_timer = delay_after_trigger
				_state = State.COUNTDOWN
		State.COUNTDOWN:
			_timer -= delta
			if _timer <= 0.0:
				_start_entering()

func _physics_process(_delta: float) -> void:
	if _state == State.ENTERING and push_players_while_entering:
		_push_players_out()


# Umriss aller Finger-Posen zusammen, in Weltkoordinaten
func _hand_global_rect() -> Rect2:
	var result := Rect2()
	var first := true
	if hand_body == null:
		return result
	for child in hand_body.get_children():
		var poly := child as CollisionPolygon2D
		if poly == null:
			continue
		var xf: Transform2D = poly.global_transform
		for p in poly.polygon:
			var g: Vector2 = xf * p
			if first:
				result = Rect2(g, Vector2.ZERO)
				first = false
			else:
				result = result.expand(g)
	return result


func _push_players_out() -> void:
	var rect: Rect2 = _hand_global_rect()
	if rect.size == Vector2.ZERO:
		return
	for node in get_tree().get_nodes_in_group("players"):
		var body := node as CharacterBody2D
		if body == null or body.get("is_dead") == true or body.get("is_in_tube") == true:
			continue

		var half: float = 8.0
		var hw: Variant = body.get("body_half_width")
		if hw != null:
			half = float(hw)

		var zone := Rect2(
			rect.position + Vector2(-half, -push_vertical_above),
			rect.size + Vector2(half * 2.0, push_vertical_above))
		if zone.has_point(body.global_position) and body.global_position.x < rect.get_center().x:
			body.global_position.x = minf(body.global_position.x, rect.position.x - half - push_margin)
			body.velocity.x = minf(body.velocity.x, 0.0)   # er soll nicht sofort zurücklaufen

func _trigger_x() -> float:
	if trigger_marker != null:
		return trigger_marker.global_position.x
	return _rest_position.x - trigger_distance


func _get_master() -> Node2D:
	if is_instance_valid(master):
		return master
	var players: Array[Node] = get_tree().get_nodes_in_group("players")
	if players.is_empty():
		return null
	return players[0] as Node2D


func _start_entering() -> void:
	_state = State.ENTERING
	visible = true
	if enter_sound != "":
		_enter_sound_player = AudioManager.play_sfx(enter_sound, 0.0, sound_volume_db)
		if _enter_sound_player != null and _enter_sound_player.stream != null:
			var length: float = _enter_sound_player.stream.get_length()
			var remaining: float = maxf(length - enter_sound_fade_start, 0.1)
			var fade: float = enter_sound_fade_time if enter_sound_fade_time > 0.0 else remaining
			AudioManager.fade_out_sfx(_enter_sound_player, minf(fade, remaining), enter_sound_fade_start)
	var from: Vector2 = global_position
	var tween: Tween = create_tween()
	tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	var step: MethodTweener = tween.tween_method(
		func(t: float) -> void: global_position = from.lerp(_rest_position, t).round(),   # pixelgenau, passt zur Pixelgrafik
		0.0, 1.0, enter_duration)
	step.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_callback(_on_entered)


func _on_entered() -> void:
	global_position = _rest_position
	_state = State.PRESENT
	set_process(false)

	_push_players_out()
	await get_tree().physics_frame   # der Wurm kommt aus der Form heraus, bevor sie fest wird
	set_physics_process(false)

	if hand_body != null:
		hand_body.collision_layer = hitbox_solid_layer
	if arrive_sound != "":
		AudioManager.play_sfx(arrive_sound, 0.05, sound_volume_db)
	entered.emit()
