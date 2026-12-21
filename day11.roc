import "day11.input" as puzzle_input : Str

solve_part_1 : Str -> Str
solve_part_1 = |input| {
	statements = parse(input)
	calc(statements, 2026).to_str()
}

solve_part_2 : Str -> Str
solve_part_2 = |input| {
	statements = parse(input)
	ranges = calc_reverse(statements.rev(), [{ start: 2026, add_to_end: 0 }])
	ranges.map(|range| range.add_to_end + 1).sum().to_str()
}

Statement : { left : Operand, operator : ArithmeticOperator, right : Operand, condition : [None, Condition(Condition)] }

Operand : [Const(I64), Acc]

ArithmeticOperator : [Plus, Minus]

Condition : { operator : ComparisonOperator, value : I64 }

ComparisonOperator : [LT, GT]

parse : Str -> List(Statement)
parse = |input| {
	input.trim().split_on("\n").fold(
		[],
		|state, line| {
			match line.drop_prefix("acc = ").split_on(" ") {
				[l, arith_op, r, .. as rest] => {
					left = match l {
						"acc" => Acc
						_ => Const(I64.from_str(l) ?? crash "Bad input")
					}
					operator = match arith_op {
						"+" => Plus
						"-" => Minus
						_ => crash "Bad input"
					}
					right = match r {
						"acc" => Acc
						_ => Const(I64.from_str(r) ?? crash "Bad input")
					}
					condition = match rest {
						[] => None
						[_, _, str_comp_op, str_value] => {
							comp_op = match str_comp_op {
								"<" => LT
								">" => GT
								_ => crash "Bad input"
							}
							value = I64.from_str(str_value) ?? crash "Bad input"
							Condition({ operator: comp_op, value })
						}
						_ => crash "Bad input"
					}
					state.append({ left, operator, right, condition })
				}
				_ => crash "Bad input"
			}
		},
	)
}

calc : List(Statement), I64 -> I64
calc = |statements, acc| {
	match statements {
		[statement, .. as rest] => {
			calc(rest, calc_stmt(statement, acc))
		}
		[] => acc
	}
}

calc_stmt : Statement, I64 -> I64
calc_stmt = |stmt, acc| {
	match stmt.condition {
		Condition(cond) => {
			match cond.operator {
				LT => if (acc >= cond.value) return acc else {}
				GT => if (acc <= cond.value) return acc else {}
			}
		}
		None => {}
	}
	left = match stmt.left {
		Acc => acc
		Const(v) => v
	}
	right = match stmt.right {
		Acc => acc
		Const(v) => v
	}
	match stmt.operator {
		Plus => left + right
		Minus => left - right
	}
}

ValueRange : { start : I64, add_to_end : I64 }

calc_reverse : List(Statement), List(ValueRange) -> List(ValueRange)
calc_reverse = |statements, ranges| {
	match statements {
		[statement, .. as rest] => {
			new_ranges = calc_reverse_stmt(statement, ranges)
			calc_reverse(rest, new_ranges)
		}
		[] => ranges
	}
}

calc_reverse_stmt : Statement, List(ValueRange) -> List(ValueRange)
calc_reverse_stmt = |stmt, ranges| {
	ranges.fold(
		[],
		|state, range| {
			match stmt.condition {
				None => state.append(calc_range(stmt, range))

				Condition(cond) => {
					# Check if we have to add the current range (or a part of it)
					new_state = match cond.operator {
						LT => {
							if (range.start >= cond.value) state.append(range)
							else if (range.start + range.add_to_end < cond.value) state
							else state.append({ start: cond.value, add_to_end: range.start + range.add_to_end - cond.value })
						}
						GT => {
							if (range.start + range.add_to_end <= cond.value) state.append(range)
							else if (range.start > cond.value) state
							else state.append({ start: range.start, add_to_end: cond.value - range.start })
						}
					}
					new_range = calc_range(stmt, range)
					# Check the new range and add it or part of it (or not)
					match cond.operator {
						LT => {
							if (new_range.start + new_range.add_to_end < cond.value) new_state.append(new_range)
							else if (new_range.start >= cond.value) new_state
							else new_state.append({ start: new_range.start, add_to_end: cond.value - new_range.start - 1 })
						}
						GT => {
							if (new_range.start > cond.value) new_state.append(new_range)
							else if (new_range.start + new_range.add_to_end <= cond.value) new_state
							else new_state.append({ start: cond.value + 1, add_to_end: new_range.start + new_range.add_to_end - cond.value - 1 })
						}
					}
				}
			}
		},
	)
		|> sort_and_merge
}

calc_range : Statement, ValueRange -> ValueRange
calc_range = |stmt, range| {
	match (stmt.left, stmt.right) {
		(Acc, Const(v)) => match stmt.operator {
			Plus => { ..range, start: range.start - v }
			Minus => { ..range, start: v + range.start }
		}
		(Const(v), Acc) => match stmt.operator {
			Plus => { ..range, start: range.start - v }
			Minus => { ..range, start: v - (range.start + range.add_to_end) }
		}
		_ => crash "Bad statement"
	}
}

sort_and_merge : List(ValueRange) -> List(ValueRange)
sort_and_merge = |ranges| {
	match ranges.sort_by(|r| r.start) {
		[] => []
		[one, .. as rest] => {
			result = rest.fold(
				([], one),
				|(done, current), range| {
					match merge_single_ranges(current, range) {
						Ok(new) => (done, new)
						Err(NoMerge) => (done.append(current), range)
					}
				},
			)
			result.0.append(result.1)
		}
	}
}

merge_single_ranges : ValueRange, ValueRange -> Try(ValueRange, [NoMerge])
merge_single_ranges = |a, b| {
	a_end = a.start + a.add_to_end
	b_end = b.start + b.add_to_end
	if (a_end + 1 >= b.start and a.start <= b.start) return Ok({ start: a.start, add_to_end: I64.max(a_end, b_end) - a.start })
	if (b_end + 1 >= a.start and b.start <= a.start) return Ok({ start: b.start, add_to_end: I64.max(a_end, b_end) - b.start })
	Err(NoMerge)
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
		\\acc = acc + 48 if acc < 460
		\\acc = 1538 - acc
		\\acc = 2109 - acc if acc > 1055
		\\acc = acc + 513
		\\acc = acc + -8 if acc > 1554
		\\acc = 3937 - acc
		\\acc = 4773 - acc if acc > 2385
		\\acc = acc + 1 if acc > 2380
		\\acc = 4765 - acc if acc < 2382
		\\acc = acc + -1 if acc < 2384
		\\acc = 4769 - acc if acc < 2385
		\\acc = acc + -359
	expected = "3545"
	got = solve_part_1(example_input)
	got == expected
}

expect {
	example_input =
		\\acc = acc + 48 if acc < 460
		\\acc = 1538 - acc
		\\acc = 2109 - acc if acc > 1055
		\\acc = acc + 513
		\\acc = acc + -8 if acc > 1554
		\\acc = 3937 - acc
		\\acc = 4773 - acc if acc > 2385
		\\acc = acc + 1 if acc > 2380
		\\acc = 4765 - acc if acc < 2382
		\\acc = acc + -1 if acc < 2384
		\\acc = 4769 - acc if acc < 2385
		\\acc = acc + -359
	expected = "40"
	got = solve_part_2(example_input)
	got == expected
}
