# Controlled ROM and Garmin simulator replay, v0.38

The user's ROM and a normal-speed, fixed-seed Garmin simulator build received
the same scripted Easy inputs in normal orientation. The ROM's frame number
is normalized by adding 16. A one-frame simulator input adjustment at ROM
frame 3700 accounts for the measured Game Boy input delay on that move.

**All 35 score and miss-start events through score 32 matched** by active-game
frame, score or miss value, and RNG counter. The first miss started at frame
2714. The next two started at frames 4065 and 4476. This covers one 5,018
ROM-frame route, not every seed, mode, or outcome.

The first divergence in the previous build was a missing regular spawn at
frame 3852. On that frame, the ROM caught a character and crossed the score
30 table threshold, increasing its active-object cap from three to four.
The watch had checked its old cap before processing the catch. Its omitted
spawn changed the random-table index and caused a different choice at frame
3894. The app now retries a timed spawn after a catch *only when the score
table raises the cap on that frame*. On the sampled route, the spawns at
3852 and 3894 match the ROM in frame, character, lane, RNG counter, and
index; scores 31 and 32 and both later miss starts then match too.

The ROM random-call trace at frame 3852 shows the score already at 30 and
only two object slots occupied before the launch calls. A broad reorder of
all launches broke an earlier branch at score 19; the cap-change condition
preserves that branch while matching this one. More seeds and longer routes
are still needed to establish the general rule.

Evidence: `work/rom_audit/comparison/easy_bot_v038_32_watch.log`,
`easy_bot_v038_32_rom_events.csv`, `easy_bot_v038_32_inputs.csv`,
`rom_spawn_3894_trace.txt`, and `work/trace_spawn_3894.py`.
