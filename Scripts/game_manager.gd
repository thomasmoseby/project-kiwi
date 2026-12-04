## Auto-load script class name GameManager
extends Node

const MAIN_MENU := "res://Scenes/main_menu.tscn"
const GAME_OVER := "res://Scenes/Game_Over.tscn"
const BATTLEGROUND := "res://Scenes/Battleground.tscn"
const KIWI := preload("res://Resources/Characters/Kiwi.tres")

var game_active: bool = false

## Sets whether a run is in progress, hiding the mouse during a run
func _set_game_active(value: bool) -> void:
	game_active = value
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN if value else Input.MOUSE_MODE_VISIBLE)

## Starts the game: builds the battleground, sets up the player
## with the chosen character, then switches to it and sets the game to active
func start_game() -> void:
	var battleground: Node = load(BATTLEGROUND).instantiate()
	var player: Player = battleground.get_node("Player")
	player.setup(KIWI)
	get_tree().change_scene_to_node.call_deferred(battleground)
	_set_game_active(true)

## Changes the scene to the Main Menu
func to_main_menu() -> void:
	_goto_scene(MAIN_MENU)
	_set_game_active(false)

func to_game_over() -> void:
	_goto_scene(GAME_OVER)
	_set_game_active(false)

## Takes file path of scene checks if valid, then changes to that scene
func _goto_scene(path: String) -> void:
	if ResourceLoader.exists(path):
		get_tree().change_scene_to_file.call_deferred(path)
