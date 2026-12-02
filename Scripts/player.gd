extends CharacterBody2D
class_name Player

signal died
signal health_changed(new_health: float, max_hp: float)
signal leveled_up(new_level: int)
signal exp_changed(current_exp: float, exp_needed: float)

const BULLET = preload("res://Scenes/bullet.tscn")

@export var current_max_hp: float = 100.0
var current_hp: float
@export var speed: float = 500.0
@export var damage: float = 50.0

@export_group("Levelling")
## Exp needed to go from level 1 to 2
@export var base_exp: float = 10.0
## How steeply the exp needed grows each level
@export var exp_growth: float = 1.5

var current_level: int = 1
var current_exp: float = 0.0
var alive: bool = true

## Player starts at full hp
func _ready() -> void:
	current_hp = current_max_hp

func _physics_process(delta: float) -> void:
	if alive:
		look_at(get_global_mouse_position())
		rotation_degrees += 90
		var direction := Input.get_vector("left", "right", "up", "down")
		direction = direction.normalized()
		velocity = direction * speed

	move_and_slide()

## Checks and handles input events
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("shoot"):
		shoot()

## Fires a bullet in the direction of the mouse
func shoot() -> void:
	var new_bullet: Bullet = BULLET.instantiate()
	new_bullet.set_damage(damage)
	new_bullet.target_pos = (get_global_mouse_position() - global_position).normalized()
	new_bullet.add_collision_exception_with(self)
	get_tree().current_scene.add_child(new_bullet)
	new_bullet.global_position = global_position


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
