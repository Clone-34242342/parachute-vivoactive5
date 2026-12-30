# Opening Easy and Hard spawn audit (v0.42)

The user's observation was that the watch seemed to start with two falling
Toads more often than the original Game Boy game. The first two launch
decisions were compared before changing the watch code.

## ROM sample

The user-supplied ROM was started from the same saved menu fixture 256 times
in Easy and 256 times in Hard. The final menu A press was delayed by 0–255
Game Boy frames. Each run then advanced 210 gameplay frames with no boat input
or catch cheat. The CSV files in `tests/data/opening_menu_delay_{easy,hard}.csv`
record the initial RNG bytes, first two spawn frames and kinds, whether two
ordinary Toads overlapped, and the maximum number of live objects. Kinds are
0 ordinary Toad, 1 Yoshi, 2 DK Jr., and 3 cannon-bound Toad.

| Result | Easy | Hard |
| --- | ---: | ---: |
| First ordinary Toad | 118/256 | 118/256 |
| First two spawns both ordinary Toads | 69/256 | 69/256 |
| Two ordinary Toads overlapped in the first 210 frames | 86/256 | 86/256 |
| First two spawn decisions reproduced by the watch rules, given the same seed | 256/256 | 256/256 |

The watch-rule comparison used a Python replay of the RNG, lane correction,
occupancy check, and spawn-history masks from the Connect IQ source. It was
not 512 separate Garmin simulator runs. The Easy and Hard ROM opening outcomes
matched for every paired RNG state in this sample. This establishes their
opening behavior for these starts, not that their later gameplay is identical.

## Seed difference and fix

The watch previously chose the RNG table index and frame counter with two
separate `Math.rand()` calls. In 256 sampled Garmin simulator seed pairs, the
watch's opening rules predicted 99 first-two-ordinary-Toad starts. The ROM
menu sample had 69. The ROM updates the two bytes together on each menu frame:
table index becomes `(5 × index + 17) mod 256`, and the frame counter rises by
one. All 256 delayed menu starts followed the orbit through the measured
fixture pair (index 121, counter 29).

`RomRandom.reseed()` now chooses one random menu phase on that orbit. A Garmin
simulator probe of 63 new seed pairs confirmed all 63 were on it. The probe
then hit its watchdog because it deliberately reseeded hundreds of times in
one initialization; production reseeds once per new round. Projecting 256
sampled `Math.rand()` outputs through the new mapping predicted 65
first-two-ordinary-Toad starts, close to the ROM's 69. This projection is not
a measured distribution of 256 production rounds on watch hardware.

The v0.42 PRG built successfully. A normal-screen simulator play run reached
gameplay with two performance samples (53–61 ms average callback gap, 0–2 ms
draw time) and no IQ error. Device behavior and other ROM startup states have
not yet been sampled. Later Easy/Hard event branches still require separate
traces; this audit covers the opening window only.
