#!/usr/bin/env -S godot --headless -s
extends SceneTree
#extends Node

var lights: Dictionary[int, PackedInt32Array]
var grid: Dictionary[Vector2i, int]

var corners: PackedInt32Array
var edges: PackedInt32Array
var centers: PackedInt32Array

enum EDGE { NONE, TOP, BOTTOM, LEFT, RIGHT }


func _init() -> void:
#func _ready() -> void:
	var f := FileAccess.open("./input.txt", FileAccess.READ)
	loadlights(f.get_as_text())
	prints(lights)
	detangle()
	prints(grid)
	# for g in grid:
	# 	prints(g, grid[g])

	prints(get_center())
	quit()


func get_center() -> int:
	var max_x := -1
	var max_y := -1
	for p in grid:
		if p.x > max_x:
			max_x = p.x
		if p.y > max_y:
			max_y = p.y

	for x in max_x:
		for y in max_y:
			if not grid.has(Vector2i(x, y)):
				prints("MISS", Vector2i(x, y))

	prints("grid size", max_x, max_y)

	return grid[Vector2i(max_x / 2, max_y / 2)]


func detangle() -> void:
	corners = get_corner_pieces()
	edges = get_edge_pieces()
	centers = get_center_pieces()

	grid[Vector2i.ZERO] = corners[0]

	grid[Vector2i.RIGHT] = lights[corners[0]][0]
	grid[Vector2i.DOWN] = lights[corners[0]][1]

	var n := 0
	var y := 0
	while n != -1:
		if not (grid.has(Vector2i(0, y)) and grid.has(Vector2i(0, y + 1))):
			break
		n = find_down_right(Vector2i(0, y))
		# prints(n)
		y += 1
		if n != -1:
			grid[Vector2i(1, y)] = n

	n = 0
	var x := 1

	# prints("RIGHT")

	for i in lights[grid[Vector2i.RIGHT]]:
		# prints(i, i == grid[Vector2i.ZERO], i == grid[Vector2i(1, 1)])
		if i != grid[Vector2i.ZERO] and i != grid[Vector2i(1, 1)]:
			grid[Vector2i(2, 0)] = i

	# prints(grid)

	while n != -1:
		if not (grid.has(Vector2i(x, 0)) and grid.has(Vector2i(x + 1, 0))):
			break
		if grid.has(Vector2i(x + 1, 1)):
			break
		n = find_down_right(Vector2i(x, 0))
		# prints(n)
		x += 1
		if n != -1:
			grid[Vector2i(x, 1)] = n

	x = 1
	y = 1
	n = 0

	while n != -1:
		if (
			grid.has(Vector2i(x, y))
			and grid.has(Vector2i(x, y + 1))
			and not grid.has(Vector2i(x + 1, y))
		):
			prints("WRAP", x, y)
			y += 1
			x = 1
			if not (grid.has(Vector2i(x, y)) and grid.has(Vector2i(x, y + 1))):
				prints("bottom???", x, y)
				break
		elif not (
			grid.has(Vector2i(x, y))
			and (grid.has(Vector2i(x + 1, y)) and grid.has(Vector2i(x, y + 1)))
		):
			prints("EDGE", x, y)
			break
		if grid.has(Vector2i(x + 1, y + 1)):
			prints("SEEN", x, y)
			x += 1
			continue
		n = find_down_right(Vector2i(x, y))
		prints(n)
		x += 1
		if n != -1:
			grid[Vector2i(x, y + 1)] = n
		else:
			prints("MISS AT", x, y)


func find_down_right(from: Vector2i) -> int:
	var out := -1

	var curr := grid[from]
	var left := grid[from + Vector2i.DOWN]
	var up := grid[from + Vector2i.RIGHT]

	for i in lights[left]:
		if i == curr:
			continue
		for j in lights[up]:
			if i == j:
				out = i

	if left in edges and from.x == 0:
		for i in lights[left]:
			if i != out and i != curr:
				grid[from + Vector2i(0, 2)] = i

	if up in edges and from.y == 0:
		for i in lights[up]:
			if i != out and i != curr:
				grid[from + Vector2i(2, 0)] = i

	return out


func get_edge_pieces() -> PackedInt32Array:
	var out: PackedInt32Array
	for l in lights:
		if lights[l].size() == 3:
			out.append(l)
	return out


func get_corner_pieces() -> PackedInt32Array:
	var out: PackedInt32Array
	for l in lights:
		if lights[l].size() == 2:
			out.append(l)
	return out


func get_center_pieces() -> PackedInt32Array:
	var out: PackedInt32Array
	for l in lights:
		if lights[l].size() == 4:
			out.append(l)
	return out


func loadlights(lightstring: String) -> void:
	for line in lightstring.split("\n", false):
		var split := line.split("-")
		var l := split[0].to_int()
		var light: PackedInt32Array = lights.get_or_add(l, [])
		var connections := split[1].split(",", false)
		for c in connections:
			if not c.to_int() in light:
				light.append(c.to_int())
			var cdat: PackedInt32Array = lights.get_or_add(c.to_int(), [])
			if not l in cdat:
				cdat.append(l)
