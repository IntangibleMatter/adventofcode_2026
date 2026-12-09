#!/usr/bin/env -S godot --headless -s
extends SceneTree

# {Identifier: [things it requires to be evaluated]}
var dependencies: Dictionary[String, PackedStringArray]

var points: Dictionary[String, Vector2i]

var lines: Array[PackedStringArray]


func _init() -> void:
	var f := FileAccess.open("./input.txt", FileAccess.READ)

	for l in f.get_as_text().split("\n", false):
		lines.append(tokenize(l))

	for line in lines:
		evaluate(line)
		prints(line)
		# just make sure to do it several times as things get resolved. Slow? Yes, but whatever
		for _i in dependencies.size():
			check_all_dependencies()
	prints(points)

	for p in points:
		if p.length() == 1:
			prints(p, points[p])
	for d in dependencies:
		if d.length() == 1:
			prints(d, dependencies[d])

	# prints(dependencies)
	prints(points["SHOVEL"])
	if dependencies.has("X"):
		prints("X dep", dependencies["X"])
	elif points.has("X"):
		prints("X point", points["X"])

	for d in dependencies["X"][0].split():
		if dependencies.has(d):
			prints(d, "dep", dependencies[d])
		elif points.has(d):
			prints(d, "point", points[d])

	quit()


func evaluate(line: PackedStringArray) -> void:
	var loc := line[0]

	if "at" in line:
		var p := line[3].split(",")
		points[loc] = Vector2i(p[0].to_int(), p[1].to_int())
	elif "from" in line:
		if points.has(line[-1]):
			var offset_raw := line[2].split(",")
			var offset := Vector2i(offset_raw[0].to_int(), offset_raw[1].to_int())
			points[loc] = points[line[-1]] + offset
		else:
			dependencies[loc] = [line[-1]]
	elif "between" in line:
		var p1 := line[3]
		var p2 := line[5]
		if points.has(p1) and points.has(p2):
			@warning_ignore_start("integer_division")
			var x: int = (points[p1].x + points[p2].x) / 2
			var y: int = (points[p1].y + points[p2].y) / 2
			@warning_ignore_restore("integer_division")
			points[loc] = Vector2i(x, y)
		else:
			dependencies[loc] = [p1, p2]
	else:
		prints("unhandled", line)

	# check_all_dependencies()


## goes through all the things in dependencies and checks if they can be evaluated yet
func check_all_dependencies() -> void:
	for d in dependencies:
		var can_handle := true
		for dep in dependencies[d]:
			can_handle = can_handle and points.has(dep)

		if can_handle:
			var idx := get_location_line_index(d)
			if idx == -1:
				prints("MISSING", d)
				continue
			evaluate(lines[idx])
			dependencies.erase(d)


func get_location_line_index(loc: String) -> int:
	for i in lines.size():
		if lines[i][0] == loc:
			return i
	prints("COULDN'T FIND", loc)
	return -1


static func tokenize(line: String) -> PackedStringArray:
	return line.split(" ", false)
