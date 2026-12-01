extends CharacterBody2D
class_name Player


const SPEED = 500.0
const JUMP_VELOCITY = -400.0


func _physics_process(delta: float) -> void:
	look_at(get_global_mouse_position())
	rotation_degrees += 90
	var direction := Input.get_vector("left", "right", "up", "down")
	direction = direction.normalized()
	velocity = direction * SPEED

	move_and_slide()
