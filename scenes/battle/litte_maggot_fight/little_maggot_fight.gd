extends Node2D

@export var menu_delay: float = 2.5   # Sekunden, bevor das Menü erscheint
@export_file("*.tscn") var main_menu_scene: String = "res://scenes/main_menu/MainMenu.tscn"

var _returning: bool = false


func _ready() -> void:
	# Die Fighter melden sich in _ready() in der Gruppe "players" an, die Arena ist danach dran
	for player in get_tree().get_nodes_in_group("players"):
		if player.has_signal("died"):
			player.died.connect(_on_player_died)


func _on_player_died(_player: Node2D) -> void:
	if _returning:
		return

	# Solange noch einer lebt, geht das Spiel weiter
	for player in get_tree().get_nodes_in_group("players"):
		if not player.get("is_dead"):
			return

	_returning = true
	await get_tree().create_timer(menu_delay).timeout
	if is_inside_tree():
		get_tree().change_scene_to_file(main_menu_scene)
