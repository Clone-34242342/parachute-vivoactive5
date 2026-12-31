# Parachute v0.49 for vívoactive 5

This repository contains the Connect IQ source and graphics for the current
watch build. The v0.49 build corrects Yoshi's fall sway timing in each lane.
The v0.47 rules passed the long altered-route check and normal Easy and Hard
simulator replays. The v0.49 production build entered gameplay in the
vívoactive 5 simulator without an IQ error; it awaits a physical watch test. The
original Game Boy ROM and the private Garmin developer key
are not included. The extracted game artwork remains the property of its
rights holders; this repository does not grant a license to that artwork.

The recorded fixed-seed Easy replay matches 43 score and miss-start events
through score 40. See `docs/rom_side_by_side_v0.40.md` and the replay files
under `tests/data`. To check those files, run:

```sh
python3 tools/verify_side_by_side_events.py \
  tests/data/easy_bot_v040_40_rom_events.csv \
  tests/data/easy_bot_v040_40_watch.log
```

This Connect IQ watch app uses graphics extracted from the ROM supplied by the
user. The 160 × 144 Game Boy scene is enlarged to 320 × 288 and centered on
the 390 × 390 round display. Some outer sky and water fall behind the curve;
the boat and three catch lanes remain visible. Menus use an uppercase and
lowercase bitmap font extracted from the supplied ROM.
The boat artwork includes the three ROM pixel rows previously clipped from
the top of Mario's cap.

## v0.49 Yoshi sway timing

Yoshi's horizontal movement now follows the ROM's 224, 128, 32, or 144-age
cycle according to its fall path. Across five altered ROM routes, the old
formula missed 14,502 sampled Yoshi horizontal positions. The new formula
matches all but one; across all ordinary characters, 143,240 of 143,243
sampled horizontal positions match. The same audit matched 143,234 vertical
positions. See `docs/ordinary_fall_oam_audit_v0.49.md` for coverage and
limits.
The accelerated v0.49 simulator replay still matched all 116 recorded
score/RNG events through score 120.
An additional [falling-pose audit](docs/fall_pose_oam_audit.md) matched
143,238 of 143,243 ROM upper-tile signatures and found exact pixel matches
for nine isolated ordinary fall bitmap exemplars.

## v0.48 center-ship Yoshi fall

The watch previously used a side-ship Yoshi height path for center-ship
launches, placing Yoshi up to 37 Game Boy pixels from the sampled ROM top
position. A new center path matches 1,164 of 1,165 observed ROM OAM heights
at ages 1–143 across all three lanes; the remaining sample differs by one
pixel. See `docs/center_yoshi_fall_audit_v0.48.md` for the route and limits.
An accelerated v0.48 simulator run reached score 120 without a crash and
matched all 116 recorded score/RNG events through that score.

## v0.47 star target and special-actor audit

A frame-by-frame comparison found one star shot targeting the wrong lane near
score 630, despite matching score events. The ROM handles the catch and
regular spawn eligibility before choosing that star lane. The watch now
preserves that order when a catch crosses a score-table threshold. On the
altered automatic-catch route, the updated test build matches all 832 score
events and 21,728 visible cannon, star, and bonus actor records on 42,695
uniquely aligned frames through score 1,000. See
`docs/special_actor_audit_v0.47.md` for the precise scope. A normal Easy
replay still matched 137 score events and three miss starts through score
141. A no-input Hard replay matched one score and three miss starts.

## v0.46 long-route RNG order

The automatic-catch comparison now matches all 832 recorded ROM score and RNG
counter events through score 1,000. Three call-order issues caused the first
differences at scores 659, 705, and 991: the ROM chooses a regular spawn
before checking the next star shot; it does not retry a spawn after a cap
increase while bonus objects remain; and its spawn eligibility draw uses the
pre-catch object count even when the score table is updated after the catch.
The same route also matched 3,608 spawn-history mask changes through 1,000.
On 42,695 uniquely aligned frames, ordinary Toad, Yoshi, and DK Jr. kind,
state, age, and available lane/source fields matched the ROM as well.
See `docs/spawn_order_audit_v0.46.md`. This altered route cannot establish
one-to-one behavior for normal inputs, misses, fish, or hazards. A separate
normal Easy replay still matches 137 score events and three miss starts
through score 141; a no-input Hard replay matches one score and three miss
starts at the tested seed.

