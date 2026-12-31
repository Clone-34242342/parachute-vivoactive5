import Toybox.ActivityMonitor;
import Toybox.Attention;
import Toybox.Application;
import Toybox.Application.Storage;
import Toybox.Graphics;
import Toybox.Math;
import Toybox.System;
import Toybox.Timer;
import Toybox.WatchUi;

class ParachuteApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        var view = new DriftView();
        return [view, new DriftInput(view)];
    }
}

class FallingItem {
    var lane;
    var y;
    var kind;
    var age;
    var state;
    var source; // 0 right ship, 1 left ship, 2 center ship for regular actors
    var waitFrames;

    function initialize(newLane, newKind, newSource) {
        lane = newLane;
        kind = newKind;
        y = newKind == 4 ? 21 :
            (newKind >= 5 ? 12 : 0);
        age = 0;
        state = newKind == 4 || newKind >= 7 ? 2 :
                (newKind >= 5 ? 10 : 1);
        source = newSource;
        waitFrames = 0;
    }
}

class DriftView extends WatchUi.View {
    var hard;
    var walking;
    var buttons;
    var flickMode;
    var orientation; // 0 normal, 1 watch turned left, 2 watch turned right
    var rotationBuffer;
    var rotationTransform;
    var rotationOptions;
    var rotationOptionsOrientation;
    var screenState; // 0 menu, 1 playing, 2 game over, 3 paused
    var demoMode;
    var boatLane;
    var walkDirection;
    var lastSteps;
    var queuedSteps;
    var score;
    var misses;
    var missKinds;
    var missLane;
    var missFromCannon;
    var missCannonRetry;
    var missCannonLane;
    var missCannonSource;
    var missCannonWaitFrames;
    var ticks;
    var starsRun;
    var starsTotal;
    var nextBonus;
    var bonusKind;
    var bonusDelay;
    var starSequenceStage;
    var starSequenceWait;
    var starShotsFired;
    var deferredSpawnKind;
    var deferredSpawnLane;
    var deferredSpawnSide;
    var pendingStar;
    var pendingBombs;
    var bombCooldown;
    var spawnCooldown;
    var lastSpawnLane;
    var shipTransitionFrames;
    var previousShipSide;
    var ageFraction;
    var highEasy;
    var highHard;
    var drops;
    var savedRound;
    var menuSelection;
    var pauseSelection;
    var loopTimer;
    var screenWidth;
    var screenHeight;
    var sceneBitmap;
    var shipBitmap;
    var leftBitmap;
    var centerBitmap;
    var rightBitmap;
    var starBitmap;
    var hudStarBitmap;
    var hudMissLabelBitmap;
    var hudMissBitmaps;
    var hudDigitBitmaps;
    var hudClockColonBitmap;
    var clockUses24Hour;
    var fishBitmaps;
    var bounceBitmaps;
    var toadFallBitmaps;
    var yoshiFallBitmaps;
    var dkFallBitmaps;
    var missSplashBitmaps;
    var missSwimBitmaps;
    var cannonBitmaps;
    var cannonToadBitmap;
    var eggBitmap;
    var eggOpenBitmap;
    var magicBitmap;
    var magicOpenBitmap;
    var heartBitmap;
    var bombBitmap;
    var menuFont;
    var romParameters;
    var cachedTableScore;
    var cachedTableIndex;
    var hudScore;
    var hudMisses;
    var hudHigh;
    var hudStars;
    var hudHard;
    var hudButtons;
    var hudOrientation;
    var scoreLabel;
    var highLabel;
    var controlLabel;
    var romRandom;
    var spawnHistory;
    var cannonPath;
    var cannonEntryPath;
    var fishBouncePath;
    var fallHeights;
    var fishMotion;
    var missSwimPath;
    var missReturnPath;
    var missSplashPath;
    var missLakituPath;
    var fishX;
    var fishJumpTicks;
    var missFrames;
    var missStartMs;
    var missCarryFrames;
    var missReturnBitmaps;
    var lakituBitmaps;
    var lastTickMs;
    var lastSimMs;
    var simFrameRemainder;
    var perfTickCount;
    var perfGapTotal;
    var perfGapMax;
    var perfLongGaps;
    var perfDrawCount;
    var perfDrawTotal;
    var perfDrawMax;
    var perfMaxDrops;
    var auditedArt;
    var assetOrientation;

    function initialize() {
        View.initialize();
        hard = (Storage.getValue("hard") == true);
        walking = false;
        var storedControl = Storage.getValue("controlMode");
        buttons = storedControl == 1 ||
                  (storedControl == null && Storage.getValue("buttons") == true);
        flickMode = storedControl == 2;
        orientation = valueOrZero(Storage.getValue("orientation"));
        if (orientation < 0 || orientation > 2) { orientation = 0; }
        rotationBuffer = null;
        rotationTransform = null;
        rotationOptions = null;
        rotationOptionsOrientation = -1;
        screenState = 0;
        demoMode = false;
        boatLane = 1;
        walkDirection = 1;
        lastSteps = null;
        queuedSteps = 0;
        score = 0;
        misses = 0;
        missKinds = [];
        missLane = 1;
        missFromCannon = false;
        missCannonRetry = false;
        missCannonLane = 2;
        missCannonSource = 1;
        missCannonWaitFrames = 0;
        ticks = 0;
        starsRun = 0;
        nextBonus = 100;
        bonusKind = 0;
        bonusDelay = -1;
        starSequenceStage = 0;
        starSequenceWait = 0;
        starShotsFired = 0;
        deferredSpawnKind = -1;
        pendingStar = false;
        pendingBombs = 0;
        bombCooldown = 0;
        spawnCooldown = 0;
        lastSpawnLane = 0;
        shipTransitionFrames = 0;
        previousShipSide = 2;
        ageFraction = 0;
        highEasy = valueOrZero(Storage.getValue("highEasy"));
        highHard = valueOrZero(Storage.getValue("highHard"));
        starsTotal = earnedStars(highEasy) + earnedStars(highHard);
        drops = [];
        savedRound = Storage.getValue("round");
        menuSelection = 0;
        pauseSelection = 0;
        loopTimer = new Timer.Timer();
        screenWidth = 390;
        screenHeight = 390;
        clockUses24Hour = System.getDeviceSettings().is24Hour;
        menuFont = WatchUi.loadResource(Rez.Fonts.MenuFont);
        romParameters = new RomParameters();
        cachedTableScore = -1;
        cachedTableIndex = 0;
        hudScore = -1;
        hudMisses = -1;
        hudHigh = -1;
        hudStars = -1;
        hudHard = false;
        hudButtons = false;
        hudOrientation = -1;
        scoreLabel = "";
        highLabel = "";
        controlLabel = "";
        romRandom = new RomRandom();
        spawnHistory = new SpawnHistory();
        cannonPath = new CannonPath();
        cannonEntryPath = new CannonEntryPath();
        fishBouncePath = new FishBouncePath();
        fallHeights = new FallHeights();
        fishMotion = new FishMotion();
        missSwimPath = new MissSwimPath();
        missReturnPath = new MissReturnPath();
        missSplashPath = new MissSplashPath();
        missLakituPath = new MissLakituPath();
        fishX = fishMotion.x();
        fishJumpTicks = -1;
        missFrames = -1;
        missStartMs = 0;
        missCarryFrames = 0;
        lastTickMs = 0;
        lastSimMs = 0;
        simFrameRemainder = 0;
        resetPerf();
        assetOrientation = -1;
        loadArt(0);
    }

    function loadTurn(normal, left, right, turn) {
        return WatchUi.loadResource(turn == 1 ? left :
                                    (turn == 2 ? right : normal));
    }

