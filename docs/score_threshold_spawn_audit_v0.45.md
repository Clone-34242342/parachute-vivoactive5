# Score threshold spawn timing, v0.45

The fixed-seed, altered automatic-catch route exposed a first gameplay-state
divergence at score 595. The ROM caught a character on frame 30,166, moving
the score from 594 to 595, then called its regular spawn selection. The old
watch model selected a spawn before applying that catch. The first differing
spawn-history mask was at score 595: ROM `[223,176,48,0]`, model
`[223,176,24,0]`. It selected the old ship side, then diverged in score and
RNG counter at score 600.

The scheduler now delays regular spawn selection on a frame where an imminent
catch crosses a ROM score-table threshold. It preserves the pre-catch slot
eligibility check. Deferring every regular spawn was also tested and diverged
earlier, near score 219, so this is a targeted correction rather than a full
claim about the ROM's call order.

In the same altered route, the corrected Connect IQ simulator model matched
every observed score and RNG counter through score 623. At score 600 both
model and ROM had RNG counter 159 and index 165; the old model had counter
114. A separate deterministic normal-play replay matched all 137 ROM score
events through score 141 and all three miss-start RNG counters. The simulator
logs are stored under `tests/data` as `auto_catch_score632_v045_watch.log`
and `easy_scripted_score141_v045_watch.log`. For example, the altered route
can be checked with:

```sh
python3 tools/verify_long_route.py \
  tests/data/easy_hard_same_seed_star_route_events.csv \
  tests/data/auto_catch_score632_v045_watch.log --through-score 623
```

The auto-catch route changes ROM behavior to catch ordinary characters and
stars automatically. It does not cover normal player input, misses, fish
rescues, Boo, bombs, or hearts. Catch-time RNG index logs can differ from a
ROM frame-end log when another random call occurs later in that frame; score
and RNG counter were the primary comparison fields. The current fix should
also be compared across other seeds and a normal Hard route. Physical-watch
timing remains untested for v0.45.

The production v0.45 build compiled successfully and entered gameplay in the
Garmin vívoactive 5 simulator. Its short smoke test logged two performance
samples and no IQ crash. This is startup coverage, not a hardware play test.
