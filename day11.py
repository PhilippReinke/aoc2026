# /// script
# dependencies = []
# ///
#
# Run it with: uv run day11.py < in.txt
import sys


def evaluate(line, acc):
    tokens = line.split()
    if len(tokens) == 9:
        comp = tokens[7]
        if comp == "<" and acc >= int(tokens[8]):
            return acc
        if comp == ">" and acc <= int(tokens[8]):
            return acc

    if tokens[2] == "acc":
        return acc + int(tokens[4])
    return int(tokens[2]) - acc


def calculate_candidates(line, ranges):
    tokens = line.split()
    add = tokens[2] == "acc"
    operand = int(tokens[4] if add else tokens[2])
    comparison = tokens[7] if len(tokens) == 9 else None
    threshold = int(tokens[8]) if comparison is not None else 0

    candidates = []
    for low, high in ranges:
        # Skipping the instruction leaves the value unchanged.
        if comparison == "<" and high >= threshold:
            candidates.append((max(low, threshold), high))
        elif comparison == ">" and low <= threshold:
            candidates.append((low, min(high, threshold)))

        # Undo the arithmetic, then check the condition on the input range.
        if add:
            low, high = low - operand, high - operand
        else:
            low, high = operand - high, operand - low

        if comparison == "<":
            high = min(high, threshold - 1)
        elif comparison == ">":
            low = max(low, threshold + 1)

        if low <= high:
            candidates.append((low, high))

    merged = []
    for low, high in sorted(candidates):
        if merged and low <= merged[-1][1] + 1:
            previous_low, previous_high = merged[-1]
            merged[-1] = (previous_low, max(previous_high, high))
        else:
            merged.append((low, high))
    return merged


if __name__ == "__main__":
    lines = sys.stdin.read().splitlines()

    # part 1
    acc = 2026
    for line in lines:
        acc = evaluate(line, acc)
    print("sol1:", acc)

    # part 2
    candidate_ranges = [(2026, 2026)]
    for line in reversed(lines):
        candidate_ranges = calculate_candidates(line, candidate_ranges)
    print("sol2:", sum(high - low + 1 for low, high in candidate_ranges))
