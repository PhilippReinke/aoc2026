package main

import pq "core:container/priority_queue"
import "core:fmt"
import "core:strings"
import "helper"

Coordinate :: struct {
	r, c: int,
}

Region :: struct {
	grid:     map[Coordinate]struct{},
	robots:   [dynamic]Coordinate,
	shelters: [dynamic]Coordinate,
}

main :: proc() {
	input_raw := helper.read_stdin()
	defer delete(input_raw)
	input := strings.trim_space(input_raw)

	// parse input
	regions: [dynamic]Region
	defer delete(regions)
	row := 0
	for line in strings.split_lines_iterator(&input) {
		if strings.trim_space(line) == "" {
			row = 0
			continue
		}
		if row == 0 {
			grid := make(map[Coordinate]struct{})
			append(&regions, Region{grid = grid})
		}

		region := &regions[len(regions) - 1]
		for tile, c in line {
			if tile == '#' {continue}
			point := Coordinate{row, c}
			region.grid[point] = struct{}{}
			if tile == '@' {append(&region.robots, point)}
			if tile == 'S' {append(&region.shelters, point)}
		}

		row += 1
	}

	// part 1
	sol1 := 1
	for region in regions {
		instruction_count := 0
		for robot in region.robots {
			best := max(int)
			for shelter in region.shelters {
				visited := make(map[Coordinate]struct{})
				distance := shortest_path(region.grid, robot, shelter, &visited)
				delete(visited)
				best = min(best, distance)
			}
			assert(best != max(int), "robot cannot reach a shelter")
			instruction_count += best
		}
		sol1 *= instruction_count
	}
	fmt.println("sol1:", sol1)

	// part 2
	sol2 := 1
	for region in regions {
		sol2 *= broadcast_moves(region)
	}
	fmt.println("sol2:", sol2)
}

shortest_path :: proc(
	grid: map[Coordinate]struct{},
	point, shelter: Coordinate,
	visited: ^map[Coordinate]struct{},
) -> int {
	if point not_in grid || point in visited^ {return max(int)}
	if point == shelter {return 0}

	visited^[point] = struct{}{}

	best := max(int)
	offsets := [4]Coordinate{{-1, 0}, {1, 0}, {0, -1}, {0, 1}}
	for offset in offsets {
		next := Coordinate{point.r + offset.r, point.c + offset.c}
		distance := shortest_path(grid, next, shelter, visited)
		if distance != max(int) {
			best = min(best, distance + 1)
		}
	}
	return best
}

//
// a* search with help from chatgpt
//
broadcast_moves :: proc(region: Region) -> int {
	State :: [16]Coordinate
	Entry :: struct {
		robots:                      State,
		instruction_count, estimate: int,
	}
	assert(len(region.robots) <= len(State{}))
	start: State
	copy(start[:], region.robots[:])
	offsets := [4]Coordinate{{-1, 0}, {1, 0}, {0, -1}, {0, 1}}

	// Find the distance from each tile to a shelter.
	distance := make(map[Coordinate]int)
	defer delete(distance)
	tiles := make([dynamic]Coordinate)
	defer delete(tiles)
	for shelter in region.shelters {
		distance[shelter] = 0
		append(&tiles, shelter)
	}
	for head := 0; head < len(tiles); head += 1 {
		point := tiles[head]
		for offset in offsets {
			next := Coordinate{point.r + offset.r, point.c + offset.c}
			if next not_in region.grid || next in distance {continue}
			distance[next] = distance[point] + 1
			append(&tiles, next)
		}
	}

	queue: pq.Priority_Queue(Entry)
	pq.init(&queue, proc(a, b: Entry) -> bool {
			if a.estimate == b.estimate {return a.instruction_count > b.instruction_count}
			return a.estimate < b.estimate
		}, pq.default_swap_proc(Entry))
	defer pq.destroy(&queue)
	visited := make(map[State]int)
	defer delete(visited)
	visited[start] = 0
	pq.push(&queue, Entry{robots = start})

	for pq.len(queue) > 0 {
		current := pq.pop(&queue)
		if current.instruction_count != visited[current.robots] {continue}
		remaining := 0
		for robot in current.robots[:len(region.robots)] {
			assert(robot in distance, "robot cannot reach a shelter")
			remaining = max(remaining, distance[robot])
		}
		if remaining == 0 {return current.instruction_count}

		for offset in offsets {
			next := current.robots
			remaining = 0
			for robot, i in current.robots[:len(region.robots)] {
				point := Coordinate{robot.r + offset.r, robot.c + offset.c}
				if point in region.grid {next[i] = point}
				remaining = max(remaining, distance[next[i]])
			}
			instruction_count := current.instruction_count + 1
			previous := visited[next] or_else max(int)
			if previous <= instruction_count {continue}
			visited[next] = instruction_count
			// Every robot needs at least its own remaining distance in broadcasts.
			pq.push(&queue, Entry{next, instruction_count, instruction_count + remaining})
		}
	}
	assert(false, "robots cannot reach shelters together")
	return -1
}
