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
solve_part_2 = |input| {
	regions = parse2(input)
	regions.map(|region| calc_region(region)).fold(1, |state, value| state * value).to_str()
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

parse2 : Str -> List(Region)
parse2 = |input| {
	input.trim().split_on("\n\n").map(parse_region)
}

calc_region : Region -> U64
calc_region = |region| {
	(robots, shelters) = region.fold(
		([], []),
		|(ros, shels), pos, type| {
			match type {
				Robot => (ros.append(pos), shels)
				Shelter => (ros, shels.append(pos))
				Path | Crystal => (ros, shels)
			}
		},
	)
	distance_map = get_distance_map(region, shelters, [], Dict.empty(), 0)
	greatest_dist = get_greatest_dist(distance_map, robots)
	calc_region_helper(region, distance_map, Dict.single(greatest_dist, Set.single((0, robots))), Set.empty())
}

get_distance_map : Region, List(Position), List(Position), Dict(Position, U64), U64 -> Dict(Position, U64)
get_distance_map = |region, positions, visited, map, dist| {
	if (positions.len() == 0) return map
	r = positions.fold(
		{ positions: [], visited: visited, map: map },
		|state, pos| {
			w = walk_one_step(region, [pos]).map(|p| p.first() ?? crash "Impossible")
			next = w.drop_if(|n| visited.contains(n) or n == pos)
			{
				positions: state.positions.concat(next),
				visited: state.visited.append(pos),
				map: state.map.insert(pos, dist),
			}
		},
	)
	get_distance_map(region, r.positions, r.visited, r.map, dist + 1)
}

insert_to_dict : Dict(k, Set(v)), k, v -> Dict(k, Set(v))
	where [
		k.is_eq : k, k -> Bool,
		k.to_hash : k, Hasher -> Hasher,
		v.is_eq : v, v -> Bool,
		v.to_hash : v, Hasher -> Hasher,
	]
insert_to_dict = |dict, k, v| {
	dict.update(
		k,
		|pv| {
			match pv {
				Ok(set) => Ok(set.insert(v))
				Err(Missing) => Ok(Set.single(v))
			}
		},
	)
}

get_greatest_dist : Dict(Position, U64), List(Position) -> U64
get_greatest_dist = |map, positions| {
	positions.fold(
		Err(NotFound),
		|state, pos| {
			match state {
				Err(NotFound) => Ok(map.get(pos) ?? crash "Impossible")
				Ok(d) => Ok(U64.max(map.get(pos) ?? crash "Impossible", d))
			}
		},
	) ?? crash "Impossible"
}

calc_region_helper : Region, Dict(Position, U64), Dict(U64, Set((U64, List(Position)))), Set(List(Position)) -> U64
calc_region_helper = |region, map, open, visited| {
	n = open.keys().min() ?? crash "Impossible"
	best = open.get(n) ?? crash "Impossible"
	r = best.fold_until(
		{ open: open.remove(n), visited: visited, result: 0 },
		|state, (count, robots)| {
			if get_greatest_dist(map, robots) == 0 {
				return Break({ ..state, result: count })
			}
			if (state.visited.contains(robots)) return Continue(state)
			new_visited = state.visited.insert(robots)
			walked = walk_one_step(region, robots).drop_if(|rs| new_visited.contains(rs))
			Continue(
				walked.fold(
					{ ..state, visited: new_visited },
					|inner_state, moved_robots| {
						new_dist = get_greatest_dist(map, moved_robots)
						{
							..inner_state,
							open: insert_to_dict(inner_state.open, new_dist + count + 1, (count + 1, moved_robots)),
						}
					},
				),
			)
		},
	)
	if (r.result != 0) return r.result
	calc_region_helper(region, map, r.open, r.visited)
}

walk_one_step : Region, List(Position) -> List(List(Position))
walk_one_step = |region, robots| {
	[Up, Right, Down, Left].fold(
		[],
		|state, dir| {
			robots.fold(
				[],
				|inner_state, (x, y)| {
					new_pos =
						match dir {
							Up => (x, y - 1)
							Right => (x + 1, y)
							Down => (x, y + 1)
							Left => (x - 1, y)
						}
					match region.get(new_pos) ?? Crystal {
						Robot | Path | Shelter => inner_state.append(new_pos)
						Crystal => inner_state.append((x, y))
					}
				},
			)
				|> state.append()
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
	expected = (21.U64 * 16 * 34).to_str()
	got = solve_part_2(example_input)
	got == expected
}
