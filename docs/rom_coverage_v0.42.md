# ROM-to-watch coverage through v0.47

This is the current evidence map for the goal of matching Modern Parachute.
A verified result applies only to the seeds, inputs, modes, and frames named
here. The app is not yet a proven one-to-one port.

| System | Verified evidence | Remaining comparison |
| --- | --- | --- |
| Opening RNG and ordinary spawns | 256 ROM menu timings in each mode; a replay of the watch rules matched the first two decisions for every sampled seed. The old independent watch seed draws overproduced two-Toad openings; v0.42 uses a paired menu-phase seed. [Opening audit](opening_rng_audit_v0.42.md). | Other hardware startup states, later spawns across many seeds, and an on-watch opening-frequency sample. |
| Easy versus Hard | With the same seed, 43,028 frames of object and bonus state were identical through score 1,000 on an altered auto-catch route. [Mode route audit](mode_route_audit_v0.42.md). | Normal player input, misses, fish rescues, and hazard branches in Hard. |
| Scoring and long sessions | The v0.47 altered automatic-catch route matched all 832 score/RNG counter events through score 1,000. A normal Easy replay matched 137 score events and three miss starts through score 141; a Hard idle replay matched one score and three miss starts. [Special-actor audit](special_actor_audit_v0.47.md). | The [input relay audit](input_relay_audit_v0.42.md) found variable touch delivery and clock drift in live comparisons. Extend normal mirrored Easy and Hard sessions toward 1,000 and compare object positions and animations. |
| Catch windows | Direct ROM sweeps measured long Toad, short Yoshi, and DK Jr. arrival/departure frames. [Catch window audit](rom_catch_window_audit_v0.40.md). | Middle-depth Yoshi, cannon return, fish-assisted catch, hazards, and watch input timing at boundary frames. |
| Character motion and art | ROM-derived fall heights and sprites are implemented. Three full cannon-entry Toad paths and three cannon spark stages were sampled. A v0.47 altered-route check matched ordinary actor kind, state, age, and available lane/source fields on 42,695 uniquely aligned frames through score 1,000. [Special-actor audit](special_actor_audit_v0.47.md). | Automated per-frame vertical-position, sprite-pose, and OAM comparisons for every character, source, lane, and score speed, including 277 watch frames that could not be uniquely aligned. The ROM draws near 60 Hz; Garmin timer callbacks measured about 20 Hz in simulator. |
| Miss reaction and fish | Sampled miss clearing, lane-specific timings, and one fish rescue were implemented in earlier audits. | Full stage timing and animation for each character and lane, fish position and collision boundaries, repeated misses, and recovery input alignment. |
| Cannon and bonuses | The altered route exercised score thresholds through 1,000 and matched 21,728 visible cannon, star, and bonus actor records on 42,695 aligned frames, including target lanes. The deterministic route matches a queued cannon through one miss. Additional ROM probes measured late and early cannon waits, including a launch during a miss, in Easy and Hard. [Special-actor audit](special_actor_audit_v0.47.md). | Reproduce the forced early-miss branches in the watch model. Other cannon target choices and launch timings, Boo/bomb/heart behavior, bonus occupancy and RNG consumption after missed or caught specials. |
| Controls, persistence, and hardware | Prior user play confirmed an earlier build ran on the watch. Normal Easy and Hard v0.47 simulator replay builds ran without an IQ crash; the production build entered gameplay in a short vívoactive 5 simulator smoke test without an IQ error. | Install and play v0.47 on the watch to test touch modes, buttons, pause/resume, saved scores and stars, vibration, round display, and battery/frame pacing. Walking control was removed from the menu at the user's later direction. |

The next ROM audit should replay a normal, same-seed Easy and Hard input route
and log each object's state change, player lane, score, RNG state, and fish and
cannon state. Compare at the first mismatch, including frames spent in miss
reactions. The controller relay also needs timing calibration so its own click
latency cannot be mistaken for a game-rule difference.
