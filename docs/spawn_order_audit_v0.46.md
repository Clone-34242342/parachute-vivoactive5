# Long-route spawn and RNG order audit, v0.46

The user-supplied ROM and a fixed-seed Garmin test build ran an altered
automatic-catch route from RNG index 121, counter 29. The ROM hook catches
ordinary characters and stars in any lane. It leaves other branches outside
this test. The Garmin simulator advanced the normal per-frame game loop at
10 times real time for this comparison; its draw rate and hardware timing
were not tested at that speed.

The v0.45 model first differed in score/RNG counter at score 659. A ROM trace
showed a Toad spawn at ROM frame 31,533, counter 37. The model skipped it on
the corresponding game frame and spawned it 11 frames later. The ROM called
its regular spawn random draw before the star repeat draw; the model had
reversed them. Moving the star check after the regular spawn choice kept the
route aligned through the next bonus cycle.

The next mismatch was score 705. The first RNG index difference was at
score 702, when a catch raised the score-table object cap while three bonus
objects remained. The model's post-catch retry consumed two extra random
draws; the ROM made none. The retry now waits until the bonus objects are
gone. The corrected route matched through score 990.

At score 990, the ROM caught a Toad, then used the pre-catch occupied-slot
count for spawn eligibility under the new score table. The model recounted
after the catch and skipped one eligibility draw, choosing DK Jr. where the
ROM chose a Toad. The deferred spawn path now retains the pre-catch count.

With all three corrections, the test build matched every one of the ROM
fixture's 832 score and RNG counter events through score 1,000. The score
1,000 event was counter 202 and RNG index 214 in both traces. Recheck the
stored prefix with:

```sh
python3 tools/verify_long_route.py \
  tests/data/easy_hard_same_seed_star_route_events.csv \
  tests/data/auto_catch_score1000_v046_watch.log --through-score 1000
```

A later test also compared the ROM and model's spawn-history masks at every
change in this route. All 3,608 recorded score/counter/mask states matched
through score 1,000. This checks more internal state than the score-event
fixture, but it still does not compare every object's position or animation.
Some RNG index snapshots differ within a frame. Recheck the history fixture
with:

```sh
python3 tools/verify_history_route.py \
  tests/data/auto_catch_history_rom.csv.gz \
  tests/data/auto_catch_history_v046_watch.log.gz
```

An ordinary-actor comparison aligned 42,695 frames uniquely by score and RNG
counter. It matched Toad, Yoshi, and DK Jr. kind, state, and age on every one
of those frames through score 1,000. For launch state, the ROM's origin
coordinates also matched the model's source and lane; for falling state, its
target X matched the model's lane. These frames include 42,277 with at least
one ordinary actor and 134,853 actor records. Another 245 watch frames could
not be uniquely paired by score and counter, so they are not included in
this check. The comparison does not check vertical pixel placement, sprite
poses, cannon/bonus/hazard actors, or the visible Garmin redraw cadence.
Recheck with:

```sh
python3 tools/verify_ordinary_objects.py \
  tests/data/easy_hard_same_seed_star_route_objects.csv.gz \
  tests/data/auto_catch_ordinary_v046_watch.log.gz \
  --through-score 1000 --min-frames 40000
```

This proves the recorded event sequence for one altered seed and route. It
does not prove all intermediate object states, normal player input, Hard
misses, fish rescues, Boo/bombs/hearts, every animation frame, or physical
watch performance. A separate deterministic normal Easy replay matched 137
score events and all three miss-start RNG counters through score 141. A
no-input Hard trace measured one score and three miss starts at RNG counters
171, 142, 33, and 20; the model matched those counters. The watch game-frame
log pauses during miss reactions, so its absolute frame numbers differ from
the ROM. Recheck those two fixtures with:

```sh
python3 tools/verify_idle_route.py \
  tests/data/easy_scripted_score141_rom_events.csv \
  tests/data/easy_scripted_score141_v046_watch.log --misses 3
python3 tools/verify_idle_route.py \
  tests/data/hard_idle_seed121_29_rom.csv \
  tests/data/hard_idle_seed121_29_v046_watch.log --misses 3
```

The physical watch still needs the v0.46 build installed and played.
The production v0.46 build entered gameplay in the vívoactive 5 simulator;
its short smoke run recorded three performance samples and no IQ crash.
