# Controller relay timing limits the current side-by-side test

The desktop comparison tool sends each controller move to the ROM immediately
and starts an asynchronous `xdotool` click for the Garmin simulator. The
simulator then delivers a touch callback to the watch model. The two inputs
do not necessarily land on the same game frame.

In the saved aligned Easy run, all 251 moves reached the watch model in the
same left/right order. Comparing the model's RNG counter at each touch with
the ROM counter at the paired press gave 0–7 frames of delay for 250 moves;
one arrived one frame earlier. The ROM and model matched score and RNG state
through score 136 before the model took an extra miss.

Repeating the same recorded input script produced a different result: the
model missed at score 28 while the ROM had not missed yet. All 92 delivered
moves still had the correct direction, but the counter difference grew from a
few frames to dozens before the miss. This shows that the test clocks or
input relay drifted in this run. It is not evidence of a changed game rule.
The raw input and simulator logs for both runs are in `tests/data` under the
`interactive_easy_v041_aligned_full_*` and `interactive_easy_v041_repeat_*`
names.

The measured catch windows for some characters are only two to four Game Boy
frames ([catch audit](rom_catch_window_audit_v0.40.md)). A same-direction
relay is therefore insufficient evidence that the two games received the
same effective input. A later deterministic watch replay with the same
controller route reproduced the score-136 divergence without desktop input
delivery. ROM hooks then identified a pending cannon shot whose lane choice
continued through the miss. The corrected model matches that route through
its final miss at score 141. See [cannon miss RNG audit](cannon_miss_rng_audit.md).

For further live controller comparisons, log the actual delivery frame of
each input and keep both games on a shared logical frame schedule. Use the
deterministic route when attributing a gameplay difference.
