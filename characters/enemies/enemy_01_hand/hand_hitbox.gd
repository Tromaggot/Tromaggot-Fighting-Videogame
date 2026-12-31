extends StaticBody2D

@export var sprite: AnimatedSprite2D            # leer lassen: sucht den AnimatedSprite2D im Elternknoten
@export var pingpong_source_frames: int = 4     # Anzahl der gezeichneten Frames bei -d:pp, 0 = kein Ping-Pong

var _ranges: Dictionary = {}   # Form -> Vector2i(von, bis)


func _ready() -> void:
	collision_layer = 0   # noch nicht fest, enemy_hand.gd schaltet es nach der Ankunft ein
	collision_mask = 0

	if sprite == null:
		for n in get_parent().get_children():
			if n is AnimatedSprite2D:
				sprite = n
				break
	if sprite == null:
		push_warning("HandBody: kein AnimatedSprite2D im Elternknoten gefunden")
		return

	var regex := RegEx.new()
	regex.compile("_f(\\d+)(?:-(\\d+))?$")
	for child in get_children():
		if not (child is CollisionShape2D or child is CollisionPolygon2D):
			continue
		var m: RegExMatch = regex.search(String(child.name))
		if m == null:
			continue
		var from_f: int = int(m.get_string(1))
		var to_f: int = int(m.get_string(2)) if m.get_string(2) != "" else from_f
		_ranges[child] = Vector2i(from_f, to_f)

	sprite.frame_changed.connect(_update_shapes)
	sprite.animation_changed.connect(_update_shapes)
	_update_shapes()


func _source_frame(f: int) -> int:
	# Ping-Pong aus 4 Frames wird in Godot zu 0,1,2,3,2,1: die Rückwärts-Frames zeigen auf ihr Original
	var n: int = pingpong_source_frames
	if n > 1 and f >= n:
		return 2 * n - 2 - f
	return f


func _update_shapes() -> void:
	if sprite == null:
		return
	var f: int = _source_frame(sprite.frame)
	for shape in _ranges:
		var r: Vector2i = _ranges[shape]
		shape.set_deferred("disabled", not (f >= r.x and f <= r.y))
