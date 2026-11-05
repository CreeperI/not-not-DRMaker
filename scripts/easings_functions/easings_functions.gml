function easeLinear(t) {
    return t;
}

function easeInSine(t) {
    return 1 - cos((t * pi) / 2);
}

function easeOutSine(t) {
    return sin((t * pi) / 2);
}

function easeInOutSine(t) {
    return -(cos(pi * t) - 1) / 2;
}

function easeInQuad(t) {
    return t * t;
}

function easeOutQuad(t) {
    return 1 - (1 - t) * (1 - t);
}

function easeInOutQuad(t) {
    if (t < 0.5) return 2 * t * t;
    var u = -2 * t + 2;
    return 1 - (u * u) / 2;
}

function easeInCubic(t) {
    return t * t * t;
}

function easeOutCubic(t) {
    var u = 1 - t;
    return 1 - u * u * u;
}

function easeInOutCubic(t) {
    if (t < 0.5) return 4 * t * t * t;
    var u = -2 * t + 2;
    return 1 - (u * u * u) / 2;
}

function easeInQuart(t) {
    return t * t * t * t;
}

function easeOutQuart(t) {
    var u = 1 - t;
    return 1 - u * u * u * u;
}

function easeInOutQuart(t) {
    if (t < 0.5) return 8 * t * t * t * t;
    var u = -2 * t + 2;
    return 1 - (u * u * u * u) / 2;
}

function easeInQuint(t) {
    return t * t * t * t * t;
}

function easeOutQuint(t) {
    var u = 1 - t;
    return 1 - u * u * u * u * u;
}

function easeInOutQuint(t) {
    if (t < 0.5) return 16 * t * t * t * t * t;
    var u = -2 * t + 2;
    return 1 - (u * u * u * u * u) / 2;
}

function easeInExpo(t) {
    if (t <= 0) return 0;
    return power(2, 10 * t - 10);
}

function easeOutExpo(t) {
    if (t >= 1) return 1;
    return 1 - power(2, -10 * t);
}

function easeInOutExpo(t) {
    if (t <= 0) return 0;
    if (t >= 1) return 1;
    if (t < 0.5) return power(2, 20 * t - 10) / 2;
    return (2 - power(2, -20 * t + 10)) / 2;
}

function easeInCirc(t) {
    return 1 - sqrt(max(0, 1 - t * t));
}

function easeOutCirc(t) {
    var u = t - 1;
    return sqrt(max(0, 1 - u * u));
}

function easeInOutCirc(t) {
    if (t < 0.5) {
        var u = 2 * t;
        return (1 - sqrt(max(0, 1 - u * u))) / 2;
    }
    var v = -2 * t + 2;
    return (sqrt(max(0, 1 - v * v)) + 1) / 2;
}

function easeInBack(t) {
    var c1 = 1.70158;
    var c3 = c1 + 1;
    return c3 * t * t * t - c1 * t * t;
}

function easeOutBack(t) {
    var c1 = 1.70158;
    var c3 = c1 + 1;
    var u = t - 1;
    return 1 + c3 * u * u * u + c1 * u * u;
}

function easeInOutBack(t) {
    var c1 = 1.70158;
    var c2 = c1 * 1.525;
    if (t < 0.5) {
        var u = 2 * t;
        return (u * u * ((c2 + 1) * u - c2)) / 2;
    }
    var v = 2 * t - 2;
    return (v * v * ((c2 + 1) * v + c2) + 2) / 2;
}

function easeInElastic(t) {
    if (t <= 0) return 0;
    if (t >= 1) return 1;
    var c4 = (2 * pi) / 3;
    return -power(2, 10 * t - 10) * sin((t * 10 - 10.75) * c4);
}

function easeOutElastic(t) {
    if (t <= 0) return 0;
    if (t >= 1) return 1;
    var c4 = (2 * pi) / 3;
    return power(2, -10 * t) * sin((t * 10 - 0.75) * c4) + 1;
}

function easeInOutElastic(t) {
    if (t <= 0) return 0;
    if (t >= 1) return 1;
    var c5 = (2 * pi) / 4.5;
    if (t < 0.5) return -(power(2, 20 * t - 10) * sin((20 * t - 11.125) * c5)) / 2;
    return (power(2, -20 * t + 10) * sin((20 * t - 11.125) * c5)) / 2 + 1;
}

function easeOutBounce(t) {
    var n1 = 7.5625;
    var d1 = 2.75;
    if (t < 1 / d1) return n1 * t * t;
    if (t < 2 / d1) {
        var u = t - 1.5 / d1;
        return n1 * u * u + 0.75;
    }
    if (t < 2.5 / d1) {
        var v = t - 2.25 / d1;
        return n1 * v * v + 0.9375;
    }
    var w = t - 2.625 / d1;
    return n1 * w * w + 0.984375;
}

function easeInBounce(t) {
    return 1 - easeOutBounce(1 - t);
}

function easeInOutBounce(t) {
    if (t < 0.5) return (1 - easeOutBounce(1 - 2 * t)) / 2;
    return (1 + easeOutBounce(2 * t - 1)) / 2;
}