    function loadArt(turn) {
        assetOrientation = turn;
        sceneBitmap = loadTurn(Rez.Drawables.Scene, Rez.Drawables.SceneTurnL, Rez.Drawables.SceneTurnR, turn);
        shipBitmap = loadTurn(Rez.Drawables.Ship, Rez.Drawables.ShipTurnL, Rez.Drawables.ShipTurnR, turn);
        leftBitmap = loadTurn(Rez.Drawables.BoatLeft, Rez.Drawables.BoatLeftTurnL, Rez.Drawables.BoatLeftTurnR, turn);
        centerBitmap = loadTurn(Rez.Drawables.BoatCenter, Rez.Drawables.BoatCenterTurnL, Rez.Drawables.BoatCenterTurnR, turn);
        rightBitmap = loadTurn(Rez.Drawables.BoatRight, Rez.Drawables.BoatRightTurnL, Rez.Drawables.BoatRightTurnR, turn);
        starBitmap = loadTurn(Rez.Drawables.Star, Rez.Drawables.StarTurnL, Rez.Drawables.StarTurnR, turn);
        hudStarBitmap = loadTurn(Rez.Drawables.HudStar, Rez.Drawables.HudStarTurnL, Rez.Drawables.HudStarTurnR, turn);
        hudMissLabelBitmap = loadTurn(Rez.Drawables.HudMissLabel, Rez.Drawables.HudMissLabelTurnL, Rez.Drawables.HudMissLabelTurnR, turn);
        hudMissBitmaps = [loadTurn(Rez.Drawables.HudMiss0, Rez.Drawables.HudMiss0TurnL, Rez.Drawables.HudMiss0TurnR, turn),
                          loadTurn(Rez.Drawables.HudMiss1, Rez.Drawables.HudMiss1TurnL, Rez.Drawables.HudMiss1TurnR, turn),
                          loadTurn(Rez.Drawables.HudMiss2, Rez.Drawables.HudMiss2TurnL, Rez.Drawables.HudMiss2TurnR, turn)];
        hudDigitBitmaps = [loadTurn(Rez.Drawables.HudDigit0, Rez.Drawables.HudDigit0TurnL, Rez.Drawables.HudDigit0TurnR, turn),
                           loadTurn(Rez.Drawables.HudDigit1, Rez.Drawables.HudDigit1TurnL, Rez.Drawables.HudDigit1TurnR, turn),
                           loadTurn(Rez.Drawables.HudDigit2, Rez.Drawables.HudDigit2TurnL, Rez.Drawables.HudDigit2TurnR, turn),
                           loadTurn(Rez.Drawables.HudDigit3, Rez.Drawables.HudDigit3TurnL, Rez.Drawables.HudDigit3TurnR, turn),
                           loadTurn(Rez.Drawables.HudDigit4, Rez.Drawables.HudDigit4TurnL, Rez.Drawables.HudDigit4TurnR, turn),
                           loadTurn(Rez.Drawables.HudDigit5, Rez.Drawables.HudDigit5TurnL, Rez.Drawables.HudDigit5TurnR, turn),
                           loadTurn(Rez.Drawables.HudDigit6, Rez.Drawables.HudDigit6TurnL, Rez.Drawables.HudDigit6TurnR, turn),
                           loadTurn(Rez.Drawables.HudDigit7, Rez.Drawables.HudDigit7TurnL, Rez.Drawables.HudDigit7TurnR, turn),
                           loadTurn(Rez.Drawables.HudDigit8, Rez.Drawables.HudDigit8TurnL, Rez.Drawables.HudDigit8TurnR, turn),
                           loadTurn(Rez.Drawables.HudDigit9, Rez.Drawables.HudDigit9TurnL, Rez.Drawables.HudDigit9TurnR, turn)];
        hudClockColonBitmap = loadTurn(Rez.Drawables.HudClockColon, Rez.Drawables.HudClockColonTurnL, Rez.Drawables.HudClockColonTurnR, turn);
        fishBitmaps = [loadTurn(Rez.Drawables.Fish0, Rez.Drawables.Fish0TurnL, Rez.Drawables.Fish0TurnR, turn),
                       loadTurn(Rez.Drawables.Fish1, Rez.Drawables.Fish1TurnL, Rez.Drawables.Fish1TurnR, turn),
                       loadTurn(Rez.Drawables.Fish2, Rez.Drawables.Fish2TurnL, Rez.Drawables.Fish2TurnR, turn),
                       loadTurn(Rez.Drawables.Fish3, Rez.Drawables.Fish3TurnL, Rez.Drawables.Fish3TurnR, turn),
                       loadTurn(Rez.Drawables.Fish4, Rez.Drawables.Fish4TurnL, Rez.Drawables.Fish4TurnR, turn)];
        bounceBitmaps = [loadTurn(Rez.Drawables.BounceToad, Rez.Drawables.BounceToadTurnL, Rez.Drawables.BounceToadTurnR, turn),
                         loadTurn(Rez.Drawables.BounceYoshi, Rez.Drawables.BounceYoshiTurnL, Rez.Drawables.BounceYoshiTurnR, turn),
                         loadTurn(Rez.Drawables.BounceDk, Rez.Drawables.BounceDkTurnL, Rez.Drawables.BounceDkTurnR, turn)];
        toadFallBitmaps = [loadTurn(Rez.Drawables.ToadFallCenter, Rez.Drawables.ToadFallCenterTurnL, Rez.Drawables.ToadFallCenterTurnR, turn),
                           loadTurn(Rez.Drawables.ToadFallLeft, Rez.Drawables.ToadFallLeftTurnL, Rez.Drawables.ToadFallLeftTurnR, turn),
                           loadTurn(Rez.Drawables.ToadFallRight, Rez.Drawables.ToadFallRightTurnL, Rez.Drawables.ToadFallRightTurnR, turn)];
        yoshiFallBitmaps = [loadTurn(Rez.Drawables.YoshiFallCenter, Rez.Drawables.YoshiFallCenterTurnL, Rez.Drawables.YoshiFallCenterTurnR, turn),
                            loadTurn(Rez.Drawables.YoshiFallLeft, Rez.Drawables.YoshiFallLeftTurnL, Rez.Drawables.YoshiFallLeftTurnR, turn),
                            loadTurn(Rez.Drawables.YoshiFallRight, Rez.Drawables.YoshiFallRightTurnL, Rez.Drawables.YoshiFallRightTurnR, turn)];
        dkFallBitmaps = [loadTurn(Rez.Drawables.DkFallCenter, Rez.Drawables.DkFallCenterTurnL, Rez.Drawables.DkFallCenterTurnR, turn),
                         loadTurn(Rez.Drawables.DkFallLeft, Rez.Drawables.DkFallLeftTurnL, Rez.Drawables.DkFallLeftTurnR, turn),
                         loadTurn(Rez.Drawables.DkFallRight, Rez.Drawables.DkFallRightTurnL, Rez.Drawables.DkFallRightTurnR, turn)];
        missSplashBitmaps = [
            loadTurn(Rez.Drawables.MissSplashT7F0, Rez.Drawables.MissSplashT7F0TurnL, Rez.Drawables.MissSplashT7F0TurnR, turn),
            loadTurn(Rez.Drawables.MissSplashT8F0, Rez.Drawables.MissSplashT8F0TurnL, Rez.Drawables.MissSplashT8F0TurnR, turn),
            loadTurn(Rez.Drawables.MissSplashT9F0, Rez.Drawables.MissSplashT9F0TurnL, Rez.Drawables.MissSplashT9F0TurnR, turn),
            loadTurn(Rez.Drawables.MissSplashT10F0, Rez.Drawables.MissSplashT10F0TurnL, Rez.Drawables.MissSplashT10F0TurnR, turn),
            loadTurn(Rez.Drawables.MissSplashT25F0, Rez.Drawables.MissSplashT25F0TurnL, Rez.Drawables.MissSplashT25F0TurnR, turn),
            loadTurn(Rez.Drawables.MissSplashT25F1, Rez.Drawables.MissSplashT25F1TurnL, Rez.Drawables.MissSplashT25F1TurnR, turn),
            loadTurn(Rez.Drawables.MissSplashT26F0, Rez.Drawables.MissSplashT26F0TurnL, Rez.Drawables.MissSplashT26F0TurnR, turn),
            loadTurn(Rez.Drawables.MissSplashT26F1, Rez.Drawables.MissSplashT26F1TurnL, Rez.Drawables.MissSplashT26F1TurnR, turn)
        ];
        missSwimBitmaps = [
            loadTurn(Rez.Drawables.MissSwimK0P0F0, Rez.Drawables.MissSwimK0P0F0TurnL, Rez.Drawables.MissSwimK0P0F0TurnR, turn),
            loadTurn(Rez.Drawables.MissSwimK0P0F1, Rez.Drawables.MissSwimK0P0F1TurnL, Rez.Drawables.MissSwimK0P0F1TurnR, turn),
            loadTurn(Rez.Drawables.MissSwimK0P1F0, Rez.Drawables.MissSwimK0P1F0TurnL, Rez.Drawables.MissSwimK0P1F0TurnR, turn),
            loadTurn(Rez.Drawables.MissSwimK0P1F1, Rez.Drawables.MissSwimK0P1F1TurnL, Rez.Drawables.MissSwimK0P1F1TurnR, turn),
            loadTurn(Rez.Drawables.MissSwimK1P0F0, Rez.Drawables.MissSwimK1P0F0TurnL, Rez.Drawables.MissSwimK1P0F0TurnR, turn),
            loadTurn(Rez.Drawables.MissSwimK1P0F1, Rez.Drawables.MissSwimK1P0F1TurnL, Rez.Drawables.MissSwimK1P0F1TurnR, turn),
            loadTurn(Rez.Drawables.MissSwimK1P1F0, Rez.Drawables.MissSwimK1P1F0TurnL, Rez.Drawables.MissSwimK1P1F0TurnR, turn),
            loadTurn(Rez.Drawables.MissSwimK1P1F1, Rez.Drawables.MissSwimK1P1F1TurnL, Rez.Drawables.MissSwimK1P1F1TurnR, turn),
            loadTurn(Rez.Drawables.MissSwimK2P0F0, Rez.Drawables.MissSwimK2P0F0TurnL, Rez.Drawables.MissSwimK2P0F0TurnR, turn),
            loadTurn(Rez.Drawables.MissSwimK2P0F1, Rez.Drawables.MissSwimK2P0F1TurnL, Rez.Drawables.MissSwimK2P0F1TurnR, turn),
            loadTurn(Rez.Drawables.MissSwimK2P1F0, Rez.Drawables.MissSwimK2P1F0TurnL, Rez.Drawables.MissSwimK2P1F0TurnR, turn),
            loadTurn(Rez.Drawables.MissSwimK2P1F1, Rez.Drawables.MissSwimK2P1F1TurnL, Rez.Drawables.MissSwimK2P1F1TurnR, turn)
        ];
        cannonBitmaps = [loadTurn(Rez.Drawables.Cannon0, Rez.Drawables.Cannon0TurnL, Rez.Drawables.Cannon0TurnR, turn),
                         loadTurn(Rez.Drawables.Cannon1, Rez.Drawables.Cannon1TurnL, Rez.Drawables.Cannon1TurnR, turn),
                         loadTurn(Rez.Drawables.Cannon2, Rez.Drawables.Cannon2TurnL, Rez.Drawables.Cannon2TurnR, turn)];
        cannonToadBitmap = loadTurn(Rez.Drawables.CannonToad, Rez.Drawables.CannonToadTurnL, Rez.Drawables.CannonToadTurnR, turn);
        eggBitmap = loadTurn(Rez.Drawables.Egg, Rez.Drawables.EggTurnL, Rez.Drawables.EggTurnR, turn);
        eggOpenBitmap = loadTurn(Rez.Drawables.EggOpen, Rez.Drawables.EggOpenTurnL, Rez.Drawables.EggOpenTurnR, turn);
        magicBitmap = loadTurn(Rez.Drawables.MagicBall, Rez.Drawables.MagicBallTurnL, Rez.Drawables.MagicBallTurnR, turn);
        magicOpenBitmap = loadTurn(Rez.Drawables.MagicOpen, Rez.Drawables.MagicOpenTurnL, Rez.Drawables.MagicOpenTurnR, turn);
        heartBitmap = loadTurn(Rez.Drawables.Heart, Rez.Drawables.HeartTurnL, Rez.Drawables.HeartTurnR, turn);
        bombBitmap = loadTurn(Rez.Drawables.Bomb, Rez.Drawables.BombTurnL, Rez.Drawables.BombTurnR, turn);
        missReturnBitmaps = [
            loadTurn(Rez.Drawables.MissReturnK0P0, Rez.Drawables.MissReturnK0P0TurnL, Rez.Drawables.MissReturnK0P0TurnR, turn),
            loadTurn(Rez.Drawables.MissReturnK0P1, Rez.Drawables.MissReturnK0P1TurnL, Rez.Drawables.MissReturnK0P1TurnR, turn),
            loadTurn(Rez.Drawables.MissReturnK0P2, Rez.Drawables.MissReturnK0P2TurnL, Rez.Drawables.MissReturnK0P2TurnR, turn),
            loadTurn(Rez.Drawables.MissReturnK1P0, Rez.Drawables.MissReturnK1P0TurnL, Rez.Drawables.MissReturnK1P0TurnR, turn),
            loadTurn(Rez.Drawables.MissReturnK1P1, Rez.Drawables.MissReturnK1P1TurnL, Rez.Drawables.MissReturnK1P1TurnR, turn),
            loadTurn(Rez.Drawables.MissReturnK1P2, Rez.Drawables.MissReturnK1P2TurnL, Rez.Drawables.MissReturnK1P2TurnR, turn),
            loadTurn(Rez.Drawables.MissReturnK2P0, Rez.Drawables.MissReturnK2P0TurnL, Rez.Drawables.MissReturnK2P0TurnR, turn),
            loadTurn(Rez.Drawables.MissReturnK2P1, Rez.Drawables.MissReturnK2P1TurnL, Rez.Drawables.MissReturnK2P1TurnR, turn),
            loadTurn(Rez.Drawables.MissReturnK2P2, Rez.Drawables.MissReturnK2P2TurnL, Rez.Drawables.MissReturnK2P2TurnR, turn)
        ];
        lakituBitmaps = [
            loadTurn(Rez.Drawables.LakituTemplate0, Rez.Drawables.LakituTemplate0TurnL, Rez.Drawables.LakituTemplate0TurnR, turn),
            loadTurn(Rez.Drawables.LakituTemplate1, Rez.Drawables.LakituTemplate1TurnL, Rez.Drawables.LakituTemplate1TurnR, turn),
            loadTurn(Rez.Drawables.LakituTemplate2, Rez.Drawables.LakituTemplate2TurnL, Rez.Drawables.LakituTemplate2TurnR, turn),
            loadTurn(Rez.Drawables.LakituTemplate3, Rez.Drawables.LakituTemplate3TurnL, Rez.Drawables.LakituTemplate3TurnR, turn),
            loadTurn(Rez.Drawables.LakituTemplate4, Rez.Drawables.LakituTemplate4TurnL, Rez.Drawables.LakituTemplate4TurnR, turn),
            loadTurn(Rez.Drawables.LakituTemplate5, Rez.Drawables.LakituTemplate5TurnL, Rez.Drawables.LakituTemplate5TurnR, turn),
            loadTurn(Rez.Drawables.LakituTemplate6, Rez.Drawables.LakituTemplate6TurnL, Rez.Drawables.LakituTemplate6TurnR, turn),
            loadTurn(Rez.Drawables.LakituTemplate7, Rez.Drawables.LakituTemplate7TurnL, Rez.Drawables.LakituTemplate7TurnR, turn),
            loadTurn(Rez.Drawables.LakituTemplate8, Rez.Drawables.LakituTemplate8TurnL, Rez.Drawables.LakituTemplate8TurnR, turn)
        ];
        auditedArt = new AuditedArt(turn);
    }

    function resetPerf() {
        perfTickCount = 0;
        perfGapTotal = 0;
        perfGapMax = 0;
        perfLongGaps = 0;
        perfDrawCount = 0;
        perfDrawTotal = 0;
        perfDrawMax = 0;
        perfMaxDrops = 0;
    }

    function recordDraw(startMs) {
        if (screenState != 1) { return; }
        var duration = System.getTimer() - startMs;
        if (duration < 0 || duration > 10000) { return; }
        perfDrawCount += 1;
        perfDrawTotal += duration;
        if (duration > perfDrawMax) { perfDrawMax = duration; }
    }

