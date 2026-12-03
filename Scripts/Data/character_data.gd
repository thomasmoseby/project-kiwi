extends Resource
class_name CharacterData

@export_group("Identity")
@export var name: String
@export var description: String
@export var icon: Texture2D

@export_group("Stats")
@export var max_hp: float = 100.0
@export var speed: float = 500.0
@export var damage: float = 50.0
## Shots per second
@export var fire_rate: float = 20.0

@export_group("Visuals")
@export var sprite: SpriteFrames
