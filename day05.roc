import "day05.input" as puzzle_input : Str

Button : [
	Append(U64),
	Multiply(U64),
	Divide(U64),
	Replace(Str, Str),
	Oct,
	Bksp,
]

solve_part_1 : Str -> Str
solve_part_1 = |input| {
	buttons = parse(input)
	[1, 2, 3].fold(
		Set.single(0),
		|values, _| {
			press_buttons(buttons, values)
		},
	).fold(0, U64.plus).to_str()
}

solve_part_2 : Str -> Str
solve_part_2 = |input| {
	buttons = parse(input)
	helper = |values| {
		new_values = press_buttons(buttons, values)
		if (new_values == values) return values
		helper(new_values)
	}
	helper(Set.single(0)).fold(0, U64.plus).to_str()
}

press_buttons : List(Button), Set(U64) -> Set(U64)
press_buttons = |buttons, screen_values| {
	screen_values.fold(
		screen_values,
		|state, value| {
			buttons.fold(
				state,
				|inner_state, button| {
					inner_state.insert(update(value, button))
				},
			)
		},
	)
}

parse : Str -> List(Button)
parse = |input| {
	input.trim().split_on(" ").map(to_button)
}

to_button : Str -> Button
to_button = |s| {
	match s {
		"[bksp]" => Bksp
		"[oct]" => Oct
		"[*${val}]" => (U64.from_str(val) ?? crash "Uh, oh") |> Multiply
		"[/${val}]" => (U64.from_str(val) ?? crash "Uh, oh") |> Divide
		"[${val1}->${val2}]" => Replace(val1, val2)
		"[${val}]" => (U64.from_str(val) ?? crash "Uh, oh") |> Append
		_ => crash "Uh,oh"
	}
}

expect to_button("[9]") == Append(9)
expect to_button("[*4]") == Multiply(4)
expect to_button("[/7]") == Divide(7)
expect to_button("[4->8]") == Replace("4", "8")
expect to_button("[oct]") == Oct
expect to_button("[bksp]") == Bksp

# We add the limitations from part 2 to this function which is also used in part
# 1 but there it should not harm.
update : U64, Button -> U64
update = |value, button| {
	updated = match button {
		Append(a) => value * 10 + a
		Multiply(a) => value * a
		Divide(a) => value // a
		Replace(a, b) => value.to_str().replace_each(a, b) |> U64.from_str ?? crash "Uh, oh"
		Oct => to_oct(value)
		Bksp => value // 10
	}
	if (updated > 9999) value else updated
}

expect update(0, Append(4)) == 4
expect update(1, Append(4)) == 14
expect update(0, Multiply(4)) == 0
expect update(1, Multiply(4)) == 4
expect update(2, Multiply(4)) == 8
expect update(123, Multiply(11)) == 1353
expect update(9, Divide(2)) == 4
expect update(8, Divide(2)) == 4
expect update(808, Replace("8", "1")) == 101
expect update(7, Oct) == 7
expect update(9, Oct) == 11
expect update(123, Oct) == 173
expect update(173, Oct) == 255
expect update(123, Bksp) == 12
expect update(12, Bksp) == 1
expect update(1, Bksp) == 0
expect update(8000, Append(1)) == 8000

to_oct : U64 -> U64
to_oct = |n| {
	to_oct_helper(n, 0)
}

to_oct_helper : U64, U64 -> U64
to_oct_helper = |a, b| {
	if (a == 0) return b
	l = if (b == 0) 0 else b.to_str().to_utf8().len()
	to_oct_helper(a // 8, (a % 8) * U64.pow(10, l) + b)
}

main! = |args| {
	puzzle = if args.contains("__never_ever__") {
		""
	} else {
		puzzle_input
	}
	echo!("${solve_part_1(puzzle)}\n")
	echo!("${solve_part_2(puzzle)}\n")
	Ok({})
}

expect {
	example_input = "[9] [*9] [/2] [1->9] [oct] [bksp]"
	expected = "4268"
	got = solve_part_1(example_input)
	got == expected
}

expect {
	example_input = "[9] [*9] [/2] [1->9] [oct] [bksp]"
	expected = "35332647"
	got = solve_part_2(example_input)
	dbg got
	got == expected
}
