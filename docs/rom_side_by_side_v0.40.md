# Parachute v0.40 fish rescue and mode audit

The user-provided ROM and a normal-speed, fixed-seed Garmin simulator build
received the same Easy-mode route. The unmodified ROM collision code caught
and missed actors naturally. All **43 score and miss-start events through
score 40** matched by active gameplay frame, score or miss value, and ROM RNG
counter. This includes a right-lane fish rescue at frame 5116, score 40 at
5146, and the following miss at 5166. The earlier watch model incorrectly
recorded a miss at 5116.

The ROM holds Cheep Cheep's station timer for 13 frames after each fish
bounce. Two pauses during one station visit delayed its next phase by 26
frames. After the miss reaction, the ROM reloads a 240-frame station timer;
the old watch model kept using its initial 256-frame timer. The updated
fish model incorporates both measured rules. `tests/data` in the public
source repository contains the paired replay and input route.

Easy and Hard used byte-identical 101-record score tables. I also selected
the ROM's Hard menu explicitly, set both modes to the same active-game RNG
state, and ran an altered collision probe that automatically caught ordinary
parachutists. Gameplay RAM `C200:C2FF` matched every frame through score
150; tracked score, spawn scheduler, speed, fish, and miss state matched
through score 300. These are controlled observations, not a proof of complete
mode equivalence. The watch's previous Hard-only `3`-pixel bonus fall step
was unsupported by those results and has been removed.

The catch-window sweep is documented separately in
`rom_catch_window_audit_v0.40.md`. The watch's touch callback and redraw
cadence remain possible causes of perceived late catches, even where the
collision age threshold matches the ROM. Further branches, especially
post-300 bonuses and normal Hard play, still need paired tests.
