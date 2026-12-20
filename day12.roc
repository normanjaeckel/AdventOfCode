import "day12.input" as puzzle_input : Str

Room : { recursive_mode : Grid, mundane_mode : Grid }

Grid : Dict(Position, Str)

Position : (U64, U64)

solve_part_1 : Str -> Str
solve_part_1 = |input| {
	(rooms, dimension) = parse(input)
	mundane = calc_mundane_mode(rooms, dimension)
	recursive = calc_recursive_mode(rooms, dimension, mundane)
	costs = calc_costs_recursively(mundane, recursive, 8 + 1)
	start = West
	end = East
	name = "T"
	get_cost(costs, name, start, end).map_ok(|c| c.to_str()) ?? crash "No result"
}

calc_costs_recursively : Dict(Str, Dict(Direction, Dict(Direction, U64))), Dict(Str, Dict(Direction, Dict(Direction, RecursiveLen))), U64 -> Dict(Str, Dict(Direction, Dict(Direction, U64)))
calc_costs_recursively = |mundane, recursive, count| {
	if (count == 0) return mundane
	new_mundane = recursive.fold(
		Dict.empty(),
		|state1, name, dict| {
			new_dict = dict.fold(
				Dict.empty(),
				|state2, d1, d1_dict| {
					new_d1_dict = d1_dict.fold(
						Dict.empty(),
						|state3, d2, steps| {
							new_costs = steps.fold(
								0,
								|acc, step| {
									match step {
										BorderCrossing => acc + 1
										Walking(n, from, to) => {
											acc + (get_cost(mundane, n, from, to) ?? crash "No costs found")
										}
									}
								},
							)
							state3.insert(d2, new_costs)
						},
					)
					state2.insert(d1, new_d1_dict)
				},
			)
			state1.insert(name, new_dict)
		},
	)
	calc_costs_recursively(new_mundane, recursive, count - 1)
}

# run : Dict(Str, Dict(Direction, Dict(Direction, RecursiveLen))), Dict(Str, Dict(Direction, Dict(Direction, U64))), Str, Direction, Direction, U64 -> U64
# run = |recursive, mundane, name, start, end, count| {
# 	if count == 0 {
# 		return get_cost(mundane, name, start, end) ?? crash "No costs here"
# 	}
# 	rec_len = get_cost(recursive, name, start, end) ?? crash "No costs here"
# 	rec_acc = rec_len.fold(
# 		Dict.empty(),
# 		|acc, step| {
# 			acc.update(
# 				step,
# 				|pv| {
# 					match pv {
# 						Err(Missing) => Ok(1.U64)
# 						Ok(n) => Ok(n + 1)
# 					}
# 				},
# 			)
# 		},
# 	)
# 	rec_acc.fold(
# 		0,
# 		|state, step, num| {
# 			match step {
# 				BorderCrossing => state + num
# 				Walking(n, d1, d2) => {
# 					state + num * run(recursive, mundane, n, d1, d2, count - 1)
# 				}
# 			}
# 		},
# 	)
# }

solve_part_2 : Str -> Str
solve_part_2 = |_input| {
	""
}

parse : Str -> (Dict(Str, Room), U64)
parse = |input| {
	input.trim().split_on("\n\n\n").fold((Dict.empty(), 0), |state, room| parse_room(state, room))
}

parse_room : (Dict(Str, Room), U64), Str -> (Dict(Str, Room), U64)
parse_room = |(rooms, _), s| {
	match s.split_on("\n\n") {
		[headline, rec_grid, mund_grid] => {
			name = headline.drop_prefix("Room \"").drop_suffix("\":")
			(recursive_mode, dim) = parse_grid(rec_grid)
			(mundane_mode, _) = parse_grid(mund_grid)
			(rooms.insert(name, { recursive_mode, mundane_mode }), dim)
		}
		_ => crash "Bad room input"
	}
}

parse_grid : Str -> (Grid, U64)
parse_grid = |s| {
	s.split_on("\n").fold_with_index(
		(Dict.empty(), 0),
		|state, line, y| {
			line.to_utf8().fold_with_index(
				state,
				|inner_state, char, x| {
					(inner_state.0.insert((x, y), Str.from_utf8([char]) ?? crash "Bad char"), x + 1)
				},
			)
		},
	)
}

Direction : [West, North, East, South]

