# ROM-to-watch coverage through v0.45

This is the current evidence map for the goal of matching Modern Parachute.
A verified result applies only to the seeds, inputs, modes, and frames named
here. The app is not yet a proven one-to-one port.

| System | Verified evidence | Remaining comparison |
| --- | --- | --- |
| Opening RNG and ordinary spawns | 256 ROM menu timings in each mode; a replay of the watch rules matched the first two decisions for every sampled seed. The old independent watch seed draws overproduced two-Toad openings; v0.42 uses a paired menu-phase seed. [Opening audit](opening_rng_audit_v0.42.md). | Other hardware startup states, later spawns across many seeds, and an on-watch opening-frequency sample. |
| Easy versus Hard | With the same seed, 43,028 frames of object and bonus state were identical through score 1,000 on an altered auto-catch route. [Mode route audit](mode_route_audit_v0.42.md). | Normal player input, misses, fish rescues, and hazard branches in Hard. |
| Scoring and long sessions | The altered ROM route reached 1,000. A v0.45 watch-model comparison matched score and RNG counter through 632 after correcting the score-595 spawn side. A deterministic Easy controller replay matched all 137 ROM score events and three miss onsets through its final miss at score 141. [Threshold spawn audit](score_threshold_spawn_audit_v0.45.md). | The [input relay audit](input_relay_audit_v0.42.md) found variable touch delivery and clock drift in live comparisons. Extend the v0.45 altered route to 1,000 and normal mirrored sessions toward 1,000. |
| Catch windows | Direct ROM sweeps measured long Toad, short Yoshi, and DK Jr. arrival/departure frames. [Catch window audit](rom_catch_window_audit_v0.40.md). | Middle-depth Yoshi, cannon return, fish-assisted catch, hazards, and watch input timing at boundary frames. |
| Character motion and art | ROM-derived fall heights and sprites are implemented. Three full cannon-entry Toad paths and three cannon spark stages were sampled; the simulator uses those positions. [Animation audit](animation_audit_v0.41.md). | Automated per-frame pixel and OAM comparisons for every character, pose, source, lane, and score speed. The ROM draws near 60 Hz; Garmin timer callbacks measured about 20 Hz in simulator. |
| Miss reaction and fish | Sampled miss clearing, lane-specific timings, and one fish rescue were implemented in earlier audits. | Full stage timing and animation for each character and lane, fish position and collision boundaries, repeated misses, and recovery input alignment. |
| Cannon and bonuses | The star-only altered route exercised score thresholds through 1,000; cannon entry and spark drawing were traced. The deterministic route matches a queued cannon through one miss. Additional ROM probes measured late and early cannon waits, including a launch during a miss, in Easy and Hard. [Cannon wait audit](cannon_wait_audit_v0.44.md). | Reproduce the forced early-miss branches in the watch model. Other cannon target choices and launch timings, Boo/bomb/heart behavior, bonus occupancy and RNG consumption after missed or caught specials. |
| Controls, persistence, and hardware | Prior user play confirmed v0.40 ran on the watch. The production v0.45 build entered gameplay in the Garmin simulator with no IQ crash in a short smoke test. | Install and play v0.45 on the watch to test touch modes, buttons, pause/resume, saved scores and stars, vibration, round display, and battery/frame pacing. Walking control was removed from the menu at the user's later direction. |

The next ROM audit should replay a normal, same-seed Easy and Hard input route
and log each object's state change, player lane, score, RNG state, and fish and
cannon state. Compare at the first mismatch, including frames spent in miss
reactions. The controller relay also needs timing calibration so its own click
latency cannot be mistaken for a game-rule difference.
