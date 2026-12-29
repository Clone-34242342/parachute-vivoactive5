# Demo Play simulator check, v0.37

A simulator-only build ran Demo Play at ten times the normal game-frame rate
for 130 seconds in normal orientation. It reached score 1,825 with zero
misses and no Connect IQ crash. The boat changed lanes as characters were
caught. A screen tap paused the demo; the pause menu displayed **DEMO PAUSED**
and **RESUME DEMO**. Screenshots show the original-font clock beneath the game.

This acceleration is only in the test build. The packaged watch app runs at
normal elapsed-time speed. The physical watch has not yet been tested with
Demo Play, and this test does not prove that every possible RNG branch is
perfectly handled.

Evidence: `work/rom_audit/demo_test/watch.log`, `playing.png`, and
`paused.png`. The test harness is `work/test_demo_sim.py`.
