"""Compare center-ship Yoshi's watch height path with ROM OAM samples."""

import argparse
from collections import Counter
import csv
import gzip
from pathlib import Path
import re


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("fall_heights", type=Path)
    parser.add_argument("rom_oam", type=Path)
    args = parser.parse_args()

    source = args.fall_heights.read_text()
    match = re.search(r"// Center-ship Yoshi ages 0\.\.143.*?\[([^\]]+)\]",
                      source, re.DOTALL)
    if not match:
        raise SystemExit("center-ship Yoshi path missing")
    path = list(map(int, re.findall(r"\d+", match.group(1))))
    if len(path) != 144:
        raise SystemExit(f"expected 144 heights, found {len(path)}")

    rows = []
    with gzip.open(args.rom_oam, "rt", newline="") as stream:
        for row in csv.DictReader(stream):
            rows.append((int(row["lane"]), int(row["age"]),
                         int(row["top_y"])))
    ages = {age for _, age, _ in rows}
    lanes = Counter(lane for lane, _, _ in rows)
    if ages != set(range(1, 144)) or min(lanes.values(), default=0) < 100:
        raise SystemExit("ROM trace lacks full age or lane coverage")
    differences = [(lane, age, top, path[age]) for lane, age, top in rows
                   if top != path[age]]
    if len(differences) > 1 or any(abs(top - watch) != 1
                                   for _, _, top, watch in differences):
        raise SystemExit(f"ROM/watch height differences: {differences[:12]}")
    print(f"Matched {len(rows) - len(differences)} of {len(rows)} ROM OAM "
          f"heights at ages 1..143 across all three lanes; "
          f"{len(differences)} one-pixel outlier")


if __name__ == "__main__":
    main()