## v0.45 score threshold spawn timing

The ROM catches a character before choosing a regular spawn on frames that
raise the score to a new parameter-table entry. The watch model previously
used the old score table and old ship side on those frames. A fixed-seed
automatic-catch comparison diverged at score 600. The adjusted scheduler
matched the ROM's score and RNG counter through score 623, including that
transition. The deterministic normal-play replay still matched all 137 score
events through score 141 and all three miss starts. See
`docs/score_threshold_spawn_audit_v0.45.md`. These tests do not establish
one-to-one behavior for other seeds or branches.

## v0.44 cannon wait during a miss

The ROM can start cannon lane selection partway through a miss if a cannon
was already waiting. A shot can also fire during the reaction when its lane
becomes free. The model now carries the cannon's remaining wait and occupancy
state through the miss. ROM probes covered 23 forced misses across 32 seeds,
plus early and late cannon waits in Easy and Hard. The deterministic v0.44
simulator replay still matched all 140 score and miss onset events through
score 141. See `docs/cannon_wait_audit_v0.44.md`. Other seeds and real-watch
play remain open.

## v0.43 cannon retry after a miss

The ROM keeps a queued cannon shot active during a water reaction. Its cannon
routine chooses a random lane on every reaction frame, then launches the shot
on the first active frame after recovery. The watch model now carries that
pending shot through the miss and stores it in the saved round. A deterministic
simulator replay matched all 140 ROM score and miss onset events through the
third miss at score 141; the previous model diverged at score 136. See
`docs/cannon_miss_rng_audit.md`. This route does not cover other seeds or
longer games. The v0.43 build has not been installed on the physical watch.

## v0.42 opening and mode audit

The original ROM's menu advances its two RNG bytes together. The watch now
chooses a random phase on that measured sequence. In 256 delayed menu starts
per mode, the ROM began with two ordinary Toad spawns 69 times; the previous
watch seed generator predicted 99 such starts in a 256-seed simulator sample.
Given matching RNG states, an independent replay of the watch's opening rules
matched the first two ROM spawn decisions in all 256 Easy and all 256 Hard
samples. See
`docs/opening_rng_audit_v0.42.md` and `tests/data/opening_menu_delay_{easy,hard}.csv`.

An altered automatic-catch ROM route with the same RNG seed produced identical
Easy and Hard score, RNG, bonus-state, and active-object traces across 43,028
frames through score 1,000. This covers that route, not normal input or miss
branches. See `docs/mode_route_audit_v0.42.md`. The v0.42 build ran in the
Garmin simulator without an IQ error; installation and timing on a physical
watch are pending. [The coverage map](docs/rom_coverage_v0.42.md) separates
these results from the unverified branches. The
[input relay audit](docs/input_relay_audit_v0.42.md) records the earlier
desktop controller timing issue; the deterministic replay above isolated a
separate game-rule difference.

## v0.41 animation and cannon audit

The game now requests a redraw every 50 ms. The simulator delivered roughly
20 redraws per second, compared with roughly 10 in v0.40, with 0–2 ms draw
times in the measured run. Simulation still advances from elapsed time at the
ROM's approximate 59.73 Hz rate. The cannon-entry Toad now follows measured
ROM positions and poses, and the cannon spark uses three measured frames at
their matching positions and times. A corrected startup offset in the local
side-by-side test tool produced matching score and RNG counter through score
136 of the recorded controller replay. See
`docs/animation_audit_v0.41.md` for limits and details. The build was copied
to the watch over USB; real-device animation and battery timing still need
observation after disconnecting it.

## v0.40 fish timing and collision audit

The ROM pauses Cheep Cheep's timer for 13 frames after a bounce and uses a
240-frame station timer after a miss. The updated model matches the sampled
fish rescue at frame 5116; the previous build treated it as a miss. A paired
normal-speed replay now matches score 40 and the following miss. The ROM
catch-window sweep found only two valid frames for a long-path Toad and four
for a short-path Yoshi or DK Jr. See `docs/rom_catch_window_audit_v0.40.md`.

Easy and Hard share the extracted score table. A controlled same-seed ROM
probe found matching gameplay state through score 150 and tracked events
through score 300. The prior Hard-only bonus fall multiplier was removed;
normal Hard gameplay still needs broader side-by-side testing.

## v0.39 clock seconds

