extends Node2D

@export var liquid_area: ColorRect                 # das ColorRect "LiquidTint" (grüne Flüssigkeit)
@export var max_bubbles: int = 24
@export var spawn_interval: float = 0.25           # Sekunden zwischen neuen Bläschen
@export var rise_speed_min: float = 8.0            # Pixel pro Sekunde
@export var rise_speed_max: float = 20.0
@export var wobble_speed: float = 4.0              # leichtes Hin- und Herwackeln beim Aufsteigen
@export var wind_kick: float = 22.0                # Stoß zur Seite, wenn sich der Wurm dreht
@export var wind_damping: float = 2.5              # wie schnell der Stoß ausklingt
@export var bubble_colors: Array[Color] = [
	Color(0.85, 1.0, 0.90, 0.75),
	Color(0.60, 0.95, 0.70, 0.60),
]

var _bubbles: Array[Dictionary] = []
var _spawn_timer: float = 0.0
var _wind: float = 0.0
var _time: float = 0.0
var _last_facing_left: Dictionary = {}


func _process(delta: float) -> void:
	if liquid_area == null:
		return
	_time += delta
	_check_turns()
	_wind = lerpf(_wind, 0.0, 1.0 - exp(-wind_damping * delta))

	_spawn_timer -= delta
	if _spawn_timer <= 0.0 and _bubbles.size() < max_bubbles:
		_spawn_timer = spawn_interval * randf_range(0.6, 1.4)
		_spawn_bubble()

	var rect: Rect2 = liquid_area.get_global_rect()
	for i in range(_bubbles.size() - 1, -1, -1):
		var b: Dictionary = _bubbles[i]
		var pos: Vector2 = b["pos"]
		pos.y -= float(b["speed"]) * delta
		pos.x += (sin(_time * 2.5 + float(b["phase"])) * wobble_speed + _wind * float(b["wind_factor"])) * delta
		pos.x = clampf(pos.x, rect.position.x + 1.0, rect.end.x - 2.0)
		if pos.y < rect.position.y:
			_bubbles.remove_at(i)   # an der Oberfläche angekommen
		else:
			b["pos"] = pos
	queue_redraw()


func _draw() -> void:
	for b in _bubbles:
		var size_px: float = float(b["size"])
		var p: Vector2 = to_local(b["pos"]).round()   # pixelgenau
		draw_rect(Rect2(p, Vector2(size_px, size_px)), b["color"])


func _spawn_bubble() -> void:
	var rect: Rect2 = liquid_area.get_global_rect()
	if rect.size.x < 4.0 or rect.size.y < 4.0:
		return
	_bubbles.append({
		"pos": Vector2(
			randf_range(rect.position.x + 1.0, rect.end.x - 2.0),
			randf_range(rect.end.y - rect.size.y * 0.25, rect.end.y - 1.0)
		),
		"speed": randf_range(rise_speed_min, rise_speed_max),
		"phase": randf() * TAU,
		"size": 1 if randf() < 0.7 else 2,
		"color": bubble_colors.pick_random(),
		"wind_factor": randf_range(0.6, 1.0),
	})


func _check_turns() -> void:
	for p in get_tree().get_nodes_in_group("players"):
		if not p.get("is_in_tube"):
			_last_facing_left.erase(p)
			continue
		var turning: bool = p.get("tube_turning")
		var facing_left: bool = p.get("tube_turn_to_left") if turning else p.get("tube_facing_left")
		if _last_facing_left.has(p) and _last_facing_left[p] != facing_left:
			# Wurm dreht sich nach rechts: Bläschen driften nach rechts, nach links entsprechend
			_wind += (-1.0 if facing_left else 1.0) * wind_kick
		_last_facing_left[p] = facing_left
