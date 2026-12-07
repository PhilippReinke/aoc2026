package main

import "core:fmt"
import "core:strconv"
import "core:strings"
import "helper"

Coord :: [2]f64

Instruction_Kind :: enum {
	AT,
	BETWEEN,
	FROM,
}

Instruction :: struct {
	kind:          Instruction_Kind,
	coord:         Coord,
	first, second: string,
}

main :: proc() {
	input_raw := helper.read_stdin()
	defer delete(input_raw)
	lines := strings.split_lines(input_raw)
	defer delete(lines)

	instructions := make(map[string]Instruction, len(lines))
	defer delete(instructions)
	for line in lines {
		line := strings.trim_space(line)
		if line == "" {continue}

		name, separator, rule := strings.partition(line, " is ")
		assert(separator != "")

		if strings.has_prefix(rule, "at ") {
			instructions[name] = {
				kind  = .AT,
				coord = parse_coord(rule[len("at "):]),
			}
		} else if strings.has_prefix(rule, "between ") {
			first, and_sep, second := strings.partition(rule[len("between "):], " and ")
			assert(and_sep != "")
			instructions[name] = {
				kind   = .BETWEEN,
				first  = first,
				second = second,
			}
		} else {
			offset, from_sep, origin := strings.partition(rule, " from ")
			assert(from_sep != "")
			instructions[name] = {
				kind  = .FROM,
				coord = parse_coord(offset),
				first = origin,
			}
		}
	}

	// part 1
	positions := make(map[string]Coord)
	defer delete(positions)
	shovel := resolve("SHOVEL", instructions, &positions)
	fmt.printf("sol1: %v,%v\n", shovel.x, shovel.y)
}

parse_coord :: proc(value: string) -> Coord {
	r_text, separator, c_text := strings.partition(value, ",")
	assert(separator != "")
	r, r_ok := strconv.parse_int(r_text, 10)
	c, c_ok := strconv.parse_int(c_text, 10)
	assert(r_ok && c_ok)

	return {f64(r), f64(c)}
}

resolve :: proc(
	name: string,
	instructions: map[string]Instruction,
	positions: ^map[string]Coord,
) -> Coord {
	if position, known := positions[name]; known {
		return position
	}

	instruction, found := instructions[name]
	assert(found, name)
	position: Coord
	switch instruction.kind {
	case .AT:
		position = instruction.coord
	case .FROM:
		position = resolve(instruction.first, instructions, positions) + instruction.coord
	case .BETWEEN:
		first := resolve(instruction.first, instructions, positions)
		second := resolve(instruction.second, instructions, positions)
		position = (first + second) / 2
	}

	positions[name] = position

	return position
}
