// Cheep Cheep's unbroken route measured from the supplied Modern Parachute ROM.
class FishMotion {
    var phase;
    var phaseFrames;
    var animFrames;
    var dwell;
    var positions;
    var missActive;
    var missPhase;
    var missAge;
    var missFirstDuration;
    var missStaleFrames;
    var missX;
    var missPositions;
    var missCodes;
    var missTargetCode;
    var missEnd;
    var freezeFrames;
    var postMissDwell;
    var previousPhase;
    var previousPhaseFrames;
    var previousAnimFrames;

    function initialize() {
        dwell = [257, 5, 257, 5, 257, 257, 5, 257, 5, 257];
        positions = [20, 36, 52, 68, 84, 84, 68, 52, 36, 20];
        missPositions = [20, 20, 20, 36, 52, 68, 84, 84, 84, 68, 52, 36];
        missCodes = [0, 253, 3, 253, 4, 253, 5, 253, 2, 253, 1, 253];
        reset();
    }

    function reset() {
        dwell = [257, 5, 257, 5, 257, 257, 5, 257, 5, 257];
        phase = 0;
        // The ROM's first visible frame is age zero of phase zero.
        phaseFrames = -1;
        animFrames = -1;
        missActive = false;
        missPhase = 0;
        missAge = 0;
        missFirstDuration = 8;
        missStaleFrames = 0;
        missX = 20;
        missTargetCode = 0;
        missEnd = 0;
        freezeFrames = 0;
        postMissDwell = false;
    }

    function setState(savedPhase, savedFrames, savedAnim) {
        phase = savedPhase >= 0 && savedPhase < 10 ? savedPhase : 0;
        phaseFrames = savedFrames;
        animFrames = savedAnim;
        missActive = false;
        missTargetCode = 0;
        missEnd = 0;
        freezeFrames = 0;
    }

    function setTimingState(savedFreezeFrames, savedPostMissDwell) {
        freezeFrames = savedFreezeFrames;
        postMissDwell = savedPostMissDwell;
        if (postMissDwell) {
            dwell = [241, 5, 241, 5, 241, 241, 5, 241, 5, 241];
        }
    }

    function setMissState(active, savedPhase, savedAge, firstDuration,
                          savedX, staleFrames) {
        missActive = active;
        missPhase = savedPhase >= 0 && savedPhase < 12 ? savedPhase : 0;
        missAge = savedAge;
        missFirstDuration = firstDuration;
        missX = savedX;
        missStaleFrames = staleFrames;
    }

    function setGateState(targetCode, endFrame) {
        missTargetCode = targetCode;
        missEnd = endFrame;
    }

    function advance() {
        previousPhase = phase;
        previousPhaseFrames = phaseFrames;
        previousAnimFrames = animFrames;
        if (freezeFrames > 0) {
            freezeFrames -= 1;
            return;
        }
        phaseFrames += 1;
        animFrames += 1;
        if (phaseFrames >= dwell[phase]) {
            phase = (phase + 1) % 10;
            phaseFrames = 0;
            animFrames = 0;
        }
    }

    function beginBounce() {
        // The ROM holds C2F5 for 13 frames each time a swimmer bounces off
        // Cheep Cheep. The first held frame is the impact frame itself.
        phase = previousPhase;
        phaseFrames = previousPhaseFrames;
        animFrames = previousAnimFrames;
        freezeFrames = 12;
    }

    function beginMiss(lane) {
        missX = x();
        var wasCrossing = crossing();
        missTargetCode = wasCrossing ? 253 :
                         (missX <= 20 ? 0 : (missX >= 84 ? 2 : 1));
        if (wasCrossing) {
            // The ROM's between-lane marker enters phase 2 while retaining
            // the crossing x until the next phase transition.
            missPhase = 2;
            missStaleFrames = dwell[phase] - phaseFrames;
            missFirstDuration = missStaleFrames + 9;
        } else {
            missPhase = missX <= 20 ? 0 : (missX >= 84 ? 8 : 10);
            missFirstDuration = 8;
            missStaleFrames = 0;
        }
        missAge = 0;
        missActive = true;
        missEnd = predictMissEnd(lane == 0 ? 276 :
                                 (lane == 1 ? 254 : 240));
    }

