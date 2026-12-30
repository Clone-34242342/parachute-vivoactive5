"""Compare the deterministic Easy controller route through score 141."""

import csv
import argparse
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "tests" / "data"
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--watch", type=Path,
                    default=DATA / "easy_scripted_score141_watch.log")
args = parser.parse_args()
rom_path = DATA / "easy_scripted_score141_rom_events.csv"
watch_path = args.watch

rom = []
score = 0
with rom_path.open(newline="") as source:
    for row in csv.DictReader(source):
        if row["event"] == "score":
            score = int(row["value"])
            rom.append(("score", int(row["counter"]), score))
        elif row["event"] == "miss" and int(row["value"]) > 0:
            rom.append(("miss", int(row["counter"]), score))

watch = []
for line in watch_path.read_text().splitlines():
    match = re.search(
        r"INTERACTIVE score frame \d+ counter (\d+) index \d+ score (\d+)",
        line,
    )
    if match:
        watch.append(("score", int(match[1]), int(match[2])))
    match = re.search(
        r"INTERACTIVE miss frame \d+ counter (\d+) score (\d+) kind",
        line,
    )
    if match:
        watch.append(("miss", int(match[1]), int(match[2])))

if rom != watch:
    for index, (a, b) in enumerate(zip(rom, watch)):
        if a != b:
            raise SystemExit(f"Mismatch at event {index}: ROM {a}, watch {b}")
    raise SystemExit(f"Event count differs: ROM {len(rom)}, watch {len(watch)}")
print(f"Matched {len(rom)} score/miss onset events through score {score}.")
