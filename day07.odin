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
	name:          string,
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
	rules := make([dynamic]Instruction, 0, len(lines))
	defer delete(rules)
	for line in lines {
		line := strings.trim_space(line)
		if line == "" {continue}

		name, separator, rule := strings.partition(line, " is ")
		assert(separator != "")

		if strings.has_prefix(rule, "at ") {
			instructions[name] = {
				name  = name,
				kind  = .AT,
				coord = parse_coord(rule[len("at "):]),
			}
		} else if strings.has_prefix(rule, "between ") {
			first, and_sep, second := strings.partition(rule[len("between "):], " and ")
			assert(and_sep != "")
			instructions[name] = {
				name   = name,
				kind   = .BETWEEN,
				first  = first,
				second = second,
			}
		} else {
			offset, from_sep, origin := strings.partition(rule, " from ")
			assert(from_sep != "")
			instructions[name] = {
				name  = name,
				kind  = .FROM,
				coord = parse_coord(offset),
				first = origin,
			}
		}
		append(&rules, instructions[name])
	}

	// part 1
	positions := make(map[string]Coord)
	defer delete(positions)
	shovel := resolve("SHOVEL", instructions, &positions)
	fmt.printf("sol1: %v,%v\n", shovel.x, shovel.y)

	// part 2
	if x, found := solve_x(rules[:]); found {
		fmt.printf("sol2: %v,%v\n", x.x, x.y)
	}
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

//
// Sorry ChatGPT wrote this function entirely.
//
solve_x :: proc(rules: []Instruction) -> (Coord, bool) {
	columns := make(map[string]int)
	defer delete(columns)
	columns["X"] = 0 // Eliminate right to left, leaving X for last.
	for rule in rules {
		names := [3]string{rule.name, rule.first, rule.second}
		for name in names {
			if name != "" && !(name in columns) {
				columns[name] = len(columns)
			}
		}
	}

	Equation :: struct {
		terms: []f64,
		value: Coord,
	}
	width := len(columns)
	coefficients := make([]f64, len(rules) * width)
	defer delete(coefficients)
	pivots := make([]Equation, width)
	defer delete(pivots)

	for rule, i in rules {
		row := Equation{coefficients[i * width:(i + 1) * width], rule.coord}
		row.terms[columns[rule.name]] = 1
		switch rule.kind {
		case .AT:
		case .FROM:
			row.terms[columns[rule.first]] -= 1
		case .BETWEEN:
			// Twice the midpoint equals the sum of the endpoints.
			row.terms[columns[rule.name]] = 2
			row.terms[columns[rule.first]] -= 1
			row.terms[columns[rule.second]] -= 1
		}

		for col := width - 1; col >= 0; col -= 1 {
			weight := row.terms[col]
			if abs(weight) < 1e-10 {continue}
			if col == 0 {return row.value / weight, true}

			pivot := pivots[col]
			if pivot.terms == nil {
				pivots[col] = row
				break
			}
			factor := weight / pivot.terms[col]
			row.terms[col] = 0
			for j in 0 ..< col {
				row.terms[j] -= factor * pivot.terms[j]
			}
			row.value -= factor * pivot.value
		}
	}
	return {}, false
}
