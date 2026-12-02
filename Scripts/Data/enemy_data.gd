extends Resource
class_name EnemyData

@export_group("Stats")
@export var hp: float = 50.0
@export var damage: float = 5.0
@export var speed: float = 350.0
## Exp dropped when this enemy is killed
@export var exp_drop: float = 5.0

@export_group("Spawning")
## Seconds between spawns while this enemy type's wave is active
@export var spawn_interval: float = 1.0

@export_group("Visuals")
@export var sprite: SpriteFrames
