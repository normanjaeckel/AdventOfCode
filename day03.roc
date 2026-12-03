import "day03.input" as puzzle_input : Str

Tree : (U64, U64)
Forest : List(Tree)

solve_part_1 : Str -> Str
solve_part_1 = |input| {
	walk(parse(input), 0).to_str()
}

walk : Forest, U64 -> U64
walk = |forest, count| {
	match forest {
		[] => count
		[tree, .. as rest] => {
			walk(rest, count + check_tree(rest, tree))
		}
	}
}

check_tree : Forest, Tree -> U64
check_tree = |forest, (x, y)| {
	forest.fold_until(
		0,
		|state, (x2, y2)| {
			if y2 == y {
				len = x2 - x
				tree3 = (x2, y + len)
				tree4 = (x, y + len)
				if forest.contains(tree3) and forest.contains(tree4) {
					Continue(state + 1)
				} else {
					Continue(state)
				}
			} else {
				Break(state)
			}
		},
	)
}

solve_part_2 : Str -> Str
solve_part_2 = |input| {
	walk2(parse(input), 0).to_str()
}

walk2 : Forest, U64 -> U64
walk2 = |forest, count| {
	match forest {
		[] => count
		[tree, .. as rest] => {
			walk2(rest, count + check_tree_2(rest, tree))
		}
	}
}

check_tree_2 : Forest, Tree -> U64
check_tree_2 = |forest, (x, y)| {
	forest.fold(
		0,
		|state, (x2, y2)| {
			if x2 > x {
				len_x = x2 - x
				len_y = y2 - y
				if x2 >= len_y and x >= len_y {
					tree3 = (x2 - len_y, y2 + len_x)
					tree4 = (x - len_y, y + len_x)
					if forest.contains(tree3) and forest.contains(tree4) {
						return state + 1
					}
				}
			}
			state
		},
	)
}

parse : Str -> Forest
parse = |input| {
	input.trim().split_on("\n").fold_with_index(
		[],
		|forest, line, y| {
			forest.concat(
				line.to_utf8().fold_with_index(
					[],
					|tree_line, point, x| {
						if point == '#' {
							tree_line.append((x, y))
						} else {
							tree_line
						}
					},
				),
			)
		},
	)
}

main! = |_args| {
	echo!("${solve_part_1(puzzle_input)}\n")
	echo!("${solve_part_2(puzzle_input)}\n")
	Ok({})
}

expect {
	example_input =
		\\#.#.#
		\\.....
		\\#.#.#
		\\.....
		\\#.#.#
	expected = "5"
	got = solve_part_1(example_input)
	got == expected
}

expect {
	example_input =
		\\#####
		\\#####
		\\#####
		\\#####
		\\#####
	expected = "30"
	got = solve_part_1(example_input)
	got == expected
}

expect {
	example_input =
		\\#######
		\\#######
		\\#######
		\\#######
		\\#######
		\\#######
		\\#######
	expected = "196"
	got = solve_part_2(example_input)
	got == expected
}
