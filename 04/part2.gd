#!/usr/bin/env -S godot --headless -s
extends SceneTree


func _init() -> void:
	var f := FileAccess.open("./input.txt", FileAccess.READ)

	var barcodes := f.get_as_text().split("\n", false)
	# oops it's all one big barcode!!
	var barcode := "".join(barcodes)

	var instruction_count := find_instruction_string(barcode)

	print(instruction_count)

	quit()


func find_instruction_string(bar: String) -> int:
	var inst_count := get_unique_char_count(bar)

	while true:
		var instructions := "?".repeat(inst_count)

		var clean := true

		for i in bar.length():
			if bar[i] == "?":
				continue
			if instructions[i % inst_count] == "?":
				instructions[i % inst_count] = bar[i]
			elif instructions[i % inst_count] == bar[i]:
				continue
			else:
				inst_count += 1
				clean = false
				break

		# prints(instructions)
		if clean:
			break

	return max(inst_count, 1)


func get_unique_char_count(barcode: String) -> int:
	var count := 0
	for c in "roygbv":
		if c in barcode:
			count += 1

	return count
