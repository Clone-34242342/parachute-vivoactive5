# v0.41 animation audit

The production app was redrawing once per 100 ms, about 10 frames per second.
The Garmin simulator clamps shorter `Timer.Timer` periods to about 50 ms:
both 17 ms and 1 ms requests produced roughly 50–54 ms callback gaps. A
separate `WatchUi.animate` experiment triggered drawings about 40 ms apart,
but did not advance the game model between timer callbacks. The candidate
uses a 50 ms timer and advances the ROM model by elapsed wall time, preserving
the approximate 59.73 Hz game clock. The fish-jump display counter now uses
game frames rather than timer callbacks. The simulator measured 0–2 ms draw
times and showed no IQ error in a 23-second normal-orientation smoke run.
The PRG was sent to the watch's hidden Connect IQ app folder over MTP. The
device reported the expected new file size (346300 bytes). Hardware frame
pacing and battery cost still need a play test after USB disconnection.

The cannon-bound Toad was previously drawn at a fixed cannon position
throughout its 112-age entry state. Three ROM OAM occurrences have identical
per-age x, y, and pose values for ages 0–111. `CannonEntryPath.mc` now uses
those exact positions. The three sampled Toad pose sprites match the ROM
pixels; the one-frame narrow entry sprite differs by two pixels from the
existing shared bitmap and remains to be corrected.

The cannon spark uses three ROM OAM tile layouts, visible during firing ages
0–10, 11–19, and 20–28. Its measured sprite origins are (125,78), (122,75),
and (120,73). The previous app drew only two poses at one origin and showed
a spark during the Toad's entry state, when the ROM shows none. The candidate
uses all three extracted poses at their ROM positions and times.

This addresses a major cannon animation error and reduces visible position
jumps for Toad, Yoshi, and DK Jr. The ROM still draws at roughly 60 Hz; the
timer-driven Garmin build is about 20 Hz in the simulator. Full falling and
cannon-flight frame comparisons on watch hardware remain open.

The side-by-side controller tool also had a 16-frame startup offset: ROM
events occurred 16 frames before the watch model's events at the same RNG
counter. After correcting the offset and replaying the recorded input sequence
at aligned frames, both models matched score and RNG counter through score
136. Their first two misses also occurred at matching scores and RNG counters
(127/140 and 136/225). The simulator then incurred another miss and ended its
round while the ROM continued to score 141. The watch model's game-frame log
does not count frames spent in a miss reaction; raw frame numbers therefore
cannot be compared across a miss. The controller relay and miss recovery still
need a closer audit before claiming full-session parity. Around score 100,
some ROM score event frame numbers are one greater than the watch's despite
matching RNG counters; this may reflect the ROM's own occasional frame stall.
The later [input relay audit](input_relay_audit_v0.42.md) found variable touch
delivery and test-clock drift, so the extra miss cannot yet be attributed to
the game model.
