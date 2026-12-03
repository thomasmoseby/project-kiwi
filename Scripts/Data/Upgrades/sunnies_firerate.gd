extends UpgradeData
class_name Sunnies

@export var fire_rate_bonus_per_tier: float = 0.05

func apply_effect(player: Player) -> void:
	player.fire_rate_multiplier += fire_rate_bonus_per_tier
