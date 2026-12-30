# Same-seed Easy and Hard route through score 1,000

The user-supplied ROM was started in Easy and Hard with the same RNG state
(table index 121, frame counter 29). Three ROM collision branches were hooked
so ordinary parachutists always counted as caught and the miss counter could
not end the round. Bonus kind 6 was caught; other bonus items kept their ROM
behavior. This is an altered research route, not a normal-play result.

Each mode reached score 1,000 after 43,028 gameplay frames and produced 832
score and miss change events. The event CSVs were byte-identical. Each frame
also recorded score, RNG state, bonus state bytes C310–C319, and the full
8-byte record of each active object slot. These 43,028-frame traces were also
byte-identical (SHA-256
`d2598e8d71431263fbc32a6f6ed1ae099a4b8405350e5d752779410b23e95b02`).
One compressed trace and the shared event list are in `tests/data`.

This supports using the same score and spawn tables for Easy and Hard on the
observed route. It does not cover missed catches, player lane input, fish
rescue, or every RNG start. Those branches still need paired normal-play or
controlled-event traces. The initial 256-menu-delay audit is recorded in
`docs/opening_rng_audit_v0.42.md`.