    function recordTickGap() {
        var now = System.getTimer();
        var gap = now - lastTickMs;
        lastTickMs = now;
        if (gap < 0 || gap > 10000) { return; }
        perfTickCount += 1;
        perfGapTotal += gap;
        if (gap > perfGapMax) { perfGapMax = gap; }
        if (gap > 150) { perfLongGaps += 1; }
        if (drops.size() > perfMaxDrops) { perfMaxDrops = drops.size(); }
        if (perfTickCount >= 100) {
            var averageGap = floorInt(perfGapTotal / perfTickCount);
            var averageDraw = perfDrawCount == 0 ? 0 :
                              floorInt(perfDrawTotal / perfDrawCount);
            var freeBytes = System.getSystemStats().freeMemory;
            System.println("PERF gap " + averageGap + "/" + perfGapMax +
                           " long " + perfLongGaps + " draw " +
                           averageDraw + "/" + perfDrawMax +
                           " drops " + perfMaxDrops +
                           " turn " + orientation +
                           " free " + freeBytes);
            resetPerf();
        }
    }

    function floorInt(value) {
        return Math.floor(value).toNumber();
    }

    function valueOrZero(value) {
        return value == null ? 0 : value;
    }

    function earnedStars(points) {
        var value = 0;
        while (points >= 200 && value < 5) {
            points -= 200;
            value += 1;
        }
        return value;
    }

    function onShow() {
        lastTickMs = System.getTimer();
        lastSimMs = lastTickMs;
        if (missFrames >= 0) {
            missStartMs = System.getTimer() - floorInt(missFrames * 100000.0 / 5973.0);
        }
        loopTimer.start(method(:onTick), 50, true);
    }

    function onHide() {
        if (screenState == 1 && !demoMode) {
            saveRound();
        }
        loopTimer.stop();
    }

    function readSteps() {
        var info = ActivityMonitor.getInfo();
        if (info == null || info.steps == null) { return null; }
        return info.steps;
    }

    function clearRound() {
        savedRound = null;
        Storage.deleteValue("round");
    }

    function saveRound() {
        var itemStates = [];
        for (var i = 0; i < drops.size(); i += 1) {
            var item = drops[i];
            itemStates.add([item.lane, item.y, item.kind, item.age, item.state,
                            item.source, item.waitFrames]);
        }
        savedRound = [28, hard, walking, false, boatLane, walkDirection,
                      score, misses, ticks, starsRun, itemStates,
                      nextBonus, pendingStar, spawnCooldown, ageFraction,
                      pendingBombs, bombCooldown, fishX, fishJumpTicks,
                      romRandom.index, romRandom.counter, lastSpawnLane,
                      spawnHistory.bytes, missFrames, bonusKind, bonusDelay,
                      missKinds, missLane, simFrameRemainder,
                      fishMotion.state(), shipTransitionFrames, missFromCannon,
                      starSequenceStage, starSequenceWait, starShotsFired,
                      missCannonRetry, missCannonLane, missCannonSource,
                      missCannonWaitFrames];
        Storage.setValue("round", savedRound);
    }

    function resumeSaved() {
        if (savedRound == null || savedRound.size() < 11 ||
            (savedRound[0] != 1 && savedRound[0] != 2 &&
             savedRound[0] != 3 && savedRound[0] != 4 &&
             savedRound[0] != 5 && savedRound[0] != 6 &&
             savedRound[0] != 7 && savedRound[0] != 8 &&
             savedRound[0] != 9 && savedRound[0] != 10 &&
             savedRound[0] != 11 && savedRound[0] != 12 &&
             savedRound[0] != 13 && savedRound[0] != 14 &&
             savedRound[0] != 15 && savedRound[0] != 16 &&
             savedRound[0] != 17 && savedRound[0] != 18 &&
             savedRound[0] != 19 && savedRound[0] != 20 &&
             savedRound[0] != 21 && savedRound[0] != 22 &&
             savedRound[0] != 23 && savedRound[0] != 24 &&
             savedRound[0] != 25 && savedRound[0] != 26 &&
             savedRound[0] != 27 && savedRound[0] != 28)) { return; }
        var savedVersion = savedRound[0];
        demoMode = false;
        simFrameRemainder = savedVersion >= 15 && savedRound.size() > 28 ?
                            savedRound[28] : 0;
        hard = savedRound[1];
        walking = false;
        boatLane = savedRound[4];
        walkDirection = savedRound[5];
        score = savedRound[6];
        previousShipSide = romParameters.shipSides[romParameters.indexFor(score)];
        shipTransitionFrames = savedVersion >= 19 && savedRound.size() > 30 ?
                               savedRound[30] : 0;
        misses = savedRound[7];
        missKinds = savedVersion >= 14 && savedRound.size() > 26 ?
                    savedRound[26] : [];
        while (missKinds.size() < misses) { missKinds.add(0); }
        missLane = savedVersion >= 14 && savedRound.size() > 27 ?
                   savedRound[27] : 1;
        missFromCannon = savedVersion >= 20 && savedRound.size() > 31 ?
                         savedRound[31] : false;
        missCannonRetry = savedVersion >= 26 && savedRound.size() > 35 ?
                          savedRound[35] : false;
        missCannonLane = savedVersion >= 27 && savedRound.size() > 36 ?
                         savedRound[36] : 2;
        missCannonSource = savedVersion >= 27 && savedRound.size() > 37 ?
                           savedRound[37] : 1;
        missCannonWaitFrames = savedVersion >= 28 && savedRound.size() > 38 ?
                               savedRound[38] : 50;
        ticks = savedRound[8];
        starsRun = savedRound[9];
        nextBonus = savedVersion >= 3 && savedRound.size() > 11 ? savedRound[11] : 100;
        bonusKind = savedVersion >= 13 && savedRound.size() > 24 ?
                    savedRound[24] : 0;
        bonusDelay = savedVersion >= 13 && savedRound.size() > 25 ?
                     savedRound[25] : -1;
        starSequenceStage = savedVersion >= 23 && savedRound.size() > 32 ?
                            savedRound[32] : 0;
        starSequenceWait = savedVersion >= 23 && savedRound.size() > 33 ?
                           savedRound[33] : 0;
        starShotsFired = savedVersion >= 24 && savedRound.size() > 34 ?
                         savedRound[34] : (starSequenceStage != 0 ? 1 : 0);
        pendingStar = savedVersion >= 3 && savedRound.size() > 12 ?
                      savedRound[12] : false;
        spawnCooldown = savedVersion >= 4 && savedRound.size() > 13 ?
                        savedRound[13] : 0;
        if (savedVersion < 10) { spawnCooldown = 0; }
        lastSpawnLane = savedVersion >= 10 && savedRound.size() > 21 ?
                        savedRound[21] : 0;
        if (savedVersion >= 11 && savedRound.size() > 22) {
            spawnHistory.setState(savedRound[22]);
        } else {
            spawnHistory.reset();
        }
        ageFraction = savedVersion >= 5 && savedRound.size() > 14 ?
                      savedRound[14] : 0;
        if (savedVersion < 8) {
            ageFraction = floorInt(ageFraction * 64.0 / 1000.0);
        }
        pendingBombs = savedVersion >= 6 && savedRound.size() > 15 ?
                       savedRound[15] : 0;
        bombCooldown = savedVersion >= 6 && savedRound.size() > 16 ?
                       savedRound[16] : 0;
        fishX = savedVersion >= 7 && savedRound.size() > 17 ?
                savedRound[17] : 52;
        if (savedVersion >= 16 && savedRound.size() > 29 &&
            savedRound[29].size() >= 3) {
            fishMotion.setState(savedRound[29][0], savedRound[29][1],
                                savedRound[29][2]);
            if (savedVersion >= 17 && savedRound[29].size() >= 9) {
                fishMotion.setMissState(savedRound[29][3], savedRound[29][4],
                                        savedRound[29][5], savedRound[29][6],
                                        savedRound[29][7], savedRound[29][8]);
            }
            if (savedVersion >= 18 && savedRound[29].size() >= 11) {
                fishMotion.setGateState(savedRound[29][9],
                                        savedRound[29][10]);
            }
            if (savedVersion >= 21 && savedRound[29].size() >= 13) {
                fishMotion.setTimingState(savedRound[29][11],
                                          savedRound[29][12]);
            }
            fishX = fishMotion.x();
        } else {
            fishMotion.reset();
        }
        fishJumpTicks = savedVersion >= 7 && savedRound.size() > 18 ?
                        savedRound[18] : -1;
        if (savedVersion < 25 && fishJumpTicks >= 0) {
            fishJumpTicks *= 6;
        }
        missFrames = savedVersion >= 12 && savedRound.size() > 23 ?
                     savedRound[23] : -1;
        if (savedVersion >= 9 && savedRound.size() > 20) {
            romRandom.setState(savedRound[19], savedRound[20]);
        } else {
            romRandom.reseed();
        }
        drops = [];
        var itemStates = savedRound[10];
        for (var i = 0; i < itemStates.size(); i += 1) {
            var state = itemStates[i];
            if (state.size() >= 3) {
                var savedKind = state[2];
                if (savedVersion < 3 && savedKind == 1) { savedKind = 4; }
                var savedSource = savedVersion >= 5 && state.size() > 5 ?
                                  state[5] : 0;
                var item = new FallingItem(state[0], savedKind, savedSource);
                item.y = savedVersion == 1 ? 21 + state[1] * 79 / 100 : state[1];
                if (state.size() >= 4) { item.age = state[3]; }
                if (savedVersion < 3 && savedKind != 4) {
                    item.age *= 4;
                    item.state = 2;
                } else if (state.size() >= 5) {
                    item.state = state[4];
                }
                if (savedVersion >= 22 && state.size() >= 7) {
                    item.waitFrames = state[6];
                } else if (item.state == 4) {
                    // Older saves contain only the age-unit estimate.
                    item.waitFrames = floorInt(item.age * 64.0 / speedStep());
                }
                drops.add(item);
                if (savedVersion < 12 && item.state == 8) {
                    missFrames = 0;
                }
            }
        }
        lastSteps = readSteps();
        queuedSteps = 0;
        pauseSelection = 0;
        screenState = 3;
        lastTickMs = System.getTimer();
        WatchUi.requestUpdate();
    }

    function startGame() { beginRound(false); }

    function startDemo() { beginRound(true); }

    function beginRound(asDemo) {
        if (!asDemo) { clearRound(); }
        demoMode = asDemo;
        screenState = 1;
        lastSimMs = System.getTimer();
        walking = false;
        boatLane = 1;
        walkDirection = 1;
        lastSteps = readSteps();
        queuedSteps = 0;
        score = 0;
        misses = 0;
        missKinds = [];
        missLane = 1;
        missFromCannon = false;
        missCannonRetry = false;
        missCannonLane = 2;
        missCannonSource = 1;
        missCannonWaitFrames = 0;
        ticks = 0;
        starsRun = 0;
        nextBonus = 100;
        bonusKind = 0;
        bonusDelay = -1;
        starSequenceStage = 0;
        starSequenceWait = 0;
        starShotsFired = 0;
        deferredSpawnKind = -1;
        pendingStar = false;
        pendingBombs = 0;
        bombCooldown = 0;
        spawnCooldown = 16;
        lastSpawnLane = 0;
        shipTransitionFrames = 0;
        previousShipSide = 2;
        spawnHistory.reset();
        ageFraction = 0;
        drops = [];
        fishMotion.reset();
        fishX = fishMotion.x();
        fishJumpTicks = -1;
        missFrames = -1;
        missStartMs = 0;
        missCarryFrames = 0;
        romRandom.reseed();
        lastTickMs = System.getTimer();
        lastSimMs = lastTickMs;
        simFrameRemainder = 0;
        resetPerf();
        WatchUi.requestUpdate();
    }

    function pauseGame() {
        if (screenState != 1) { return; }
        if (!demoMode) { saveRound(); }
        pauseSelection = 0;
        screenState = 3;
        WatchUi.requestUpdate();
    }

    function scrollPause(direction) {
        if (screenState != 3) { return; }
        pauseSelection = (pauseSelection + direction + 5) % 5;
        WatchUi.requestUpdate();
    }

    function selectPause() {
        if (screenState != 3) { return; }
        if (pauseSelection == 0) { resumeGame(); }
        else if (pauseSelection == 1) { toggleButtons(); }
        else if (pauseSelection == 2) { cycleOrientation(); }
        else if (pauseSelection == 3) { showMenu(); }
        else { saveAndExit(); }
    }

    function pauseLabel(index) {
        if (index == 0) { return demoMode ? "RESUME DEMO" : "RESUME"; }
        if (index == 1) {
            return buttons ? "CONTROL: BUTTONS" :
                   (flickMode ? "CONTROL: TOUCH FLICK" : "CONTROL: TOUCH");
        }
        if (index == 2) { return orientationLabel(); }
        if (index == 3) { return "MAIN MENU"; }
        return "SAVE & EXIT";
    }

