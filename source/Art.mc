import Toybox.WatchUi;

class AuditedArt {
    var spawnImages;
    var fallImages;
    var spawnX;
    var spawnY;

    var turn;

    function loadTurn(normal, left, right) {
        return WatchUi.loadResource(turn == 1 ? left :
                                    (turn == 2 ? right : normal));
    }

    function initialize(orientation) {
        turn = orientation;
        spawnImages = [
        [loadTurn(Rez.Drawables.K0S1F0, Rez.Drawables.K0S1F0TurnL, Rez.Drawables.K0S1F0TurnR), loadTurn(Rez.Drawables.K0S1F1, Rez.Drawables.K0S1F1TurnL, Rez.Drawables.K0S1F1TurnR), loadTurn(Rez.Drawables.K0S1F2, Rez.Drawables.K0S1F2TurnL, Rez.Drawables.K0S1F2TurnR), loadTurn(Rez.Drawables.K0S1F3, Rez.Drawables.K0S1F3TurnL, Rez.Drawables.K0S1F3TurnR), loadTurn(Rez.Drawables.K0S1F4, Rez.Drawables.K0S1F4TurnL, Rez.Drawables.K0S1F4TurnR), loadTurn(Rez.Drawables.K0S1F5, Rez.Drawables.K0S1F5TurnL, Rez.Drawables.K0S1F5TurnR), loadTurn(Rez.Drawables.K0S1F6, Rez.Drawables.K0S1F6TurnL, Rez.Drawables.K0S1F6TurnR), loadTurn(Rez.Drawables.K0S1F7, Rez.Drawables.K0S1F7TurnL, Rez.Drawables.K0S1F7TurnR)],
        [loadTurn(Rez.Drawables.K1S1F0, Rez.Drawables.K1S1F0TurnL, Rez.Drawables.K1S1F0TurnR), loadTurn(Rez.Drawables.K1S1F1, Rez.Drawables.K1S1F1TurnL, Rez.Drawables.K1S1F1TurnR), loadTurn(Rez.Drawables.K1S1F2, Rez.Drawables.K1S1F2TurnL, Rez.Drawables.K1S1F2TurnR), loadTurn(Rez.Drawables.K1S1F3, Rez.Drawables.K1S1F3TurnL, Rez.Drawables.K1S1F3TurnR), loadTurn(Rez.Drawables.K1S1F4, Rez.Drawables.K1S1F4TurnL, Rez.Drawables.K1S1F4TurnR), loadTurn(Rez.Drawables.K1S1F5, Rez.Drawables.K1S1F5TurnL, Rez.Drawables.K1S1F5TurnR), loadTurn(Rez.Drawables.K1S1F6, Rez.Drawables.K1S1F6TurnL, Rez.Drawables.K1S1F6TurnR), loadTurn(Rez.Drawables.K1S1F7, Rez.Drawables.K1S1F7TurnL, Rez.Drawables.K1S1F7TurnR)],
        [loadTurn(Rez.Drawables.K2S1F0, Rez.Drawables.K2S1F0TurnL, Rez.Drawables.K2S1F0TurnR), loadTurn(Rez.Drawables.K2S1F1, Rez.Drawables.K2S1F1TurnL, Rez.Drawables.K2S1F1TurnR), loadTurn(Rez.Drawables.K2S1F2, Rez.Drawables.K2S1F2TurnL, Rez.Drawables.K2S1F2TurnR), loadTurn(Rez.Drawables.K2S1F3, Rez.Drawables.K2S1F3TurnL, Rez.Drawables.K2S1F3TurnR), loadTurn(Rez.Drawables.K2S1F4, Rez.Drawables.K2S1F4TurnL, Rez.Drawables.K2S1F4TurnR), loadTurn(Rez.Drawables.K2S1F5, Rez.Drawables.K2S1F5TurnL, Rez.Drawables.K2S1F5TurnR), loadTurn(Rez.Drawables.K2S1F6, Rez.Drawables.K2S1F6TurnL, Rez.Drawables.K2S1F6TurnR), loadTurn(Rez.Drawables.K2S1F7, Rez.Drawables.K2S1F7TurnL, Rez.Drawables.K2S1F7TurnR)]
    ];
        fallImages = [
        [loadTurn(Rez.Drawables.K0S2F0, Rez.Drawables.K0S2F0TurnL, Rez.Drawables.K0S2F0TurnR), loadTurn(Rez.Drawables.K0S2F1, Rez.Drawables.K0S2F1TurnL, Rez.Drawables.K0S2F1TurnR), loadTurn(Rez.Drawables.K0S2F2, Rez.Drawables.K0S2F2TurnL, Rez.Drawables.K0S2F2TurnR), loadTurn(Rez.Drawables.K0S2F3, Rez.Drawables.K0S2F3TurnL, Rez.Drawables.K0S2F3TurnR)],
        [loadTurn(Rez.Drawables.K1S2F0, Rez.Drawables.K1S2F0TurnL, Rez.Drawables.K1S2F0TurnR), loadTurn(Rez.Drawables.K1S2F1, Rez.Drawables.K1S2F1TurnL, Rez.Drawables.K1S2F1TurnR), loadTurn(Rez.Drawables.K1S2F2, Rez.Drawables.K1S2F2TurnL, Rez.Drawables.K1S2F2TurnR), loadTurn(Rez.Drawables.K1S2F3, Rez.Drawables.K1S2F3TurnL, Rez.Drawables.K1S2F3TurnR)],
        [loadTurn(Rez.Drawables.K2S2F0, Rez.Drawables.K2S2F0TurnL, Rez.Drawables.K2S2F0TurnR), loadTurn(Rez.Drawables.K2S2F1, Rez.Drawables.K2S2F1TurnL, Rez.Drawables.K2S2F1TurnR), loadTurn(Rez.Drawables.K2S2F2, Rez.Drawables.K2S2F2TurnL, Rez.Drawables.K2S2F2TurnR), loadTurn(Rez.Drawables.K2S2F3, Rez.Drawables.K2S2F3TurnL, Rez.Drawables.K2S2F3TurnR)]
    ];
        spawnX = [
        [97, 90, 74, 63, 52, 43, 31, 20],
        [115, 111, 104, 99, 93, 91, 87, 81],
        [101, 97, 88, 81, 73, 67, 58, 51]
    ];
        spawnY = [
        [-2, -2, 6, 9, 12, 15, 3, 16],
        [1, -2, 6, 19, 28, 41, 42, 75],
        [0, -2, 11, 22, 33, 44, 45, 72]
    ];
    }

    function spawnBitmap(kind, frame) { return spawnImages[kind][frame]; }
    function fallBitmap(kind, frame) { return fallImages[kind][frame]; }
    function x(kind, frame) { return spawnX[kind][frame]; }
    function y(kind, frame) { return spawnY[kind][frame]; }
}
