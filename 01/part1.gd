#!/usr/bin/env -S godot --headless -s
extends SceneTree


func _init() -> void:
	var f := FileAccess.open("./input.txt", FileAccess.READ)
	var idmap: Dictionary[int, int]
	for line in f.get_as_text().split("\n", false):
		var i := line.to_int()
		if not idmap.has(i):
			idmap[i] = 0
		idmap[i] += 1

	var idlist: Array[PackedInt32Array]

	for id in idmap:
		idlist.append([id, idmap[id]])

	idlist.sort_custom(func(a: PackedInt32Array, b: PackedInt32Array) -> bool: return a[1] > b[1])

	prints("ids:", idlist)

	print(idlist[0][0] * idlist[1][0] * idlist[2][0])
	quit()
