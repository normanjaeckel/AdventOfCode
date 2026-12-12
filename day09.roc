import "day09.input" as puzzle_input : Str

Tile : [Obstruction, Damaged, Vertical, Horizontal, CornerBR, CornerBL, CornerAR, CornerAL]

Tile2 : [Obstruction, Vertical, Horizontal, CornerBR, CornerBL, CornerAR, CornerAL]

Mainboard : Dict((U64, U64), Tile)

Mainboard2 : Dict((U64, U64), List(Tile2))

solve_part_1 : Str -> Str
solve_part_1 = |input| {
	board = parse(input)
	print(find(board)).to_str()
}

solve_part_2 : Str -> Str
solve_part_2 = |input| {
	board = mainboard_convert(find(parse(input)))
	print(mainboard_convert_back(find_again(board))).to_str()
}

mainboard_convert : Mainboard -> Mainboard2
mainboard_convert = |board| {
	board.map(
		|_, tile| {
			match tile {
				Damaged => [Vertical, Horizontal, CornerBR, CornerBL, CornerAR, CornerAL]
				Obstruction => [Obstruction]
				Vertical => [Vertical]
				Horizontal => [Horizontal]
				CornerBR => [CornerBR]
				CornerBL => [CornerBL]
				CornerAR => [CornerAR]
				CornerAL => [CornerAL]
			}
		},
	)
}

mainboard_convert_back : Mainboard2 -> Mainboard
mainboard_convert_back = |board| {
	board.map(
		|pos, tiles| {
			match tiles {
				[tile] => {
					match tile {
						Obstruction => Obstruction
						Vertical => Vertical
						Horizontal => Horizontal
						CornerBR => CornerBR
						CornerBL => CornerBL
						CornerAR => CornerAR
						CornerAL => CornerAL
					}
				}
				_ => crash "Bad mainbord (type 2) at ${Str.inspect(pos)} with ${Str.inspect(tiles)}."
			}
		},
	)
}

parse : Str -> Mainboard
parse = |input| {
	input.trim().split_on("\n").fold_with_index(
		Dict.empty(),
		|state, line, y| {
			line.to_utf8().fold_with_index(
				state,
				|inner_state, char, x| {
					tile = match char {
						'#' => Obstruction
						'.' => Damaged
						'|' => Vertical
						'-' => Horizontal
						'F' => CornerBR
						'7' => CornerBL
						'L' => CornerAR
						'J' => CornerAL
						_ => crash "Bad input"
					}
					inner_state.insert((x, y), tile)
				},
			)
		},
	)
}

print : Mainboard -> U64
print = |board| {
	board.fold(
		0,
		|state, (x, y), tile| {
			state + (print_time(tile) * (1 + y + 1000 * x))
		},
	)
}

print_time : Tile -> U64
print_time = |tile| {
	match tile {
		Obstruction | Damaged => 0
		Vertical => 2
		Horizontal => 3
		CornerBR => 5
		CornerBL => 7
		CornerAR => 11
		CornerAL => 13
	}
}

expect {
	input =
		\\F-7
		\\|#|
		\\L-J
	expected = 50104
	got = parse(input) |> print
	expected == got
}

find : Mainboard -> Mainboard
find = |board| {
	r = board.fold(
		[],
		|state, pos, tile| {
			if (tile != Damaged) return state
			match check_tile(board, pos) {
				Ok(new_tile) => state.append((pos, new_tile))
				Err(Undefined) => state
			}
		},
	)
	if (r.len() == 0) return board
	new_board = r.fold(board, |state, (pos, tile)| state.insert(pos, tile))
	find(new_board)
}

