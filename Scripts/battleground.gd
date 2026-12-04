extends Node2D
class_name BattleGround

signal wave_started(wave: int)
signal game_finished

const ENEMY = preload("res://Scenes/Enemy.tscn")
const STOAT = preload("res://Resources/Stoat.tres")
const EXP = preload("res://Scenes/Exp_pickup.tscn")
const UPGRADES: Array[UpgradeData] = [
	preload("res://Resources/Upgrades/chocfish.tres"),
	preload("res://Resources/Upgrades/jandals.tres"),
	preload("res://Resources/Upgrades/sunnies.tres")
]

@export_group("Waves")
## Enemy type for each wave (index 0 = wave 1). Reuses the last entry if the list is short.
@export var wave_enemies: Array[EnemyData] = []
@export var wave_length: float = 60.0
@export var max_waves: int = 10

@export_group("Spawning")
@export var max_enemies: int = 300
## How far outside the screen edge enemies spawn
@export var spawn_margin: float = 100.0
## Enemies from earlier waves further than this from the player are removed
@export var despawn_distance: float = 2500.0

@onready var player: Player = $Player
@onready var camera: Camera2D = $Player/Camera2D
@onready var enemies: Node2D = $Enemies
@onready var ui: Ui = $CanvasLayer/Game_UI
@onready var bullets: Node2D = $Bullets
@onready var exp: Node2D = $Pickups/Exp

var wave: int = 0
var time_elapsed: float = 0.0
## Whole seconds currently shown on the time label
var shown_seconds: int = -1
var wave_time: float = 0.0
var spawn_timer: float = 0.0
var despawn_timer: float = 0.0
var finished: bool = false
var paused: bool = false
var pending_level_ups: int = 0
var choosing_upgrade: bool = false

func _ready() -> void:
	wave_started.connect(ui.update_wavelabel)
	player.leveled_up.connect(ui.update_levellabel)
	player.leveled_up.connect(_on_player_leveled_up)
	player.died.connect(_on_player_died)
	player.health_changed.connect(ui.update_healthbar)
	player.exp_changed.connect(ui.update_expbar)
	player.bullet_shot.connect(_spawn_bullet)
	ui.update_levellabel(player.current_level)
	ui.update_healthbar(player.current_hp, player.current_max_hp)
	ui.update_expbar(player.current_exp, player.get_exp_to_next_level())
	ui.upgrade_select.option_picked.connect(_on_upgrade_picked)
	_start_wave(1)

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("pause") and not choosing_upgrade:
		pause_game()
	
	if finished or not player.alive or paused:
		return
	time_elapsed += delta
	# Only change the label when the shown second changes, as setting its text redoes its layout
	if int(time_elapsed) != shown_seconds:
		shown_seconds = int(time_elapsed)
		ui.update_timelabel(time_elapsed)
	wave_time += delta

	spawn_timer += delta
	if spawn_timer >= _get_wave_enemy().spawn_interval:
		spawn_timer = 0.0
		_spawn_enemy()

	despawn_timer += delta
	if despawn_timer >= 1.0:
		despawn_timer = 0.0
		_despawn_old_enemies()

	if wave_time >= wave_length:
		if wave >= max_waves:
			_finish_game()
		else:
			_start_wave(wave + 1) 

## Begins the given wave and resets the wave timers
func _start_wave(number: int) -> void:
	wave = number
	wave_time = 0.0
	spawn_timer = 0.0
	wave_started.emit(wave)

## Returns the enemy type for the current wave
func _get_wave_enemy() -> EnemyData:
	if wave_enemies.is_empty():
		return STOAT
	return wave_enemies[min(wave - 1, wave_enemies.size() - 1)]

## Spawns one enemy just off screen around the player
func _spawn_enemy() -> void:
	if enemies.get_child_count() >= max_enemies:
		return
	var enemy: Enemy = ENEMY.instantiate()
	enemy.setup(_get_wave_enemy(), wave)
	enemy.died.connect(spawn_exp_pickup)
	enemy.global_position = _get_spawn_position()
	enemies.add_child(enemy)

## Random point on a circle just outside the camera view
func _get_spawn_position() -> Vector2:
	var view_size := get_viewport_rect().size / camera.zoom
	var radius := view_size.length() / 2.0 + spawn_margin
	return player.global_position + Vector2.RIGHT.rotated(randf() * TAU) * radius

## Removes enemies from earlier waves that are far away from the player
func _despawn_old_enemies() -> void:
	for enemy: Enemy in enemies.get_children():
		if enemy.wave < wave and enemy.global_position.distance_to(player.global_position) > despawn_distance:
			enemy.queue_free()

## Called when the player's hp reaches 0
func _on_player_died() -> void:
	finished = true
	GameManager.to_game_over()

## Called when the final wave ends
func _finish_game() -> void:
	finished = true
	for enemy in enemies.get_children():
		enemy.queue_free()
	game_finished.emit()
	GameManager.to_game_over()

## Spawns an exp pickup worth the given amount at the given position
func spawn_exp_pickup(pos: Vector2, amount: float) -> void:
	var pickup: ExpPickup = EXP.instantiate()
	pickup.exp_amount = amount
	pickup.global_position = pos
	exp.add_child.call_deferred(pickup)

func _spawn_bullet(new_bullet: Bullet) -> void:
	bullets.add_child.call_deferred(new_bullet)
	new_bullet.global_position = player.global_position

## Queues an upgrade pick for each level gained
func _on_player_leveled_up(_new_level: int) -> void:
	pending_level_ups += 1
	if not choosing_upgrade:
		_show_upgrade_choice()

## Pauses and shows up to 3 random upgrades the player hasn't maxed.
## Skips the pick if every upgrade is maxed
func _show_upgrade_choice() -> void:
	var options := _get_upgrade_options(3)
	if options.is_empty():
		_close_upgrade_choice()
		return
	choosing_upgrade = true
	_set_paused(true)
	ui.show_upgrade_options(options)

## Returns up to count random upgrades that aren't at max tier for the player
func _get_upgrade_options(count: int) -> Array[UpgradeData]:
	var available: Array[UpgradeData] = []
	for upgrade in UPGRADES:
		var owned: UpgradeData = player.get_upgrade(upgrade.name)
		if owned == null or not owned.is_max_tier():
			available.append(upgrade)
	available.shuffle()
	available.resize(min(count, available.size()))
	return available

## Applies the picked upgrade, then shows the next pick or resumes the game
func _on_upgrade_picked(upgrade: UpgradeData) -> void:
	player.add_upgrade(upgrade)
	pending_level_ups -= 1
	if pending_level_ups > 0:
		_show_upgrade_choice()
	else:
		_close_upgrade_choice()

## Hides the popup and resumes the game
func _close_upgrade_choice() -> void:
	pending_level_ups = 0
	choosing_upgrade = false
	ui.hide_upgrade_options()
	_set_paused(false)

## Toggles the pause from the pause key
func pause_game() -> void:
	_set_paused(not paused)

## Keeps the tree pause and the battleground's paused flag in sync
func _set_paused(value: bool) -> void:
	paused = value
	get_tree().paused = value
