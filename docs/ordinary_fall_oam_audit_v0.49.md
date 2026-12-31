# Ordinary falling-position audit, v0.49

The v0.48 center-ship Yoshi fix corrected a vertical path. A wider audit
then compared the ROM's upper sprite tile with the watch's horizontal and
vertical drawing formulas for ordinary Toad, Yoshi, and DK Jr. Five fixed
RNG indices were run in Easy mode for 18,000 frames each with a catch hook.
Only observations with one unambiguous upper-tile height for the actor's
kind and lane were retained. The fixture contains 143,243 observations and
covers all 27 kind/source/lane combinations. About 25,564 actor observations
were excluded because OAM could not be paired uniquely.

The height tables matched 143,234 observations exactly. Eight outliers were
one pixel and one was two pixels. The old Yoshi horizontal-sway formula used
a 224-age cycle for every source and lane. The ROM instead uses 224 ages for
a long fall, 128 for a middle fall, 32 for a short fall, and 144 for a
center-ship fall. Each cycle has eight equal pose/sway segments. The old
formula disagreed with 14,502 sampled Yoshi horizontal positions. The v0.49
formula matches all but one sampled Yoshi position; across every ordinary
actor it matches 143,240 of 143,243 positions exactly. The other two
horizontal outliers are Toad samples at one ROM frame.
An accelerated v0.49 simulator route reached score 120 without an IQ crash
and matched all 116 recorded score/RNG events through that score. The
production build entered gameplay in a short vívoactive 5 simulator run
without an IQ error.

```sh
python3 tools/verify_ordinary_fall_positions.py \
  source/FallHeights.mc tests/data/ordinary_fall_oam_v049.csv.gz
python3 tools/verify_long_route.py \
  tests/data/easy_hard_same_seed_star_route_events.csv \
  tests/data/auto_catch_score120_v049_watch.log --through-score 120
```

This test checks the OAM upper tile's left and top coordinates against the
drawing formulas. It does not compare the bitmap pixels, sprite priority,
state-1 launch path, catch timing, miss reaction, or watch redraw cadence.
The route alters catches and uses one RNG counter phase. These limits still
matter for a one-to-one gameplay and animation claim.
