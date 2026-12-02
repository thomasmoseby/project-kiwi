extends CharacterBody2D
class_name Enemy

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitbox: Area2D = $Hitbox
@onready var damage_timer: Timer = $DamageTimer

@export var test_data: EnemyData
var data: EnemyData
var player: Player

## Sets up the enemy
## if a test data resource is detected that data resource will be used
func _ready() -> void:
	if test_data:
		data = test_data
	animated_sprite_2d.sprite_frames = data.sprite
	player = get_tree().current_scene.get_node("Player")
	damage_timer.timeout.connect(_check_damage)

## The Enemy moves towards the position of the player
func _physics_process(_delta: float) -> void:
	if player and player.alive:
		velocity = global_position.direction_to(player.global_position) * data.speed
	else:
		velocity = Vector2.ZERO
	move_and_slide()
	if damage_timer.is_stopped():
		_check_damage()

## Damages the player if they are inside the hitbox, then starts the cooldown
func _check_damage() -> void:
	for body in hitbox.get_overlapping_bodies():
		if body is Player and body.alive:
			body.take_damage(data.damage)
			damage_timer.start()
			return
