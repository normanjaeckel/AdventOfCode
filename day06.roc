import "day06.input" as puzzle_input : Str

Airfield : Dict(U64, Set(U64))

solve_part_1 : Str -> Str
solve_part_1 = |input| {
	airfield = parse(input)
	width = airfield.len().to_dec().sqrt().to_u64_wrap()
	corners = get_corners(airfield)
	result = corners.fold(
		Set.empty(),
		|state, corner| {
			r = reach_in_steps(airfield, Set.empty(), Set.single(corner), width - 1)
			if (state.is_empty()) return r
			state.intersection(r)
		},
	)
	(result.to_list().first() ?? crash "Uh, oh").to_str()
}

solve_part_2 : Str -> Str
solve_part_2 = |_input| {
	""
}

parse : Str -> Airfield
parse = |input| {
	input.trim().split_on("\n").fold(
		[],
		|state, line| {
			match line.split_on("-") {
				[id, wires] => {
					i = U64.from_str(id) ?? crash "Uh, oh"
					wires.split_on(",").fold(
						state,
						|inner_state, wire| {
							w = U64.from_str(wire) ?? crash "Uh, oh"
							inner_state.append((i, w)).append((w, i))
						},
					)
				}
				_ => crash "Uh, oh"
			}
		},
	).fold(
		Dict.empty(),
		|state, (k, v)| {
			state.update(
				k,
				|current| {
					match current {
						Ok(s) => Ok(s.insert(v))
						Err(Missing) => Ok(Set.single(v))
					}
				},
			)
		},
	)
}

get_corners : Airfield -> List(U64)
get_corners = |airfield| {
	airfield.fold(
		[],
		|state, k, v| {
			if v.len() == 2 {
				state.append(k)
			} else {
				state
			}
		},
	)
}

reach_in_steps : Airfield, Set(U64), Set(U64), U64 -> Set(U64)
reach_in_steps = |airfield, visited, current, steps| {
	if (steps == 0) return current
	new_visited = visited.union(current)
	next = current.fold(
		Set.empty(),
		|state, c| {
			new = (airfield.get(c) ?? crash "Uh, oh").to_list().drop_if(|n| new_visited.contains(n))
			state.union(Set.from_list(new))
		},
	)
	reach_in_steps(airfield, new_visited, next, steps - 1)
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
		\\7-8
		\\6-9,8
		\\1-4,6
		\\5-7,6,2
		\\9-2,4
		\\3-1
		\\8-3
	expected = "6"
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
