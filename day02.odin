package main

import "core:fmt"
import "core:strings"
import "helper"

main :: proc() {
	input_raw := helper.read_stdin()
	defer delete(input_raw)
	input := strings.trim_space(input_raw)

	// Here we are walking on and input tells us next color to go to.
	waypoints := "roygbv"

	// part 1
	distance := 0
	pos := 0 // current position
	for color in input {
		next := strings.index_rune(waypoints, color)
		assert(next >= 0, "color not found in waypoints")

		// From current position calculate steps needed. Keep in mind cycle.
		steps := (next - pos + 6) % 6
		if steps == 0 {
			steps = 6
		}

		pos = next
		distance += steps
	}
	fmt.println("sol1:", distance)

	// part 2
	// Input can be rearranged to maximise distance travelled.
	counts: [6]int
	for color in input {
		index := strings.index_rune(waypoints, color)
		assert(index >= 0, "color not found in waypoints")
		counts[index] += 1
	}
	// counts = number of times we are allowed to move to this color based on
	// input.

	distance = 0; pos = 0 // reset
	for _ in input {
		// From current position moves as far as possible.
		for steps := 6; steps >= 1; steps -= 1 {
			next := (pos + steps) % 6
			if counts[next] == 0 {
				continue
			}

			counts[next] -= 1
			pos = next
			distance += steps
			break
		}
	}
	fmt.println("sol2:", distance)
}
