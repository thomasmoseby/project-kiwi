extends UpgradeData
class_name Jandals

@export var speed_bonus_per_tier = 0.05

func apply_effect(player: Player) -> void:
	player.speed_multiplier += speed_bonus_per_tier
