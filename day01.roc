app [main!] {}

import "day01.input" as puzzle_input : Str

solve_part_1 : Str -> Str
solve_part_1 = |input| {
	solve(input, List.take_first)
}

solve_part_2 : Str -> Str
solve_part_2 = |input| {
	solve(input, List.take_last)
}

solve : Str, (List((U64, U64)), U64 -> List((U64, U64))) -> Str
solve = |input, take_fn| {
	parse(input).fold(
		Dict.empty(),
		|state, item| state.update(
			item,
			|v| Ok(
				(v ?? 0.U64) + 1,
			),
		),
	).to_list().sort_by_reversed(
		|(_, v)| v,
	)
		|> take_fn(3)
		|> List.fold(1, |state, (item, _)| state * item)
		|> U64.to_str
}

parse : Str -> List(U64)
parse = |input| {
	input.trim().split_on("\n").map_try(U64.from_str) ?? []
}

main! = |_args| {
	echo!("${solve_part_1(puzzle_input)}\n")
	echo!("${solve_part_2(puzzle_input)}\n")
	Ok({})
}

expect {
	example_input =
		\\57
		\\57
		\\55
		\\57
		\\76
		\\78
		\\57
		\\45
		\\43
		\\78
		\\43
		\\76
		\\43
		\\78
		\\57
		\\45
		\\57
		\\76
		\\43
		\\43
		\\76
	expected = "186276"
	got = solve_part_1(example_input)
	got == expected
}

expect {
	example_input =
		\\57
		\\57
		\\55
		\\57
		\\76
		\\78
		\\57
		\\45
		\\43
		\\78
		\\43
		\\76
		\\43
		\\78
		\\57
		\\45
		\\57
		\\76
		\\43
		\\43
		\\76
	expected = "193050"
	got = solve_part_2(example_input)
	got == expected
}
