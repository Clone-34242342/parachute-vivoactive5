"""Compare ordinary watch fall positions with fixed-seed ROM OAM traces."""

import argparse
import ast
from collections import Counter
import csv
import gzip
from pathlib import Path
import re


def heights(path):
    source = path.read_text()
    start = source.index("paths = [") + len("paths = ")
    end = source.index("\n        ];", start) + len("\n        ]")
    table = ast.literal_eval(re.sub(r"//[^\n]*", "", source[start:end]))
    if len(table) != 6:
        raise SystemExit(f"expected six fall paths, found {len(table)}")
    return table


def horizontal(kind, source, lane, age):
    base = 16 + lane * 32
    if kind == 0:
        unit, cycle = 14, 112
        positive = 2
    elif kind == 1:
        depth = lane if source == 0 else 2 - lane
        unit = 18 if source == 2 else (28 if depth == 0 else
                                      16 if depth == 1 else 4)
        cycle = unit * 8
        positive = 1
    else:
        unit, cycle = 4, 32
        positive = 1
    phase = age % cycle
    pose = 0 if phase < unit or 4 * unit <= phase < 5 * unit else (
        1 if phase < 4 * unit else 2)
    position = base + (0 if pose == 0 else positive if pose == 1 else -2)
    if 2 * unit <= phase < 3 * unit:
        position += 1
    elif 6 * unit <= phase < 7 * unit:
        position -= 1
    return position


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("fall_heights", type=Path)
    parser.add_argument("rom_oam", type=Path)
    parser.add_argument("--min-samples", type=int, default=140000)
    args = parser.parse_args()

    paths = heights(args.fall_heights)
    samples = 0
    vertical = []
    horizontal_differences = []
    coverage = Counter()
    with gzip.open(args.rom_oam, "rt", newline="") as stream:
        for row in csv.DictReader(stream):
            kind, source, lane, age, top, left = (int(row[key]) for key in
                                                  ("kind", "source", "lane", "age",
                                                   "top_y", "left_x"))
            if kind == 0:
                path = paths[0]
            elif kind == 1 and source == 2:
                path = paths[5]
            elif kind == 1:
                depth = lane if source == 0 else 2 - lane
                path = paths[1 + depth]
            elif kind == 2:
                path = paths[4]
            else:
                raise SystemExit(f"invalid ordinary kind {kind}")
            expected_y = path[min(age, len(path) - 1)]
            expected_x = horizontal(kind, source, lane, age)
            samples += 1
            coverage[kind, source, lane] += 1
            key = (row["seed_index"], row["frame"], kind, source, lane, age)
            if top != expected_y:
                vertical.append((*key, top, expected_y))
            if left != expected_x:
                horizontal_differences.append((*key, left, expected_x))
    required = {(kind, source, lane) for kind in range(3)
                for source in range(3) for lane in range(3)}
    if samples < args.min_samples or set(coverage) != required:
        raise SystemExit(f"insufficient ROM coverage: {samples} samples, "
                         f"{len(coverage)} of 27 combinations")
    if (len(vertical) > 9 or len(horizontal_differences) > 3 or
            any(abs(row[-2] - row[-1]) > 2
                for row in vertical + horizontal_differences)):
        raise SystemExit(f"vertical: {vertical[:12]}\n"
                         f"horizontal: {horizontal_differences[:12]}")
    print(f"Compared {samples} ROM OAM positions across all 27 "
          f"kind/source/lane combinations: {samples - len(vertical)} "
          f"matching heights, {samples - len(horizontal_differences)} "
          f"matching horizontal positions; "
          f"{len(vertical)} vertical and {len(horizontal_differences)} "
          "horizontal outliers")


if __name__ == "__main__":
    main()
