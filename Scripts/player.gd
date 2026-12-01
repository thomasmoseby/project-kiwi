extends CharacterBody2D
class_name Player

const BULLET = preload("res://Scenes/bullet.tscn")

@export var speed: float = 500.0

func _physics_process(delta: float) -> void:
	look_at(get_global_mouse_position())
	rotation_degrees += 90
	var direction := Input.get_vector("left", "right", "up", "down")
	direction = direction.normalized()
	velocity = direction * speed

	move_and_slide()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("shoot"):
		shoot()

func shoot() -> void:
	var new_bullet: Bullet = BULLET.instantiate()
	new_bullet.target_pos = (get_global_mouse_position() - global_position).normalized()
	new_bullet.add_collision_exception_with(self)
	get_tree().current_scene.add_child(new_bullet)
	new_bullet.global_position = global_position
