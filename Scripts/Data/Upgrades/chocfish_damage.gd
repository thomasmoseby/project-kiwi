extends UpgradeData
class_name ChocFish

@export var damage_bonus_per_tier = 0.05

func apply_effect(player: Player) -> void:
	player.damage_multiplier += damage_bonus_per_tier
