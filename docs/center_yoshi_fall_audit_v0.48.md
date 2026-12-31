# Center-ship Yoshi fall-height audit, v0.48

The v0.47 actor-state comparison checked kind, lane, source, state, and age,
but not rendered pixel positions. The watch height lookup treated a Yoshi
launched from the center ship as a side-ship Yoshi. Its selected path could
end after 32 ages even though the center-ship Yoshi keeps falling until
about age 144. This made its drawn height stop early or start far from the
ROM position, depending on lane.

The user-supplied ROM was run in normal orientation with fixed starting RNG
states and a catch hook so center-ship launches could be observed. Five
starting RNG indices yielded 1,165 OAM top-pixel observations in all three
lanes. A separate run allowed a center-ship Yoshi to miss, supplying ages
141–143. The observed ages cover every age from 1 through 143. At the same
age, the three lanes use the same top height. There is one one-pixel OAM
outlier at age 38; all other recorded heights agree with the new path.

The watch now selects this measured 144-entry path for center-ship Yoshi.
Against the sampled ROM OAM, the old lookup had mean absolute top-pixel
errors of 20.5, 2.8, and 31.7 Game Boy pixels in lanes 0, 1, and 2.
The new table matches 1,164 of 1,165 samples exactly and differs by one
pixel on the remaining sample. This corrects the vertical drawing path; it
does not change spawn, catch, score, or RNG rules.
An accelerated v0.48 simulator run reached score 120 without an IQ crash
and matched all 116 recorded score/RNG events through that score. The
production build also entered gameplay in a short vívoactive 5 simulator
smoke test without an IQ error.

```sh
python3 tools/verify_center_yoshi_fall.py \
  source/FallHeights.mc tests/data/center_yoshi_oam_v048.csv.gz
python3 tools/verify_long_route.py \
  tests/data/easy_hard_same_seed_star_route_events.csv \
  tests/data/auto_catch_score120_v048_watch.log --through-score 120
```

The trace identifies the upper OAM tiles for Yoshi. It does not compare
horizontal sway, tile poses, sprite priority, redraw cadence, or hardware
smoothness. The state-2 age-zero transition had no matching Yoshi upper tile
in the sampled frame; its first visible height is verified from age one.
