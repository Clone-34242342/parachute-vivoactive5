# Star target and special-actor audit, v0.47

The v0.46 automatic-catch route matched scores, ordinary actors, and
spawn-history masks through score 1,000, but a comparison of visible special
actors found 122 mismatched frames. At score 630, the ROM fired a star toward
lane 2 while the model chose lane 1. The star's state and age matched, so a
score-only comparison did not reveal the different target.

At ROM frame 31,140, counter 158, a Toad catch raised the score to 630 and
the object cap from 6 to 7. The ROM made a regular spawn eligibility draw,
then the waiting star's lane draw. The old model drew the star lane first
and retried the spawn after the catch, consuming two extra random draws.
At counter 169, the ROM star entered flight in lane 2; the model's shot was
in lane 1.

On a frame with a projected catch crossing a score-table threshold, the
v0.47 scheduler now defers the regular spawn choice and waiting-star lane
choice until the catch is applied. The regular choice uses the pre-catch
occupied count; the star choice follows it. The test build then matched the
ROM's score/RNG counter sequence through 1,000, including the score-630
frame-end RNG index and star target lane. A separate accelerated history
trace matched all 3,608 ROM spawn-history changes through 1,000.

The stored test trace aligns ROM and model frames uniquely by score and RNG
counter. Across 42,695 aligned frames, 21,728 visible special-actor records
matched. The comparison covers cannon Toad kind, visible state, age, origin
when stored, and target lane; star shot state, age, and target lane; and the
three bonus contents, states, ages, and lanes. Ordinary actor checks still
match 134,853 records on those frames. Another 277 watch frames could not be
paired uniquely by score and counter and were excluded. Pixel positions,
sprite poses, hidden waits, hazards outside this route, and watch redraw
smoothness are not covered. The test route alters catches and runs the normal
per-frame simulation at ten times real time; it is not a normal play or
physical-watch performance test.

```sh
python3 tools/verify_long_route.py \
  tests/data/easy_hard_same_seed_star_route_events.csv \
  tests/data/auto_catch_score1000_v047_watch.log --through-score 1000
python3 tools/verify_special_objects.py \
  tests/data/easy_hard_same_seed_star_route_objects.csv.gz \
  tests/data/auto_catch_special_v047_watch.log.gz \
  --through-score 1000 --min-frames 40000
python3 tools/verify_ordinary_objects.py \
  tests/data/easy_hard_same_seed_star_route_objects.csv.gz \
  tests/data/auto_catch_special_v047_watch.log.gz \
  --through-score 1000 --min-frames 40000
python3 tools/verify_history_route.py \
  tests/data/auto_catch_history_rom.csv.gz \
  tests/data/auto_catch_history_v047_watch.log.gz
```

The normal Easy replay matched 137 score events and three miss starts through
score 141. The Hard idle replay matched one score event and three miss starts.
Both were simulator tests of the v0.47 rules at normal speed. The production
build opened gameplay in a short vívoactive 5 simulator smoke test with no IQ
error. Physical-watch installation and performance testing remain open.

```sh
python3 tools/verify_scripted_route.py \
  tests/data/easy_scripted_score141_rom_events.csv \
  tests/data/easy_scripted_score141_v047_watch.log
python3 tools/verify_idle_route.py \
  tests/data/hard_idle_seed121_29_rom.csv \
  tests/data/hard_idle_seed121_29_v047_watch.log --misses 3
```
