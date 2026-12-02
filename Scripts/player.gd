extends CharacterBody2D
class_name Player

signal died
signal health_changed(new_health: float, max_hp: float)

const BULLET = preload("res://Scenes/bullet.tscn")

@export var current_max_hp: float = 100.0
var current_hp: float
@export var speed: float = 500.0
@export var damage: float = 50.0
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
