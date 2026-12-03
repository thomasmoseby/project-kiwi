extends Panel
class_name UpgradeSelect

signal option_picked(upgrade: UpgradeData)

@onready var option_buttons: Array[Button] = [
	$VBoxContainer/Option1, $VBoxContainer/Option2, $VBoxContainer/Option3
]

@export var upgrade_options: Array[UpgradeData]

## Puts each option's name on a button and hides any spare buttons
func setup_options() -> void:
	for i in option_buttons.size():
		var button := option_buttons[i]
		button.visible = i < upgrade_options.size()
		if button.visible:
			button.text = upgrade_options[i].name

func _on_option_1_pressed() -> void:
	option_picked.emit(upgrade_options[0])

func _on_option_2_pressed() -> void:
	option_picked.emit(upgrade_options[1])

func _on_option_3_pressed() -> void:
	option_picked.emit(upgrade_options[2])
