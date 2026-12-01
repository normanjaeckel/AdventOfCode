app [main!] {}

import "day01.input" as puzzle_input : List(U8)

solve_part_1 : List(U8) -> Try(Str, _)
solve_part_1 = |input| {
	parsed = parse(input)
	solution = parsed.fold(
		Dict.empty(),
		|state, item| state.update(
			item,
			|v| Ok(
				(v ?? 0.U64) + 1,
			),
		),
	).to_list().sort_by_reversed(
		|(_, v)| v,
	).take_first(3).map(|(k, _)| k).fold(1, |state, item| state * item).to_str()
	Ok(solution)
}

solve_part_2 : List(U8) -> Try(Str, _)
solve_part_2 = |input| {
	parsed = parse(input)
	solution = parsed.fold(
		Dict.empty(),
		|state, item| state.update(
			item,
			|v| Ok(
				(v ?? 0.U64) + 1,
			),
		),
	).to_list().sort_by_reversed(
		|(_, v)| v,
	).take_last(3).map(|(k, _)| k).fold(1, |state, item| state * item).to_str()
	Ok(solution)
}

parse : List(U8) -> List(U64)
parse = |input| {
	input.fold(
		{ lines: [], line: [] },
		|state, item| {
			if item == '\n' {
				{
					lines: state.lines.append(state.line),
					line: [],
				}
			} else {
				{
					lines: state.lines,
					line: state.line.append(item),
				}
			}
		},
	).lines
		|> List.map_try(
			|bytes| {
				s = Str.from_utf8(bytes)?
				U64.from_str(s)
			},
		) ?? []
}

main! = |_args| {
	solution_1 = solve_part_1(puzzle_input).map_err(
		|err| "Error: ${Str.inspect(err)}",
	).collapse()
	solution_2 = solve_part_2(puzzle_input).map_err(
		|err| "Error: ${Str.inspect(err)}",
	).collapse()
	echo!("${solution_1}\n")
	echo!("${solution_2}\n")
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
		\\
	expected = "186276"
	got = solve_part_1(example_input.to_utf8())
	got == Ok(expected)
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
		\\
	expected = "193050"
	got = solve_part_2(example_input.to_utf8())
	got == Ok(expected)
}
