"""Genera rutas exclusivas para la aldea y guarda sus soluciones conjuntas."""
import argparse
from collections import deque
from random import Random

from catalog_io import literal, read_manifest, write_generated


CELLS = [(x, y) for y in range(7) for x in range(12)]
DIRECTIONS = [(1, 0), (0, 1), (-1, 0), (0, -1)]
COUNT = 16


def distance(a, b):
    return abs(a[0] - b[0]) + abs(a[1] - b[1])


def trace(start, goal, blocked, crossings, rng):
    # Un cruce se recorre de un salto por el carril perpendicular.
    steps = rng.sample(DIRECTIONS, 4)
    queue = deque([[start]])
    seen = blocked | {start}
    while queue:
        path = queue.popleft()
        x, y = path[-1]
        for dx, dy in steps:
            target = (x + dx, y + dy)
            segment = []
            if target in crossings and crossings[target] == abs(dx):
                segment.append(target)
                target = (x + 2 * dx, y + 2 * dy)
            if target in seen or not (0 <= target[0] < 12 and 0 <= target[1] < 7):
                continue
            seen.add(target)
            extended = path + segment + [target]
            if target == goal:
                return extended
            queue.append(extended)
    return []


def candidate(level, rng):
    points = rng.sample(CELLS, 6)
    if any(distance(a, b) < 6 or a[0] == b[0] or a[1] == b[1]
           for a, b in zip(points[:3], points[3:])):
        return
    if sum(0 < x < 11 and 0 < y < 6 for x, y in points) < 2:
        return
    starts, goals = points[:3], points[3:]
    if len({x for x, y in starts}) < 3 or len({y for x, y in goals}) < 2:
        return
    rocks = rng.sample([c for c in CELLS if c not in points], 8 + 2 * level)
    used = set(rocks)
    bridges, solution, crossings = [], [], {}
    for a, b in zip(starts, goals):
        path = trace(a, b, used | (set(points) - {a, b}), crossings, rng)
        if len(path) < 8 or len(path) > 19:
            return
        for prev, cell, nxt in zip(path, path[1:], path[2:]):
            if cell in crossings:
                bridges.append(cell)
                del crossings[cell]
            elif distance(prev, nxt) == 2 and (prev[0] == nxt[0] or prev[1] == nxt[1]):
                crossings[cell] = int(prev[0] == nxt[0])
        solution.append(path)
        used.update(path)
    if sum(map(len, solution)) < 26 + level * 2:
        return
    if not (int(level >= 2) <= len(bridges) <= (1 if level <= 2 else 3)):
        return
    if level == 4 and len(bridges) < 2:
        return
    return dict(starts=starts, goals=goals, obstacles=rocks, bridges=bridges, solution=solution)


def generate():
    campaign = read_manifest("data/grid_variants/catalog.json")
    seen = {frozenset(map(tuple, board["starts"] + board["goals"]))
            for group in campaign["levels"].values()
            for board in [group["base"], *group["variants"]]}
    rng = Random(43012)
    for level in range(1, 5):
        count = 0
        for _ in range(500000):
            board = candidate(level, rng)
            if not board:
                continue
            key = frozenset(board["starts"] + board["goals"])
            if key in seen:
                continue
            seen.add(key)
            yield level, board
            count += 1
            if count == COUNT:
                break
        else:
            raise ValueError(f"Faltan retos para el nivel {level}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    lines = ["## Generado por tools/build_village_paths.py", "extends RefCounted", "",
             "const LEVELS: Dictionary = {"]
    boards = list(generate())
    for number in range(1, 5):
        lines.append(f"\t{number}: [")
        lines.extend("\t\t" + literal(board) + "," for level, board in boards if level == number)
        lines.append("\t],")
    lines.append("}")
    write_generated("scripts/features/grid_paths/data/village_paths.gd",
                    "\n".join(lines) + "\n", args.check)
    print(f"Retos de aldea verificados: {len(boards)}.")
