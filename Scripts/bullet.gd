extends CharacterBody2D
class_name Bullet

var target_pos
var damage: float = 5.0

@export var speed: float = 400.0
@export var despawn_time = 2
## Speed an enemy is knocked back at when hit, in pixels per second
@export var knockback: float = 400.0

func _ready() -> void:
	despawn()

func _physics_process(delta: float) -> void:
	velocity = target_pos * speed
	move_and_slide()

func despawn() -> void:
	await get_tree().create_timer(despawn_time).timeout
	queue_free()

func _on_hitbox_body_entered(body: Node2D) -> void:
	if body is Enemy:
		body.take_damage(damage, target_pos * knockback)
		queue_free()

func set_damage(value: float) -> void:
	damage = value
