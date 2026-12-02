#!/usr/bin/env -S godot --headless -s
extends SceneTree

const searchstring := "roygbvroygbvroygbv"

var outstring := ""


func _init() -> void:
	var f := FileAccess.open("./input.txt", FileAccess.READ)

	var path := f.get_as_text().strip_edges()

	var counts: Dictionary[String, int] = {
		"r": path.count("r"),
		"o": path.count("o"),
		"y": path.count("y"),
		"g": path.count("g"),
		"b": path.count("b"),
		"v": path.count("v"),
	}

	var pos := 0

	prints(counts)
	var c := "r"
	for _i in path.length():
		var jump := get_longest_jump(c, counts)
		pos += jump[1]
		c = jump[0]
		# prints(jump, pos, c)
	# pos = searchstring.find(c, pos + 1)
	# prints(pos, c)

	prints(pos)

	quit()


func get_longest_jump(chara: String, counts: Dictionary) -> Array:
	var longest: int = 0
	var best_char: String = ""

	if counts[chara] > 0:
		counts[chara] -= 1
		outstring += chara
		return [chara, 6]

	var start := searchstring.find(chara)

	for c in counts:
		if counts[c] == 0:
			continue

		# var jump := searchstring.find(c, start)
		var jump := searchstring.substr(start).find(c)
		# if jump > 6:
		# 	jump %= 6

		if jump > longest:
			longest = jump
			best_char = c

	counts[best_char] -= 1

	outstring += best_char

	return [best_char, longest]
