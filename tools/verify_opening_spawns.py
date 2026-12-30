"""Compare opening spawn rules with recorded user-ROM menu-delay samples."""

import csv
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parent.parent
WATCH = ROOT / "source"
AUDIT = ROOT / "tests" / "data"
random_source = (WATCH / "RomRandom.mc").read_text()
table_text = random_source.split("table = [", 1)[1].split("]", 1)[0]
table = [int(x) for x in re.findall(r"\d+", table_text)]
history_source = (WATCH / "SpawnHistory.mc").read_text()
masks_text = history_source.split("masks = [", 1)[1].split("];", 1)[0]
masks = [[int(x) for x in re.findall(r"\d+", group)]
         for group in re.findall(r"\[([^]]+)\]", masks_text)]
assert len(table) == 256 and len(masks) == 27


class Random:
    def __init__(self, index, counter):
        self.index, self.counter = index, counter

    def tick(self):
        self.counter = (self.counter + 1) & 255
        self.index = (self.index * 5 + 17) & 255

    def sample(self):
        value = table[self.index]
        self.index = (self.index + ((self.counter | 1) + 1)) & 255
        return value

    def lane(self):
        value = self.sample() or 1
        while True:
            value = (value >> 2) | ((value & 3) << 6)
            lane_value = value & 3
            if lane_value:
                return lane_value - 1


def opening(index, counter):
    random = Random(index, counter)
    history = [0, 0, 0, 0]
    last_lane = 0
    spawns = []
    for frame in range(1, 211):
        random.tick()
        if frame < 17 or (frame - 17) % 16 != 0:
            continue
        carry = 0
        for i in range(3, -1, -1):
            next_carry = int(bool(history[i] & 128))
            history[i] = ((history[i] << 1) & 255) | carry
            carry = next_carry
        if len(spawns) >= 2:
            continue
        if spawns:
            occupancy_roll = random.sample()
            if occupancy_roll & 1 == 0:
                continue
        lane = random.lane()
        if lane == last_lane:
            if random.sample() & 1:
                lane += 1
                if lane >= 2:
                    lane = 0
            else:
                lane -= 1
                if lane < 0:
                    lane = 2
        roll = random.sample()
        kind = 1 if roll < 48 else (2 if roll < 80 else (3 if roll < 112 else 0))
        if kind == 3:
            if not spawns:
                lane = 2
            elif lane != 2:
                continue
        if kind != 3:
            mask = masks[kind * 9 + 2 * 3 + lane]
            if any(a & b for a, b in zip(history, mask)):
                continue
            history = [a | b for a, b in zip(history, mask)]
        last_lane = lane
        spawns.append((frame, kind, lane))
        if len(spawns) == 2:
            break
    return spawns


for mode in ("easy", "hard"):
    rows = list(csv.DictReader((AUDIT / f"opening_menu_delay_{mode}.csv").open()))
    first_matches = 0
    second_matches = 0
    mismatches = []
    for row in rows:
        predicted = opening(int(row["start_index"]), int(row["start_counter"]))
        observed = [(int(row["first_frame"]) - 1, int(row["first_kind"]))]
        if int(row["second_frame"]) >= 0:
            observed.append((int(row["second_frame"]) - 1,
                             int(row["second_kind"])))
        first_matches += bool(predicted and predicted[0][:2] == observed[0])
        second_matches += [item[:2] for item in predicted[:2]] == observed
        if [item[:2] for item in predicted[:2]] != observed:
            mismatches.append((row["menu_delay"], observed, predicted[:2]))
    print(mode, "first matches", first_matches, "/", len(rows),
          "second matches", second_matches, "/", len(rows),
          "first mismatches", mismatches[:12])
    if mismatches or len(rows) != 256:
        raise SystemExit(f"{mode} opening replay differed")
