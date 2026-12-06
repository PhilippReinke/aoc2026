package main

import "core:container/queue"
import "core:fmt"
import "core:slice"
import "core:strconv"
import "core:strings"
import "helper"

main :: proc() {
	input_raw := helper.read_stdin()
	defer delete(input_raw)

	connections := make(map[int][dynamic]int)
	defer delete(connections)
	remaining := input_raw
	for line in strings.split_lines_iterator(&remaining) {
		dash_split := strings.split(line, "-")
		defer delete(dash_split)
		assert(len(dash_split) == 2)

		// before dash
		from, ok := strconv.parse_int(dash_split[0], 10)
		assert(ok)

		// after dash
		comma_split := strings.split(dash_split[1], ",")
		defer delete(comma_split)
		for num_string in comma_split {
			to, ok := strconv.parse_int(num_string, 10)
			assert(ok)

			neighbors := connections[from]
			append(&neighbors, to)
			connections[from] = neighbors

			// it's bidirectional -> put it in both directions.
			neighbors = connections[to]
			append(&neighbors, from)
			connections[to] = neighbors
		}
	}

	// part 1
	fmt.println("sol1:", find_center(connections))

	// part 2
	// The light with ID 1 goes at coordinates 47,30.
	// The light with ID 2 goes at coordinates 29,59.
	// The light with ID 3 goes at coordinates 56,35.
	// Find coordinates for 2026.
	d1 := shortest_distance(connections, 2026, 1)
	assert(d1 > 0)
	possible_d1 := possible_coordinates(Coord{47, 30}, d1)
	defer delete(possible_d1)

	d2 := shortest_distance(connections, 2026, 2)
	assert(d2 > 0)
	possible_d2 := possible_coordinates(Coord{29, 59}, d2)
	defer delete(possible_d2)

	d3 := shortest_distance(connections, 2026, 3)
	assert(d3 > 0)
	possible_d3 := possible_coordinates(Coord{56, 35}, d3)
	defer delete(possible_d3)

	target_sum := 0
	for id, neighbors in connections {
		if len(neighbors) != 2 {continue}
		to_1 := shortest_distance(connections, id, 1)
		to_3 := shortest_distance(connections, id, 3)
		// Only the top-left corner sees both coordinate increases as extra steps.
		if to_3 - to_1 == (56 - 47) + (35 - 30) {
			target_sum = 47 + 30 + shortest_distance(connections, id, 2026) - to_1
			break
		}
	}

	for coord in possible_d1 {
		if coord.r + coord.c != target_sum {continue}
		if slice.contains(possible_d2, coord) && slice.contains(possible_d3, coord) {
			fmt.printf("sol2: %d,%d\n", coord.r, coord.c)
		}
	}
}

find_center :: proc(connections: map[int][dynamic]int) -> int {
	counts := make(map[int]int)
	defer delete(counts)
	q: queue.Queue(int)
	queue.init(&q)
	defer queue.destroy(&q)

	for id, neighbors in connections {
		counts[id] = len(neighbors)
		if len(neighbors) < 4 {
			queue.enqueue(&q, id)
		}
	}

	// remove outer layers till center is reached
	center, processed := 0, 0
	for queue.len(q) > 0 {
		center = queue.dequeue(&q)
		processed += 1
		for neighbor in connections[center] {
			counts[neighbor] -= 1
			if counts[neighbor] == 3 {
				queue.enqueue(&q, neighbor)
			}
		}
	}
	assert(processed > 0 && processed == len(connections))

	return center
}

shortest_distance :: proc(connections: map[int][dynamic]int, id1, id2: int) -> int {
	if _, exists := connections[id1]; !exists {
		return -1
	}
	distances := make(map[int]int)
	defer delete(distances)

	distances[id1] = 0
	q: queue.Queue(int)
	queue.init(&q)
	defer queue.destroy(&q)
	queue.enqueue(&q, id1)

	for queue.len(q) > 0 {
		id := queue.dequeue(&q)
		if id == id2 {
			return distances[id]
		}
		for neighbor in connections[id] {
			if _, visited := distances[neighbor]; !visited {
				distances[neighbor] = distances[id] + 1
				queue.enqueue(&q, neighbor)
			}
		}
	}

	return -1
}

Coord :: struct {
	r, c: int,
}

possible_coordinates :: proc(start: Coord, distance: int) -> []Coord {
	assert(distance >= 0)
	coordinates := make([]Coord, max(1, 4 * distance))
	i := 0
	for dr in -distance ..= distance {
		dc := distance - abs(dr)
		coordinates[i] = {start.r + dr, start.c + dc}
		i += 1
		if dc != 0 {
			coordinates[i] = {start.r + dr, start.c - dc}
			i += 1
		}
	}

	return coordinates
}