    function predictMissEnd(stage9Start) {
        var predictedPhase = missPhase;
        var predictedAge = 0;
        var predictedFirst = missFirstDuration;
        var predictedStale = missStaleFrames;
        for (var frame = 0; frame < 512; frame += 1) {
            if (frame > 0) {
                predictedAge += 1;
                var limit = predictedFirst > 0 ? predictedFirst :
                            (predictedPhase % 2 == 0 ? 9 : 5);
                if (predictedAge >= limit) {
                    predictedPhase = (predictedPhase + 1) % 12;
                    predictedAge = 0;
                    predictedFirst = 0;
                    predictedStale = 0;
                }
            }
            var code = predictedStale > 0 &&
                       predictedAge < predictedStale ? 253 :
                       missCodes[predictedPhase];
            if (frame >= stage9Start && code == missTargetCode) {
                // Stage 10 and stage 11 each occupy one further frame.
                return frame + 3;
            }
        }
        return stage9Start + 62;
    }

    function missDuration() { return missEnd; }

    function advanceMiss(previous, current, duration) {
        for (var age = previous + 1; age <= current; age += 1) {
            if (!missActive) {
                advance();
                continue;
            }
            missAge += 1;
            if (missStaleFrames > 0 && missAge == missStaleFrames) {
                missX = missPositions[missPhase];
            }
            var limit = missFirstDuration > 0 ? missFirstDuration :
                        (missPhase % 2 == 0 ? 9 : 5);
            if (missAge >= limit) {
                missPhase = (missPhase + 1) % 12;
                missAge = 0;
                missFirstDuration = 0;
                missStaleFrames = 0;
                missX = missPositions[missPhase];
            }
            if (age >= duration - 2) {
                // The ROM resumes ordinary fish movement two frames before
                // the miss flag clears.
                missActive = false;
                // After the miss route, the ROM reloads the station timer
                // with 240 rather than the initial 256.
                postMissDwell = true;
                dwell = [241, 5, 241, 5, 241, 241, 5, 241, 5, 241];
                phase = missX <= 20 ? 0 : (missX >= 84 ? 4 : 2);
                phaseFrames = dwell[phase] - 8;
                animFrames = 11;
            }
        }
    }

    function x() { return missActive ? missX : positions[phase]; }
    function rescueLane() {
        if (missActive) { return -1; }
        if (phase == 0 || phase == 9) { return 0; }
        if (phase == 2 || phase == 7) { return 1; }
        if (phase == 4 || phase == 5) { return 2; }
        // Between-lane phases have the ROM's no-rescue code 253.
        return -1;
    }
    function visible() {
        return !missActive || (missPhase != 1 && missPhase != 7);
    }
    function y() {
        if (missActive) {
            if (missPhase == 3 || missPhase == 5) { return 124; }
            if (missPhase == 9 || missPhase == 11) { return 108; }
            if (missPhase == 2 || missPhase == 4 || missPhase == 6) {
                return 132;
            }
            return 116;
        }
        return crossing() ? 108 : 116;
    }
    function crossing() {
        if (missActive) {
            return missPhase == 3 || missPhase == 5 ||
                   missPhase == 9 || missPhase == 11;
        }
        return phase == 1 || phase == 3 || phase == 6 || phase == 8;
    }
    function frame() {
        if (missActive) {
            if (crossing()) { return 2; }
            var duration = missFirstDuration > 0 ? missFirstDuration : 9;
            var secondPose = missAge >= duration - 4;
            var lowerRoute = missPhase == 2 || missPhase == 4 ||
                             missPhase == 6;
            if (lowerRoute) { return secondPose ? 0 : 1; }
            return secondPose ? 1 : 0;
        }
        var cycle = animFrames;
        while (cycle >= 22) { cycle -= 22; }
        if (phase >= 5) { return cycle >= 11 ? 1 : 0; }
        return cycle >= 11 ? 0 : 1;
    }
    function state() {
        return [phase, phaseFrames, animFrames, missActive, missPhase,
                missAge, missFirstDuration, missX, missStaleFrames,
                missTargetCode, missEnd, freezeFrames, postMissDwell];
    }
}
