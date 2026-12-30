# Cannon retry during a miss: ROM trace

This audit uses the user-supplied ROM and the saved 251-move Easy controller
route. The route reaches score 136 with two misses before the third miss in the
watch model. The controller moves are injected at exact simulation frames in
the watch test clone, so a desktop input relay cannot explain this branch.

## Observed ROM sequence

At ROM frame 10949 the second miss starts: score 136, RNG counter 225,
index 133. The miss lasts 254 frames, ending at frame 11203 with counter 223,
index 203. A PyBoy hook at bank 0 address `063D` records one random call on
each miss frame; its caller is `6E82`. A hook at bank 36 address `6E7F`
identifies the lane selection caller as `4FC4`, the cannon retry path. The
first miss at score 127 has no repeated lane selection: its RNG index follows
only the per-frame update. Sixteen separate opening misses with no pending
cannon also had no repeated selection in their first 20 reaction frames.

At frame 11204, the first frame after the second miss, the ROM makes one more
cannon lane selection and launches a cannon object. Its RNG is counter 224,
index 234, and its cannon occupancy byte is 124. The previous watch model
cleared all objects at the end of the miss and did not retain the pending
cannon launch. Its first recovery state was counter 224, index 104, and no
falling object. The resulting spawn branch ended in a third watch miss at
score 136; the ROM caught another object and reached score 141.

## Model correction and replay result

When a cannon object is already waiting to choose a lane at miss onset, the
model remembers that pending shot, chooses a lane once on each miss frame,
and restores the queued shot for the first active frame after recovery.
Round save data includes this pending state. The deterministic simulator
replay now matches all 140 ROM score and miss onset events in this route,
including the third miss at score 141 with RNG counter 182. At recovery,
both have RNG counter 224, index 234, cooldown 14, and a cannon object
launched at age 1. The earlier watch route missed at score 136.

This is one scripted route; it does not establish full gameplay parity.
Physical watch verification, other cannon and fish combinations, and visual
timing remain open.

Raw ROM trace: `tests/data/score136_rom_state_extended.csv`. The local
PyBoy hook script used for the trace is `work/rom_audit/trace_score136_rom.py`.