    function resumeGame() {
        if (screenState != 3) { return; }
        lastSteps = readSteps();
        queuedSteps = 0;
        if (missFrames >= 0) {
            missStartMs = System.getTimer() - floorInt(missFrames * 100000.0 / 5973.0);
        }
        lastTickMs = System.getTimer();
        lastSimMs = lastTickMs;
        screenState = 1;
        WatchUi.requestUpdate();
    }

    function showMenu() {
        screenState = 0;
        demoMode = false;
        menuSelection = 0;
        WatchUi.requestUpdate();
    }

    function menuCount() {
        return savedRound == null ? 6 : 7;
    }

    function menuLabel(index) {
        if (index == 0) { return "NEW GAME"; }
        if (savedRound != null && index == 1) { return "RESUME ROUND"; }
        var adjusted = index - (savedRound == null ? 0 : 1);
        if (adjusted == 1) { return "DEMO PLAY"; }
        if (adjusted == 2) { return hard ? "MODE: HARD" : "MODE: EASY"; }
        if (adjusted == 3) {
            return buttons ? "CONTROL: BUTTONS" :
                   (flickMode ? "CONTROL: TOUCH FLICK" : "CONTROL: TOUCH");
        }
        if (adjusted == 4) { return orientationLabel(); }
        return "EXIT";
    }

    function scrollMenu(direction) {
        if (screenState != 0) { return; }
        menuSelection = (menuSelection + direction + menuCount()) % menuCount();
        WatchUi.requestUpdate();
    }

    function selectMenu() {
        if (screenState != 0) { return; }
        if (menuSelection == 0) {
            startGame();
            return;
        }
        if (savedRound != null && menuSelection == 1) {
            resumeSaved();
            return;
        }
        var adjusted = menuSelection - (savedRound == null ? 0 : 1);
        if (adjusted == 1) {
            startDemo();
            return;
        } else if (adjusted == 2) {
            hard = !hard;
            Storage.setValue("hard", hard);
        } else if (adjusted == 3) {
            toggleButtons();
        } else if (adjusted == 4) {
            cycleOrientation();
        } else {
            System.exit();
        }
        WatchUi.requestUpdate();
    }

    function scrollFocused(direction) {
        if (screenState == 3) { scrollPause(direction); }
        else if (screenState == 0) { scrollMenu(direction); }
    }

    function saveAndExit() {
        if (!demoMode && (screenState == 1 || screenState == 3)) { saveRound(); }
        System.exit();
    }

    function toggleWalking() {
        // Reserved for a later hardware-tested motion control mode.
    }

    function toggleButtons() {
        if (buttons) {
            buttons = false;
            flickMode = true;
        } else if (flickMode) {
            flickMode = false;
        } else {
            buttons = true;
        }
        Storage.setValue("controlMode", buttons ? 1 : (flickMode ? 2 : 0));
        Storage.setValue("buttons", buttons);
        System.println("CONTROL " + (buttons ? "BUTTONS" :
                       (flickMode ? "TOUCH FLICK" : "TOUCH TAP")));
        if (screenState == 3 && !demoMode) { saveRound(); }
        WatchUi.requestUpdate();
    }

    function orientationLabel() {
        if (orientation == 1) { return "SCREEN: LEFT TURN"; }
        if (orientation == 2) { return "SCREEN: RIGHT TURN"; }
        return "SCREEN: NORMAL";
    }

    function cycleOrientation() {
        orientation = (orientation + 1) % 3;
        Storage.setValue("orientation", orientation);
        if (screenState == 3 && !demoMode) { saveRound(); }
        WatchUi.requestUpdate();
    }

    function moveBoat(direction) {
        if (missFrames >= 0 || demoMode) { return; }
        boatLane += direction;
        if (boatLane < 0) { boatLane = 0; }
        if (boatLane > 2) { boatLane = 2; }
        WatchUi.requestUpdate();
    }

    function touchMotion(direction) {
        if (screenState != 1 || !flickMode || demoMode) { return; }
        var move = 0;
        if (orientation == 0) {
            if (direction == WatchUi.SWIPE_LEFT) { move = -1; }
            else if (direction == WatchUi.SWIPE_RIGHT) { move = 1; }
        } else if (orientation == 1) {
            if (direction == WatchUi.SWIPE_UP) { move = -1; }
            else if (direction == WatchUi.SWIPE_DOWN) { move = 1; }
        } else {
            if (direction == WatchUi.SWIPE_UP) { move = 1; }
            else if (direction == WatchUi.SWIPE_DOWN) { move = -1; }
        }
        if (move == 0) { return; }
        System.println("TOUCH swipe " + direction +
                       " lane " + boatLane);
        moveBoat(move);
    }

    function moveForStep() {
        boatLane += walkDirection;
        if (boatLane >= 2) {
            boatLane = 2;
            walkDirection = -1;
        } else if (boatLane <= 0) {
            boatLane = 0;
            walkDirection = 1;
        }
    }

    function pollWalking() {
        if (!walking || screenState != 1) { return; }
        var current = readSteps();
        if (current == null) { return; }
        if (lastSteps == null || current < lastSteps) {
            lastSteps = current;
            queuedSteps = 0;
            return;
        }
        if (current > lastSteps) {
            queuedSteps += current - lastSteps;
            lastSteps = current;
        }
        if (queuedSteps > 0) {
            moveForStep();
            queuedSteps -= 1;
        }
    }

    function recordScore() {
        var nextSide = shipSide();
        if (nextSide != previousShipSide) {
            // ROM C2DE: 16 frames in state 3, five in 4, then 11 in 1.
            // Regular spawning resumes in state 2 on the following frame.
            shipTransitionFrames = 32;
            previousShipSide = nextSide;
        }
        if (demoMode) {
            starsRun = earnedStars(score);
            return;
        }
        if (hard) {
            if (score > highHard) {
                highHard = score;
                Storage.setValue("highHard", highHard);
            }
        } else if (score > highEasy) {
            highEasy = score;
            Storage.setValue("highEasy", highEasy);
        }
        starsRun = earnedStars(score);
        starsTotal = earnedStars(highEasy) + earnedStars(highHard);
    }

    function vibrateCatch() {
        if (demoMode) { return; }
        if (Attention has :vibrate) {
            Attention.vibrate([new Attention.VibeProfile(25, 80)]);
        }
    }

    function spawnLimit(kind, lane, source) {
        // C2DE side 1 is the center ship. Its launch distance differs from
        // either edge ship: Toad takes 80 age units, Yoshi/DK Jr. take 96.
        if (source == 2) { return kind == 0 ? 80 : 96; }
        // Cannon Toad always targets the right lane. The ROM takes 112 age
        // units from the right ship and 80 from the left ship.
        if (kind == 3) { return source == 0 ? 112 : 80; }
        if (kind == 0) {
            return (source == 0 && lane == 0) ||
                   (source == 1 && lane == 2) ? 96 : 80;
        }
        return source == 0 ? 80 + lane * 16 : 112 - lane * 16;
    }

    function catchAge(kind, lane, source) {
        if (kind == 3) { return 999; }
        if (source == 2 && kind == 1) { return 141; }
        var depthLane = source == 0 ? lane : 2 - lane;
        if (kind == 0 || (kind == 1 && depthLane == 0)) { return 223; }
        if (kind == 1 && depthLane == 1) { return 125; }
        return 29;
    }

    function waterAge(kind, lane, source) {
        if (kind == 3) { return 999; }
        if (source == 2 && kind == 1) { return 144; }
        var depthLane = source == 0 ? lane : 2 - lane;
        if (kind == 0 || (kind == 1 && depthLane == 0)) { return 224; }
        if (kind == 1 && depthLane == 1) { return 128; }
        return 32;
    }

    function fallY(kind, lane, source, age) {
        var depthLane = source == 0 ? lane : 2 - lane;
        return fallHeights.y(kind, depthLane, source, age);
    }

    function spawnNext(frameRate) {
        if (pendingStar) {
            drops.add(new FallingItem(romRandom.lane(), 4, 0));
            pendingStar = false;
            return;
        }
        var thresholds = typeThresholds();
        var lane = romRandom.lane();
        if (lane == lastSpawnLane) {
            if ((romRandom.sample() & 1) != 0) {
                // Bank 36 0x4B73-0x4B7C: increment, but values >= 2 wrap to 0.
                lane += 1;
                if (lane >= 2) { lane = 0; }
            } else {
                // Bank 36 0x4B7D-0x4B85: decrement, wrapping -1 to 2.
                lane -= 1;
                if (lane < 0) { lane = 2; }
            }
        }
        var roll = romRandom.sample();
        var kind = roll < thresholds[0] ? 1 :
                   (roll < thresholds[0] + thresholds[1] ? 2 :
                   (roll < thresholds[0] + thresholds[1] + thresholds[2] ?
                    3 : 0));
        if (kind == 3) {
            // C319 bit 0 blocks another cannon Toad while one is queued.
            if (starSequenceStage != 0) { return; }
            for (var queued = 0; queued < drops.size(); queued += 1) {
                var existing = drops[queued];
                if (existing.kind == 3 && existing.state <= 4) { return; }
            }
            if (activeSpawnCount() == 0) { lane = 2; }
            else if (lane != 2) { return; }
        }
        var side = shipSide();
        if (!spawnHistory.permits(kind, side, lane)) {
            deferredSpawnKind = kind;
            deferredSpawnLane = lane;
            deferredSpawnSide = side;
            return;
        }
        var source = shipSource();
        var launched = new FallingItem(lane, kind, source);
        // The ROM launch frame shows state 1, age 0; age advances next frame.
        launched.age = -frameRate;
        drops.add(launched);
        spawnHistory.mark(kind, side, lane);
        lastSpawnLane = lane;
    }

    function activeSpawnCount() {
        var count = 0;
        for (var i = 0; i < drops.size(); i += 1) {
            // Cannon Toad is stored while waiting to fire, but its ROM
            // object slot is free at that point.
            if (drops[i].state != 4) { count += 1; }
        }
        return count;
    }

    function projectedScoreGain(frameRate) {
        var gain = 0;
        for (var i = 0; i < drops.size(); i += 1) {
            var item = drops[i];
            var inBoat = demoMode || item.lane == boatLane;
            if (!inBoat) { continue; }
            var nextAge = item.age + frameRate;
            if (item.kind == 4 && item.y + 2 >= 100) {
                gain += 5;
            } else if (item.kind == 7 && item.state == 6 &&
                       nextAge >= 84) {
                gain += 5;
            } else if (item.kind == 3 && item.state == 6 &&
                       nextAge >= 84) {
                gain += 1;
            } else if (item.kind <= 2 && item.state == 7 &&
                       ((nextAge >= 1 && nextAge <= 4) || nextAge >= 99)) {
                gain += 1;
            } else if (item.kind <= 2 && item.state == 2 &&
                       nextAge >= catchAge(item.kind, item.lane,
                                           item.source)) {
                gain += 1;
            }
        }
        return gain;
    }

    function attemptRegularSpawn(frameRate, ignoreNewTransition) {
        attemptRegularSpawnAtActive(frameRate, ignoreNewTransition,
                                    activeSpawnCount());
    }

    function attemptRegularSpawnAtActive(frameRate, ignoreNewTransition, active) {
        if (!ignoreNewTransition && shipTransitionFrames > 0) { return; }
        if (active >= activeLimit()) { return; }
        if (active > 0 && (romRandom.sample() & 1) == 0) { return; }
        spawnNext(frameRate);
    }

    function typeThresholds() {
        var index = parameterIndex();
        return [romParameters.yoshiWeights[index],
                romParameters.dkWeights[index],
                romParameters.cannonWeights[index]];
    }

    function parameterIndex() {
        if (score != cachedTableScore) {
            cachedTableScore = score;
            cachedTableIndex = romParameters.indexFor(score);
        }
        return cachedTableIndex;
    }

    function activeLimit() {
        return romParameters.caps[parameterIndex()];
    }

    function starShotGoal() {
        if (score >= 1000) { return 7; }
        var hundreds = floorInt(score / 100) % 10;
        return hundreds > 7 ? 7 : hundreds;
    }

