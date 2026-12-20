import "day11.input" as puzzle_input : Str

solve_part_1 : Str -> Str
solve_part_1 = |input| {
	statements = parse(input)
	calc(statements, 2026).to_str()
}

solve_part_2 : Str -> Str
solve_part_2 = |input| {
	statements = parse(input)
	calc_reverse(statements.rev(), [2026]).len().to_str()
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

calc_reverse : List(Statement), List(I64) -> List(I64)
calc_reverse = |statements, values| {
	match statements {
		[statement, .. as rest] => {
			calc_reverse(rest, calc_reverse_stmt(statement, values))
		}
		[] => values
	}
}

calc_reverse_stmt : Statement, List(I64) -> List(I64)
calc_reverse_stmt = |stmt, values| {
	values.fold(
		[],
		|state, val| {
			new_val = match (stmt.left, stmt.right) {
				(Acc, Const(v)) => match stmt.operator {
					Plus => val - v
					Minus => v + val
				}
				(Const(v), Acc) => match stmt.operator {
					Plus => val - v
					Minus => v - val
				}
				_ => crash "Bad statement"
			}
			match stmt.condition {
				None => state.append(new_val)
				Condition(cond) => {
					match cond.operator {
						LT => {
							new_state = if (new_val < cond.value) state.append(new_val) else state
							if (val >= cond.value) new_state.append(val) else new_state
						}
						GT => {
							new_state = if (new_val > cond.value) state.append(new_val) else state
							if (val <= cond.value) new_state.append(val) else new_state
						}
					}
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
