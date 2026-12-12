# /// script
# dependencies = []
# ///
#
# Run it with: uv run day12.py < in.txt
import sys
from heapq import heapify, heappop, heappush


def parse_rooms(lines):
    recursive = {}
    mundane = {}
    for line in lines:
        if line.startswith('Room "'):
            name = line[6]
            recursive[name] = []
            mundane[name] = []
        elif line and line[0] in "#.":
            mundane[name].append(line)
        elif line:
            recursive[name].append(line)
    return recursive, mundane


def distances(graph, starts):
    best = {point: 0 for point in starts}
    queue = [(0, point) for point in best]
    heapify(queue)
    while queue:
        steps, point = heappop(queue)
        if steps != best[point]:
            continue
        yield point, steps
        for neighbor, cost in graph[point]:
            total = steps + cost
            if neighbor not in best or total < best[neighbor]:
                best[neighbor] = total
                heappush(queue, (total, neighbor))


def summarize(graph, size):
    # A parent only needs the shortest distances between boundary openings.
    boundary = {
        (row, col) for row, col in graph if row in (0, size - 1) or col in (0, size - 1)
    }
    summary = {}
    for start in boundary:
        paths = [
            (end, steps)
            for end, steps in distances(graph, [start])
            if end != start and end in boundary
        ]
        row, col = start
        # A lone opening is a dead end unless it touches two seams at a corner.
        if paths or (row in (0, size - 1) and col in (0, size - 1)):
            summary[start] = paths
    return summary


def mundane_graph(diagram):
    floor = {
        (row, col)
        for row, line in enumerate(diagram)
        for col, cell in enumerate(line)
        if cell == "."
    }
    return {
        (row, col): [
            (neighbor, 1)
            for neighbor in (
                (row - 1, col),
                (row + 1, col),
                (row, col - 1),
                (row, col + 1),
            )
            if neighbor in floor
        ]
        for row, col in floor
    }


def recursive_graph(diagram, rooms, size):
    graph = {}
    for tile_row, line in enumerate(diagram):
        for tile_col, name in enumerate(line):
            top = tile_row * size
            left = tile_col * size
            for (row, col), paths in rooms[name].items():
                graph[top + row, left + col] = [
                    ((top + end_row, left + end_col), steps)
                    for (end_row, end_col), steps in paths
                ]

    # Crossing an aligned opening at a seam takes one step.
    for (row, col), paths in graph.items():
        for neighbor, crosses_seam in (
            ((row + 1, col), (row + 1) % size == 0),
            ((row, col + 1), (col + 1) % size == 0),
        ):
            if crosses_seam and neighbor in graph:
                paths.append((neighbor, 1))
                graph[neighbor].append(((row, col), 1))
    return graph


def shortest_path(recursive, mundane, expansions):
    size = len(mundane["T"])
    rooms = {
        name: summarize(mundane_graph(diagram), size)
        for name, diagram in mundane.items()
    }
    for _ in range(expansions):
        rooms = {
            name: summarize(recursive_graph(diagram, rooms, size), len(diagram) * size)
            for name, diagram in recursive.items()
        }
        size *= len(recursive["T"])

    root = recursive["T"]
    graph = recursive_graph(root, rooms, size)
    starts = [point for point in graph if point[1] == 0]
    return next(
        steps
        for (_, col), steps in distances(graph, starts)
        if col == len(root) * size - 1
    )


if __name__ == "__main__":
    lines = sys.stdin.read().splitlines()
    recursive, mundane = parse_rooms(lines)
    print("sol:", shortest_path(recursive, mundane, 8))
