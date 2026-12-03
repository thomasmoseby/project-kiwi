extends Resource
class_name UpgradeData

@export_group("Identity")
@export var name: String
@export var description: String
@export var icon: Texture2D

@export_group("Tier")
var tier: int = 1
@export var max_tier: int = 3

## Called to apply the upgrade's effect to the given player
func apply_effect(player: Player) -> void:
	pass

## Increases the tier of the upgrade by 1, 
## can't be greater than the max tier
func increase_tier() -> void:
	tier = clamp(tier + 1, 1, max_tier)

## True when the upgrade can't go any higher, so it shouldn't be offered
func is_max_tier() -> bool:
	return tier >= max_tier
