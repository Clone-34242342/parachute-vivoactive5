// Bank 36, CPU 0x6A6D: four-byte exclusion masks indexed by
// character kind * 9 + ship side * 3 + lane.
class SpawnHistory {
    var bytes;
    var masks;

    function initialize() {
        masks = [
            [0, 0, 48, 0], [0, 0, 48, 0], [0, 0, 24, 0],
            [0, 0, 48, 0], [0, 0, 48, 0], [0, 0, 48, 0],
            [0, 0, 24, 0], [0, 0, 48, 0], [0, 0, 48, 0],
            [0, 192, 0, 0], [0, 6, 0, 0], [0, 0, 48, 0],
            [0, 3, 0, 0], [0, 3, 0, 0], [0, 3, 0, 0],
            [0, 0, 48, 0], [0, 6, 0, 0], [0, 192, 0, 0],
            [0, 192, 0, 0], [1, 128, 0, 0], [3, 0, 0, 0],
            [1, 128, 0, 0], [1, 128, 0, 0], [1, 128, 0, 0],
            [3, 0, 0, 0], [1, 128, 0, 0], [0, 192, 0, 0]
        ];
        reset();
    }

    function reset() {
        bytes = [0, 0, 0, 0];
    }

    function setState(saved) {
        reset();
        if (saved == null || saved.size() != 4) { return; }
        for (var i = 0; i < 4; i += 1) {
            bytes[i] = saved[i] & 255;
        }
    }

    function shift() {
        var carry = 0;
        for (var i = 3; i >= 0; i -= 1) {
            var nextCarry = (bytes[i] & 128) != 0 ? 1 : 0;
            bytes[i] = ((bytes[i] << 1) & 255) | carry;
            carry = nextCarry;
        }
    }

    function permits(kind, shipSide, lane) {
        if (kind == 3) { return true; }
        var mask = masks[kind * 9 + shipSide * 3 + lane];
        for (var i = 0; i < 4; i += 1) {
            if ((bytes[i] & mask[i]) != 0) { return false; }
        }
        return true;
    }

    function mark(kind, shipSide, lane) {
        if (kind == 3) { return; }
        var mask = masks[kind * 9 + shipSide * 3 + lane];
        for (var i = 0; i < 4; i += 1) {
            bytes[i] = bytes[i] | mask[i];
        }
    }

    function claimCannon() {
        // Bank 36, 0x4FC1 checks the same four-byte occupancy map against
        // the cannon mask at 0x6AD9, then reserves it before firing.
        if ((bytes[1] & 124) != 0) { return false; }
        bytes[1] = bytes[1] | 124;
        return true;
    }

    function claimStar() {
        // Bank 36 0x5E44 uses the star-shot mask at 0x6AE5.
        if ((bytes[1] & 56) != 0) { return false; }
        bytes[1] = bytes[1] | 56;
        return true;
    }
}