The on-screen clock now shows hours, minutes, and seconds with the ROM's
number tiles. Its wider blue panel stays within the round screen's safe
area in normal and sideways orientations.

## v0.38 score-threshold spawn audit

A fixed-seed ROM branch caught an actor on the same frame that score 30
increased the allowed active-object count from three to four. The ROM
launched a replacement immediately after that catch. The app now retries
the timed spawn after a catch when the score table raises the cap on that
frame. This also preserves the ROM random-table call order in the measured
branch. A normal-speed replay matched 35 score and miss-start events through
score 32. See `outputs/rom_side_by_side_v0.38.md`.

## v0.37 Demo Play

Choose Demo Play from the main menu to watch the boat automatically catch
characters and bonuses while avoiding bombs. A touch or physical button
pauses the demo. Demo points do not change your saved high scores or stars,
and starting a demo preserves a previously saved human round. The game HUD
shows the local time while the app is visible. Garmin controls the screen's
sleep state, so the game does not animate while the display is asleep.

## v0.36 longer paired replay

A fixed-seed Easy route now matches 32 ROM score and miss-start events through
score 30 by frame and RNG counter. See `outputs/rom_side_by_side_v0.36.md`.
The launch-age and early fish-bounce catch windows were corrected for that
route. Other seeds and later score branches remain under audit.

## v0.26 character motion audit

Four independent Easy/Hard ROM runs measured 354 completed ordinary launch
transitions across Toad, Yoshi, DK Jr., and cannon Toad. The first three
characters' pre-transition ages matched the watch's character, lane, and
ship-side limits within the ROM's one or two age-unit boundary. Cannon Toad
has a separate right-ship case: it launches for 112 age units toward the
right lane, rather than 80. That limit is now corrected. Sampled normal-screen
OAM poses and horizontal flip bits matched the watch's falling-pose cycles
for all three ordinary characters. These checks do not yet establish exact
spawn sprite paths or event-by-event parity.

## v0.27 fish rescue gate

The watch now uses Cheep Cheep's lane phase to decide whether a falling
character bounces. Crossing phases have no rescue lane, matching the ROM's
code 253. A 2,500-frame normal-route ROM trace matched the phase-to-code
table; controlled ROM branches confirmed the rescue decision for all three
Toad landing lanes and for Toad, Yoshi, and DK Jr. in the right lane. This
corrects false rescues when the fish is visibly between lanes. Fish motion,
impact timing, and repeat bounces still need broader frame-level comparison.

## v0.28 input and Pause menu

The Pause menu's Control row now shows the currently active mode, followed
by "Tap to change". Previously it showed the next mode that tapping would
select, which could make Touch and Buttons appear reversed. A long touch's
release is filtered from subsequent tap callbacks at the same position so
its release cannot choose a menu item or pause play. Physical keys remain
responsive. The watch logs input key codes and control mode at each key
event, plus touchscreen-caused pauses in Buttons mode, to diagnose any
remaining hardware-only double-tap issue.

## v0.29 ROM fall paths and collision ages

Falling character heights now come from five ROM OAM paths: Toad, three
Yoshi landing depths, and DK Jr. Across 205,717 visible ROM OAM samples,
205,715 matched the resulting table exactly; two isolated samples were one
pixel away from their age's dominant value. The old fitted curves differed
by up to five pixels. The app also separates the earlier boat-catch age
from the later water/fish decision age. Normal-screen Easy/Hard ROM traces
measured these boundaries across multiple scores and startup delays.
Spawn artwork and ship motion are still approximate, and timing around
simultaneous actors needs more direct differential checks.

## v0.30 touchscreen handling

During gameplay, swipes and flick callbacks never navigate to Pause. Touch
Flick now moves at the first delivered drag update after crossing 24 screen
pixels; its later swipe callback cannot move the boat again. Touch mode treats
the first drag callback as one half-screen input and filters the duplicate tap
at release. A stationary tap still uses Garmin's tap callback, which the
vívoactive 5 simulator emits on release. A physical button pauses Touch and
Touch Flick mode. Input logs include the active control mode and touch event.

## v0.31 gesture Pause fix

The vívoactive 5 reports some left-to-right touchscreen gestures as key code
5, without calling `onSwipe`. The v0.30 hardware log showed that event
opening Pause in Touch mode. During Touch and Touch Flick gameplay, key code
5 is now consumed; the top physical button pauses. Both buttons still
navigate menus. Buttons mode retains its top-left/bottom-right movement.

