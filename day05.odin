package main

import "core:fmt"
import "core:strconv"
import "core:strings"
import "helper"

Button_Kind :: enum {
	Append,
	Multiply,
	Divide,
	Replace,
	Octal,
	Backspace,
}

Button :: struct {
	kind: Button_Kind,
	a, b: int,
}

main :: proc() {
	input_raw := helper.read_stdin()
	defer delete(input_raw)
	input := strings.trim_space(input_raw)

	buttons := make([dynamic]Button)
	defer delete(buttons)

	for token in strings.fields_iterator(&input) {
		if token == "[oct]" {
			append(&buttons, Button{kind = .Octal})
			continue
		}
		if token == "[bksp]" {
			append(&buttons, Button{kind = .Backspace})
			continue
		}
		if strings.contains(token, "*") {
			assert(strings.has_prefix(token, "[*") && strings.has_suffix(token, "]"))
			factor, ok := strconv.parse_int(token[2:len(token) - 1], 10)
			assert(ok && factor >= 0)
			append(&buttons, Button{kind = .Multiply, a = factor})
			continue
		}
		if strings.contains(token, "/") {
			assert(strings.has_prefix(token, "[/") && strings.has_suffix(token, "]"))
			divisor, ok := strconv.parse_int(token[2:len(token) - 1], 10)
			assert(ok && divisor > 0)
			append(&buttons, Button{kind = .Divide, a = divisor})
			continue
		}
		if strings.contains(token, ">") {
			assert(strings.has_prefix(token, "[") && strings.has_suffix(token, "]"))
			arrow := strings.index(token, "->")
			assert(arrow > 1)
			from, from_ok := strconv.parse_int(token[1:arrow], 10)
			to, to_ok := strconv.parse_int(token[arrow + 2:len(token) - 1], 10)
			assert(from_ok && to_ok && from >= 0 && to >= 0)
			append(&buttons, Button{kind = .Replace, a = from, b = to})
			continue
		}

		// it must be [A] or something is off
		assert(strings.has_prefix(token, "[") && strings.has_suffix(token, "]"))
		value, ok := strconv.parse_int(token[1:len(token) - 1], 10)
		assert(ok && value >= 0)
		append(&buttons, Button{kind = .Append, a = value})
	}

	// part 1
	{
		seen := make(map[int]struct{})
		defer delete(seen)
		collect(0, 3, buttons[:], &seen)
		sum := 0
		for n in seen {
			sum += n
		}
		fmt.println("sol1:", sum)
	}

	// part 2
	{
		visited: [10000]bool
		visited[0] = true

		queue := make([dynamic]int)
		defer delete(queue)
		append(&queue, 0)

		sum := 0
		for i := 0; i < len(queue); i += 1 {
			for button in buttons {
				next := press(button, queue[i])

				// no change on overflow
				if next > 9999 {
					continue
				}
				if visited[next] {
					continue
				}

				visited[next] = true
				sum += next
				append(&queue, next)
			}
		}

		fmt.println("sol2:", sum)
	}
}

press :: proc(b: Button, n: int) -> int {
	switch b.kind {
	case .Append:
		return n * 10 + b.a
	case .Multiply:
		return n * b.a
	case .Divide:
		return n / b.a
	case .Replace:
		digits := fmt.tprintf("%d", n)
		from := fmt.tprintf("%d", b.a)
		to := fmt.tprintf("%d", b.b)
		replaced, allocated := strings.replace_all(digits, from, to)
		defer if allocated {delete(replaced)}
		result, ok := strconv.parse_int(replaced, 10)
		assert(ok)
		return result
	case .Octal:
		n_oct, ok := strconv.parse_int(fmt.tprintf("%o", n), 10)
		assert(ok)
		return n_oct
	case .Backspace:
		return n / 10
	}

	unreachable()
}

collect :: proc(n, remaining: int, buttons: []Button, seen: ^map[int]struct{}) {
	seen[n] = struct{}{}
	if remaining == 0 {
		return
	}

	for button in buttons {
		collect(press(button, n), remaining - 1, buttons, seen)
	}
}
