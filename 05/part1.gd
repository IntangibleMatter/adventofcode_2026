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
		find_numbers(x[3].to_int())

	for x in buttons.filter(func(b: String) -> bool: return b.is_valid_int()):
		prints("searching", x)
		find_numbers(x.to_int())

	outputs.sort()

	prints(outputs)
	var sum: int = outputs.reduce(func(a: int, b: int) -> int: return a + b, 0)
	prints(sum)

	quit()


func find_numbers(start: int) -> void:
	for b1 in buttons:
		var x := start

		x = apply_button(b1, x)

		if not x in outputs:
			outputs.append(x)

		for b2 in buttons:
			var x2 = apply_button(b2, x)

			if not x2 in outputs:
				outputs.append(x2)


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
