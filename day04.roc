import "day04.input" as puzzle_input : Str

Color : [Red, Orange, Yellow, Green, Blue, Violet, Illegible]

solve_part_1 : Str -> Str
solve_part_1 = |input| {
	parse_part_1(input).fold(0, |sum, barcode| sum + walk(barcode, [])).to_str()
}

walk : List(Color), List(Color) -> U64
walk = |barcode_rest, pattern| {
	match barcode_rest {
		[] => crash "Uh oh"
		[color, .. as new_rest] => {
			new_pattern = pattern.append(color)
			if check_pattern(new_pattern, new_rest).is_ok() {
				new_pattern.len()
			} else {
				walk(new_rest, new_pattern)
			}
		}
	}
}

check_pattern : List(Color), List(Color) -> Try(List(Color), [NotFound])
check_pattern = |pattern, barcode_rest| {
	barcode_rest.fold_with_index_until(
		Ok(pattern),
		|state, color, index| {
			match state {
				Ok(inner_pattern) => {
					wrapped_index = index % inner_pattern.len()
					point = inner_pattern.get(wrapped_index) ?? crash "Uh, oh"
					if color == Illegible or color == point {
						return Continue(Ok(inner_pattern))
					}
					if point == Illegible {
						changed_pattern = inner_pattern.set(wrapped_index, color) ?? crash "Uh, oh"
						return Continue(Ok(changed_pattern))
					}
					Break(Err(NotFound))
				}
				Err(NotFound) => crash "Uh, oh"
			}
		},
	)
}

expect check_pattern([Red, Green], [Red, Green, Red]).is_ok()
expect check_pattern([Red], [Red, Green, Red]).is_err()
expect check_pattern([Red], [Red]).is_ok()
expect check_pattern([Red], [Red, Green, Violet]).is_err()
expect check_pattern([Red, Violet], [Red, Green, Violet]).is_err()
expect check_pattern([Red, Green, Violet], [Red, Green, Violet]).is_ok()
expect check_pattern([Red, Green], [Red, Green, Illegible]).is_ok()
expect check_pattern([Green], [Illegible, Green, Illegible]).is_ok()
expect check_pattern([Green, Red], [Illegible, Green, Illegible]).is_err()

expect walk(parse_part_2("rgbrgbrgbr"), []) == 3
expect walk(parse_part_2("?rv"), []) == 2
expect walk(parse_part_2("o??v???y"), []) == 5
expect walk(parse_part_2("??bg?v??"), []) == 4
expect walk(parse_part_2("??b?????"), []) == 1
expect walk(parse_part_2("???"), []) == 1

solve_part_2 : Str -> Str
solve_part_2 = |input| {
	barcode = parse_part_2(input)
	walk(barcode, []).to_str()
}

parse_part_1 : Str -> List(List(Color))
parse_part_1 = |input| {
	input.trim().split_on("\n").map(|line| line.to_utf8().map(char_to_color))
}

parse_part_2 : Str -> List(Color)
parse_part_2 = |input| {
	input.trim().split_on("\n").map(|line| line.to_utf8().map(char_to_color)).join()
}

char_to_color : U8 -> Color
char_to_color = |char| {
	match char {
		'r' => Red
		'o' => Orange
		'y' => Yellow
		'g' => Green
		'b' => Blue
		'v' => Violet
		'?' => Illegible
		_ => crash "Uh, oh"
	}
}

main! = |args| {
	puzzle = if args.contains("__never_ever__") {
		"rrr"
	} else {
		puzzle_input
	}
	echo!("${solve_part_1(puzzle)}\n")
	echo!("${solve_part_2(puzzle)}\n")
	Ok({})
}

expect {
	example_input =
		\\rgbrgbrgbr
		\\?rv
		\\o??v???y
		\\??bg?v??
		\\??b?????
		\\???
	expected = "16"
	got = solve_part_1(example_input)
	got == expected
}

expect {
	example_input =
		\\rro??
		\\?g
		\\?g???
		\\??r?????
		\\??g?
		\\??
		\\yy?v?o
		\\???v
		\\b?g??
		\\?y??v?or
		\\????r?o
		\\??
		\\?????
		\\?r??v?r
	expected = "16"
	got = solve_part_2(example_input)
	got == expected
}