    function spawnBonus() {
        starShotsFired = 0;
        if (bonusKind == 6) {
            var heartLane = romRandom.lane();
            for (var ball = 0; ball < 3; ball += 1) {
                drops.add(new FallingItem(ball, 6,
                          ball == heartLane ? 1 : 0));
            }
        } else {
            // Bank 36 5CB2/5D77: one random byte chooses a three-lane
            // permutation. Each two-bit field is plain, star, or Boo.
            var pattern = [36, 24, 33, 9, 18, 6, 33, 24]
                          [romRandom.sample() & 7];
            for (var lane = 0; lane < 3; lane += 1) {
                var romContent = (pattern >> (lane * 2)) & 3;
                // ROM 6 fires the star; 7 is plain; 8 vanishes at launch.
                var content = romContent == 0 ? 1 :
                              (romContent == 1 ? 0 : 2);
                drops.add(new FallingItem(lane, 5, content));
            }
        }
        nextBonus += 100;
        bonusKind = 0;
        bonusDelay = -1;
    }

    function shipSource() {
        var side = shipSide();
        return side == 1 ? 2 : (side == 0 ? 1 : 0);
    }

    function shipSide() {
        return romParameters.shipSides[parameterIndex()];
    }

    function speedStep() {
        return romParameters.speedValues[parameterIndex()];
    }

    function shotX(item) {
        var travel = item.age > 80 ? 80 : item.age;
        return 110 - floorInt((110 - (16 + item.lane * 32)) *
                                travel / 80.0);
    }

    function shotY(item) {
        if (item.age <= 80) {
            return floorInt(59 - 0.75 * item.age +
                              0.0094 * item.age * item.age);
        }
        return 59 + floorInt((item.age - 80) * 0.50);
    }

    function fishCatches(lane) {
        return fishMotion.rescueLane() == lane;
    }

    function missDuration() {
        // The measured center-lane cannon return finishes three frames
        // before FishMotion's current phase estimate.
        if (missFromCannon && missLane == 1) { return 254; }
        var fishEnd = fishMotion.missDuration();
        if (fishEnd > 0) { return fishEnd; }
        // The ROM's Lakitu travel distance depends on the missed lane in
        // both modes. Other moving-object interactions may shorten a stage.
        if (missLane == 0) { return 338; }
        if (missLane == 1) { return missFromCannon ? 254 : 257; }
        return 254;
    }

    function recordMiss(kind, lane) {
        misses += 1;
        missKinds.add(kind >= 0 && kind <= 2 ? kind : 0);
        missLane = lane;
        missFromCannon = kind == 3;
        // ROM bank 36 caller 4FC4 keeps its cannon wait timer running
        // during the water reaction. Lane choices start when it expires,
        // even after the visible objects are cleared.
        missCannonRetry = false;
        missCannonWaitFrames = 0;
        for (var pending = 0; pending < drops.size(); pending += 1) {
            var candidate = drops[pending];
            if (candidate.kind == 3 && candidate.state == 4) {
                missCannonRetry = true;
                missCannonLane = candidate.lane;
                missCannonSource = candidate.source;
                missCannonWaitFrames = candidate.waitFrames;
                break;
            }
        }
    }

    function healMiss() {
        if (misses <= 0) { return; }
        misses -= 1;
        if (missKinds.size() > 0) {
            missKinds = missKinds.slice(0, missKinds.size() - 1);
        }
        vibrateCatch();
    }

    function advanceMiss() {
        var previous = missFrames;
        var elapsed = System.getTimer() - missStartMs;
        if (elapsed < 0) {
            missStartMs = System.getTimer() - floorInt(missFrames * 100000.0 / 5973.0);
            elapsed = System.getTimer() - missStartMs;
        }
        var elapsedFrames = floorInt(elapsed * 5973.0 / 100000.0);
        if (elapsedFrames >= missDuration()) {
            missCarryFrames = elapsedFrames - missDuration();
            missFrames = missDuration();
        } else {
            missFrames = elapsedFrames;
        }
        if (missFrames < previous) { missFrames = previous; }
        // The cannon's hidden wait continues during the miss. ROM bank 36
        // chooses a lane once per frame after the wait expires. A successful
        // occupancy claim can launch a shot during the reaction.
        for (var missFrame = previous + 1;
             missFrame <= missFrames; missFrame += 1) {
            romRandom.tickFrames(1);
            if (missCannonRetry) {
                missCannonWaitFrames += 1;
                if (missCannonWaitFrames >= 51) {
                    var targetLane = romRandom.lane();
                    if (spawnHistory.claimCannon()) {
                        missCannonRetry = false;
                        var launched = false;
                        for (var queued = 0; queued < drops.size(); queued += 1) {
                            var waiting = drops[queued];
                            if (waiting.kind != 3 || waiting.state != 4) { continue; }
                            waiting.lane = targetLane;
                            waiting.state = 5;
                            waiting.age = 0;
                            launched = true;
                            break;
                        }
                        if (!launched) {
                            var shot = new FallingItem(targetLane, 3,
                                                       missCannonSource);
                            shot.state = 5;
                            shot.age = 0;
                            drops.add(shot);
                        }
                    }
                }
            }
        }
        fishMotion.advanceMiss(previous, missFrames, missDuration());
        fishX = fishMotion.x();
        for (var i = drops.size() - 1; i >= 0; i -= 1) {
            var item = drops[i];
            if (item.state == 8) {
                item.age = missFrames;
                if (missFrames >= missDuration()) { drops.remove(item); }
            } else if (missFrames >= 58) {
                // The ROM clears surviving objects at miss stage 3 (frame 58).
                drops.remove(item);
            }
        }
        if (missFrames >= missDuration()) {
            drops = [];
            spawnHistory.reset();
            if (missCannonRetry && misses < 3) {
                var retryCannon = new FallingItem(missCannonLane, 3,
                                                  missCannonSource);
                retryCannon.state = 4;
                retryCannon.waitFrames = missCannonWaitFrames;
                drops.add(retryCannon);
            }
            missFrames = -1;
            if (misses >= 3) { screenState = 2; clearRound(); }
        }
    }

