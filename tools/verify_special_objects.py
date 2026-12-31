"""Compare visible cannon, star, and bonus actor state on aligned frames.

This checks kind/content, state, age, and target lane where the ROM stores it.
It excludes hidden waits, pixel placement, and hazards outside this route.
"""

import argparse
from collections import defaultdict
import csv
import gzip
import re
from pathlib import Path


BONUS_SPAWN = {(56, 224): 0, (64, 248): 1, (72, 16): 2}
FALL_LANE = {24: 0, 56: 1, 88: 2}
BONUS_CONTENT = {6: 1, 7: 0, 8: 2}
CANNON_ORIGIN = {(120, 224): 0, (24, 64): 1, (72, 16): 2}
TARGET_BY_Y = {156: 0, 188: 1, 220: 2}
TARGET_BY_X = {28: 0, 60: 1, 92: 2}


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
                state, age, kind, _, x, y, *_ = map(
                    int, token.split(":")[1].split(".")
                )
                if kind == 3:
                    if state == 1:
                        actors.append(("c", state, age, 2,
                                       CANNON_ORIGIN[(x, y)]))
                    elif state == 3:
                        actors.append(("c", state, age, 2, -1))
                    elif state == 5:
                        actors.append(("c", state, age, TARGET_BY_Y[y], -1))
                    elif state == 6:
                        actors.append(("c", state, age, TARGET_BY_X[x], -1))
                elif kind == 6 and state in (5, 6):
                    lane = TARGET_BY_Y[y] if state == 5 else TARGET_BY_X[x]
                    actors.append(("s", state, age, lane, -1))
                elif kind in BONUS_CONTENT and state in (1, 2):
                    lane = BONUS_SPAWN[(x, y)] if state == 1 else FALL_LANE[x]
                    actors.append(("b", state, age, lane,
                                   BONUS_CONTENT[kind]))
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
                if kind == 3 and state in (1, 3, 5, 6):
                    actors.append(("c", state, age, lane,
                                   source if state == 1 else -1))
                elif kind == 7 and state in (5, 6):
                    actors.append(("s", state, age, lane, -1))
                elif kind == 5 and state in (10, 11):
                    actors.append(("b", 1 if state == 10 else 2,
                                   age, lane, source))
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
    print(f"Matched {len(aligned)} special-actor states through "
          f"score {args.through_score}, including {occupied} occupied "
          f"frames and {actors} actor records")


if __name__ == "__main__":
    main()
