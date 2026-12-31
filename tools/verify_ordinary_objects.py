"""Compare ordinary actor state on uniquely aligned fixed-seed frames.

The ROM stores a launch position in state 1 and a lane position in state 2.
The watch trace stores kind, lane, source, state, and age directly. This
checks those fields; it does not check pixel art, fall Y, or special objects.
"""

import argparse
from collections import defaultdict
import csv
import gzip
import re
from pathlib import Path


SPAWN_POSITION = {
    (104, 176): (0, 0), (112, 200): (0, 1), (120, 224): (0, 2),
    (8, 16): (1, 0), (16, 40): (1, 1), (24, 64): (1, 2),
    (56, 224): (2, 0), (64, 248): (2, 1), (72, 16): (2, 2),
}
FALL_LANE = {24: 0, 56: 1, 88: 2}


def lines(path):
    if path.suffix == ".gz":
        return gzip.open(path, "rt", errors="replace")
    return path.open(errors="replace")


def rom_objects(path):
    result = defaultdict(list)
    with lines(path) as stream:
        for row in csv.DictReader(stream):
            actors = []
            for token in row["objects"].split(";"):
                if not token:
                    continue
                data = list(map(int, token.split(":")[1].split(".")))
                state, age, kind, _, x, y = data[:6]
                if kind > 2:
                    continue
                lane, source = -1, -1
                if state == 1:
                    source, lane = SPAWN_POSITION[(x, y)]
                elif state == 2:
                    lane = FALL_LANE[x]
                actors.append((kind, state, age, lane, source))
            key = int(row["score"]), int(row["counter"])
            result[key].append(tuple(sorted(actors)))
    return result


def watch_objects(path):
    result = defaultdict(list)
    pattern = re.compile(
        r"TRACE659 frame \d+ score (\d+) counter (\d+).*? drops (.*)"
    )
    with lines(path) as stream:
        for line in stream:
            match = pattern.search(line)
            if not match:
                continue
            actors = []
            for token in re.findall(r"\[(.*?)\]", match.group(3)):
                kind, lane, source, state, age, *_ = map(int, token.split(","))
                if kind > 2:
                    continue
                if state == 2:
                    source = -1
                elif state != 1:
                    lane, source = -1, -1
                actors.append((kind, state, age, lane, source))
            key = int(match.group(1)), int(match.group(2))
            result[key].append(tuple(sorted(actors)))
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("rom_frames", type=Path)
    parser.add_argument("watch_log", type=Path)
    parser.add_argument("--through-score", type=int, required=True)
    parser.add_argument("--min-frames", type=int, required=True)
    args = parser.parse_args()

    rom = rom_objects(args.rom_frames)
    watch = watch_objects(args.watch_log)
    if max((score for score, _ in watch), default=-1) < args.through_score:
        raise SystemExit("watch trace did not reach required score")
    aligned = [key for key in watch if key[0] <= args.through_score and
               len(watch[key]) == len(rom[key]) == 1]
    if len(aligned) < args.min_frames:
        raise SystemExit(f"only {len(aligned)} uniquely aligned frames")
    for key in aligned:
        if watch[key][0] != rom[key][0]:
            raise SystemExit(f"difference at score/counter {key}: "
                             f"watch {watch[key][0]}, ROM {rom[key][0]}")
    occupied = sum(bool(watch[key][0]) for key in aligned)
    actors = sum(len(watch[key][0]) for key in aligned)
    print(f"Matched {len(aligned)} ordinary actor states through "
          f"score {args.through_score}, including {occupied} occupied "
          f"frames and {actors} actor records; "
          f"{sum(len(rows) for rows in watch.values()) - len(aligned)} "
          f"watch frames were not uniquely aligned")


if __name__ == "__main__":
    main()
