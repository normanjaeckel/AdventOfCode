import "day08.input" as puzzle_input : Str

solve_part_1 : Str -> Str
solve_part_1 = |input| {
	i = parse(input)
	calc_result(i)
}

solve_part_2 : Str -> Str
solve_part_2 = |input| {
	i = parse(input)
	calc_result({ ..i, start: i.start + 100000000000000 })
}

PuzzelInput : { seed : Str, start : U64, length : U64 }

parse : Str -> PuzzelInput
parse = |input| {
	match input.trim().split_on("\n") {
		[seed_line, start_line, length_line] => {
			seed = seed_line.drop_prefix("Seed: ")
			start = start_line.drop_prefix("Password start: ") |> U64.from_str ?? crash "Bad input"
			length = length_line.drop_prefix("Password length: ") |> U64.from_str ?? crash "Bad input"
			{ seed, start, length }
		}
		_ => crash "Bad input"
	}
}

calc_result : PuzzelInput -> Str
calc_result = |input| {
	min_len = input.start - input.seed.to_utf8().len()
	n_min = (-1 / 2 + Dec.sqrt(1 / 4 + 2 * min_len.to_dec())).floor_to_u64_try() ?? crash "Uh, oh"
	start_pos = ((n_min - 1) * (n_min - 1) + n_min - 1) // 2 + 1 + input.seed.to_utf8().len()
	a = generate_letters(input.seed.to_utf8(), n_min)
	b = generate_letters(input.seed.to_utf8(), n_min + 1)
	a.concat(b).sublist({ start: input.start - start_pos, len: input.length }) |> Str.from_utf8 ?? crash "Oh oh"
}

generate_letters : List(U8), U64 -> List(U8)
generate_letters = |seed, n| {
	(1..=n).iter()
		|> List.from_iter
		|> List.fold_until(
			seed,
			|state, i| {
				new = cycle(state, i)
				if (new.len() >= 2 * n - 1) return Break(new)
				Continue(new)
			},
		)
		.sublist({ start: n - 1, len: n }).rev()
}

cycle : List(U8), U64 -> List(U8)
cycle = |s, n| {
	new = s.sublist({ start: n - 1, len: n }).rev()
	s.concat(new)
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
		\\Seed: abcde
		\\Password start: 60
		\\Password length: 8
	expected = "dceacbed"
	got = solve_part_1(example_input)
	got == expected
}

expect {
	example_input =
		\\Seed: abcde
		\\Password start: 60
		\\Password length: 8
	expected = "edebcaac"
	got = solve_part_2(example_input)
	got == expected
}
