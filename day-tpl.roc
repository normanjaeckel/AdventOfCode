import "day00.input" as puzzle_input : Str

solve_part_1 : Str -> Str
solve_part_1 = |input| {
	input
}

solve_part_2 : Str -> Str
solve_part_2 = |_input| {
	""
}

parse : Str -> Str
parse = |input| {
	# input.trim().split_on("\n")
	input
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
	example_input =
		\\
	expected = ""
	got = solve_part_1(example_input)
	got == expected
}

expect {
	example_input =
		\\
	expected = ""
	got = solve_part_2(example_input)
	got == expected
}
