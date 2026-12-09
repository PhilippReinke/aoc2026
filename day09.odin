package main

import "core:fmt"
import "core:strings"
import "helper"

Pos :: struct {
	r, c: int,
}

Direction :: enum {
	Up,
	Right,
	Down,
	Left,
}
Connections :: bit_set[Direction;u8]

Tile :: enum {
	Damaged,
	Obstruction,
	Vertical,
	Horizontal,
	F,
	Seven,
	L,
	J,
}
symbols :: ".#|-F7LJ"

main :: proc() {
	connections := [Tile]Connections {
		.Damaged     = {},
		.Obstruction = {},
		.Vertical    = {.Up, .Down},
		.Horizontal  = {.Left, .Right},
		.F           = {.Down, .Right},
		.Seven       = {.Down, .Left},
		.L           = {.Up, .Right},
		.J           = {.Up, .Left},
	}
	print_times := [Tile]int {
		.Damaged     = 0,
		.Obstruction = 0,
		.Vertical    = 2,
		.Horizontal  = 3,
		.F           = 5,
		.Seven       = 7,
		.L           = 11,
		.J           = 13,
	}

	input := helper.read_stdin()
	defer delete(input)

	lines := strings.split_lines(strings.trim_space(input))
	defer delete(lines)
	width := len(lines[0])
	grid := make(map[Pos]Tile)
	defer delete(grid)

	for line, r in lines {
		for c in 0 ..< width {
			tile := strings.index_byte(symbols, line[c])
			assert(tile >= 0, "unknown board tile")
			grid[Pos{r, c}] = Tile(tile)
		}
	}

	offsets := [Direction]Pos {
		.Up    = {-1, 0},
		.Right = {0, 1},
		.Down  = {1, 0},
		.Left  = {0, -1},
	}
	opposite := [Direction]Direction {
		.Up    = .Down,
		.Right = .Left,
		.Down  = .Up,
		.Left  = .Right,
	}

	// part 1
	for {
		changed := false
		for point, tile in grid {
			if tile != .Damaged {continue}

			// required holds directions that must be pointed into.
			// allowed holds directions that can be pointed into.
			required, allowed: Connections
			for offset, direction in offsets {
				neighbor := grid[Pos{point.r + offset.r, point.c + offset.c}] or_continue
				if opposite[direction] in connections[neighbor] {
					required += {direction}
					allowed += {direction}
				} else if neighbor == .Damaged {
					allowed += {direction}
				}
			}

			// A shape fits if it uses all required directions and only allowed
			// directions. Repair the tile if exactly one shape fits.
			match := Tile.Damaged
			for shape in Tile.Vertical ..= Tile.J {
				edges := connections[shape]
				if edges & required != required || edges & allowed != edges {continue}
				if match != .Damaged {
					match = .Damaged
					break
				}
				match = shape
			}
			if match != .Damaged {
				grid[point] = match
				changed = true
			}
		}
		if !changed {break}
	}

	total: int
	for point, tile in grid {
		total += print_times[tile] * (1 + point.r + 1000 * point.c)
	}
	fmt.println("sol1:", total)

	// part 2
	trace_count := 0
	for _, tile in grid {
		if tile != .Obstruction {trace_count += 1}
	}

	solved := repair(&grid, trace_count, connections, offsets, opposite)
	assert(solved, "board has no single-loop repair")

	total = 0
	for point, tile in grid {
		total += print_times[tile] * (1 + point.r + 1000 * point.c)
	}
	fmt.println("sol2:", total)
}

//
// Sorry ChatGPT helped me with the part below.
//

repair :: proc(
	grid: ^map[Pos]Tile,
	trace_count: int,
	connections: [Tile]Connections,
	offsets: [Direction]Pos,
	opposite: [Direction]Direction,
) -> bool {
	for {
		changed := false
		choice: Pos
		options: bit_set[Tile]
		for point, tile in grid^ {
			if tile != .Damaged {continue}

			required, allowed: Connections
			ends: [Direction]Pos
			lengths: [Direction]int
			for offset, direction in offsets {
				next := Pos{point.r + offset.r, point.c + offset.c}
				neighbor := grid[next] or_continue
				if neighbor != .Damaged {
					if opposite[direction] not_in connections[neighbor] {continue}
					required += {direction}
				}
				allowed += {direction}
				ends[direction], lengths[direction] = follow_arm(
					grid,
					point,
					direction,
					connections,
					offsets,
					opposite,
				)
				if lengths[direction] < 0 {return false}
			}

			fits: bit_set[Tile]
			for shape in Tile.Vertical ..= Tile.J {
				edges := connections[shape]
				if edges & required != required || edges & allowed != edges {continue}

				arms: [dynamic; 2]Direction
				for arm in edges {append(&arms, arm)}
				a, b := arms[0], arms[1]

				// Arms meeting at this tile or another damaged tile force a loop.
				if ends[a] == point {
					if lengths[a] + 1 < trace_count {continue}
				} else if ends[a] == ends[b] {
					if lengths[a] + lengths[b] + 2 < trace_count {continue}
				}
				fits += {shape}
			}

			if card(fits) == 0 {return false}
			if card(fits) == 1 {
				for shape in fits {grid[point] = shape}
				changed = true
			} else {
				choice, options = point, fits
			}
		}
		if changed {continue}

		if card(options) == 0 {
			for point, tile in grid^ {
				for direction in connections[tile] {
					end, length := follow_arm(
						grid,
						point,
						direction,
						connections,
						offsets,
						opposite,
					)
					return end == point && length + 1 == trace_count
				}
			}
			return false
		}

		// When deductions stall, try each remaining shape at one tile.
		for shape in options {
			branch := make(map[Pos]Tile)
			defer delete(branch)
			for p, t in grid^ {branch[p] = t}
			branch[choice] = shape
			if repair(&branch, trace_count, connections, offsets, opposite) {
				for p, t in branch {grid[p] = t}
				return true
			}
		}
		return false
	}
}

// Count the known tiles between start and the next damaged tile (or start again).
follow_arm :: proc(
	grid: ^map[Pos]Tile,
	start: Pos,
	direction: Direction,
	connections: [Tile]Connections,
	offsets: [Direction]Pos,
	opposite: [Direction]Direction,
) -> (
	Pos,
	int,
) {
	point, forward := start, direction
	for length := 0;; length += 1 {
		step := offsets[forward]
		point = Pos{point.r + step.r, point.c + step.c}
		tile, exists := grid[point]
		if !exists {return point, -1}
		if tile == .Damaged {return point, length}
		if opposite[forward] not_in connections[tile] {return point, -1}
		if point == start {return point, length}

		for exit in (connections[tile] - Connections{opposite[forward]}) {forward = exit}
	}
}
