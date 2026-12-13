import "day10.input" as puzzle_input : Str

Region : Dict(Position, Block)

Position : (U64, U64)

Block : [Path, Crystal, Robot, Shelter]

Graph : { vertices : List(Vertex), edges : List(Edge) }

Vertex : { pos : Position, type : [Robot, Path, Shelter] }

Edge : (Vertex, Vertex, U64)

solve_part_1 : Str -> Str
solve_part_1 = |input| {
	graphs = parse(input)
	graphs.map(
		|graph| {
			graph.vertices.keep_if(|v| v.type == Robot).map(|robot| search_path(graph, robot, [], 0) ?? crash "Must found something").sum()
		},
	).fold(1, |state, value| state * value).to_str()
}

solve_part_2 : Str -> Str
solve_part_2 = |_input| {
	""
}

parse : Str -> List(Graph)
parse = |input| {
	input.trim().split_on("\n\n").map(parse_region).map(to_graph)
}

parse_region : Str -> Region
parse_region = |input| {
	input.split_on("\n").fold_with_index(
		Dict.empty(),
		|state, line, y| {
			line.to_utf8().fold_with_index(
				state,
				|inner_state, char, x| {
					block = match char {
						'.' => Path
						'#' => Crystal
						'@' => Robot
						'S' => Shelter
						_ => crash "Bad input"
					}
					inner_state.insert((x, y), block)
				},
			)
		},
	)
}

to_graph : Region -> Graph
to_graph = |region| {
	robots = region.fold([], |state, pos, block| if (block == Robot) state.append(pos) else state)
	robots.fold(
		{ vertices: [], edges: [] },
		|graph, robot| {
			vertex = { pos: robot, type: Robot }
			robot_walk(region, { ..graph, vertices: graph.vertices.append(vertex) }, robot, [robot], vertex, 0)
		},
	)
}

robot_walk : Region, Graph, Position, List(Position), Vertex, U64 -> Graph
robot_walk = |region, graph, pos, visited, parent, steps| {
	block = region.get(pos) ?? crash "Uh, oh"
	if block == Shelter {
		vertex = { pos: pos, type: Shelter }
		edge = (parent, vertex, steps)
		return { vertices: graph.vertices.append(vertex), edges: graph.edges.append(edge) }
	}
	neighbours = get_neighbours(region, pos, visited)
	match neighbours {
		[] => graph
		[next] => robot_walk(region, graph, next, visited.append(next), parent, steps + 1)
		next => {
			(new_graph, new_parent) = match block {
				Robot => (graph, parent)
				Path => {
					vertex = { pos: pos, type: Path }
					edge = (parent, vertex, steps)
					(
						{ ..graph, vertices: graph.vertices.append(vertex), edges: graph.edges.append(edge) },
						vertex,
					)
				}
				Shelter | Crystal => crash "Impossible"
			}
			next.fold(new_graph, |state, n| robot_walk(region, state, n, visited.append(n), new_parent, 1))
		}
	}
}

get_neighbours : Region, Position, List(Position) -> List(Position)
get_neighbours = |region, (x, y), visited| {
	[(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)].drop_if(|n| visited.contains(n)).keep_if(
		|neighbour| {
			match region.get(neighbour) ?? Crystal {
				Path | Shelter => True
				Crystal => False
				Robot => crash "Impossible: Must not walk back to robot."
			}
		},
	)
}

search_path : Graph, Vertex, List(Vertex), U64 -> Try(U64, [NotFound])
search_path = |graph, current, visited, steps| {
	if (current.type == Shelter) return Ok(steps)
	edges = graph.edges.keep_if(|(a, _b, _len)| a == current).drop_if(|(_a, b, _len)| visited.contains(b))
	edges.fold_until(
		Err(NotFound),
		|_, (a, b, len)| {
			match search_path(graph, b, visited.append(a), steps + len) {
				Ok(v) => Break(Ok(v))
				Err(NotFound) => Continue(Err(NotFound))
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
		\\###################
		\\#@#...#@....#@....#
		\\#.#.#.#.###.#.#####
		\\#...#.#.#.#.#.#...#
		\\#.#####.#.#.#.#.#.#
		\\#....S#...#S#...#S#
		\\###################
		\\
		\\#########################
		\\#@..#.#@....#@..#.#@....#
		\\#.###.#.#####.#.#.#####.#
		\\#.....#.#...#.#.#.#.#...#
		\\#####.#.#.###.###.#.#.###
		\\#....S#....S#....S#....S#
		\\#########################
		\\
		\\#########################
		\\#@..#...#@....#.#@......#
		\\#.#.#.#.#.#####.#.#.#####
		\\#.#...#.#.#.....#.#.....#
		\\#.#######.#.###.#.#####.#
		\\#...#...#.#...#.#.#...#.#
		\\#.#.#.###.###.#.#.###.#.#
		\\#.#....S#.....#S#...#..S#
		\\#########################
	expected = "48384"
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
