# Controlled ROM and Garmin simulator replay, v0.39

A fixed-seed Easy route in normal orientation drove the user's ROM and a
normal-speed Garmin simulator build with the same scripted inputs. The ROM's
frame is normalized by adding 16. One scripted watch move at ROM frame 3700
is delayed one frame to account for the measured Game Boy input delay.

**All 41 score and miss-start events through score 38 matched** by frame,
score or miss value, and RNG counter. The three misses started at active
frames 2714, 4065, and 4988. The replay covered 5,615 ROM frames. The
second branch caught characters in two different lanes before the third
miss, extending the previous score-32 replay.

This is evidence for one deterministic route. It does not prove one-to-one
behavior for other seeds, Hard mode, later bonuses, or every fish and cannon
interaction. The clock display change in v0.39 does not affect game state.

Evidence: `work/rom_audit/comparison/easy_bot_v039_38_watch.log`,
`easy_bot_v039_38_rom_events.csv`, `easy_bot_v039_38_inputs.csv`,
`easy_bot_route_38.csv`, and `work/verify_side_by_side_events.py`.
