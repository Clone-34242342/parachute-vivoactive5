# Long-session ROM probe

The user's Game Boy Color ROM was run in PyBoy ten times: five Easy and five
Hard sessions. Each reached 1,000 points. The sessions took 49,440–51,931
emulated frames each and produced 19,560 logged events in total. At the
recorded wall-clock rate, the parallel runs processed 934–973 emulated frames
per second each. Per-session summaries and the score-100 through score-1000
milestones are in `work/rom_audit/score1000_ten/summary.json`.

These are **ROM exploration runs**, not mirrored watch sessions. The probe
forces ordinary catch collisions and disables miss-counter increments so it
can keep observing later branches. It does not force catches for hazards. This
changes gameplay, so event frequencies and timing from these runs cannot be
assumed to match a human-played game. The script is `outputs/parachute_probe.py`;
per-session event CSVs and milestone snapshots are under
`work/rom_audit/score1000_ten/`.

The controlled side-by-side replay still uses unmodified ROM collision and
scoring behavior. With the same scripted Easy inputs, the watch simulator and
ROM currently match score events through 21 points by frame and RNG counter,
apart from a one-frame/one-counter difference at score 20. The first two miss
starts, after score 21, also match by frame and RNG counter. The cannon miss
recovery matches the ROM's RNG counter and index, and the next three regular
spawns match by frame, kind, lane, counter, and index. The cannon hold time is
still an empirical rule for this branch. These results do not establish
parity through 1,000 points.
