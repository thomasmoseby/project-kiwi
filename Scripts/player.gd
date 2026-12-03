extends CharacterBody2D
class_name Player

signal died
signal health_changed(new_health: float, max_hp: float)
signal leveled_up(new_level: int)
signal exp_changed(current_exp: float, exp_needed: float)
signal bullet_shot(bullet: Bullet)

const BULLET = preload("res://Scenes/bullet.tscn")

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

@export_group("Levelling")
@export var base_exp: float = 10.0
@export var exp_growth: float = 1.5

var character_data: CharacterData

## Current stats, copied from character_data and changed by upgrades during a run
var current_max_hp: float
var current_hp: float
var speed: float
var damage: float
var fire_rate: float ## Base shots per second
var shoot_cooldown: float = 0.0

var speed_multiplier: float = 1.0 ## Multiplies the base speed
var damage_multiplier: float = 1.0 ## Multiplies the base damage
var fire_rate_multiplier: float = 1.0 ## Multiplies the base fire rate


## Upgrades picked this run
var upgrades: Array[UpgradeData] = []

var current_level: int = 1
var current_exp: float = 0.0
var alive: bool = true

## Called by the GameManager before the player is added to the scene.
## Copies the character's stats and starts at full hp
func setup(data: CharacterData) -> void:
	character_data = data
	current_max_hp = data.max_hp
	speed = data.speed
	damage = data.damage
	fire_rate = data.fire_rate
	current_hp = current_max_hp

## Applies the character's sprite
func _ready() -> void:
	if character_data == null:
		push_error("Player.setup() wasn't called before the player entered the scene")
		return
	if character_data.sprite:
		animated_sprite_2d.sprite_frames = character_data.sprite

func _physics_process(delta: float) -> void:
	shoot_cooldown = max(0.0, shoot_cooldown - delta)
	if alive:
		look_at(get_global_mouse_position())
		rotation_degrees += 90
		var direction := Input.get_vector("left", "right", "up", "down")
		direction = direction.normalized()
		velocity = direction * (speed * speed_multiplier)

		if Input.is_action_pressed("shoot") and shoot_cooldown <= 0.0:
			shoot()
			shoot_cooldown = 1.0 / get_fire_rate()

	move_and_slide()

## Shots per second after upgrades
func get_fire_rate() -> float:
	return fire_rate * fire_rate_multiplier

## Fires a bullet in the direction of the mouse
func shoot() -> void:
	var new_bullet: Bullet = BULLET.instantiate()
	new_bullet.set_damage(damage * damage_multiplier)
	new_bullet.target_pos = (get_global_mouse_position() - global_position).normalized()
	new_bullet.add_collision_exception_with(self)
	bullet_shot.emit(new_bullet)

## the player takes the specified number of damage
## emits died once when hp reaches 0
func take_damage(amount: float) -> void:
	if not alive: return
	current_hp = max(0, current_hp - amount)
	if current_hp <= 0:
		alive = false
		died.emit()
	health_changed.emit(current_hp, current_max_hp)

## Exp needed to go from the current level to the next
func get_exp_to_next_level() -> float:
	return base_exp * pow(current_level, exp_growth)

## Adds exp and levels up as many times as the exp allows
func add_exp(amount: float) -> void:
	current_exp += amount
	while current_exp >= get_exp_to_next_level():
		current_exp -= get_exp_to_next_level()
		current_level += 1
		leveled_up.emit(current_level)
	exp_changed.emit(current_exp, get_exp_to_next_level())

## Returns the player's copy of an upgrade by name, or null if they don't have it
func get_upgrade(upgrade_name: String) -> UpgradeData:
	for owned in upgrades:
		if owned.name == upgrade_name:
			return owned
	return null

## Gives the player an upgrade, or raises its tier if they already have it.
## Only applies the effect if the upgrade was added or went up a tier.
func add_upgrade(upgrade: UpgradeData) -> void:
	var owned: UpgradeData = get_upgrade(upgrade.name)
	if owned:
		if not owned.is_max_tier():
			owned.increase_tier()
			owned.apply_effect(self)
		return
	var new_upgrade: UpgradeData = upgrade.duplicate()
	upgrades.append(new_upgrade)
	new_upgrade.apply_effect(self)
