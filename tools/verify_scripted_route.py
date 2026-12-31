"""Check the ordered score and miss starts of a normal Easy replay."""

import argparse
import csv
import re
from pathlib import Path


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("rom_events", type=Path)
    parser.add_argument("watch_log", type=Path)
    args = parser.parse_args()

    with args.rom_events.open(newline="") as stream:
        expected = [(row["event"], int(row["counter"]), int(row["value"]))
                    for row in csv.DictReader(stream)
                    if row["event"] == "score" or
                    (row["event"] == "miss" and row["value"] == "1")]

    score_pattern = re.compile(
        r"INTERACTIVE score frame \d+ counter (\d+) index \d+ score (\d+)")
    miss_pattern = re.compile(
        r"INTERACTIVE miss frame \d+ counter (\d+) score \d+")
    actual = []
    for line in args.watch_log.read_text(errors="replace").splitlines():
        score = score_pattern.search(line)
        miss = miss_pattern.search(line)
        if score:
            actual.append(("score", int(score.group(1)), int(score.group(2))))
        elif miss:
            actual.append(("miss", int(miss.group(1)), 1))

    if actual != expected:
        for index, (rom, watch) in enumerate(zip(expected, actual)):
            if rom != watch:
                raise SystemExit(f"First difference at event {index}: ROM {rom}, watch {watch}")
        raise SystemExit(f"Event count differs: ROM {len(expected)}, watch {len(actual)}")
    print(f"Matched {len(actual)} ordered events, including "
          f"{sum(event == 'miss' for event, _, _ in actual)} miss starts")


if __name__ == "__main__":
    main()
