extends Node
class_name GameManager

const MAIN_MENU := "res://Scenes/main_menu.tscn"

var game_active: bool = false

func start_game() -> void:
	_goto_scene(MAIN_MENU)
	game_active = true

func _goto_scene(path: String) -> void:
	get_tree().change_scene_to_file.call_deferred(path)
