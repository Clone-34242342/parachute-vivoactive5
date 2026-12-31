"""Check a fixed-seed simulator trace against a ROM score-event prefix.

The ROM data is a separate, altered auto-catch route or scripted normal route.
This verifies the event sequence named by the supplied fixtures, not all play.
"""

import argparse
import csv
import re
from pathlib import Path


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("rom_events", type=Path)
    parser.add_argument("watch_log", type=Path)
    parser.add_argument("--through-score", type=int, required=True)
    args = parser.parse_args()

    with args.rom_events.open(newline="") as stream:
        rom_scores = [(int(row["value"]), int(row["counter"]))
                      for row in csv.DictReader(stream) if row["event"] == "score"]
    score_line = re.compile(
        r"INTERACTIVE score frame \d+ counter (\d+) index \d+ score (\d+)"
    )
    watch_scores = []
    for line in args.watch_log.read_text(errors="replace").splitlines():
        match = score_line.search(line)
        if match:
            watch_scores.append((int(match.group(2)), int(match.group(1))))
            if watch_scores[-1][0] >= args.through_score:
                break
    if not watch_scores or watch_scores[-1][0] < args.through_score:
        raise SystemExit("watch trace did not reach required score")
    for position, actual in enumerate(watch_scores):
        expected = rom_scores[position] if position < len(rom_scores) else None
        if actual != expected:
            raise SystemExit(
                f"difference at score event {position + 1}: "
                f"watch {actual}, ROM {expected}"
            )
    print(f"Matched {len(watch_scores)} score/RNG events through "
          f"score {watch_scores[-1][0]}")


if __name__ == "__main__":
    main()