## v0.32 cannon timing and RNG

Cannon Toad now moves directly from its launch state into the cannon pose,
as the ROM does. The cannon's hidden waiting state no longer occupies an
active spawn slot. Its countdown and RNG lane draw continue during a miss,
until the ROM's stage-3 clear. In the normal-screen fixed-seed Easy trace,
the first eight spawn events now match the ROM exactly in frame, RNG counter
and index, character, and lane. The first three miss starts also match in
frame and RNG state. This covers one replay, not every score or seed.

## v0.33 Hard miss timer

The ROM keeps its regular spawn timer at the value from immediately before
the frame that starts a miss. The watch now restores that value on the miss
frame and preserves it through the water reaction. With the measured Hard
startup RNG state, seven of seven observed Hard spawns matched the ROM in
frame, RNG counter and index, kind, and lane; the first two Hard miss starts
and ends also matched. This is one fixed-seed, no-input Hard replay.

## Controls

- Main and Pause menus: top/bottom buttons or swipes change the yellow center
  selection; a tap selects it. Sideways rotation maps menu swipes to left/right.
- Touch mode: left/right half of the screen moves the boat. The top button pauses.
  A drag starts one move before finger release if the device delivers drag
  events. A stationary tap moves when Garmin delivers its tap event. A long
  touch cannot call Pause.
- Touch Flick mode: each directional flick moves one lane during the drag when
  Garmin delivers intermediate drag events. Separate quick flicks
  can move two lanes. The same directions follow the selected screen turn.
  A screen tap does not pause in this mode; the top button does.
- Connect IQ exposes tap, hold, drag, swipe, and key callbacks, but no raw
  stationary touch-down or independent multi-finger contacts. Two-finger
  behavior depends on which events the watch firmware delivers.
- Buttons mode: top moves left and bottom moves right. A tap opens Pause.
- Control mode is an app option saved independently of the round snapshot.
- Screen setting: Normal, Left Turn, Right Turn. Left Turn keeps top=left and
  bottom=right. Right Turn reverses them. In touch mode, the physical top or
  bottom half becomes left/right after a quarter-turn.
- Pause saves the round. It offers Resume, Control, Screen, Main Menu, and
  Save & Exit. Resume Round opens the paused menu with no game frames advanced
  until Resume is selected.
- Walking controls are absent while hardware behavior remains unverified.

## Gameplay and saving

Three character kinds, concurrent drops, ship movement, and stage-based
animations are present. The app now renders separate Cheep Cheep, swimming,
and cannon frames extracted from the ROM. It has fish bounce, water miss,
cannon return, egg, magic ball, heart, star, and Bob-omb paths. A catch gives
a short low-duty vibration.
An ordinary water miss now pauses regular play for a lane-dependent interval:
338 frames on the left, 257 in the middle, or 254 on the right in the sampled
Easy and Hard traces. Its stages use elapsed watch time, measured splash
tile positions, and separate Toad, Yoshi, and DK Jr. swimming and recovery
sprites. Lakitu's cloud and fishing line now follow their measured ROM OAM
path from entry through the lift. A cannon return now
rises along a measured ROM path, crosses toward a selected lane, then falls by
that lane. Its trigger timing and collisions with airborne characters still
need more work.
The 101-entry ROM score table controls the active-object cap, character
weights, ship position, and fixed-point object speed through score 999.
Regular character and lane selection use the ROM's 256-byte random lookup,
per-frame index update `(5 × index + 17) mod 256`, and table-draw stride.
The regular spawn timer now follows the ROM's
16-step underflow cycle, active-object cap, 50% gate when objects are present,
and rule that moves a repeated lane to an adjacent one. The initial seed and
some call sites still differ. The watch also uses the ROM's 27 four-byte
launch-history masks to suppress repeated character, ship-side, and lane
combinations. The masks shift on each regular spawn-timer underflow.

The current best scores are saved for Easy and Hard. Gallery stars are earned
at high scores 200, 400, 600, 800, and 1,000 in each mode, up to five per
mode. Pause saves score, misses, boat position, active objects and their stages,
spawn timing, and pending bonus shots. Previous save versions remain readable.
The gameplay HUD uses the ROM score numerals and character-specific miss
icons, plus a star counter and local clock. A heart removes one miss icon.
The numerals are assembled from ROM tiles, so passing characters cannot add
stray pixels to the score or clock. Menus use the ROM's complete uppercase
and lowercase pixel alphabet.
At score 200, 500, or 700 with a miss, three heart balls replace that hundred's
egg trio, matching the controlled ROM trace. Their launch is delayed roughly
ten game frames and waits for three free object slots.

