#!/usr/bin/env -S godot --headless -s
extends SceneTree

const DOWNRIGHT := Vector2i(1, 1)

var grid: Array[Vector2i]

var grid_size: Vector2i

var lines: Dictionary[Vector2i, Array]


func _init() -> void:
	var f := FileAccess.open("./input.txt", FileAccess.READ)

	var count: int = 0

	grid = load_grid(f.get_as_text())

	# prints(grid_size, grid)

	for pos in grid:
		get_lines(pos)

	# prints(lines)

	for l in lines:
		count += get_squares(l)

	prints(count)

	quit()


func get_squares(line: Vector2i) -> int:
	var count: int = 0
	var sides: Array[Vector2i]
	sides.assign(lines[line])

	var check_diff := Vector2i(-line.y, line.x)

	for s in sides:
		if s + check_diff in sides:
			count += 1

	return count


func get_lines(start: Vector2i) -> void:
	var options: Array[Vector2i]
	options.assign(grid.filter(func(p: Vector2i) -> bool: return p.x > start.x and p.y >= start.y))

	for opt in options:
		# get the line from start to end
		var line := opt - start
		# because we already store the line implicitly we only need the start point
		lines.get_or_add(line, []).append(start)


func load_grid(base: String) -> Array[Vector2i]:
	var out: Array[Vector2i]

	var lines := base.split("\n", false)

	for y in lines.size():
		for x in lines[y].length():
			if lines[y][x] == "#":
				out.append(Vector2i(x, y))

	grid_size = Vector2i(lines.size(), lines[0].length())
	return out
