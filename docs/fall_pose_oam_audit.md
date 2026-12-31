# Ordinary falling-pose audit

The v0.49 position trace was extended to record the ROM upper OAM tile IDs
and horizontal flip bits. Five fixed-seed Easy routes with automatic catches
produced 143,243 unambiguous ordinary falling observations across all 27
Toad, Yoshi, and DK Jr. kind/source/lane combinations. The watch's pose
phase formula matches 143,238 upper-tile signatures. The five other rows
come from three ROM moments: overlapping Toad upper tiles at frames 12,380,
12,385–12,386; a Yoshi pose boundary at frame 12,642; and a Toad pose
boundary at frame 14,226. Those rows were retained in the fixture and not
counted as matches.

One isolated full OAM composite for each of the three ordinary fall poses
of each character was compared pixel for pixel with its corresponding
watch PNG after reducing the watch image from 32 × 32 to the ROM's 16 × 16.
All nine exemplar composites matched exactly. The comparison frames were
Toad 147/160/216, Yoshi 1731/1734/1750, and DK Jr. 115/118/134, in
center/left/right pose order on the fixed-seed 121 route.

```sh
python3 tools/verify_fall_pose.py tests/data/ordinary_fall_pose_v050.csv.gz
```

This verifies selected OAM pose signatures and nine bitmap exemplars, not
every rendered pixel on every frame. It does not cover state-1 launch art,
cannon entry and return, fish, water reactions, bonus objects, redraw
cadence, or physical-watch output. The altered catch route and single RNG
counter phase limit claims about normal play.