    function onTick() {
        if (screenState != 1) { return; }
        recordTickGap();
        var elapsedMs = lastTickMs - lastSimMs;
        lastSimMs = lastTickMs;
        if (elapsedMs < 0 || elapsedMs > 10000) { elapsedMs = 100; }
        // Game Boy frames run at about 59.73 Hz; the 50 ms draw timer
        // follows them while elapsed time preserves simulation speed.
        var frameUnits = simFrameRemainder + elapsedMs * 5973;
        var frameCount = floorInt(frameUnits / 100000) + missCarryFrames;
        missCarryFrames = 0;
        simFrameRemainder = frameUnits % 100000;
        ticks += 1;
        if (fishJumpTicks >= 0) {
            fishJumpTicks += frameCount;
            if (fishJumpTicks >= 42) { fishJumpTicks = -1; }
        }
        if (missFrames >= 0) {
            advanceMiss();
            WatchUi.requestUpdate();
            return;
        }
        // The ROM's C283 remainder keeps six fractional bits. C284 receives
        // the integer carry from C282 + C283 on each emulated frame.
        for (var frame = 0; frame < frameCount; frame += 1) {
            romRandom.tickFrames(1);
            deferredSpawnKind = -1;
            var starCheckDue = starSequenceStage == 2;
            if (starSequenceStage == 1) {
                starSequenceWait -= 1;
                if (starSequenceWait < 0) { starSequenceStage = 2; }
            } else if (starSequenceStage == 3) {
                var shotActive = false;
                for (var shotIndex = 0; shotIndex < drops.size(); shotIndex += 1) {
                    if (drops[shotIndex].kind == 7 &&
                        (drops[shotIndex].state == 5 || drops[shotIndex].state == 6)) {
                        shotActive = true;
                        break;
                    }
                }
                if (!shotActive) {
                    if (starSequenceWait > 0) { starSequenceWait -= 1; }
                    else { starSequenceStage = 4; }
                }
            }
            fishMotion.advance();
            fishX = fishMotion.x();
            ageFraction += speedStep();
            var frameRate = 0;
            while (ageFraction >= 64) {
                ageFraction -= 64;
                frameRate += 1;
            }
            if (starSequenceStage == 4) {
                var repeatStar = new FallingItem(0, 7, 3);
                repeatStar.state = 4;
                repeatStar.waitFrames = 17;
                drops.add(repeatStar);
                starSequenceStage = 5;
            }
            // The ROM samples its random table each frame during the latter
            // part of a cannon wait, before the regular spawn selection.
            for (var waitingIndex = 0; waitingIndex < drops.size(); waitingIndex += 1) {
                var cannonWaiting = drops[waitingIndex];
                if (cannonWaiting.state == 4 && cannonWaiting.kind != 7 &&
                    cannonWaiting.waitFrames + 1 >=
                    (cannonWaiting.kind == 7 ? 18 : 51)) {
                    var cannonLane = romRandom.lane();
                    var spaceAvailable = cannonWaiting.kind == 7 ?
                                         spawnHistory.claimStar() :
                                         spawnHistory.claimCannon();
                    if (spaceAvailable) {
                        if (cannonWaiting.kind == 7) {
                            starSequenceStage = 1;
                            starSequenceWait = 16;
                            starShotsFired += 1;
                        }
                        cannonWaiting.lane = cannonLane;
                        cannonWaiting.state = 5;
                        cannonWaiting.age = cannonWaiting.kind == 7 ?
                                            -frameRate : 0;
                    }
                }
            }
            var spawnCooldownBeforeFrame = spawnCooldown;
            var preCatchActive = activeSpawnCount();
            var retryAfterCatch = false;
            var deferForTable = false;
            var deferredStarWaiters = [];
            var priorCap = activeLimit();
            spawnCooldown -= frameRate;
            if (spawnCooldown < 0) {
                spawnCooldown += 16;
                spawnHistory.shift();
                if (bonusDelay < 0) {
                    var projectedGain = projectedScoreGain(frameRate);
                    deferForTable = projectedGain > 0 &&
                        romParameters.indexFor(score + projectedGain) !=
                        parameterIndex() && shipTransitionFrames <= 0;
                    // A catch can raise the score table's object cap before
                    // the ROM's launch choice on this same frame.
                    retryAfterCatch = !deferForTable &&
                                      shipTransitionFrames <= 0 &&
                                      activeSpawnCount() >= priorCap;
                    if (!retryAfterCatch && !deferForTable) {
                        attemptRegularSpawn(frameRate, false);
                    }
                }
            }
            // The ROM chooses a regular spawn before drawing for the next
            // star shot on frames where both are due.
            if (!deferForTable && starCheckDue && starSequenceStage == 2 &&
                (romRandom.sample() & 7) != 0) {
                starSequenceStage = 3;
                starSequenceWait = 32;
            }
            for (var repeatIndex = 0; repeatIndex < drops.size(); repeatIndex += 1) {
                var repeatWaiting = drops[repeatIndex];
                if (repeatWaiting.kind == 7 && repeatWaiting.state == 4 &&
                    repeatWaiting.waitFrames + 1 >= 18) {
                    if (deferForTable) {
                        deferredStarWaiters.add(repeatWaiting);
                    } else {
                        var repeatLane = romRandom.lane();
                        if (spawnHistory.claimStar()) {
                            repeatWaiting.lane = repeatLane;
                            repeatWaiting.state = 5;
                            repeatWaiting.age = -frameRate;
                            starSequenceStage = 1;
                            starSequenceWait = 16;
                            starShotsFired += 1;
                        }
                    }
                }
            }
        if (shipTransitionFrames > 0) { shipTransitionFrames -= 1; }
        if (bombCooldown > 0) { bombCooldown -= 1; }
        if (pendingBombs > 0 && bombCooldown <= 0 && drops.size() < 8) {
            var bomb = new FallingItem(romRandom.lane(), 8, 0);
            bomb.y = 62;
            drops.add(bomb);
            pendingBombs -= 1;
            bombCooldown = 12;
        }
        for (var i = drops.size() - 1; i >= 0; i -= 1) {
            var item = drops[i];
            item.age += frameRate;
            if (item.kind == 5 || item.kind == 6) {
                if (item.state == 10) {
                    item.y = 12 + floorInt(item.age * 72.0 / 128.0);
                    if (item.age >= 128) {
                        if (item.source == 2) {
                            drops.remove(item);
                            continue;
                        }
                        item.state = 11; item.age = 0;
                    }
                } else {
                    item.y = 84 + floorInt(item.age * 20.0 / 128.0);
                    if (item.age >= (item.kind == 5 ? 106 : 126) &&
                        item.source == 1 &&
                        (demoMode || item.lane == boatLane)) {
                        if (demoMode) { boatLane = item.lane; }
                        if (item.kind == 5) {
                            item.kind = 7; item.state = 4; item.age = 0;
                            item.waitFrames = 0;
                        } else {
                            item.kind = 9; item.state = 2; item.age = 0;
                            item.y = 55;
                        }
                        continue;
                    }
                    if (item.age >= 128) {
                        drops.remove(item);
                    }
                }
                continue;
            }
            if (item.state == 4) {
                item.waitFrames += 1;
                continue;
            }
            if (item.kind == 7 && item.state == 5) {
                item.y = cannonPath.risingY(item.age);
                if (item.age >= 96) { item.state = 6; item.age = 0; }
                continue;
            }
            if (item.kind == 7 && item.state == 6) {
                item.y = cannonPath.fallingY(item.age);
                if (item.age >= 84 &&
                    (demoMode || item.lane == boatLane)) {
                    if (demoMode) { boatLane = item.lane; }
                    score += 5; recordScore(); vibrateCatch();
                    drops.remove(item);
                    if (starShotsFired >= starShotGoal()) {
                        starSequenceStage = 0;
                    } else {
                        starSequenceWait = 31;
                    }
                } else if (item.age >= 101) {
                    drops.remove(item);
                }
                continue;
            }
            if (item.kind >= 7 && item.kind <= 9) {
                if (item.kind == 9) { item.y += 2; }
                else { item.y = shotY(item); }
                if (item.y >= 101) {
                    if (demoMode && item.kind == 8) {
                        if (boatLane == item.lane) {
                            boatLane = (item.lane + 1) % 3;
                        }
                    } else if (demoMode || item.lane == boatLane) {
                        if (demoMode) { boatLane = item.lane; }
                        if (item.kind == 7) { score += 5; recordScore(); vibrateCatch(); }
                        else if (item.kind == 8) { recordMiss(0, item.lane); }
                        else { healMiss(); }
                    }
                    drops.remove(item);
                    if (misses >= 3) { screenState = 2; clearRound(); }
                }
                continue;
            }
            if (item.state == 8) {
                continue;
            }
            if (item.state == 7) {
                if (((item.age >= 1 && item.age <= 4) || item.age >= 99) &&
                    (demoMode || item.lane == boatLane)) {
                    if (demoMode) { boatLane = item.lane; }
                    score += 1;
                    vibrateCatch();
                    recordScore();
                    drops.remove(item);
                    continue;
                } else if (item.age >= 104) {
                    if (fishCatches(item.lane)) {
                        item.age = item.age % 104;
                        fishJumpTicks = 0;
                        fishMotion.beginBounce();
                        fishX = fishMotion.x();
                    } else {
                        recordMiss(item.kind, item.lane);
                        item.state = 8; item.age = 0; item.y = 111;
                        fishMotion.beginMiss(item.lane);
                        fishX = fishMotion.x();
                        fishJumpTicks = -1;
                        missFrames = 0;
                        missStartMs = System.getTimer() -
                                      floorInt((frameCount - frame - 1) *
                                               100000.0 / 5973.0);
                        break;
                    }
                }
                item.y = fishBouncePath.y(item.age) +
                         (item.kind == 1 ? -3 : (item.kind == 2 ? 1 : 0));
                continue;
            }
            if (item.state == 3) {
                if (item.age >= 112) {
                    item.state = 4; item.age = 0; item.waitFrames = 0;
                }
                continue;
            }
            if (item.state == 4) {
                item.waitFrames += 1;
                continue;
            }
            if (item.state == 5) {
                item.y = cannonPath.risingY(item.age);
                if (item.age >= 96) { item.state = 6; item.age = 0; }
                continue;
            }
            if (item.state == 6) {
                item.y = cannonPath.fallingY(item.age);
                if (item.age >= 84 && (demoMode || item.lane == boatLane)) {
                    if (demoMode) { boatLane = item.lane; }
                    score += 1; vibrateCatch(); recordScore();
                    drops.remove(item);
                } else if (item.age >= 101) {
                    recordMiss(3, item.lane);
                    item.state = 8; item.age = 0; item.y = 111;
                    fishMotion.beginMiss(item.lane);
                    fishX = fishMotion.x();
                    fishJumpTicks = -1;
                    missFrames = 0;
                    missStartMs = System.getTimer() -
                                  floorInt((frameCount - frame - 1) *
                                           100000.0 / 5973.0);
                    break;
                }
                continue;
            }
            if (item.kind != 4 && item.state == 1 &&
                item.age >= spawnLimit(item.kind, item.lane, item.source)) {
                item.state = item.kind == 3 ? 3 : 2;
                item.age = 0;
            }
            if (item.kind == 4) {
                item.y += 2;
            } else if (item.state == 2) {
                item.y = fallY(item.kind, item.lane, item.source, item.age);
            }
            var starLands = item.kind == 4 && item.y >= 100;
            var catchReady = item.kind != 4 && item.state == 2 &&
                             (demoMode || item.lane == boatLane) &&
                             item.age >= catchAge(item.kind, item.lane,
                                                  item.source);
            var waterReady = item.kind != 4 && item.state == 2 &&
                             item.age >= waterAge(item.kind, item.lane,
                                                   item.source);
            if (starLands || catchReady || waterReady) {
                if (demoMode || item.lane == boatLane) {
                    if (demoMode) { boatLane = item.lane; }
                    score += item.kind == 4 ? 5 : 1;
                    vibrateCatch();
                    // Gallery stars are high-score milestones, not caught items.
                    recordScore();
                } else {
                    if (item.kind != 4 && fishCatches(item.lane)) {
                        item.state = 7; item.age = 0;
                        item.y = fishBouncePath.y(0) +
                                 (item.kind == 1 ? -3 : (item.kind == 2 ? 1 : 0));
                        fishJumpTicks = 0;
                        fishMotion.beginBounce();
                        fishX = fishMotion.x();
                        continue;
                    }
                    recordMiss(item.kind, item.lane);
                    item.state = 8; item.age = 0; item.y = 111;
                    fishMotion.beginMiss(item.lane);
                    fishX = fishMotion.x();
                    fishJumpTicks = -1;
                    missFrames = 0;
                    missStartMs = System.getTimer() -
                                  floorInt((frameCount - frame - 1) *
                                           100000.0 / 5973.0);
                    break;
                }
                drops.remove(item);
            }
        }
        if (missFrames == 0) {
            // A miss stops the ROM's regular scheduler before this frame's
            // timer subtraction. Keep C274's pre-frame value across the
            // water sequence instead of restarting every branch at zero.
            spawnCooldown = spawnCooldownBeforeFrame;
        }
        if (deferredSpawnKind >= 0 && shipSide() != deferredSpawnSide &&
            spawnHistory.permits(deferredSpawnKind, shipSide(), deferredSpawnLane)) {
            var deferred = new FallingItem(deferredSpawnLane,
                                           deferredSpawnKind, shipSource());
            deferred.age = 0;
            drops.add(deferred);
            spawnHistory.mark(deferredSpawnKind, shipSide(), deferredSpawnLane);
            lastSpawnLane = deferredSpawnLane;
        }
        if (retryAfterCatch && missFrames < 0 && activeLimit() > priorCap &&
            activeSpawnCount() < activeLimit()) {
            var bonusObjectActive = false;
            for (var bonusIndex = 0; bonusIndex < drops.size(); bonusIndex += 1) {
                if (drops[bonusIndex].kind == 5 || drops[bonusIndex].kind == 6) {
                    bonusObjectActive = true;
                    break;
                }
            }
            if (!bonusObjectActive) { attemptRegularSpawn(0, true); }
        }
        if (deferForTable && missFrames < 0) {
            // Catch first for the score table, but retain the slot count
            // used by the ROM's pre-catch spawn eligibility check.
            attemptRegularSpawnAtActive(0, true, preCatchActive);
            if (starCheckDue && starSequenceStage == 2 &&
                (romRandom.sample() & 7) != 0) {
                starSequenceStage = 3;
                starSequenceWait = 32;
            }
            for (var starIndex = 0; starIndex < deferredStarWaiters.size();
                 starIndex += 1) {
                var waitingStar = deferredStarWaiters[starIndex];
                if (waitingStar.state != 4) { continue; }
                var starLane = romRandom.lane();
                if (spawnHistory.claimStar()) {
                    waitingStar.lane = starLane;
                    waitingStar.state = 5;
                    waitingStar.age = 0;
                    waitingStar.y = cannonPath.risingY(0);
                    starSequenceStage = 1;
                    starSequenceWait = 16;
                    starShotsFired += 1;
                }
            }
        }
        if (screenState == 1 && missFrames < 0) {
            if (bonusDelay < 0 && score >= nextBonus) {
                bonusKind = (misses > 0 &&
                             (nextBonus == 200 || nextBonus == 500 ||
                              nextBonus == 700)) ? 6 : 5;
                bonusDelay = 0;
            } else if (bonusDelay >= 0) {
                bonusDelay += 1;
                if (bonusDelay >= 10 && drops.size() <= 5) {
                    spawnBonus();
                }
            }
        }
        if (missFrames >= 0) { break; }
        }
        WatchUi.requestUpdate();
    }

    function onTouch(x, y) {
        if (screenState == 1) {
            if (demoMode || buttons) {
                pauseGame();
            } else if (flickMode) {
                return;
            } else if (missFrames >= 0) {
                return;
            } else if ((orientation == 0 && x < screenWidth / 2) ||
                       (orientation == 1 && y < screenHeight / 2) ||
                       (orientation == 2 && y >= screenHeight / 2)) {
                moveBoat(-1);
            } else {
                moveBoat(1);
            }
            return;
        }
        if (screenState == 3) {
            selectPause();
            return;
        }
        if (screenState == 2) { showMenu(); return; }
        selectMenu();
    }

    function topButton() {
        if (screenState == 1) {
            if (demoMode) { pauseGame(); }
            else if (buttons) { moveBoat(orientation == 2 ? 1 : -1); }
            else { pauseGame(); }
        } else if (screenState == 3) {
            scrollPause(-1);
        } else if (screenState == 0) {
            scrollMenu(-1);
        } else {
            showMenu();
        }
    }

    function bottomButton() {
        if (screenState == 1) {
            if (demoMode) { pauseGame(); }
            else if (buttons) { moveBoat(orientation == 2 ? -1 : 1); }
            else { pauseGame(); }
        } else if (screenState == 3) {
            scrollPause(1);
        } else if (screenState == 0) {
            scrollMenu(1);
        } else {
            showMenu();
        }
    }

    function drawCentered(dc, label, y, color) {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(screenWidth / 2, y, menuFont, label, Graphics.TEXT_JUSTIFY_CENTER);
    }

    function refreshHudLabels() {
        if (score != hudScore || misses != hudMisses) {
            scoreLabel = score.toString() + "  MISS " + misses.toString();
            hudScore = score;
            hudMisses = misses;
        }
        var best = hard ? highHard : highEasy;
        if (best != hudHigh || starsTotal != hudStars || hard != hudHard) {
            highLabel = "HI " + best.toString() +
                        "  STARS " + starsTotal.toString();
            hudHigh = best;
            hudStars = starsTotal;
            hudHard = hard;
        }
        if (buttons != hudButtons || orientation != hudOrientation) {
            controlLabel = buttons ?
                           (orientation == 2 ? "TOP R   BOTTOM L" :
                                               "TOP L   BOTTOM R") :
                           (orientation == 0 ? "TAP LEFT / RIGHT" :
                                               "TAP TOP / BOTTOM");
            hudButtons = buttons;
            hudOrientation = orientation;
        }
    }

    function stageFrame(age, limit, count) {
        var frame = 0;
        for (var index = 1; index < count; index += 1) {
            if (age * count >= limit * index) { frame = index; }
        }
        return frame;
    }

    function paint(dc, x, y, bitmap) {
        if (assetOrientation == 1) {
            dc.drawBitmap(screenWidth - y - bitmap.getWidth(), x, bitmap);
        } else if (assetOrientation == 2) {
            dc.drawBitmap(y, screenHeight - x - bitmap.getHeight(), bitmap);
        } else {
            dc.drawBitmap(x, y, bitmap);
        }
    }

