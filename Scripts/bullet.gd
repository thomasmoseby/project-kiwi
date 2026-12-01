extends CharacterBody2D
class_name Bullet

var target_pos

@export var speed: float = 400.0
@export var despawn_time = 1

func _ready() -> void:
	despawn()

func _physics_process(delta: float) -> void:
	velocity = target_pos * speed
	move_and_slide()

func despawn() -> void:
	await get_tree().create_timer(despawn_time).timeout
	queue_free()
