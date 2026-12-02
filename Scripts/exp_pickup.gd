extends Area2D
class_name ExpPickup

var exp_amount: float

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_body_entered(body: Node2D) -> void:
	if body is Player and body.alive:
		body.add_exp(exp_amount)
		queue_free()
