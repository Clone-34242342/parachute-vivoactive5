"""Compare ROM score/miss events with a fixed-seed Garmin simulator trace."""

from __future__ import annotations

import argparse
import csv
import re
from pathlib import Path


def rom_events(path: Path, offset: int) -> list[tuple[str, int, int, int]]:
    events = []
    with path.open(newline="") as source:
        for row in csv.DictReader(source):
            if row["event"] == "score" or (row["event"] == "miss" and row["value"] == "1"):
                events.append((row["event"], int(row["rom_frame"]) + offset,
                               int(row["counter"]), int(row["value"])))
    return events


def watch_events(path: Path) -> list[tuple[str, int, int, int]]:
    events = []
    miss_frame = None
    for line in path.read_text(errors="replace").splitlines():
        if match := re.search(r"DIFF score frame (\d+) counter (\d+) score (\d+)", line):
            events.append(("score", *map(int, match.groups())))
        elif match := re.search(r"DIFF miss time (\d+)", line):
            miss_frame = int(match.group(1))
        elif match := re.search(r"DIFF miss start counter (\d+)", line):
            if miss_frame is None:
                raise ValueError("miss counter appeared without a miss frame")
            events.append(("miss", miss_frame, int(match.group(1)), 1))
            miss_frame = None
    return events


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("rom_events", type=Path)
    parser.add_argument("watch_log", type=Path)
    parser.add_argument("--offset", type=int, default=16)
    args = parser.parse_args()
    rom = rom_events(args.rom_events, args.offset)
    watch = watch_events(args.watch_log)
    if rom != watch:
        print("ROM:", rom)
        print("Watch:", watch)
        raise SystemExit(1)
    print(f"Matched {len(rom)} score/miss-start events: {rom}")


if __name__ == "__main__":
    main()
