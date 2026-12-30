# Modern Parachute catch window audit

I swept the boat's arrival and departure frame around three natural catches in
the user-provided ROM, with ordinary collision code unchanged. These are
active Game Boy frames. In the test harness, a direction press changes the
boat lane on the following frame.

| Sample | First catch frame | Last successful late catch | First too-late press | Catch ages |
| --- | ---: | ---: | ---: | ---: |
| Short-path Yoshi | 142 | 145 | press 145, boat moves 146 | 29–32 |
| Long-path Toad | 368 | 369 | press 369, boat moves 370 | 223–224 |
| DK Jr. | 1758 | 1761 | press 1761, boat moves 1762 | 29–32 |

Leaving the lane one frame before the first catch prevented each catch.
Leaving on the first catch frame was already too late: the ROM had credited
the point. The threshold implementation in `Main.mc` agrees with these
samples: catch begins at fall age 29, 125, or 223, while the water/fish branch
begins at age 32, 128, or 224. A middle-depth Yoshi therefore has ages
125–128, although this audit did not sweep a middle-depth sample.

At 59.73 Game Boy frames per second, four frames span about 67 ms and two
frames about 33 ms. Score-dependent two-age steps can compress those ranges
in wall-clock frames. At the time of this v0.40 audit, the Garmin app redrew
on a 100 ms timer; v0.41 and later request 50 ms redraws while simulation
remains tied to elapsed time. Its `onTap` callback also comes after a quick
touch is released, per Garmin's [InputDelegate documentation](https://developer.garmin.com/connect-iq/api-docs/Toybox/WatchUi/InputDelegate.html).
`onDrag` can move on an intermediate drag event, and physical buttons remain
another control option. The ROM thresholds are correct in this sample, but
the watch's input and display cadence can make an edge catch feel late.

Reproduce with `work/audit_catch_window.py`. The DK arrival sweep uses a
modified route that holds the boat in the center lane after frame 1738,
then presses right at frames 1753–1762. This avoids the ROM's movement
cooldown after consecutive directions on the original route.
