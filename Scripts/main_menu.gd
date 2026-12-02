extends Control
@onready var quit_button: Button = $VBoxContainer/QuitButton
@onready var start_button: Button = $VBoxContainer/StartButton
@onready var settings_menu: SettingsMenu = $SettingsMenu


func _on_start_button_pressed() -> void:
	GameManager.start_game()

func _on_settings_button_pressed() -> void:
	settings_menu.show()

func _on_quit_button_pressed() -> void:
	get_tree().quit()
