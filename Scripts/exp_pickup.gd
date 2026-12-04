extends Area2D
class_name ExpPickup

var exp_amount: float

func _on_body_entered(body: Node2D) -> void:
	if body is Player and body.alive:
		body.add_exp(exp_amount)
		queue_free()
