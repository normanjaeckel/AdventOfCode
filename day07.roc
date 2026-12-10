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

Equation : { el : Dict(Location, Dec), sum : Dec }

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
				equ_x.append({ el: el, sum: x }),
				equ_y.append({ el: el, sum: y }),
			)
		}

		"${a} is between ${b} and ${c}" => {
			el = Dict.from_list([(a, -2), (b, 1), (c, 1)])
			(
				equ_x.append({ el: el, sum: 0 }),
				equ_y.append({ el: el, sum: 0 }),
			)
		}

		"${loc} is ${a},${b} from ${ref}" => {
			x = Dec.from_str(a) ?? crash "Bad line at x"
			y = Dec.from_str(b) ?? crash "Bad line at y"
			el = Dict.from_list([(loc, 1), (ref, -1)])
			(
				equ_x.append({ el: el, sum: x }),
				equ_y.append({ el: el, sum: y }),
			)
		}

		_ => crash "Bad line at all"
	}
}

find : List(Equation), Location -> Dec
find = |equs, target| {
	(next, m) = equs.fold_until(
		([], Err(NotFound)),
		|(state, _), equ| {
			if (equ.el.is_empty()) crash "Empty equation"
			if equ.el.len() == 1 {
				match equ.el.get(target) {
					Ok(f) => Break(([], Ok(equ.sum / f)))
					Err(KeyNotFound) => Continue((state.append(equ), Err(NotFound)))
				}
			} else {
				match equs.find_first(
					|e| {
						e != equ and e.el.keys().all(|i| equ.el.keys().contains(i))
					},
				) {
					Ok(e) => {
						dbg (equ, e)
						new_equ = get_new_equ(equ, e)
						Continue((state.append(new_equ), Err(NotFound)))
					}
					Err(NotFound) => Continue((state.append(equ), Err(NotFound)))
				}
			}
		},

	)
	_ = match m {
		Ok(r) => return r
		Err(NotFound) => 0
	}
	find(next, target)
}

get_new_equ : Equation, Equation -> Equation
get_new_equ = |equ1, equ2| {
	param = equ2.el.keys().first() ?? crash "Impossible"
	fac1 = equ1.el.get(param) ?? crash "Impossible"
	fac2 = equ2.el.get(param) ?? crash "Impossible"
	fac = -fac1 / fac2
	new_el = equ1.el.fold(
		Dict.empty(),
		|state, l, e1| {
			e2 = equ2.el.get(l) ?? 0
			result = e1 + e2 * fac
			if (result != 0) return state.insert(l, result)
			state
		},
	)
	{ el: new_el, sum: equ1.sum + equ2.sum * fac }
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
