# Parachute known issues and test status, v0.33

## Build status

- **Confirmed installed:** v0.31 on the vívoactive 5; file readback matched the build. The user subsequently said the controls felt good, but there is no new watch log for a repeated swipe test.
- **Built and staged on the Steam Deck:** v0.33. It compiled and opened gameplay in the Garmin simulator without an IQ error. The watch was not connected at the last USB check, so v0.33 has not been installed or played there. v0.32 was an intermediate build and is superseded.
- **Test-only builds:** fixed-seed Easy and Hard simulator builds. Their deterministic results apply to the specified ROM replay, not every play session.

## Issues changed and directly tested

| Area | Change | Direct evidence and limit |
| --- | --- | --- |
| Touch swipe opening Pause | The watch converted a left-to-right gesture into key code 5; v0.31 consumes it during Touch and Touch Flick gameplay, leaving the top button for Pause. | The v0.30 watch log showed `INPUT key 5 state 1 buttons false` immediately before Pause. v0.31 was installed and read back byte-for-byte; the user reported satisfaction. A deliberate repeated-swipe v0.31 watch log has not been collected. |
| Touch drag responsiveness | Touch moves on the first delivered drag; Touch Flick moves after 24 screen pixels and filters its later swipe callback. Long touch does not open Pause. | Garmin simulator traces showed movement before release and one movement for the tested drag. Actual multi-finger priority and stationary touch-down cannot be established from Connect IQ's event callbacks. |
| Round menu and orientation | Menu labels moved inward, the Pause Control row displays the active mode, and sideways artwork is pre-rotated instead of rotating the full frame. | Garmin simulator screenshots and prior user play. The v0.13 watch log measured 150 ms average rotated draw before pre-rotated assets; a later v0.14 watch log measured about 36 ms average. Every current sideways menu/control path has not been retested on hardware. |
| Basic crash recovery | Earlier IQ crash was fixed; later builds launch, play, miss, and enter Pause. | User reported normal watch play after the earlier crash; v0.33 simulator opened gameplay without an IQ error. Long sessions and all special branches remain untested. |
| ROM score and spawn model | ROM's 256-byte random table, index update, draw stride, 16-step spawn timer, score-indexed weights/cap/speed, adjacent-lane rule, and 27 launch-history masks are implemented. | A 184-frame/9-draw RNG check and deterministic event comparisons. One Easy replay matched 8/8 observed spawns and 3 miss starts; one Hard replay matched 7/7 spawns and its first two miss starts/ends. Side-by-side fixed-seed runs matched observed score/miss frames and RNG counters in Easy idle, Hard idle, a one-move Easy branch, and a two-move Easy branch with four catches before its miss. Other seeds, scores, and inputs remain open. |
| Cannon Toad scheduling | Removed the extra falling state, freed its hidden waiting state from the active spawn count, let its countdown and RNG draw continue during a miss, and kept the pre-miss spawn timer. | ROM state and RNG traces located the cannon draw at ROM frame 1086, counter 36, pre-draw index 174. The fixed Easy replay then matched its next three spawns. The Hard timer correction matched all seven observed Hard spawns in one replay. Cannon hitboxes and all firing branches are not verified. |
| Character fall motion | Added ROM-extracted Toad, Yoshi and DK Jr. sprites, sway cycles, five height paths, and separate boat catch versus water/fish ages. | 354 measured launch transitions; 205,715 of 205,717 sampled fall OAM y values matched lookup heights; 111 Toad, 209 Yoshi and 28 DK Jr. pose/offset ages matched sampled traces. Spawn artwork and all simultaneous-actor cases remain open. |
| Fish movement and bounce | Added ordinary and miss-route Cheep Cheep phases, discrete rescue-lane gate, and a 104-frame bounce path. | 2,444 normal-route frames, 5,598 miss-route phase/x frames, rescue probes across Toad lanes and character kinds, and sampled bounce-arc checks. Contact timing and repeated bounce outcomes need more branches. |
| Water miss and Lakitu | Added lane-dependent/variable miss durations, splash and swimmer sprites, panic/lift paths, Lakitu cloud/line motion, and clearing surviving drops during the reaction. | 18 ROM miss branches; 1,080 splash, 2,298 swimmer, 1,242 recovered-character, 2,910 visible and 2,184 hidden Lakitu OAM-frame checks. Simulator runs completed the reaction. The user previously reported that the watch reaction still looked wrong; final hardware visual comparison is pending. |
| Bonus and HUD | Added ROM score digits/font, character-specific miss icons, clock, star count, eggs, heart balls, Boo, Bob-omb and high-score milestones. | ROM bonus probes at score 200 with and without a miss; a simulator build rendered the heart trio without crashing. The digit artifact was removed by rebuilding numerals from tile data. Full bonus RNG order, miss-icon removal order, and every HUD/bonus state remain unverified. |
| Performance | Replaced full-frame sideways rotation and reduced some rendering costs; added watch timing logs. | Watch logs measured the old 150 ms rotated draw and later ~36 ms draw. A newer watch log averaged ~100 ms callback gaps and ~23–29 ms draw with 2–4 drops, but still had occasional gaps over 200 ms. Busy-scene lag is not fixed conclusively. |
| Side-by-side controller test | Opens the user-provided ROM and a fixed-seed Garmin test build in Easy or Hard; relays DualSense left/right to both and records inputs. | The harness now prevents duplicate SDL input, renders PyBoy independently of window focus, retries the Garmin menu click, and sends gameplay clicks asynchronously. Scripted right/right inputs differed by at most one RNG-counter frame in one Easy run and three in one Hard run; a corrected capture shows both boats in the right lane. Long-session event synchronization and a person's live controller presses remain untested. |

## Implemented but not adequately verified on the watch

- v0.33 cannon and Hard miss-timer changes; the watch still has v0.31.
- Touch Flick rapid repeated gestures, simultaneous fingers, sideways touch mapping, and top/bottom button behavior in both rotated orientations.
- Save/resume of an active round, independent control preference, high scores and earned stars across app exits and watch restarts. An isolated simulator check showed Resume Round opens Pause without advancing frames; that is narrower than full persistence verification.
- Catch rumble strength and frequency on the watch.
- All three character-specific miss reactions, fish rescues, cannon returns, bonuses, clock, and miss icons together during long real play.

## Known open or approximate behavior

- The app is not one-to-one across all ROM states. Spawn sprite paths, ship and character arcs, some projectile collisions, cannon target timing, bonus RNG consumption, fish-impact edge cases, and simultaneous actors still need frame-by-frame differential work.
- The production initial RNG seed comes from the watch, not the ROM's original hardware startup state. Matching one fixed test seed does not imply matching every session's events.
- Stationary taps arrive on Garmin's tap callback, which the simulator emits on release; Connect IQ exposes no raw stationary touch-down callback or independent multi-finger IDs. Rapid two-finger behavior needs an on-watch test and may be limited by firmware events.
- The user's requested walking control was removed from menus at their direction because it did not work reliably. It remains unimplemented as an active option.
- The original game music has not been ported, and this app currently has no sound output. Only short catch vibration is implemented.
- Hardware timing still shows occasional long gaps, and visual/audio equivalence with the Game Boy is not established.
