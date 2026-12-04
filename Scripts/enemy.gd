extends CharacterBody2D
class_name Enemy

signal died(pos: Vector2, exp_amount: float)


@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

@export var test_data: EnemyData
## How quickly knockback fades, in pixels per second per second
@export var knockback_recovery: float = 2000.0
## Seconds between hits on the player while touching them
@export var attack_interval: float = 0.5
var data: EnemyData
var player: Player

var current_hp: float
var current_speed: float
var current_damage: float
var alive: bool = true
var wave: int = 0
## Knockback velocity from bullet hits, fades out over time
var knockback: Vector2 = Vector2.ZERO
## Seconds until this enemy can hit the player again
var attack_cooldown: float = 0.0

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

## Velocity this enemy wants this frame: towards the player, plus knockback.
## Strong knockback overrides the chase, which fades back in as it weakens.
## Called by the EnemyGrid every physics frame, which moves the enemy
func get_move_velocity(pos: Vector2, player_pos: Vector2, delta: float) -> Vector2:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	knockback = knockback.move_toward(Vector2.ZERO, knockback_recovery * delta)
	if player and player.alive and alive:
		var chase_weight := 1.0 - clampf(knockback.length() / maxf(current_speed, 1.0), 0.0, 1.0)
		velocity = pos.direction_to(player_pos) * current_speed * chase_weight + knockback
	else:
		velocity = knockback
	_flip_sprite()
	return velocity

## Called by the EnemyGrid while this enemy is touching the player.
## Damages the player, then waits attack_interval before it can again
func touch_player() -> void:
	if not alive or attack_cooldown > 0.0 or not player.alive:
		return
	player.take_damage(current_damage)
	attack_cooldown = attack_interval

## Enemy take specified amount of damage
## Is despawned when hp reaches 0
func take_damage(amount: float, hit_knockback: Vector2 = Vector2.ZERO) -> void:
	if not alive: return
	knockback += hit_knockback
	current_hp = maxf(0.0, current_hp - amount)
	if current_hp <= 0:
		alive = false
		died.emit(global_position, data.exp_drop)
		queue_free()

## Flips the sprite to face the direction it's moving
func _flip_sprite() -> void:
	if velocity.x > 0:
		animated_sprite_2d.flip_h = true
	elif velocity.x < 0:
		animated_sprite_2d.flip_h = false