check_tile : Mainboard, (U64, U64) -> Try(Tile, [Undefined])
check_tile = |board, (x, y)| {
	a = if (y > 0) board.get((x, y - 1)) ?? Obstruction else Obstruction
	r = board.get((x + 1, y)) ?? Obstruction
	b = board.get((x, y + 1)) ?? Obstruction
	l = if (x > 0) board.get((x - 1, y)) ?? Obstruction else Obstruction
	a_connect = [CornerBL, CornerBR, Vertical].contains(a)
	r_connect = [CornerBL, CornerAL, Horizontal].contains(r)
	b_connect = [CornerAL, CornerAR, Vertical].contains(b)
	l_connect = [CornerBR, CornerAR, Horizontal].contains(l)
	_ = match (a_connect, r_connect, b_connect, l_connect) {
		(True, True, False, False) => return Ok(CornerAR)
		(True, False, True, False) => return Ok(Vertical)
		(True, False, False, True) => return Ok(CornerAL)
		(False, True, True, False) => return Ok(CornerBR)
		(False, True, False, True) => return Ok(Horizontal)
		(False, False, True, True) => return Ok(CornerBL)
		_ => {}
	}
	a_possible = [CornerBL, CornerBR, Vertical, Damaged].contains(a)
	r_possible = [CornerBL, CornerAL, Horizontal, Damaged].contains(r)
	b_possible = [CornerAL, CornerAR, Vertical, Damaged].contains(b)
	l_possible = [CornerBR, CornerAR, Horizontal, Damaged].contains(l)
	match (a_possible, r_possible, b_possible, l_possible) {
		(True, True, False, False) => Ok(CornerAR)
		(True, False, True, False) => Ok(Vertical)
		(True, False, False, True) => Ok(CornerAL)
		(False, True, True, False) => Ok(CornerBR)
		(False, True, False, True) => Ok(Horizontal)
		(False, False, True, True) => Ok(CornerBL)
		_ => Err(Undefined)
	}
}

Direction : [FromBottom, FromLeft, FromAbove, FromRight]

find_again : Mainboard2 -> Mainboard2
find_again = |board| {
	r = board.fold(
		[],
		|state, pos, tiles| {
			if (tiles.len() == 1) return state
			candidates = tiles.fold(
				[],
				|inner_state, tile| {
					(res1, res2, ok3, ok4) = match tile {
						Obstruction => crash "Impossible"
						Vertical => (
							check_loop(board, pos, FromBottom, pos),
							check_loop(board, pos, FromAbove, pos),
							check_blocking(board, FromLeft, pos),
							check_blocking(board, FromRight, pos),
						)
						Horizontal => (
							check_loop(board, pos, FromLeft, pos),
							check_loop(board, pos, FromRight, pos),
							check_blocking(board, FromBottom, pos),
							check_blocking(board, FromAbove, pos),
						)
						CornerBR => (
							check_loop(board, pos, FromAbove, pos),
							check_loop(board, pos, FromLeft, pos),
							check_blocking(board, FromBottom, pos),
							check_blocking(board, FromRight, pos),
						)
						CornerBL => (
							check_loop(board, pos, FromAbove, pos),
							check_loop(board, pos, FromRight, pos),
							check_blocking(board, FromBottom, pos),
							check_blocking(board, FromLeft, pos),
						)
						CornerAR => (
							check_loop(board, pos, FromBottom, pos),
							check_loop(board, pos, FromLeft, pos),
							check_blocking(board, FromAbove, pos),
							check_blocking(board, FromRight, pos),
						)
						CornerAL => (
							check_loop(board, pos, FromBottom, pos),
							check_loop(board, pos, FromRight, pos),
							check_blocking(board, FromAbove, pos),
							check_blocking(board, FromLeft, pos),
						)
					}

					if res1.is_ok() and res2.is_ok() and ok3 and ok4 {
						ok_loop = Try.map2(res1, res2, |v1, v2| v1 != v2) ?? False
						inner_state.append((tile, ok_loop))
					} else {
						inner_state
					}
				},
			)

			no_loop = candidates.keep_if(|(_, ok_loop)| ok_loop).map(|(t, _)| t)
			new_tiles = if (no_loop.len() > 0) no_loop else candidates.map(|(t, _)| t)

			if (new_tiles != tiles) return state.append((pos, new_tiles))
			state
		},
	)
	if (r.len() == 0) return board
	new_board = r.fold(board, |state, (pos, tiles)| state.insert(pos, tiles))
	find_again(new_board)
}

