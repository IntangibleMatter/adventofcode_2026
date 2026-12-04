#!/usr/bin/env -S godot --headless -s
extends SceneTree

const DOWNRIGHT := Vector2i(1, 1)

var grid: Array[Vector2i]

var grid_size: Vector2i


func _init() -> void:
	var f := FileAccess.open("./input.txt", FileAccess.READ)

	var count: int = 0

	grid = load_grid(f.get_as_text())

	prints(grid_size, grid)

	for pos in grid:
		var diags := check_diagonals(pos)

		count += check_squares(pos, diags)

	prints(count)

	quit()


func check_squares(start: Vector2i, diagonals: Array[Vector2i]) -> int:
	var count: int = 0

	for d in diagonals:
		if Vector2i(start.x, d.y) in grid and Vector2i(d.x, start.y) in grid:
			count += 1

	return count


func check_diagonals(start: Vector2i) -> Array[Vector2i]:
	var check_spot: Vector2i = start

	var diagonals: Array[Vector2i]

	check_spot += DOWNRIGHT

	while check_spot.x < grid_size.x and check_spot.y < grid_size.y:
		if check_spot in grid:
			diagonals.append(check_spot)
		check_spot += DOWNRIGHT

	return diagonals


func load_grid(base: String) -> Array[Vector2i]:
	var out: Array[Vector2i]

	var lines := base.split("\n", false)

	for y in lines.size():
		for x in lines[y].length():
			if lines[y][x] == "#":
				out.append(Vector2i(x, y))

	grid_size = Vector2i(lines.size(), lines[0].length())
	return out
