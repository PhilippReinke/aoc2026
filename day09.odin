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

}