This is **not yet a frame-exact ROM port**. The watch uses approximations for
some spawn gates, RNG, fish and cannon timing, projectile behavior, and some arcs.
The source audit describes what has been directly measured and what remains
to derive. The bonus rules follow the supplied ROM trace, Nintendo manual,
and Super Mario Wiki, but the visual and timing paths are still being checked.
Sideways gameplay draws pre-rotated original artwork directly; it no longer
rotates the full screen on every frame. During active play the
app writes a short timing line to the Connect IQ log about every ten seconds;
this is for measuring frame gaps and redraw cost on the watch.
Touch Flick moves on an intermediate drag callback when one is delivered;
the swipe callback is a fallback. Flick callbacks from the same gesture are
observed without moving the boat a second time.

## v0.17 timing audit

The 100 ms drawing timer now advances gameplay by elapsed Game Boy frames at
approximately 59.73 Hz. Skipped watch callbacks therefore advance the frame
counter and spawn countdown. Drawing remains paced by the watch timer. The
first regular spawn countdown starts at 16, matching the first spawn at the
17th active ROM frame in the fixed startup trace. A deterministic emulator
trace checked 184 consecutive ROM frames and nine random-table draws against
the index equations with no mismatch. Three fixed startup delays produced
separate repeatable gameplay traces, but event-by-event parity with the
watch simulation has not yet been established. The ROM's cannon artwork now
also appears beside the waiting Toad during the first 24 shot-age steps.
In six emulated button trials, the boat moved one ROM frame after the press.
Watch touch and button callbacks continue to move immediately without an
injected delay. The fish bounce path and sprites still need correction.

## v0.18 miss reset audit

The sampled Easy and Hard ROM traces confirm that a miss clears the failed object's
slot at once, holds the surviving object motion for 58 frames, then clears
those other slots at miss stage 3. At the end of the sampled 338-frame Easy
left-lane or 254-frame Hard right-lane sequence, the launch-history mask resets and the next active
frame can spawn a fresh character if its retained timer is zero. The watch
clears the other drops at frame 58, resets the mask, preserves the pre-miss
spawn timer, and starts a new branch.
The miss clock now also uses approximately 59.73 Game Boy frames per second.

## v0.19 character and replay audit

Frame-by-frame OAM traces revealed three different falling pose cycles. Toad
holds center/left/center/right for 14/42/14/42 character-age steps and repeats
every 112. Yoshi uses 28/84/28/84 over 224. DK Jr. uses 4/12/4/12 over 32.
Each now has three ROM-extracted sprites, including the horizontal flips, and
pre-rotated alternatives for the watch's sideways display. The pixel art is
enlarged at an integer 2× scale without stretching the narrower center pose.
The sampled ordinary Toad and DK Jr. spawns each have more tile/flip
transitions than the current eight-frame watch mapping; Yoshi has a distinct
egg phase. Spawn animation, horizontal drift, fish motion, and collision
timing still need more frame-level work before the whole experience can match
the ROM.

An Easy fixed-seed trace now matches the ROM's first three spawn decisions and
the first miss start. The miss clock caps at exactly 338 game frames, carrying
surplus timer frames into resumed play. This aligns the miss-end RNG index and
frame counter with the ROM. The ROM also retains the previous spawn lane
through the miss; when the sampled lane repeats, an odd random value sends it
one lane left. The watch now follows both rules. The fixed-seed simulator
matched the first five ROM spawn decisions, including the first spawn after
that miss. Broader event parity still needs testing.
The 104-frame fish-bounce rise/fall path was extracted from the ROM for Toad,
Yoshi, and DK Jr. Its trigger depends on fish behavior that is still approximate.

## v0.20 normal fish motion

The ordinary Cheep Cheep route now follows the ROM's ten movement phases.
Its lane dwell phases last 257 game frames and its four crossing phases last
five frames. The fish crosses one lane at a time, rises eight Game Boy pixels
during each crossing, and alternates its two swim sprites every 11 game frames.
The reverse-direction phases start on the opposite swim pose. The movement
phase and animation clock are saved with a paused round; old saves still open.
The measured route matched 2,444 consecutive ROM frames in a controlled run
without a miss. Fish rescue collision rules remain under audit.

