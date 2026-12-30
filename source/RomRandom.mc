// Lookup and update rule from the user-supplied ROM at CPU 0x063D.
import Toybox.Math;
class RomRandom {
    var table;
    var index;
    var counter;
    function initialize() {
        table = [
            39,126,219,204,48,20,79,156,136,210,144,114,41,193,62,122,130,44,68,82, 
            96,201,137,5,19,103,10,178,226,199,104,221,101,109,194,102,131,151,83,84, 
            50,167,240,224,209,200,8,118,36,246,163,183,87,98,117,251,92,129,182,7, 
            214,181,218,169,206,220,57,113,205,119,89,172,128,135,73,145,132,90,228,34, 
            211,29,77,195,18,1,248,155,142,235,141,81,97,160,187,225,26,203,100,197, 
            216,107,95,91,202,165,2,24,31,253,146,154,192,45,63,116,42,38,58,175, 
            12,121,244,76,0,71,127,23,239,247,180,93,185,37,159,74,15,188,110,152, 
            237,86,54,236,65,35,186,232,43,234,238,157,13,30,14,158,254,78,120,198, 
            143,173,49,46,27,47,242,245,241,134,138,55,6,75,148,11,230,222,115,112, 
            255,161,16,56,233,150,53,85,106,99,252,124,168,229,32,140,250,176,189,88, 
            17,72,162,69,40,217,64,21,179,164,25,227,94,231,67,190,4,133,215,243, 
            139,108,59,22,166,213,207,60,33,171,51,147,123,3,70,184,52,196,66,177, 
            28,174,80,249,170,111,61,208,105,153,191,212,125,223,149,9
        ];
        reseed();
    }
    function reseed() {
        // The ROM's menu advances FF9C and C0A8 together each frame.
        // Sampling a random menu phase preserves their paired sequence;
        // choosing the two bytes independently overproduced two-Toad starts.
        // 121/29 is the measured base pair in the supplied ROM fixture.
        index = 121;
        counter = 29;
        tickFrames(Math.rand() % 256);
    }
    function setState(newIndex, newCounter) {
        index = newIndex % 256;
        counter = newCounter % 256;
    }
    function tickFrames(frames) {
        // Bank 0 0x0629 is called once on each active game frame, before
        // gameplay selection. It updates FF9C as (5 * FF9C + 17) mod 256.
        // C0A8 increments in the same frame and supplies the table stride.
        for (var frame = 0; frame < frames; frame += 1) {
            counter = (counter + 1) % 256;
            index = (index * 5 + 17) % 256;
        }
    }
    function sample() {
        var value = table[index];
        index = (index + ((counter | 1) + 1)) % 256;
        return value;
    }
    function lane() {
        var value = sample();
        if (value == 0) { value = 1; }
        while (true) {
            value = (value >> 2) | ((value & 3) << 6);
            var laneValue = value & 3;
            if (laneValue != 0) { return laneValue - 1; }
        }
        return 0;
    }
}
