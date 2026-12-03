package main

import "core:fmt"
import "core:strings"
import "helper"

Point :: struct {
	r, c: int,
}

main :: proc() {
	input_raw := helper.read_stdin()
	defer delete(input_raw)
	input := strings.trim_space(input_raw)

	rows := make([dynamic]string)
	defer delete(rows)
	for line in strings.split_lines_iterator(&input) {
		append(&rows, line)
	}
	dimension := len(rows[0])

	grid := make(map[Point]struct{})
	defer delete(grid)
	for row, r in rows {
		for ru, c in row {
			if ru == '#' {
				grid[Point{r, c}] = struct{}{}
			}
		}
	}

	// part 1
	square_count := 0
	for start_row in 0 ..< dimension - 1 {
		for start_col in 0 ..< dimension - 1 {
			_ = grid[Point{start_row, start_col}] or_continue

			max_width := dimension - max(start_row, start_col)
			for width in 1 ..< max_width {
				_ = grid[Point{start_row + width, start_col}] or_continue
				_ = grid[Point{start_row, start_col + width}] or_continue
				_ = grid[Point{start_row + width, start_col + width}] or_continue
				square_count += 1
			}
		}
	}
	fmt.println("sol1:", square_count)

	// part 2
	square_count = 0

	for start_row in 0 ..< dimension - 1 {
		for start_col in 0 ..< dimension - 1 {
			_ = grid[Point{start_row, start_col}] or_continue

			/*
				Rotation (r_offset, c_offset) by 90 degrees gives
				(c_offset, -r_offset) and hence

				(start_row,                       start_col)
				(start_row + r_offset,            start_col + c_offset)
				(start_row + c_offset,            start_col - r_offset)
				(start_row + r_offset + c_offset, start_col + c_offset - r_offset)
			*/

			for c_offset in 1 ..< dimension - start_col {
				for r_offset := 0; start_row + r_offset + c_offset < dimension; r_offset += 1 {
					_ = grid[Point{start_row + r_offset, start_col + c_offset}] or_continue
					_ = grid[Point{start_row + c_offset, start_col - r_offset}] or_continue
					_ = grid[Point{start_row + r_offset + c_offset, start_col + c_offset - r_offset}] or_continue
					square_count += 1
				}
			}
		}
	}
	fmt.println("sol2:", square_count)
}