## v0.21 miss lane and fish route audit

Controlled misses in both Easy and Hard produced the same lane-specific
durations: left 338, middle 257, right 254 game frames. The watch now uses
the missed lane for its timer and Lakitu return start, rather than the game
mode. The early miss stages match the sampled ROM timings. Later-stage timing
can vary with fish position and follows the stage 9 gate described below.

The fish now follows a 12-phase miss route with measured visible, hidden,
raised, and submerged poses. Its entry phase comes from its position when the
miss begins. A crossing fish briefly retains its old x before joining the
route. Across 18 sampled branches, the route matched 5,598 ROM fish phase
and x frames up to the final reset; the first full miss also matched 336
frames of visible poses and hidden intervals. End-of-miss restoration in all
conditions, rescue gates, and character-specific water motion still need
further work.

## v0.22 variable miss ending

The ROM ends miss stage 9 when the fish's route code matches the position code
captured when the miss began. The watch now predicts that first match from
its measured 12-phase fish route, then advances through the two final one-frame
stages. This accounts for the 281-frame left-lane exception in which the fish
was between lanes. The predictor matched all 17 sampled miss branches and six
controlled lane/mode runs. Standard left/middle/right durations remain a
fallback for older saved rounds. Lakitu motion and the swimmer's detailed
animation remain approximate.

## v0.23 character fall audit

Frame-level ROM sprite traces show that all three falling characters shift
sideways within their left and right poses. Toad repeats a 112-frame pose
cycle, Yoshi a 224-frame cycle, and DK Jr. a 32-frame cycle. The watch now
uses the measured middle-segment sway and the ROM's narrower first falling
sprite. A trace check matches 111 Toad, 209 Yoshi, and 28 DK Jr. falling
ages. These checks cover pose and horizontal position in sampled lanes;
spawn, vertical paths, collision windows, water recovery, and cannon Toad
still need differential testing before character behavior can be called exact.
Forced ROM misses for ordinary Toad, Yoshi, DK Jr., and cannon-bound Toad
confirmed shared early miss stages but different character swimming tiles.
Each swaps its two main swim poses every nine game frames. Version 0.24
replaces the generic water-reaction art as described below.

## v0.24 character miss animation

Eighteen independent ROM miss branches covered the three ordinary character
kinds, all three lanes, and two fixed startup delays. Their early splash tiles
and positions matched across 1,080 frames after subtracting lane offset. The
swimmer's OAM x, pose, and flip matched across 2,298 frames; its y coordinate
was fixed per character. The panicked and lifted character's OAM position and
pose matched across 1,242 frames. Those measured paths and the corresponding
ROM sprites now replace the watch's generic water art. Cannon-bound Toad uses
Toad's recovery art, as observed in one separate ROM miss trace. The first
water-entry transition frame still needs a separate audit.
The Garmin simulator opened normal-orientation Toad, Yoshi, and DK Jr. miss
scenes without an IQ error. This build has not yet been tested on the watch.

## v0.25 Lakitu motion

Eighteen ROM miss branches showed the same Lakitu sprite sequence for each
missed lane, regardless of Toad/Yoshi/DK Jr. kind or the two sampled startup
delays. Lakitu first becomes visible at miss age 94, enters from the left,
extends and retracts its line, carries the recovered character leftward,
and disappears before the fish-gated final stage. Nine distinct tile layouts
cover the entire sequence. The watch now uses those ROM-extracted layouts
and 485 measured position/pose codes, replacing the three static cloud/line
poses. The verification checked 2,910 visible and 2,184 hidden OAM frames
across the 18 branches, plus exact artwork pixels on 148 fully visible frames.
The normal-orientation simulator completed a fixed-seed miss without an IQ
error; one performance sample showed a 1 ms maximum draw, about 99 ms between
callbacks, and about 656 KB free. Hardware timing still needs a watch test.

## Build and install

Build with the Garmin Connect IQ SDK for `vivoactive5` using `monkeyc` and a
local developer key. The key is private and is not included with this source.
Copy the PRG to `GARMIN/Apps` on the watch over MTP, safely disconnect, then
open Parachute in the watch app list.
