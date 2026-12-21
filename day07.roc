import "day07.input" as puzzle_input : Str

solve_part_1 : Str -> Str
solve_part_1 = |input| {
	instructions = parse(input)
	target = "SHOVEL"
	x = find(instructions.0, target)
	y = find(instructions.1, target)
	"${x.to_str().drop_suffix(".0")},${y.to_str().drop_suffix(".0")}"
}

solve_part_2 : Str -> Str
solve_part_2 = |input| {
	instructions = parse(input)
	target = "X"
	x = find(instructions.0, target)
	y = find(instructions.1, target)
	"${x.to_str().drop_suffix(".0")},${y.to_str().drop_suffix(".0")}"
}

Location : Str

Equation : { elems : Dict(Location, Dec), sum : Dec }

parse : Str -> (List(Equation), List(Equation))
parse = |input| {
	input.trim().split_on("\n").fold(
		([], []),
		|state, line| {
			parse_line(state, line)
		},
	)
}

parse_line : (List(Equation), List(Equation)), Str -> (List(Equation), List(Equation))
parse_line = |(equ_x, equ_y), line| {
	match line {
		"${loc} is at ${a},${b}" => {
			x = Dec.from_str(a) ?? crash "Bad line at x"
			y = Dec.from_str(b) ?? crash "Bad line at y"
			el = Dict.single(loc, 1)
			(
				equ_x.append({ elems: el, sum: x }),
				equ_y.append({ elems: el, sum: y }),
			)
		}

		"${a} is between ${b} and ${c}" => {
			el = Dict.from_list([(a, -2), (b, 1), (c, 1)])
			(
				equ_x.append({ elems: el, sum: 0 }),
				equ_y.append({ elems: el, sum: 0 }),
			)
		}

		"${loc} is ${a},${b} from ${ref}" => {
			x = Dec.from_str(a) ?? crash "Bad line at x"
			y = Dec.from_str(b) ?? crash "Bad line at y"
			el = Dict.from_list([(loc, 1), (ref, -1)])
			(
				equ_x.append({ elems: el, sum: x }),
				equ_y.append({ elems: el, sum: y }),
			)
		}

		_ => crash "Bad line at all"
	}
}

find : List(Equation), Location -> Dec
find = |equs, target| {
	_ = match equs.find_first(
		|e| {
			if (e.elems.len() != 1) return False
			e.elems.get(target).is_ok()
		},
	) {
		Ok(e) => return e.sum / (e.elems.get(target) ?? crash "Impossible")
		Err(NotFound) => {}
	}
	index = equs.find_first_index(|e| !e.elems.contains(target)) ?? crash "Target not found in equations"
	new_equs = reduce_equations(equs.drop_at(index), equs.get(index) ?? crash "Impossible")
	find(new_equs, target)
}

expect {
	e = [{ elems: Dict.from_list([("FOO", 7), ("BAR", 2)]), sum: 42 }, { elems: Dict.from_list([("BAR", 1)]), sum: -14 }]
	got = find(e, "FOO")
	got == 10
}

reduce_equations : List(Equation), Equation -> List(Equation)
reduce_equations = |equs, e| {
	(e_first_name, e_first_val) = e.elems.to_list().first() ?? crash "Equation without elements"
	equs.fold(
		[],
		|state, current| {
			match current.elems.get(e_first_name) {
				Err(KeyNotFound) => state.append(current)
				Ok(cur_val) => {
					elim_factor = -1 * cur_val / e_first_val
					s1 = Set.from_list(current.elems.keys())
					s2 = Set.from_list(e.elems.keys())
					new_elems = s1.union(s2).fold(
						Dict.empty(),
						|new_elems_state, name| {
							c_v = current.elems.get(name) ?? 0
							e_v = e.elems.get(name) ?? 0
							new_v = e_v * elim_factor + c_v
							if (new_v == 0) return new_elems_state
							new_elems_state.insert(name, new_v)
						},
					)
					new_sum = e.sum * elim_factor + current.sum
					state.append({ elems: new_elems, sum: new_sum })
				}
			}
		},
	)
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
