package main

import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"
import "helper"

// EXAMPLE

main :: proc() {
	input := helper.read_stdin()
	defer delete(input)

	remaining := input
	for line in strings.split_lines_iterator(&remaining) {
		d := line[:1]
		num, ok := strconv.parse_int(line[1:])
		if !ok {
			fmt.eprintln("failed to parse int from string")
			os.exit(1)
		}
		fmt.printf("%v %v", d, num)
	}
}
