"""Compile a ROM controller CSV into the Garmin simulator's BotRoute class."""
import argparse
import csv
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument("route_csv", type=Path)
parser.add_argument("output_mc", type=Path)
parser.add_argument("--watch-delay", action="append", default=[],
                    help="ROM CSV frame:extra watch frames for measured input lag")
args = parser.parse_args()

delays = {}
for setting in args.watch_delay:
    frame_text, delay_text = setting.split(":", 1)
    delays[int(frame_text)] = int(delay_text)

with args.route_csv.open(newline="") as source:
    rows = list(csv.DictReader(source))
times = [int(row["frame"])+17+delays.get(int(row["frame"]), 0)
         for row in rows]
directions = [int(row["direction"]) for row in rows]
if times != sorted(times) or any(move not in (-1, 1) for move in directions):
    raise ValueError("Route must be ordered, with directions -1 or 1")

def literal(values):
    return "[" + ",".join(str(value) for value in values) + "]"

args.output_mc.write_text(
    "// Fixed ROM input route for a simulator-only differential test.\n"
    "class BotRoute {\n"
    "    var times;\n"
    "    var directions;\n"
    "    var cursor;\n"
    "    function initialize() {\n"
    f"        times = {literal(times)};\n"
    f"        directions = {literal(directions)};\n"
    "        cursor = 0;\n"
    "    }\n"
    "    function moveAt(frame) {\n"
    "        if (cursor >= times.size() || frame != times[cursor]) { return 0; }\n"
    "        var move = directions[cursor];\n"
    "        cursor += 1;\n"
    "        return move;\n"
    "    }\n"
    "}\n"
)
