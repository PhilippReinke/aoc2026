package main

import "core:fmt"
import "core:strings"
import "helper"

main :: proc() {
	input_raw := helper.read_stdin()
	defer delete(input_raw)
	input := strings.trim_space(input_raw)

	// part 1
	sol1 := 0
	for line in strings.split_lines_iterator(&input) {
		buffer := make([]byte, len(line))
		copy(buffer, transmute([]byte)line)

		sol1 += shortest_period(buffer)
		delete(buffer)
	}
	fmt.println("sol1:", sol1)

	// part 2
	input = strings.trim_space(input_raw)
	buffer := make([dynamic]byte)
	defer delete(buffer)
	for line in strings.split_lines_iterator(&input) {
		for i in 0 ..< len(line) {
			append(&buffer, line[i])
		}
	}
	fmt.println("sol2:", shortest_period(buffer[:]))
}

shortest_period :: proc(buf: []byte) -> int {
	colors := make([]byte, len(buf))
	defer delete(colors)

	for period in 1 ..= len(buf) {
		// clear colors
		for &color in colors[:period] {
			color = 0
		}

		done := true
		for color, idx in buf {
			if color == '?' {
				continue
			}

			slot := idx % period
			if colors[slot] != 0 && colors[slot] != color {
				done = false
				break
			}
			colors[slot] = color
		}

		if done {
			return period
		}
	}

	return len(buf)
}
