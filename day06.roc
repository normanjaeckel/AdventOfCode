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

Position : (U64, U64)

Grid : Dict(U64, Position)

solve_part_2 : Str, U64, Position, Position, Position -> Str
solve_part_2 = |input, target, real_pos_of_1, real_pos_of_2, real_pos_of_3| {
	airfield = parse(input)
	corners = get_corners(airfield)
	one_corner = corners.first() ?? crash "Uh, oh, no corners"
	start = Dict.single(one_corner, (0, 0))
	grid = build_grid(airfield, start, start.to_list())
	pos_1 = grid.get(1) ?? crash "Uh, oh"
	pos_2 = grid.get(2) ?? crash "Uh, oh"
	pos_3 = grid.get(3) ?? crash "Uh, oh"

	# We assume, that the grid has not to be rotated! This would be an extra check.

	new_grid_x = if pos_1.0 + real_pos_of_1.0 == pos_2.0 + real_pos_of_2.0 {
		# Switch grid
		if (pos_1.0 + real_pos_of_1.0 != pos_3.0 + real_pos_of_3.0) crash "Uh, oh: Bad pos"
		sum = pos_1.0 + real_pos_of_1.0
		grid.fold(
			Dict.empty(),
			|state, id, (x, y)| {
				state.insert(id, (sum - x, y))
			},
		)
	} else {
		# Move grid (only positivly)
		diff = U64.abs_diff(pos_1.0, real_pos_of_1.0)
		if (U64.abs_diff(pos_2.0, real_pos_of_2.0) != diff) crash "Uh, oh: Bad diff"
		if (U64.abs_diff(pos_3.0, real_pos_of_3.0) != diff) crash "Uh, oh: Bad diff"
		grid.fold(
			Dict.empty(),
			|state, id, (x, y)| {
				state.insert(id, (x + diff, y))
			},
		)
	}

	new_grid_y = if pos_1.1 + real_pos_of_1.1 == pos_2.1 + real_pos_of_2.1 {
		# Switch grid
		if (pos_1.1 + real_pos_of_1.1 != pos_3.1 + real_pos_of_3.1) crash "Uh, oh: Bad pos"
		sum = pos_1.1 + real_pos_of_1.1
		new_grid_x.fold(
			Dict.empty(),
			|state, id, (x, y)| {
				state.insert(id, (x, sum - y))
			},
		)
	} else {
		# Move grid (only positivly)
		diff = U64.abs_diff(pos_1.1, real_pos_of_1.1)
		if (U64.abs_diff(pos_2.1, real_pos_of_2.1) != diff) crash "Uh, oh: Bad diff"
		if (U64.abs_diff(pos_3.1, real_pos_of_3.1) != diff) crash "Uh, oh: Bad diff"
		new_grid_x.fold(
			Dict.empty(),
			|state, id, (x, y)| {
				state.insert(id, (x, y + diff))
			},
		)
	}
	new_grid_y.get(target).map_ok(|(x, y)| "${x.to_str()},${y.to_str()}") ?? crash "Not Found"
}

build_grid : Airfield, Grid, List((U64, Position)) -> Grid
build_grid = |airfield, grid, current| {
	if (current.is_empty()) return grid
	next_with_prepos = current.fold(
		Dict.empty(),
		|state, (id, pos)| {
			(airfield.get(id) ?? crash "Uh, oh").drop_if(|i| grid.contains(i)).fold(
				state,
				|inner_state, next| {
					inner_state.update(
						next,
						|possible_value| {
							match possible_value {
								Err(Missing) => Ok([pos])
								Ok(v) => Ok(v.append(pos))
							}
						},
					)
				},
			)
		},
	)
	new_elements = next_with_prepos.fold(
		Dict.empty(),
		|state, id, prepos| {
			pos = match prepos {
				[(x, y)] => {
					if (x, y) == (0, 0) {
						if state.is_empty() {
							(0, 1)
						} else {
							(1, 0)
						}
					} else if x == 0 {
						(x, y + 1)
					} else if y == 0 {
						(x + 1, y)
					} else {
						crash "Uh, oh: We have a single prepos without any zero."
					}
				}

				[(x1, y1), (x2, y2)] => (U64.max(x1, x2), U64.max(y1, y2))
				_ => crash "Uh, oh: We have more the two preposes"
			}
			state.insert(id, pos)
		},
	)
	build_grid(airfield, grid.insert_all(new_elements), new_elements.to_list())
}

main! = |args| {
	puzzle = if args.contains("__never_ever__") {
		""
	} else {
		puzzle_input
	}
	echo!("${solve_part_1(puzzle)}\n")
	echo!("${solve_part_2(puzzle, 2026, (47, 30), (29, 59), (56, 35))}\n")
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
		\\7-8
		\\6-9,8
		\\1-4,6
		\\5-7,6,2
		\\9-2,4
		\\3-1
		\\8-3
	expected = "12,22"
	got = solve_part_2(example_input, 7, (11, 20), (10, 22), (12, 20))
	got == expected
}
