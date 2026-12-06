#!/usr/bin/env -S godot --headless -s
extends SceneTree

var buttons: Array[String]

var outputs: Array[int] = [0]


func _init() -> void:
	var f := FileAccess.open("./input.txt", FileAccess.READ)
	load_buttons(f.get_as_text().strip_edges())
	prints(buttons)

	# handling a case I forgot where you have a button to turn 0 into another number
	for x in buttons.filter(func(b: String) -> bool: return b.begins_with("0->")):
		prints("searching", x[3])
		find_numbers_nonrecursive(x[3].to_int())

	for x in buttons.filter(func(b: String) -> bool: return b.is_valid_int()):
		prints("searching", x)
		find_numbers_nonrecursive(x.to_int())

	outputs.sort()

	prints(outputs)
	var sum: int = outputs.reduce(func(a: int, b: int) -> int: return a + b, 0)
	prints(sum)

	quit()


func find_numbers_nonrecursive(start: int) -> void:
	var accum: PackedInt32Array = [start]

	for n in accum:
		for b in buttons:
			var x := apply_button(b, n)
			if x <= 9999 and not x in accum:
				accum.append(x)
		prints(n)

	outputs.append_array(Array(accum).filter(func(x: int) -> bool: return not x in outputs))


# exceeds recursion depth, not used
func find_numbers_recursive(start: int) -> PackedInt32Array:
	var accum: PackedInt32Array
	var out: PackedInt32Array

	for b in buttons:
		var x := start
		x = apply_button(b, x)
		if x <= 9999 and not x in accum:
			accum.append(x)
			# outputs.append(x)

	for x in accum:
		if x in outputs:
			continue
		out.append_array(find_numbers_recursive(x))
		outputs.append(x)

	prints(start, out)

	return out


func apply_button(button: String, x: int) -> int:
	var out := x

	if button.begins_with("*"):
		out *= button[1].to_int()
	elif button.begins_with("/"):
		out /= button[1].to_int()
	elif button.contains("->"):
		var outstr := String.num_int64(out)
		outstr = outstr.replace(button[0], button[3])
		out = outstr.to_int()
	elif button == "oct":
		out = String.num_int64(out, 8).to_int()
	elif button == "bksp":
		# If I'm right this is the same as removing the last digit
		out /= 10
	else:
		if out == 0:
			out = button.to_int()
		else:
			out *= 10
			out += button.to_int()

	return out


func load_buttons(input: String) -> void:
	var parsed := input.replace("[", "").replace("]", "").split(" ", false)
	buttons.assign(parsed)
