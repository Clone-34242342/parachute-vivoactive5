"""Compare a fixed-seed ROM idle route with a Garmin simulator trace."""

import argparse
import csv
import re
from pathlib import Path


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("rom_events", type=Path)
    parser.add_argument("watch_log", type=Path)
    parser.add_argument("--misses", type=int, required=True)
    args = parser.parse_args()

    with args.rom_events.open(newline="") as stream:
        rom = [(row["event"], int(row["counter"]))
               for row in csv.DictReader(stream)
               if row["event"] == "score" or
               (row["event"] == "miss" and row["value"] == "1")]
    pattern = re.compile(r"INTERACTIVE (score|miss) frame \d+ counter (\d+)")
    watch = []
    for line in args.watch_log.read_text(errors="replace").splitlines():
        match = pattern.search(line)
        if match:
            watch.append((match.group(1), int(match.group(2))))
            if sum(event == "miss" for event, _ in watch) >= args.misses:
                break
    if watch != rom or sum(event == "miss" for event, _ in watch) != args.misses:
        raise SystemExit(f"ROM {rom}\nWatch {watch}")
    print(f"Matched {len(watch)} score/miss events, including "
          f"{args.misses} miss starts")


if __name__ == "__main__":
    main()
