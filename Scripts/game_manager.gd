## Auto-load script class name GameManager
extends Node

const MAIN_MENU := "res://Scenes/main_menu.tscn"
const GAME_OVER := "res://Scenes/Game_Over.tscn"
const BATTLEGROUND := "res://Scenes/Battleground.tscn"

var game_active: bool = false

func _process(delta: float) -> void:
	if game_active:
		Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

## Starts the game goes to the battleground scene
## sets the game to active
func start_game() -> void:
	_goto_scene(BATTLEGROUND)
	game_active = true

## Changes the scene to the Main Menu
func to_main_menu() -> void:
	_goto_scene(MAIN_MENU)
	game_active = false

func to_game_over() -> void:
	_goto_scene(GAME_OVER)
	game_active = false

## Takes file path of scene checks if valid, then changes to that scene
func _goto_scene(path: String) -> void:
	if ResourceLoader.exists(path):
		get_tree().change_scene_to_file.call_deferred(path)
