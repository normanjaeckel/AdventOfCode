import "day07.input" as puzzle_input : Str

solve_part_1 : Str -> Str
solve_part_1 = |input| {
	instructions = parse(input)
	(x, y) = find_location(instructions, "SHOVEL", []) ?? crash "No shovel found"
	"${x.to_str()},${y.to_str()}"
}

find_location : Dict(Location, List(Instruction)), Location, List(Location) -> Try((I64, I64), [NotFound])
find_location = |instructions, target, visited| {
	if (visited.contains(target)) return Err(NotFound)

	value = (instructions.get(target) ?? return Err(NotFound)).sort_by(
		|v| {
			match v {
				At(_, _) => 0
				From(_, _, _) => 1
				Alias(_) => 2
				Between(_, _) => 3
				DoubleWay(_, _) => 4
			}
		},
	)
	value.fold_until(
		Err(NotFound),
		|_, instr| {
			match instr {
				At(x, y) => Break(Ok((x, y)))

				From(loc, x, y) => {
					match find_location(instructions, loc, visited.append(target)).map_ok(|(dx, dy)| (x + dx, y + dy)) {
						Ok(v) => Break(Ok(v))
						Err(NotFound) => Continue(Err(NotFound))
					}
				}

				Between(loc1, loc2) => {
					m1 = find_location(instructions, loc1, visited.append(target))
					m2 = find_location(instructions, loc2, visited.append(target))
					match (m1, m2) {
						(Ok((x1, y1)), Ok((x2, y2))) => Break(Ok((betw(x1, x2), betw(y1, y2))))
						_ => Continue(Err(NotFound))
					}
				}

				DoubleWay(loc1, loc2) => {
					m1 = find_location(instructions, loc1, visited.append(target))
					m2 = find_location(instructions, loc2, visited.append(target))
					match (m1, m2) {
						(Ok((x1, y1)), Ok((x2, y2))) => Break(Ok((double_way(x1, x2), double_way(y1, y2))))
						_ => Continue(Err(NotFound))
					}
				}

				Alias(loc) => {
					match find_location(instructions, loc, visited.append(target)) {
						Ok(v) => Break(Ok(v))
						Err(NotFound) => Continue(Err(NotFound))
					}
				}
			}
		},
	)
}

betw : I64, I64 -> I64
betw = |a, b| {
	d = I64.abs_diff(a, b).to_i64_try() ?? crash "Out of range (integer overflow)"
	if a > b {
		d // 2 + b
	} else {
		d // 2 + a
	}
}

expect betw(3, 5) == 4
expect betw(5, 3) == 4
expect betw(500, 0) == 250

double_way : I64, I64 -> I64
double_way = |a, b| {
	d = I64.abs_diff(a, b).to_i64_try() ?? crash "Out of range (integer overflow)"
	if a > b {
		b - d
	} else {
		b + d
	}
}

expect double_way(3, 5) == 7
expect double_way(5, 3) == 1
expect double_way(500, 400) == 300

solve_part_2 : Str -> Str
solve_part_2 = |input| {
	instructions = parse(input)
	instructions_with_aliases = find_aliases(instructions).fold(
		instructions,
		|state, aliases| {
			match aliases {
				[first, second] => {
					state.update(
						first,
						|pv| {
							match pv {
								Err(Missing) => Ok([Alias(second)])
								Ok(v) => Ok(v.append(Alias(second)))
							}
						},
					).update(
						second,
						|pv| {
							match pv {
								Err(Missing) => Ok([Alias(first)])
								Ok(v) => Ok(v.append(Alias(first)))
							}
						},
					)
				}
				_ => crash "More than two aliases at once"
			}
		},
	)
	target = "X"
	(x, y) = find_location(instructions_with_aliases, target, []) ?? crash "No X found"
	"${x.to_str()},${y.to_str()}"
}

find_aliases : Dict(Location, List(Instruction)) -> List(List(Location))
find_aliases = |instructions| {
	instructions.fold(
		Dict.empty(),
		|state, k, v| {
			v.fold(
				state,
				|inner_state, i| {
					match i {
						Between(a, b) => {
							sss = [a, b].sort_by(
								|y| {
									y.to_utf8().map(|ggg| U8.to_u64(ggg)).sum()
								},
							)
							foo = Str.join_with(sss, "")
							inner_state.update(
								foo,
								|pv| {
									match pv {
										Err(Missing) => Ok([k])
										Ok(j) => Ok(j.append(k))
									}
								},
							)
						}
						_ => inner_state
					}
				},
			)
		},
	).drop_if(
		|(_k, v)| {
			v.len() < 2
		},
	).values()
}

Location : Str

Instruction : [At(I64, I64), From(Location, I64, I64), Between(Location, Location), DoubleWay(Location, Location), Alias(Location)]

parse : Str -> Dict(Location, List(Instruction))
parse = |input| {
	list = input.trim().split_on("\n").map(|line| parse_line(line))
	list.fold(
		Dict.empty(),
		|state, value| {
			value.fold(
				state,
				|inner_state, (loc, instr)| {
					inner_state.update(
						loc,
						|possible_value| {
							match possible_value {
								Err(Missing) => Ok([instr])
								Ok(v) => Ok(v.append(instr))
							}
						},
					)
				},
			)
		},
	)
}

parse_line : Str -> List((Location, Instruction))
parse_line = |line| {
	match line {
		"${loc} is at ${a},${b}" => {
			x = I64.from_str(a) ?? crash "Bad line at x"
			y = I64.from_str(b) ?? crash "Bad line at y"
			[(loc, At(x, y))]
		}

		"${loc} is between ${a} and ${b}" => {
			[(loc, Between(a, b)), (a, DoubleWay(b, loc)), (b, DoubleWay(a, loc))]
		}

		"${loc} is ${a},${b} from ${ref}" => {
			x = I64.from_str(a) ?? crash "Bad line at x"
			y = I64.from_str(b) ?? crash "Bad line at y"
			[(loc, From(ref, x, y)), (ref, From(loc, -1 * x, -1 * y))]
		}

		_ => crash "Bad line at all"
	}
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
		\\A is at 10606,13707
		\\B is +17,-161 from A
		\\C is -91,+60 from D
		\\E is at 10379,13888
		\\G is +0,-0 from H
		\\SHOVEL is between F and C
		\\F is at 9960,13817
		\\D is between E and B
	expected = "10185,13797"
	got = solve_part_1(example_input)
	got == expected
}
