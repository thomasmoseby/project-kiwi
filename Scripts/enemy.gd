extends CharacterBody2D
class_name Enemy

signal died(pos: Vector2, exp_amount: float)


@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitbox: Area2D = $Hitbox
@onready var damage_timer: Timer = $DamageTimer

@export var test_data: EnemyData
var data: EnemyData
var player: Player

var current_hp
var current_speed
var current_damage
var alive = true
var wave: int = 0
## Push away from nearby enemies, set by the EnemyGrid each physics frame
var separation: Vector2 = Vector2.ZERO

## Called by the spawner before the enemy is added to the scene
func setup(enemy_data: EnemyData, wave_number: int) -> void:
	data = enemy_data
	wave = wave_number

## Sets up the enemy
## if no data was given by the spawner, the test data resource will be used
func _ready() -> void:
	if data == null and test_data:
		data = test_data
	animated_sprite_2d.sprite_frames = data.sprite
	current_hp = data.hp
	current_speed = data.speed
	current_damage = data.damage
	player = get_tree().current_scene.get_node("Player")
	damage_timer.timeout.connect(_check_damage)

## The Enemy moves towards the position of the player
func _physics_process(_delta: float) -> void:
	if player and player.alive and alive:
		var direction := global_position.direction_to(player.global_position)
		velocity = (direction + separation).limit_length(1.0) * current_speed
	else:
		velocity = Vector2.ZERO
	move_and_slide()
	if damage_timer.is_stopped():
		_check_damage()
	_flip_sprite()

## Damages the player if they are inside the hitbox, then starts the cooldown
func _check_damage() -> void:
	if not alive: return
	for body in hitbox.get_overlapping_bodies():
		if body is Player and body.alive:
			body.take_damage(current_damage)
			damage_timer.start()
			return

## Enemy take specified amount of damage
## Is despawned when hp reaches 0
func take_damage(amount: float) -> void:
	if not alive: return
	current_hp = max(0, current_hp - amount)
	if current_hp <= 0:
		alive = false
		died.emit(global_position, data.exp_drop)
		queue_free()

## Checks if the sprite needs to be flipped to face the direction it's moving
func _flip_sprite() -> void:
	var direction := velocity.normalized()
	if direction.x > 0:
		animated_sprite_2d.flip_h = true
	elif direction.x < 0:
		animated_sprite_2d.flip_h = false
	
