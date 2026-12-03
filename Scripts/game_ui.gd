extends Control
class_name Ui

@onready var wave_label: Label = $WaveLabel
@onready var time_label: Label = $TimeLabel
@onready var health_bar: ProgressBar = $HealthBar
@onready var reticle: Sprite2D = $Reticle
@onready var level_label: Label = $LevelLabel
@onready var exp_bar: ProgressBar = $ExpBar
@onready var upgrade_select: UpgradeSelect = $UpgradeSelect

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	upgrade_select.hide()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	reticle.global_position = get_global_mouse_position()

func update_wavelabel(num: int) -> void:
	wave_label.text = "WAVE: " + str(num)

func update_timelabel(time: float) -> void:
	var seconds := int(time)
	time_label.text = "Time Elapsed: %02d:%02d" % [seconds / 60, seconds % 60]

func update_levellabel(level: int) -> void:
	level_label.text = "LEVEL: " + str(level)

## Sets the health bar to the player's current and max hp
func update_healthbar(new_health: float, max_hp: float) -> void:
	health_bar.max_value = max_hp
	health_bar.value = new_health

func update_expbar(new_exp: float, max_exp: float) -> void:
	exp_bar.max_value = max_exp
	exp_bar.value = new_exp

func show_upgrade_options(options: Array[UpgradeData]) -> void:
	upgrade_select.upgrade_options = options
	upgrade_select.setup_options()
	upgrade_select.show()

func hide_upgrade_options() -> void:
	upgrade_select.hide()
