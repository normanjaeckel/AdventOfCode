app [main!] {}

import "day00.input" as puzzle_input : List(U8)

solve_part_1 : List(U8) -> Try(Str, _)
solve_part_1 = |input| {
	input.fold_rev(
		[],
		|item, state| {
			state.append(item)
		},
	)
		|> Str.from_utf8
}

main! = |_args| {
	solution = solve_part_1(puzzle_input).map_err(
		|err| {
			"Error: ${Str.inspect(err)}"
		},
	).collapse()
	echo!("${solution}\n")
	Ok({})
}

expect {
	example_input = "Hello, example!"
	expected = "!elpmaxe ,olleH"
	solve_part_1(example_input.to_utf8()) == Ok(expected)
}
