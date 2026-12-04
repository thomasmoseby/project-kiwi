extends Node2D
class_name EnemyGrid

## Moves this node's Enemy children and keeps them from overlapping each other
## and the player, using a spatial partition grid instead of physics collisions.
## Each physics frame:
##  1. every enemy's position is read once and moved by its velocity
##  2. enemy indices are put into grid cells
##  3. overlapping pairs are pushed apart, faster enemies pushing slower ones aside
##  4. enemies overlapping the player are pushed out of the player's way,
##     and enemies close enough to the player get to hit them
##  5. each enemy's final position is written back once
## Positions are local to this node, so it can sit anywhere in the scene

## Neighbour cells checked from each cell. Half of the surrounding 8,
## so every pair of neighbouring cells is checked exactly once
const FORWARD_CELLS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1)]

## Radius of an enemy's body. Enemies are kept at least twice this far apart
@export var enemy_radius: float = 30.0
## Radius of the player's body. Enemies are pushed out of this
@export var player_radius: float = 37.0
## How far past touching the player an enemy can still hit them
@export var damage_reach: float = 12.0
## Collision passes per frame. More passes means less overlap in dense crowds, but costs more
@export_range(1, 4) var collision_passes: int = 1

var player: Player
## Cell -> Array of enemy indices in that cell
var _grid: Dictionary = {}
## Reused every cell in _solve_pairs so no new array is made each time
var _candidates: Array = []
var _cell_size: float = 1.0
## Per-enemy working data, indexed the same as get_children()
var _positions := PackedVector2Array()
var _speeds := PackedFloat32Array()

func _ready() -> void:
	player = get_tree().current_scene.get_node("Player")

func _physics_process(delta: float) -> void:
	var list := get_children()
	var count := list.size()
	if count == 0:
		return
	_cell_size = enemy_radius * 2.0
	var player_pos := to_local(player.global_position)

	# Read each position once and move each enemy by its velocity
	_positions.resize(count)
	_speeds.resize(count)
	for i in count:
		var enemy: Enemy = list[i]
		var pos := enemy.position
		_positions[i] = pos + enemy.get_move_velocity(pos, player_pos, delta) * delta
		_speeds[i] = enemy.current_speed

	for pass_index in collision_passes:
		_build_grid(count)
		_solve_pairs()
	_resolve_player(list, count, player_pos)

	# Write each position back once
	for i in count:
		(list[i] as Node2D).position = _positions[i]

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

## Pushes apart every overlapping pair, checking each pair once.
## The faster enemy of a pair moves less, so it pushes through the slower one
func _solve_pairs() -> void:
	var min_dist := enemy_radius * 2.0
	var min_dist_sq := min_dist * min_dist
	for cell: Vector2i in _grid:
		var bucket: Array = _grid[cell]
		# This cell's enemies first, then the forward neighbours' enemies
		_candidates.clear()
		_candidates.append_array(bucket)
		for cell_offset in FORWARD_CELLS:
			var other_bucket = _grid.get(cell + cell_offset)
			if other_bucket != null:
				_candidates.append_array(other_bucket)
		var total := _candidates.size()
		# Pair each of this cell's enemies with everything after it in the list
		for a in bucket.size():
			var i: int = _candidates[a]
			for b in range(a + 1, total):
				var j: int = _candidates[b]
				var offset := _positions[i] - _positions[j]
				var dist_sq := offset.length_squared()
				if dist_sq >= min_dist_sq:
					continue
				var dist := sqrt(dist_sq)
				var direction := offset / dist if dist > 0.0 else Vector2.RIGHT.rotated(randf() * TAU)
				var overlap := min_dist - dist
				var speed_total := _speeds[i] + _speeds[j]
				var share_i := _speeds[j] / speed_total if speed_total > 0.0 else 0.5
				_positions[i] += direction * overlap * share_i
				_positions[j] -= direction * overlap * (1.0 - share_i)

## Moves any enemy overlapping the player to the player's edge (the player is never moved),
## and lets any enemy within damage_reach of touching the player hit them
func _resolve_player(list: Array[Node], count: int, player_pos: Vector2) -> void:
	var min_dist := player_radius + enemy_radius
	var min_dist_sq := min_dist * min_dist
	var hit_dist := min_dist + damage_reach
	var hit_dist_sq := hit_dist * hit_dist
	for i in count:
		var offset := _positions[i] - player_pos
		var dist_sq := offset.length_squared()
		if dist_sq >= hit_dist_sq:
			continue
		(list[i] as Enemy).touch_player()
		if dist_sq >= min_dist_sq:
			continue
		var direction := offset / sqrt(dist_sq) if dist_sq > 0.0 else Vector2.RIGHT.rotated(randf() * TAU)
		_positions[i] = player_pos + direction * min_dist