    function fillBox(dc, x, y, width, height) {
        if (assetOrientation == 1) {
            dc.fillRectangle(screenWidth - y - height, x, height, width);
        } else if (assetOrientation == 2) {
            dc.fillRectangle(y, screenHeight - x - width, height, width);
        } else {
            dc.fillRectangle(x, y, width, height);
        }
    }

    function drawMissReaction(dc, left, top) {
        if (missFrames < 0) { return; }
        if (missFrames < 60) {
            // The ROM uses two independently positioned OAM tiles here.
            // Draw the later slot first so the earlier slot keeps priority.
            for (var which = 1; which >= 0; which -= 1) {
                var splashCode = missSplashPath.code(missFrames, which);
                if (splashCode < 0) { continue; }
                var splashX = (splashCode >> 16) + missLane * 32;
                var splashY = 100 + ((splashCode >> 8) & 255);
                var splashTile = splashCode & 255;
                paint(dc,left + splashX * 2, top + splashY * 2,
                      missSplashBitmaps[splashTile]);
            }
            if (missFrames == 59 && missKinds.size() > 0 &&
                missKinds[missKinds.size() - 1] == 0) {
                paint(dc,left + (16 + missLane * 32) * 2,
                          top + 119 * 2, missSwimBitmaps[1]);
            }
            return;
        }
        var returnStart = missLane == 0 ? 218 :
                          (missLane == 1 ? 196 : 182);
        if (assetOrientation == 0) {
            dc.setClip(left, top, 320, 288);
        } else {
            dc.setClip(top, left, 288, 320);
        }
        var lakituCode = missLakituPath.code(missLane, missFrames);
        if (lakituCode >= 0) {
            var lakituX = (lakituCode >> 8) - 16;
            var lakituY = 60 + ((lakituCode >> 4) & 15);
            var lakituPose = lakituCode & 15;
            paint(dc,left + lakituX * 2, top + lakituY * 2,
                  lakituBitmaps[lakituPose]);
        }
        var characterKind = missKinds.size() > 0 ?
                            missKinds[missKinds.size() - 1] : 0;
        if (characterKind > 2) { characterKind = 0; }
        if (missFrames < returnStart - 11) {
            var swimCode = missSwimPath.code(missLane, missFrames);
            var swimX = swimCode >> 2;
            var swimPose = (swimCode >> 1) & 1;
            var swimFlip = swimCode & 1;
            var swimY = characterKind == 0 ? 119 :
                        (characterKind == 1 ? 116 : 118);
            paint(dc,left + swimX * 2, top + swimY * 2,
                  missSwimBitmaps[characterKind * 4 + swimPose * 2 + swimFlip]);
            dc.clearClip();
            return;
        }
        var returnCode = missReturnPath.code(characterKind, missLane,
                                              missFrames);
        var returnX = (returnCode >> 8) - 16;
        var returnY = 80 + ((returnCode >> 2) & 63);
        var returnPose = returnCode & 3;
        paint(dc,left + returnX * 2, top + returnY * 2,
              missReturnBitmaps[characterKind * 3 + returnPose]);
        dc.clearClip();
    }

    function drawRomNumber(dc, value, right, y, minimumDigits) {
        var digitWidth = 16;
        var divisor = 1;
        while (value >= divisor * 10) { divisor *= 10; }
        var digits = 1;
        var test = divisor;
        while (test > 1) { test = floorInt(test / 10.0); digits += 1; }
        while (digits < minimumDigits) { divisor *= 10; digits += 1; }
        var x = right - digits * digitWidth;
        while (divisor >= 1) {
            var digit = floorInt(value / divisor) % 10;
            paint(dc,x, y, hudDigitBitmaps[digit]);
            x += digitWidth;
            divisor = floorInt(divisor / 10.0);
        }
    }

    function drawGameHud(dc) {
        dc.setColor(0x4195F5, 0x4195F5);
        fillBox(dc,80, 31, 234, 39);
        drawRomNumber(dc, score, 164, 34, 1);
        paint(dc,168, 42, hudStarBitmap);
        drawRomNumber(dc, starsTotal, 218, 34, 1);
        if (misses > 0) {
            paint(dc,220, 42, hudMissLabelBitmap);
            for (var i = 0; i < missKinds.size() && i < 3; i += 1) {
                paint(dc,262 + i * 16, 42,
                              hudMissBitmaps[missKinds[i]]);
            }
        }
        var now = System.getClockTime();
        var hour = now.hour;
        if (!clockUses24Hour) {
            hour = hour % 12;
            if (hour == 0) { hour = 12; }
        }
        dc.setColor(0x4195F5, 0x4195F5);
        if (demoMode) {
            fillBox(dc,126, 304, 138, 70);
            if (orientation == 0) {
                drawCentered(dc, "DEMO", 309, 0xFFFFFF);
            }
        }
        fillBox(dc,124, 336, 142, 38);
        drawRomNumber(dc, hour, 162, 339, 2);
        paint(dc,166, 339, hudClockColonBitmap);
        drawRomNumber(dc, now.min, 210, 339, 2);
        paint(dc,214, 339, hudClockColonBitmap);
        drawRomNumber(dc, now.sec, 258, 339, 2);
    }

    function drawGame(dc) {
        var left = (screenWidth - 320) / 2;
        var top = (screenHeight - 288) / 2;
        paint(dc,left, top, sceneBitmap);
        var side = shipSide();
        paint(dc,left + (side == 0 ? 0 : (side == 1 ? 96 : 192)),
                      top + 32, shipBitmap);
        var fishFrame = fishMotion.frame();
        var fishY = fishMotion.y() * 2;
        if (fishMotion.crossing()) { fishFrame = 2; }
        if (fishJumpTicks >= 0) {
            fishFrame = fishJumpTicks < 12 ? 2 :
                        (fishJumpTicks < 30 ? 3 : 4);
            fishY = fishFrame == 2 ? 216 :
                    (fishFrame == 3 ? 232 : 264);
        }
        if (fishMotion.visible()) {
            paint(dc,left + fishX * 2, top + fishY,
                          fishBitmaps[fishFrame]);
        }
        for (var i = 0; i < drops.size(); i += 1) {
            var item = drops[i];
            if (item.state == 4) { continue; }
            if (item.kind == 5 || item.kind == 6) {
                var bonusArt = item.kind == 5 ?
                               (item.state == 10 ? eggBitmap : eggOpenBitmap) :
                               (item.state == 10 ? magicBitmap : magicOpenBitmap);
                paint(dc,left + (16 + item.lane * 32) * 2,
                              top + item.y * 2, bonusArt);
            } else if (item.kind == 7) {
                var bonusX = item.state == 5 ?
                             cannonPath.risingX(item.lane, item.age) :
                             (item.state == 6 ? 20 + item.lane * 32 :
                              shotX(item));
                paint(dc,left + bonusX * 2,
                              top + item.y * 2, starBitmap);
            } else if (item.kind == 8) {
                paint(dc,left + shotX(item) * 2,
                              top + item.y * 2, bombBitmap);
            } else if (item.kind == 9) {
                paint(dc,left + (16 + item.lane * 32) * 2,
                              top + item.y * 2, heartBitmap);
            } else if (item.state == 8) {
                continue;
            } else if (item.state == 7) {
                var rescueKind = item.kind == 3 ? 0 : item.kind;
                paint(dc,left + (16 + item.lane * 32) * 2 -
                              (rescueKind == 2 ? 2 : 0),
                          top + item.y * 2, bounceBitmaps[rescueKind]);
            } else if (item.state == 3) {
                var entryPose = cannonEntryPath.pose(item.age);
                var entryArt = entryPose == 3 ?
                               auditedArt.fallBitmap(0, 0) :
                               toadFallBitmaps[entryPose];
                paint(dc,left + cannonEntryPath.x(item.age) * 2,
                          top + cannonEntryPath.y(item.age) * 2, entryArt);
            } else if (item.state == 5) {
                if (item.age < 29) {
                    var sparkPhase = item.age < 11 ? 0 :
                                     (item.age < 20 ? 1 : 2);
                    var sparkX = sparkPhase == 0 ? 125 :
                                 (sparkPhase == 1 ? 122 : 120);
                    var sparkY = sparkPhase == 0 ? 78 :
                                 (sparkPhase == 1 ? 75 : 73);
                    paint(dc,left + sparkX * 2, top + sparkY * 2,
                              cannonBitmaps[sparkPhase]);
                }
                paint(dc,left + cannonPath.risingX(item.lane, item.age) * 2,
                              top + cannonPath.risingY(item.age) * 2,
                              cannonToadBitmap);
            } else if (item.state == 6) {
                paint(dc,left + (20 + item.lane * 32) * 2,
                              top + cannonPath.fallingY(item.age) * 2,
                              cannonToadBitmap);
            } else if (item.state == 4) {
                continue;
            } else if (item.kind == 4) {
                var starX = 16 + item.lane * 32;
                var starIx = left + starX * 2;
                var starIy = top + item.y * 2;
                paint(dc,starIx, starIy, starBitmap);
            } else if (item.state == 1) {
                var spawnFrame = stageFrame(item.age,
                                             spawnLimit(item.kind, item.lane,
                                                        item.source), 8);
                var startX = item.source == 0 ? 104 :
                             (item.source == 2 ? 56 + item.lane * 8 : 8);
                var endX = 16 + item.lane * 32;
                var spawnX = floorInt(startX +
                             (endX - startX) * spawnFrame / 7.0);
                var characterKind = item.kind == 3 ? 0 : item.kind;
                var spawnY = auditedArt.y(characterKind, spawnFrame);
                if (item.kind == 1) {
                    var depthLane = item.source == 0 ? item.lane :
                                    2 - item.lane;
                    spawnY -= floorInt((2 - depthLane) *
                                          27.0 * spawnFrame / 7.0);
                }
                var sx = left + spawnX * 2;
                var sy = top + spawnY * 2;
                paint(dc,sx, sy, auditedArt.spawnBitmap(characterKind, spawnFrame));
            } else {
                if (item.kind == 0 || item.kind == 3) {
                    var toadPhase = item.age % 112;
                    if (item.age == 0 && item.kind == 0) {
                        paint(dc,left + (21 + item.lane * 32) * 2,
                                  top + (item.y + 1) * 2,
                                  auditedArt.fallBitmap(0, 0));
                        continue;
                    }
                    var toadPose = toadPhase < 14 ||
                                   (toadPhase >= 56 && toadPhase < 70) ? 0 :
                                   (toadPhase < 56 ? 1 : 2);
                    var toadOffset = toadPose == 1 ? 2 :
                                     (toadPose == 2 ? -2 : 0);
                    // The side pose shifts another pixel for its middle
                    // 14-frame segment in the ROM's OAM trace.
                    if (toadPhase >= 28 && toadPhase < 42) {
                        toadOffset += 1;
                    } else if (toadPhase >= 84 && toadPhase < 98) {
                        toadOffset -= 1;
                    }
                    paint(dc,left + (16 + item.lane * 32 + toadOffset) * 2,
                              top + item.y * 2,
                              toadFallBitmaps[toadPose]);
                    continue;
                }
                if (item.age == 0) {
                    var firstX = 16 + item.lane * 32 +
                                 (item.kind == 1 ?
                                  (item.source == 0 ? 5 : 3) : 0);
                    var firstY = item.y + (item.kind == 1 ? 1 : -2);
                    paint(dc,left + firstX * 2, top + firstY * 2,
                              auditedArt.fallBitmap(item.kind, 0));
                    continue;
                }
                var fallPose = 0;
                var fallBitmaps = yoshiFallBitmaps;
                var fallX = 16 + item.lane * 32;
                if (item.kind == 1) {
                    var fallDepth = item.source == 0 ?
                                    item.lane : 2 - item.lane;
                    // One sway cycle spans the character's fall path:
                    // long 224, middle 128, short 32, center-ship 144 ages.
                    var yoshiUnit = item.source == 2 ? 18 :
                                    (fallDepth == 0 ? 28 :
                                     (fallDepth == 1 ? 16 : 4));
                    var yoshiPhase = item.age % (yoshiUnit * 8);
                    fallPose = yoshiPhase < yoshiUnit ||
                               (yoshiPhase >= yoshiUnit * 4 &&
                                yoshiPhase < yoshiUnit * 5) ? 0 :
                               (yoshiPhase < yoshiUnit * 4 ? 1 : 2);
                    fallX += fallPose == 0 ? 0 : (fallPose == 1 ? 1 : -2);
                    if (yoshiPhase >= yoshiUnit * 2 &&
                        yoshiPhase < yoshiUnit * 3) {
                        fallX += 1;
                    } else if (yoshiPhase >= yoshiUnit * 6 &&
                               yoshiPhase < yoshiUnit * 7) {
                        fallX -= 1;
                    }
                } else {
                    var dkPhase = item.age % 32;
                    fallPose = dkPhase < 4 ||
                               (dkPhase >= 16 && dkPhase < 20) ? 0 :
                               (dkPhase < 16 ? 1 : 2);
                    fallBitmaps = dkFallBitmaps;
                    fallX += fallPose == 0 ? 0 : (fallPose == 1 ? 1 : -2);
                    if (dkPhase >= 8 && dkPhase < 12) {
                        fallX += 1;
                    } else if (dkPhase >= 24 && dkPhase < 28) {
                        fallX -= 1;
                    }
                }
                var fx = left + fallX * 2;
                var fy = top + item.y * 2;
                paint(dc,fx, fy, fallBitmaps[fallPose]);
            }
        }
        if (boatLane == 0) {
            paint(dc,left + 32, top + 194, leftBitmap);
        } else if (boatLane == 1) {
            paint(dc,left + 96, top + 194, centerBitmap);
        } else {
            paint(dc,left + 160, top + 194, rightBitmap);
        }
        drawMissReaction(dc, left, top);
        drawGameHud(dc);
    }

