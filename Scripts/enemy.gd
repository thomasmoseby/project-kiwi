extends CharacterBody2D
class_name Enemy

signal died(pos: Vector2, exp_amount: float)


@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitbox: Area2D = $Hitbox
@onready var damage_timer: Timer = $DamageTimer

@export var test_data: EnemyData
## How quickly knockback fades, in pixels per second per second
@export var knockback_recovery: float = 2000.0
var data: EnemyData
var player: Player

var current_hp
var current_speed
var current_damage
var alive = true
var wave: int = 0
## Knockback velocity from bullet hits, fades out over time
var knockback: Vector2 = Vector2.ZERO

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

## Movement is done by the EnemyGrid, which calls get_move_velocity()
func _physics_process(_delta: float) -> void:
	if damage_timer.is_stopped():
		_check_damage()
	_flip_sprite()

## Velocity this enemy wants this frame: towards the player, plus knockback.
## Strong knockback overrides the chase, which fades back in as it weakens.
## Called by the EnemyGrid, which moves the enemy
func get_move_velocity(pos: Vector2, player_pos: Vector2, delta: float) -> Vector2:
	knockback = knockback.move_toward(Vector2.ZERO, knockback_recovery * delta)
	if player and player.alive and alive:
		var chase_weight := 1.0 - clampf(knockback.length() / maxf(current_speed, 1.0), 0.0, 1.0)
		velocity = pos.direction_to(player_pos) * current_speed * chase_weight + knockback
	else:
		velocity = knockback
	return velocity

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
func take_damage(amount: float, hit_knockback: Vector2 = Vector2.ZERO) -> void:
	if not alive: return
	knockback += hit_knockback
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
	
