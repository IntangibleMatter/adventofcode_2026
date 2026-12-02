#!/usr/bin/env -S godot --headless -s
extends SceneTree


func _init() -> void:
	var f := FileAccess.open("./input.txt", FileAccess.READ)

	var path := f.get_as_text().strip_edges()

	var searchstring := "roygbv".repeat(2048)

	var pos := 0

	for c in path:
		pos = searchstring.find(c, pos + 1)
		# prints(pos, c)

	prints(pos)

	quit()