    function renderPage(dc) {
        dc.setColor(0x102038, 0x102038);
        dc.clear();
        if (screenState == 0) {
            dc.setColor(0xFFFFFF, Graphics.COLOR_TRANSPARENT);
            dc.drawText(screenWidth / 2, 55, menuFont,
                        "PARACHUTE", Graphics.TEXT_JUSTIFY_CENTER);
            drawCentered(dc, menuLabel((menuSelection + menuCount() - 1) % menuCount()),
                         139, 0xFFFFFF);
            dc.setColor(0x29405E, 0x29405E);
            dc.fillRectangle(74, 179, screenWidth - 148, 44);
            drawCentered(dc, menuLabel(menuSelection), 185, 0xF8E060);
            drawCentered(dc, menuLabel((menuSelection + 1) % menuCount()),
                         237, 0xFFFFFF);
            drawCentered(dc, "SWIPE OR USE BUTTONS", 278, 0xA8C8E0);
            drawCentered(dc, "TAP TO SELECT", 304, 0xFFFFFF);
            drawCentered(dc, "HI " + (hard ? highHard : highEasy).toString() +
                         "  STARS " + starsTotal.toString(), 331, 0xA8C8E0);
            return;
        }
        drawGame(dc);
        if (screenState == 2 || screenState == 3) {
            dc.setColor(0x102038, 0x102038);
            if (screenState == 2) {
                dc.fillRectangle(65, 127, screenWidth - 130, 160);
                drawCentered(dc, "GAME OVER", 160, 0xFFFFFF);
                drawCentered(dc, "TAP FOR MENU", 219, 0xF8E060);
            } else {
                dc.fillRectangle(65, 95, screenWidth - 130, 205);
                drawCentered(dc, demoMode ? "DEMO PAUSED" :
                             "PAUSED & SAVED", 106, 0xFFFFFF);
                drawCentered(dc, pauseLabel((pauseSelection + 4) % 5), 143, 0xFFFFFF);
                dc.setColor(0x29405E, 0x29405E);
                dc.fillRectangle(80, 181, screenWidth - 160, 43);
                drawCentered(dc, pauseLabel(pauseSelection), 187, 0xF8E060);
                drawCentered(dc, pauseLabel((pauseSelection + 1) % 5), 231, 0xFFFFFF);
                drawCentered(dc, pauseSelection == 1 ?
                             "TAP TO CHANGE" : "TAP TO SELECT",
                             273, 0xA8C8E0);
            }
        }
    }

    function onUpdate(dc) {
        var drawStart = System.getTimer();
        screenWidth = dc.getWidth();
        screenHeight = dc.getHeight();
        if (screenState == 1) {
            if (assetOrientation != orientation) { loadArt(orientation); }
            renderPage(dc);
            recordDraw(drawStart);
            return;
        }
        if (assetOrientation != 0) { loadArt(0); }
        if (orientation == 0) {
            renderPage(dc);
            recordDraw(drawStart);
            return;
        }
        if (rotationBuffer == null ||
            rotationBuffer.getWidth() != screenWidth ||
            rotationBuffer.getHeight() != screenHeight) {
            rotationBuffer = Graphics.createBufferedBitmap({
                :width => screenWidth, :height => screenHeight
            });
            rotationOptionsOrientation = -1;
        }
        var bitmap = rotationBuffer.get();
        renderPage(bitmap.getDc());
        dc.setColor(0x102038, 0x102038);
        dc.clear();
        if (rotationTransform == null ||
            rotationOptionsOrientation != orientation) {
            rotationTransform = new Graphics.AffineTransform();
            if (orientation == 1) {
                rotationTransform.setMatrix([0.0, -1.0, screenWidth * 1.0,
                                             1.0, 0.0, 0.0]);
            } else {
                rotationTransform.setMatrix([0.0, 1.0, 0.0,
                                             -1.0, 0.0, screenHeight * 1.0]);
            }
            rotationOptions = {:transform => rotationTransform};
            rotationOptionsOrientation = orientation;
        }
        dc.drawBitmap2(0, 0, rotationBuffer, rotationOptions);
        recordDraw(drawStart);
    }
}

class DriftInput extends WatchUi.InputDelegate {
    var game;
    var lastHoldMs;
    var lastHoldReleaseMs;
    var lastHoldReleaseX;
    var lastHoldReleaseY;
    var lastSwipeMs;
    var lastDragMs;
    var lastDragX;
    var lastDragY;
    var lastDragMoveMs;
    var dragActive;
    var dragAnchor;
    var dragMoved;

    function initialize(view) {
        InputDelegate.initialize();
        game = view;
        lastHoldMs = -1000000;
        lastHoldReleaseMs = -1000000;
        lastHoldReleaseX = -1000;
        lastHoldReleaseY = -1000;
        lastSwipeMs = -1000000;
        lastDragMs = -1000000;
        lastDragX = -1000;
        lastDragY = -1000;
        lastDragMoveMs = -1000000;
        dragActive = false;
        dragAnchor = 0;
        dragMoved = false;
    }

    function recentEvent(at, duration) {
        var elapsed = System.getTimer() - at;
        return elapsed >= 0 && elapsed < duration;
    }

    function nearPoint(point, x, y) {
        var dx = point[0] - x;
        var dy = point[1] - y;
        if (dx < 0) { dx = -dx; }
        if (dy < 0) { dy = -dy; }
        return dx < 70 && dy < 70;
    }

    function recentScreenGesture(point) {
        if (recentEvent(lastHoldReleaseMs, 160) &&
            nearPoint(point, lastHoldReleaseX, lastHoldReleaseY)) {
            return true;
        }
        if (recentEvent(lastDragMs, 160) &&
            nearPoint(point, lastDragX, lastDragY)) {
            return true;
        }
        return recentEvent(lastSwipeMs, 120) &&
               !recentEvent(lastDragMs, 160);
    }

    function onTap(event) {
        // Some firmware versions issue a tap after the hold callback.
        // The release of a long touch must never choose a menu item or pause.
        var point = event.getCoordinates();
        System.println("INPUT tap x " + point[0] + " y " + point[1] +
                       " state " + game.screenState + " buttons " +
                       game.buttons + " flick " + game.flickMode);
        if (recentScreenGesture(point)) { return true; }
        if (game.screenState == 1 && game.buttons) {
            System.println("INPUT touch pause, control BUTTONS");
        }
        game.onTouch(point[0], point[1]);
        return true;
    }

    function onKey(event) {
        var key = event.getKey();
        System.println("INPUT key " + key + " state " + game.screenState +
                       " buttons " + game.buttons + " flick " + game.flickMode);
        if (key == WatchUi.KEY_ENTER || key == WatchUi.KEY_START ||
            key == WatchUi.KEY_UP) {
            game.topButton();
            return true;
        }
        if (key == WatchUi.KEY_ESC || key == WatchUi.KEY_DOWN) {
            // vívoactive 5 also reports a left-to-right touchscreen gesture
            // as KEY_ESC (5), without an onSwipe callback. It must never
            // pause Touch or Touch Flick gameplay.
            if (game.screenState == 1 && !game.buttons && !game.demoMode) {
                System.println("INPUT gameplay back key ignored");
                return true;
            }
            game.bottomButton();
            return true;
        }
        return false;
    }

    function onSwipe(event) {
        lastSwipeMs = System.getTimer();
        if (game.screenState == 1) {
            // Touch and Buttons modes consume swipes without menu actions.
            // Only the separately selected Touch Flick mode uses them.
            System.println("INPUT swipe " + event.getDirection() +
                           " buttons " + game.buttons +
                           " flick " + game.flickMode);
            if (game.flickMode &&
                (!dragMoved || !recentEvent(lastDragMoveMs, 350))) {
                // Firmware without intermediate drag events falls back to
                // the release-time swipe callback.
                game.touchMotion(event.getDirection());
            }
            dragActive = false;
            dragMoved = false;
            return true;
        }
        var direction = event.getDirection();
        var towardNext = (game.orientation == 0 && direction == WatchUi.SWIPE_UP) ||
                         (game.orientation == 1 && direction == WatchUi.SWIPE_RIGHT) ||
                         (game.orientation == 2 && direction == WatchUi.SWIPE_LEFT);
        var towardPrevious =
                         (game.orientation == 0 && direction == WatchUi.SWIPE_DOWN) ||
                         (game.orientation == 1 && direction == WatchUi.SWIPE_LEFT) ||
                         (game.orientation == 2 && direction == WatchUi.SWIPE_RIGHT);
        if (towardNext) {
            game.scrollFocused(1);
            return true;
        }
        if (towardPrevious) {
            game.scrollFocused(-1);
            return true;
        }
        return false;
    }

    function onHold(event) {
        // A long touch is never a menu action during play. Movement uses
        // short taps; the physical keys remain the pause control in touch mode.
        lastHoldMs = System.getTimer();
        System.println("INPUT hold state " + game.screenState);
        return game.screenState == 1;
    }

    function onRelease(event) {
        var point = event.getCoordinates();
        lastHoldReleaseMs = System.getTimer();
        lastHoldReleaseX = point[0];
        lastHoldReleaseY = point[1];
        return game.screenState == 1;
    }

    function onDrag(event) {
        if (game.screenState != 1) { return false; }
        if (game.demoMode) { return true; }
        var point = event.getCoordinates();
        lastDragMs = System.getTimer();
        lastDragX = point[0];
        lastDragY = point[1];
        if (!game.flickMode) {
            // On devices that deliver a drag before release, treat its first
            // position like a tap. The later synthetic tap is filtered by
            // lastDragMs above so one contact produces one movement.
            if (!game.buttons && !dragActive) {
                dragActive = true;
                game.onTouch(point[0], point[1]);
                System.println("INPUT touch drag start lane " + game.boatLane);
            }
            if (event.getType() == WatchUi.DRAG_TYPE_STOP) {
                dragActive = false;
            }
            return true;
        }
        var axis = game.orientation == 0 ? point[0] : point[1];
        var type = event.getType();
        if (type == WatchUi.DRAG_TYPE_START || !dragActive) {
            dragActive = true;
            dragAnchor = axis;
            dragMoved = false;
            return true;
        }
        var delta = axis - dragAnchor;
        if (game.orientation == 2) { delta = -delta; }
        if (!dragMoved && (delta >= 24 || delta <= -24)) {
            game.moveBoat(delta > 0 ? 1 : -1);
            dragMoved = true;
            lastDragMoveMs = System.getTimer();
            System.println("INPUT drag move " + delta);
        }
        if (type == WatchUi.DRAG_TYPE_STOP) { dragActive = false; }
        return true;
    }

    function onFlick(event) {
        lastSwipeMs = System.getTimer();
        if (game.screenState == 1 && game.flickMode) {
            // Garmin reports the same gesture as onSwipe and onFlick.
            // onSwipe is the one movement event, even when callbacks are late.
            System.println("TOUCH flick observed " + event.getDirection());
            return true;
        }
        return game.screenState == 1;
    }
}
