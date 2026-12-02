app [main!] {}

import "day02.input" as puzzle_input : Str

standard_list = "roygbv".to_utf8()

solve_part_1 : Str -> Str
solve_part_1 = |input| {
	walk(parse(input), 'r', 0).to_str()
}

walk : List(U8), U8, U64 -> U64
walk = |list, current, dist| {
	match list {
		[] => dist
		[elem, .. as rest] => {
			walk(rest, elem, distance(current, elem) + dist)
		}
	}
}

distance : U8, U8 -> U64
distance = |current, target| {
	x = standard_list.find_first_index(|e| e == current) ?? crash ("Uh oh")
	y = standard_list.find_first_index(|e| e == target) ?? crash ("Uh oh")
	if y > x {
		y - x
	} else {
		6 + y - x
	}
}

solve_part_2 : Str -> Str
solve_part_2 = |input| {
	sorted_input = parse(input).sort_by(|elem| "rvbgyo".to_utf8().find_first_index(|e| e == elem) ?? crash ("Uh oh"))
	walk(sorted_input, 'r', 0).to_str()
}

parse : Str -> List(U8)
parse = |input| {
	input.trim().to_utf8()
}

main! = |_args| {
	echo!("${solve_part_1(puzzle_input)}\n")
	echo!("${solve_part_2(puzzle_input)}\n")
	Ok({})
}

expect {
	example_input = "obbvb"
	expected = "16"
	got = solve_part_1(example_input)
	got == expected
}

expect {
	example_input = "roygbv"
	expected = "11"
	got = solve_part_1(example_input)
	got == expected
}

expect {
	example_input = "vbgyor"
	expected = "30"
	got = solve_part_1(example_input)
	got == expected
}

expect {
	example_input = "vvvvvv"
	expected = "35"
	got = solve_part_1(example_input)
	got == expected
}

expect {
	example_input = "vrvbvg"
	expected = "33"
	got = solve_part_2(example_input)
	got == expected
}

expect {
	example_input = "groovyyoyo"
	expected = "55"
	got = solve_part_2(example_input)
	got == expected
}

expect {
	example_input = "roygbvroygbvroygbv"
	expected = "103"
	got = solve_part_2(example_input)
	got == expected
}
