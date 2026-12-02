extends Control
class_name Ui

@onready var wave_label: Label = $WaveLabel
@onready var time_label: Label = $TimeLabel
@onready var health_bar: ProgressBar = $HealthBar
@onready var reticle: Sprite2D = $Reticle


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	reticle.global_position = get_global_mouse_position()

func _update_wavelabel(num: int) -> void:
	wave_label.text = "WAVE: " + str(num)

func _update_timelabel(time: float) -> void:
	var seconds := int(time)
	time_label.text = "Time Elapsed: %02d:%02d" % [seconds / 60, seconds % 60]

## Sets the health bar to the player's current and max hp
func _update_healthbar(new_health: float, max_hp: float) -> void:
	health_bar.max_value = max_hp
	health_bar.value = new_health
