package main

import "core:fmt"
import "core:math"
import "core:strconv"
import "core:strings"
import "helper"

main :: proc() {
	input_raw := helper.read_stdin()
	defer delete(input_raw)
	lines := strings.split_lines(input_raw)

	// parse input
	seed := strings.trim_space(lines[0][6:])
	pw_start_raw := strings.trim_space(lines[1][16:])
	pw_start, ok := strconv.parse_int(pw_start_raw, 10)
	assert(ok)
	pw_len_raw := strings.trim_space(lines[2][17:])
	pw_len, ok1 := strconv.parse_int(pw_len_raw, 10)
	assert(ok1)
	fmt.println("got", seed, pw_start, pw_len)

	// part 1
	{
		n := 1
		sb := strings.builder_make()
		defer strings.builder_destroy(&sb)
		strings.write_string(&sb, seed)
		for {
			current := strings.to_string(sb)
			strings.write_string(&sb, strings.reverse(current[n - 1:2 * n - 1]))

			if len(current) + n > pw_start + pw_len {break}

			n += 1
		}
		fmt.println("sol1:", strings.to_string(sb)[pw_start - 1:pw_start + pw_len - 1])
	}

	// part 2
	{
		start := pw_start + 100000000000000 - 1
		sb := strings.builder_make()
		defer strings.builder_destroy(&sb)

		for i := 0; i < pw_len; i += 1 {
			strings.write_string(&sb, letter_at(seed, start + i))
		}
		fmt.println("sol2:", strings.to_string(sb))
	}
}

letter_at :: proc(seed: string, pos: int) -> string {
	// Trace back to the seed.
	//
	// n = step that added this letter
	// end = end of that n'th step
	// p = traced back position update

	p := pos + 1
	for p > len(seed) {
		n := int(math.ceil((math.sqrt(f64(8 * (p - len(seed)) + 1)) - 1) / 2))
		end := len(seed) + n * (n + 1) / 2
		p = n + (end - p)
	}

	return seed[p - 1:p]
}
