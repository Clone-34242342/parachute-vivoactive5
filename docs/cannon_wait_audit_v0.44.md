# Cannon wait across a miss: additional ROM branches

This audit extends the score-141 replay in
[cannon_miss_rng_audit.md](cannon_miss_rng_audit.md). The probes use the
user-supplied ROM in PyBoy. Some branches insert a near-water Toad into a
free object slot to force a miss at a chosen cannon phase. They are altered
ROM executions for measuring the cannon routine, not normal games.

Sixteen ordinary miss reactions across scores 20–141 made no cannon lane
selection calls. In a separate 32-seed sweep, 23 forced misses succeeded.
All eight that began with the ROM's queued-cannon flag set selected a lane
on each of their first 40 reaction frames. All 15 without that flag made
no such selections. Nine attempted insertions did not cause a miss, often
because the fish rescued the inserted Toad. The recorded results are in
`tests/data/forced_cannon_miss_32_seeds_rom_probe.txt`.

The queued flag alone does not mean lane selection begins immediately.
When a miss was inserted before the cannon reached its hidden waiting
stage, the queue was canceled and no shot appeared on recovery. In three
seeds with a miss inserted later, the first selection could start 50, 43,
23, 20, 3, or 1 frames into the reaction, preserving the original wait
deadline. Most blocked shots kept selecting a lane every frame and launched
on the first active frame after recovery. In one altered branch, the cannon
obtained a lane on the third reaction frame and launched during the miss;
the repeated selections stopped and no shot appeared on recovery.
`tests/data/early_cannon_miss_rom_probe.txt` records these cases.
The same three seeds and six delays produced byte-for-byte identical probe
output in Hard mode; the Hard trace is stored beside the Easy trace.

The model now preserves a cannon that has entered its waiting state, carries
its remaining wait through a miss, then tries the ROM-derived occupancy claim
after each lane selection. An accepted claim launches the shot during the
reaction; a blocked queue survives to recovery. A cannon still approaching
the waiting state is cleared by the miss. Round save data includes the
remaining wait.

The deterministic v0.44 simulator replay then matched all 140 score and miss
onset events from the saved Easy ROM route through score 141. Its first
post-miss cannon launch retained the matching RNG counter and index. The
production v0.44 build opened in the Garmin simulator without an IQ error;
two measured callbacks averaged 58 ms and 55 ms with 0–3 ms draw time.
`tests/data/easy_scripted_score141_v044_watch.log` records the replay.
The altered early-miss cases have not yet been reproduced on the watch model.
Physical watch play is still untested for v0.44.