calc_mundane_mode : Dict(Str, Room), U64 -> Dict(Str, Dict(Direction, Dict(Direction, U64)))
calc_mundane_mode = |rooms, dim| {
	rooms.fold(
		Dict.empty(),
		|state, name, room| {
			west = (0, dim // 2)
			north = (dim // 2, 0)
			east = (dim - 1, dim // 2)
			south = (dim // 2, dim - 1)
			directions = [
				(West, North, west, north),
				(West, East, west, east),
				(West, South, west, south),
				(North, East, north, east),
				(North, South, north, south),
				(South, East, south, east),
			]
			dict = directions.fold(
				Dict.empty(),
				|inner_state, (d1, d2, start, end)| {
					match search_path_mundane(room.mundane_mode, start, end) {
						Ok(path) => insert_dict_dict(insert_dict_dict(inner_state, d1, d2, path), d2, d1, path)
						Err(NoPath) => inner_state
					}
				},
			)
			state.insert(name, dict)
		},
	)
}

insert_dict_dict : Dict(k1, Dict(k2, v)), k1, k2, v -> Dict(k1, Dict(k2, v))
	where [
		k1.is_eq : k1, k1 -> Bool,
		k1.to_hash : k1, Hasher -> Hasher,
		k2.is_eq : k2, k2 -> Bool,
		k2.to_hash : k2, Hasher -> Hasher,
	]
insert_dict_dict = |d, k1, k2, v| {
	d.update(
		k1,
		|pv| {
			match pv {
				Err(Missing) => Ok(Dict.single(k2, v))
				Ok(inner_dict) => Ok(inner_dict.insert(k2, v))
			}
		},
	)
}

insert_dict_list : Dict(k, List(v)), k, List(v) -> Dict(k, List(v))
	where [
		k.is_eq : k, k -> Bool,
		k.to_hash : k, Hasher -> Hasher,
	]
insert_dict_list = |d, k, v| {
	d.update(
		k,
		|pv| {
			match pv {
				Err(Missing) => Ok(v)
				Ok(list) => Ok(list.concat(v))
			}
		},
	)
}

search_path_mundane : Grid, Position, Position -> Try(U64, [NoPath])
search_path_mundane = |grid, start, end| {
	search_path_mundane_helper(grid, Dict.single(0, [start]), [], end)
}

search_path_mundane_helper : Grid, Dict(U64, List(Position)), List(Position), Position -> Try(U64, [NoPath])
search_path_mundane_helper = |grid, queue, visited, end| {
	min = queue.keys().min().map_err(|_| NoPath)?
	list = queue.get(min) ?? crash "Impossible"
	if (list.contains(end)) return Ok(min)
	(new_queue, new_visited) = list.fold(
		(queue.remove(min), visited),
		|(q, v), pos| {
			neighbours = get_neighbours_mundane(grid, pos).drop_if(|n| visited.contains(n)) # TODO: muss hier s statt visited verwenden werden?
			(insert_dict_list(q, min + 1, neighbours), v.append(pos))
		},
	)
	search_path_mundane_helper(grid, new_queue, new_visited, end)
}

get_neighbours_mundane : Grid, Position -> List(Position)
get_neighbours_mundane = |grid, (x, y)| {
	west = if (x == 0) [] else [(x - 1, y)]
	north = if (y == 0) [] else [(x, y - 1)]
	east = [(x + 1, y)]
	south = [(x, y + 1)]
	west.concat(north).concat(east).concat(south).keep_if(
		|p| {
			match grid.get(p) {
				Err(KeyNotFound) => False
				Ok(char) => char == "."
			}
		},
	)
}

RecursiveLen : List(Step)

Step : [Walking(Str, Direction, Direction), BorderCrossing]

calc_recursive_mode : Dict(Str, Room), U64, Dict(Str, Dict(Direction, Dict(Direction, U64))) -> Dict(Str, Dict(Direction, Dict(Direction, RecursiveLen)))
calc_recursive_mode = |rooms, dim, mundane| {
	rooms.fold(
		Dict.empty(),
		|state, name, room| {
			west = (0, dim // 2)
			north = (dim // 2, 0)
			east = (dim - 1, dim // 2)
			south = (dim // 2, dim - 1)
			directions = [
				(West, North, west, north),
				(West, East, west, east),
				(West, South, west, south),
				(North, East, north, east),
				(North, South, north, south),
				(South, East, south, east),
			]
			dict = directions.fold(
				Dict.empty(),
				|inner_state, (d1, d2, start, end)| {
					match search_path_recursive(room.recursive_mode, mundane, (start, d1), (end, d2)) {
						Ok(path) => insert_dict_dict(insert_dict_dict(inner_state, d1, d2, path), d2, d1, path)
						Err(NoPath) => inner_state
					}
				},
			)
			state.insert(name, dict)
		},
	)
}

search_path_recursive : Grid, Dict(Str, Dict(Direction, Dict(Direction, U64))), (Position, Direction), (Position, Direction) -> Try(RecursiveLen, [NoPath])
search_path_recursive = |grid, mundane, start, end| {
	search_path_recursive_helper(grid, mundane, Dict.single(0, [(start.0, start.1, [])]), [], end)
}

search_path_recursive_helper : Grid, Dict(Str, Dict(Direction, Dict(Direction, U64))), Dict(U64, List((Position, Direction, RecursiveLen))), List((Position, Direction)), (Position, Direction) -> Try(RecursiveLen, [NoPath])
search_path_recursive_helper = |grid, mundane, queue, visited, end| {
	min = queue.keys().min().map_err(|_| NoPath)?
	list = queue.get(min) ?? crash "Impossible"
	list.find_first(|e| (e.0, e.1) == end).map_ok(|e| e.2).on_err(
		|_| {
			(new_queue, new_visited) = list.fold(
				(queue.remove(min), visited),
				|state, (pos, dir, len)| {
					neighbours = get_neighbours_recursive(grid, mundane, pos, dir, state.1)
					neighbours.fold(
						state,
						|(q, v), n| {
							(insert_dict_list(q, min + n.3, [(n.0, n.1, len.append(n.2))]), v.append((pos, dir)))
						},
					)
				},
			)
			search_path_recursive_helper(grid, mundane, new_queue, new_visited, end)
		},
	)
}

get_neighbours_recursive : Grid, Dict(Str, Dict(Direction, Dict(Direction, U64))), Position, Direction, List((Position, Direction)) -> List((Position, Direction, Step, U64))
get_neighbours_recursive = |grid, mundane, (x, y), dir, visited| {
	[West, North, East, South].fold(
		[],
		|state, goto| {
			match goto {
				West => {
					if dir == West {
						if (x == 0) return state
						return state.append(((x - 1, y), East, BorderCrossing, 1))
					}
					name = grid.get((x, y)) ?? crash "Position must exist"
					match get_cost(mundane, name, dir, West) {
						Err(KeyNotFound) => state
						Ok(cost) => state.append(((x, y), West, Walking(name, dir, West), cost))
					}
				}
				North => {
					if dir == North {
						if (y == 0) return state
						return state.append(((x, y - 1), South, BorderCrossing, 1))
					}
					name = grid.get((x, y)) ?? crash "Position must exist"
					match get_cost(mundane, name, dir, North) {
						Err(KeyNotFound) => state
						Ok(cost) => state.append(((x, y), North, Walking(name, dir, North), cost))
					}
				}
				East => {
					if dir == East {
						if (!grid.contains((x + 1, y))) return state
						return state.append(((x + 1, y), West, BorderCrossing, 1))
					}
					name = grid.get((x, y)) ?? crash "Position must exist"
					match get_cost(mundane, name, dir, East) {
						Err(KeyNotFound) => state
						Ok(cost) => state.append(((x, y), East, Walking(name, dir, East), cost))
					}
				}
				South => {
					if dir == South {
						if (!grid.contains((x, y + 1))) return state
						return state.append(((x, y + 1), North, BorderCrossing, 1))
					}
					name = grid.get((x, y)) ?? crash "Position must exist"
					match get_cost(mundane, name, dir, South) {
						Err(KeyNotFound) => state
						Ok(cost) => state.append(((x, y), South, Walking(name, dir, South), cost))
					}
				}
			}
		},
	).drop_if(|(p, d, _, _)| visited.contains((p, d)))
}

get_cost : Dict(Str, Dict(Direction, Dict(Direction, a))), Str, Direction, Direction -> Try(a, [KeyNotFound])
get_cost = |mundane, name, dir1, dir2| {
	level1 = mundane.get(name)?
	level2 = level1.get(dir1)?
	level2.get(dir2)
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
		\\Room "T":
		\\
		\\92tt9
		\\2929t
		\\TTt2T
		\\ttt29
		\\99t9t
		\\
		\\##.##
		\\##..#
		\\..#..
		\\#...#
		\\##.##
		\\
		\\
		\\Room "t":
		\\
		\\t9tt9
		\\9t2tt
		\\t9t9t
		\\tt22t
		\\9tt29
		\\
		\\##.##
		\\##..#
		\\..#..
		\\#..##
		\\##.##
		\\
		\\
		\\Room "9":
		\\
		\\92229
		\\ttt9t
		\\t2ttt
		\\t9t29
		\\9tt9t
		\\
		\\##.##
		\\###.#
		\\..#..
		\\#.###
		\\##.##
		\\
		\\
		\\Room "2":
		\\
		\\92299
		\\222t2
		\\222t2
		\\9t222
		\\29229
		\\
		\\##.##
		\\#..##
		\\..#..
		\\##..#
		\\##.##
	expected = "19472200"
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
