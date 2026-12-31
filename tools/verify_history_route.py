"""Compare spawn-history changes on the fixed-seed automatic-catch route."""

import argparse
import csv
import gzip
import re
from pathlib import Path


def lines(path):
    if path.suffix == ".gz":
        return gzip.open(path, "rt", errors="replace")
    return path.open(errors="replace")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("rom_changes", type=Path)
    parser.add_argument("watch_log", type=Path)
    args = parser.parse_args()

    with lines(args.rom_changes) as stream:
        rom = [(int(row["score"]), int(row["counter"]),
                tuple(map(int, row["history"].split("."))))
               for row in csv.DictReader(stream)]
    pattern = re.compile(
        r"HISTORY_CHANGE frame \d+ score (\d+) counter (\d+) "
        r"index \d+ cooldown \d+ lastlane \d+ bytes \[(.*?)\]"
    )
    with lines(args.watch_log) as stream:
        watch = [(int(match.group(1)), int(match.group(2)),
                  tuple(map(int, match.group(3).split(", "))))
                 for line in stream if (match := pattern.search(line))]
    # ROM fixture starts with the untouched menu state. The watch records
    # that same zero mask at its first active frame, one RNG tick later.
    if not rom or not watch or rom[0][2] != (0, 0, 0, 0) or \
            watch[0][2] != (0, 0, 0, 0):
        raise SystemExit("missing initial zero history state")
    if len(watch) < len(rom):
        raise SystemExit(f"watch trace ended after {len(watch)} changes; "
                         f"ROM has {len(rom)}")
    for position in range(1, len(rom)):
        if watch[position] != rom[position]:
            raise SystemExit(
                f"difference at change {position}: "
                f"watch {watch[position]}, ROM {rom[position]}"
            )
    print(f"Matched {len(rom)} spawn-history states through "
          f"score {rom[-1][0]}")


if __name__ == "__main__":
    main()
