package main

import "core:fmt"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"
import "helper"

main :: proc() {
	input := helper.read_stdin()
	defer delete(input)

	count := make(map[int]int)
	defer delete(count)

	remaining := input
	for line in strings.split_lines_iterator(&remaining) {
		num, ok := strconv.parse_int(line)
		assert(ok)

		count[num] += 1
	}

	// part 1
	entries, err := slice.map_entries(count)
	assert(err == nil)
	defer delete(entries)

	slice.sort_by(entries, proc(a, b: slice.Map_Entry(int, int)) -> bool {
		return a.value > b.value
	})

	ans1 := 1
	for i in 0 ..= 2 {
		ans1 *= entries[i].key
	}
	fmt.println("sol1:", ans1)

	// part 2
	slice.sort_by(entries, proc(a, b: slice.Map_Entry(int, int)) -> bool {
		return a.value < b.value
	})
	ans2 := 1
	for i in 0 ..= 2 {
		ans2 *= entries[i].key
	}
	fmt.println("sol2:", ans2)
}
