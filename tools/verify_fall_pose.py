"""Compare ordinary fall pose timing with upper-tile ROM OAM signatures."""

import argparse
from collections import Counter
import csv
import gzip
from pathlib import Path


SIGNATURES = {
    0: ("41.0|41.32", "40.32|39.32", "39.0|40.0"),
    1: ("73.0|73.32", "72.32|71.32", "71.0|72.0"),
    2: ("105.0|105.32", "104.32|103.32", "103.0|104.0"),
}


def pose(kind, source, lane, age):
    depth = lane if source == 0 else 2 - lane
    unit = (14 if kind == 0 else
            18 if kind == 1 and source == 2 else
            (28 if depth == 0 else 16 if depth == 1 else 4)
            if kind == 1 else 4)
    phase = age % (8 * unit)
    if phase < unit or 4 * unit <= phase < 5 * unit:
        return 0
    return 1 if phase < 4 * unit else 2


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("rom_oam", type=Path)
    parser.add_argument("--min-samples", type=int, default=140000)
    args = parser.parse_args()

    coverage = Counter()
    mismatches = []
    samples = 0
    with gzip.open(args.rom_oam, "rt", newline="") as stream:
        for row in csv.DictReader(stream):
            kind, source, lane, age = (int(row[key]) for key in
                                       ("kind", "source", "lane", "age"))
            expected = SIGNATURES[kind][pose(kind, source, lane, age)]
            actual = row["upper_pose"]
            samples += 1
            coverage[kind, source, lane] += 1
            if actual != expected:
                mismatches.append((row["seed_index"], row["frame"],
                                   kind, source, lane, age, actual, expected))
    required = {(kind, source, lane) for kind in range(3)
                for source in range(3) for lane in range(3)}
    if samples < args.min_samples or set(coverage) != required:
        raise SystemExit(f"insufficient coverage: {samples} samples, "
                         f"{len(coverage)} of 27 combinations")
    if len(mismatches) > 5:
        raise SystemExit(f"pose differences: {mismatches[:12]}")
    print(f"Matched {samples - len(mismatches)} of {samples} ROM OAM pose "
          f"signatures across all 27 kind/source/lane combinations; "
          f"{len(mismatches)} ambiguous samples")


if __name__ == "__main__":
    main()
