extends AnimatedSprite2D

@export var splash_z_index: int = 5   # über Flüssigkeit und Bläschen (4), unter dem Glasrand (10)

var animation_choices: Array = ["splash01", "splash02"]


func _ready() -> void:
	z_as_relative = false
	z_index = splash_z_index
	flip_h = randf() < 0.5

	var anim_name: String = animation_choices.pick_random()
	if not sprite_frames.has_animation(anim_name):
		anim_name = sprite_frames.get_animation_names()[0]

	animation_finished.connect(queue_free)
	play(anim_name)