check_loop : Mainboard2, (U64, U64), Direction, (U64, U64) -> Try((U64, U64), [Invalid])
check_loop = |board, origin, dir, (x, y)| {
	match dir {
		FromBottom => {
			if (y == 0) return Err(Invalid)
			pos2 = (x, y - 1)
			match (board.get(pos2) ?? [Obstruction]) {
				[tile] => {
					match tile {
						Obstruction | Horizontal | CornerAR | CornerAL => Err(Invalid)
						Vertical => check_loop(board, origin, FromBottom, pos2)
						CornerBR => check_loop(board, origin, FromLeft, pos2)
						CornerBL => check_loop(board, origin, FromRight, pos2)
					}
				}
				[] => crash "Uh oh"
				tiles => {
					if (origin == pos2) return Err(Invalid)
					if (tiles.any(|t| [Vertical, CornerBR, CornerBL].contains(t))) return Ok(pos2)
					Err(Invalid)
				}
			}
		}
		FromLeft => {
			pos2 = (x + 1, y)
			match (board.get(pos2) ?? [Obstruction]) {
				[tile] => {
					match tile {
						Obstruction | Vertical | CornerAR | CornerBR => Err(Invalid)
						Horizontal => check_loop(board, origin, FromLeft, pos2)
						CornerAL => check_loop(board, origin, FromBottom, pos2)
						CornerBL => check_loop(board, origin, FromAbove, pos2)
					}
				}
				[] => crash "Uh oh"
				tiles => {
					if (origin == pos2) return Err(Invalid)
					if (tiles.any(|t| [Horizontal, CornerAL, CornerBL].contains(t))) return Ok(pos2)
					Err(Invalid)
				}
			}
		}
		FromAbove => {
			pos2 = (x, y + 1)
			match (board.get(pos2) ?? [Obstruction]) {
				[tile] => {
					match tile {
						Obstruction | Horizontal | CornerBR | CornerBL => Err(Invalid)
						Vertical => check_loop(board, origin, FromAbove, pos2)
						CornerAR => check_loop(board, origin, FromLeft, pos2)
						CornerAL => check_loop(board, origin, FromRight, pos2)
					}
				}
				[] => crash "Uh oh"
				tiles => {
					if (origin == pos2) return Err(Invalid)
					if (tiles.any(|t| [Vertical, CornerAR, CornerAL].contains(t))) return Ok(pos2)
					Err(Invalid)
				}
			}
		}
		FromRight => {
			if (x == 0) return Err(Invalid)
			pos2 = (x - 1, y)
			match (board.get(pos2) ?? [Obstruction]) {
				[tile] => {
					match tile {
						Obstruction | Vertical | CornerAL | CornerBL => Err(Invalid)
						Horizontal => check_loop(board, origin, FromRight, pos2)
						CornerAR => check_loop(board, origin, FromBottom, pos2)
						CornerBR => check_loop(board, origin, FromAbove, pos2)
					}
				}
				[] => crash "Uh oh"
				tiles => {
					if (origin == pos2) return Err(Invalid)
					if (tiles.any(|t| [Horizontal, CornerAR, CornerBR].contains(t))) return Ok(pos2)
					Err(Invalid)
				}
			}
		}
	}
}

check_blocking : Mainboard2, Direction, (U64, U64) -> Bool
check_blocking = |board, dir, (x, y)| {
	match dir {
		FromBottom => {
			if (y == 0) return True
			pos2 = (x, y - 1)
			tiles = board.get(pos2) ?? [Obstruction]
			tiles.any(|t| [Obstruction, Horizontal, CornerAR, CornerAL].contains(t))
		}
		FromLeft => {
			pos2 = (x + 1, y)
			tiles = board.get(pos2) ?? [Obstruction]
			tiles.any(|t| [Obstruction, Vertical, CornerAR, CornerBR].contains(t))
		}
		FromAbove => {
			pos2 = (x, y + 1)
			tiles = board.get(pos2) ?? [Obstruction]
			tiles.any(|t| [Obstruction, Horizontal, CornerBR, CornerBL].contains(t))
		}
		FromRight => {
			if (x == 0) return True
			pos2 = (x - 1, y)
			tiles = board.get(pos2) ?? [Obstruction]
			tiles.any(|t| [Obstruction, Vertical, CornerAL, CornerBL].contains(t))
		}
	}
}

expect {
	input =
		\\F7F-.....7
		\\|||F..|L..
		\\..||FJL-..
		\\...LJF-..J
		\\L..7#L..-7
		\\F..JF-.F7|
		\\|F7#L..|||
		\\|||F...JLJ
		\\||||..---7
		\\LJLJL----J
	expected = 1853455
	got = parse(input) |> print
	expected == got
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
		\\...#..
		\\......
		\\F...F.
		\\L..7..
		\\......
		\\...#..
	expected = "290521"
	got = solve_part_1(example_input)
	dbg (got)
	got == expected
}

expect {
	example_input =
		\\...#..
		\\......
		\\F...F.
		\\L..7..
		\\......
		\\...#..
	expected = "662985"
	got = solve_part_2(example_input)
	got == expected
}
