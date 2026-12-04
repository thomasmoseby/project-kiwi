extends Node2D
class_name EnemyGrid

## Spatial partition grid that keeps this node's Enemy children apart
## without physics collisions between them.
## Each physics frame: every enemy's position is read once into an array,
## enemy indices are put into grid cells, each nearby pair is checked once,
## and each enemy's position is written back at most once.

@export_group("Soft separation")
## Enemies steer away from each other, giving a flowing swarm
@export var use_soft_separation: bool = true
## Enemies closer than this steer away from each other
@export var separation_radius: float = 60.0
## How strongly enemies steer apart (1 = as strong as their pull toward the player)
@export var separation_strength: float = 1.2

@export_group("Hard collision")
## Overlapping enemies are pushed apart so they never sit on top of each other
@export var use_hard_collision: bool = true
## Minimum distance between two enemies' centres
@export var collision_radius: float = 40.0
## Correction passes per frame. More passes means less overlap in dense crowds
@export_range(1, 4) var collision_passes: int = 1

## Cell -> Array of enemy indices in that cell
var _grid: Dictionary = {}
var _cell_size: float = 1.0
## Per-enemy working data, indexed the same as get_children()
var _positions := PackedVector2Array()
var _pushes := PackedVector2Array()

func _physics_process(_delta: float) -> void:
	var list := get_children()
	var count := list.size()
	if count == 0:
		return
	# A cell must be at least as big as the largest radius so the 3x3 check finds every neighbour
	_cell_size = max(separation_radius, collision_radius)

	# Read every position from the engine once
	_positions.resize(count)
	for i in count:
		_positions[i] = (list[i] as Node2D).global_position
	var start_positions := _positions.duplicate()
	_pushes.resize(count)
	_pushes.fill(Vector2.ZERO)

	_build_grid(count)
	var passes := collision_passes if use_hard_collision else 1
	for pass_index in passes:
		_solve_pairs(count, pass_index == 0 and use_soft_separation)

	# Write results back to the engine once per enemy
	for i in count:
		var enemy: Enemy = list[i]
		enemy.separation = _pushes[i].limit_length(1.0) * separation_strength
		if _positions[i] != start_positions[i]:
			enemy.global_position = _positions[i]

## Puts every enemy index into the bucket for its cell
func _build_grid(count: int) -> void:
	_grid.clear()
	for i in count:
		var cell := Vector2i((_positions[i] / _cell_size).floor())
		var bucket = _grid.get(cell)
		if bucket == null:
			_grid[cell] = [i]
		else:
			bucket.append(i)

## Checks each nearby pair once, adding steering pushes and/or moving overlapping pairs apart
func _solve_pairs(count: int, add_soft_push: bool) -> void:
	var sep_sq := separation_radius * separation_radius
	var col_sq := collision_radius * collision_radius
	var check_sq := 0.0
	if add_soft_push:
		check_sq = sep_sq
	if use_hard_collision:
		check_sq = max(check_sq, col_sq)

	for i in count:
		var cell := Vector2i((_positions[i] / _cell_size).floor())
		for x in range(-1, 2):
			for y in range(-1, 2):
				var bucket = _grid.get(Vector2i(cell.x + x, cell.y + y))
				if bucket == null:
					continue
				for j: int in bucket:
					# Handle each pair once
					if j <= i:
						continue
					var offset := _positions[i] - _positions[j]
					var dist_sq := offset.length_squared()
					if dist_sq >= check_sq:
						continue
					var dist := sqrt(dist_sq)
					var direction := offset / dist if dist > 0.0 else Vector2.RIGHT.rotated(randf() * TAU)

					if add_soft_push and dist_sq < sep_sq:
						var push := direction * (1.0 - dist / separation_radius)
						_pushes[i] += push
						_pushes[j] -= push

					if use_hard_collision and dist_sq < col_sq:
						var correction := direction * (collision_radius - dist) * 0.5
						_positions[i] += correction
						_positions[j] -= correction
