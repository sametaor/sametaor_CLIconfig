.pragma library

// Circuit-board artwork as SVG path strings, generated for a w x h area from a seed.
// `u` is the base length: trace segments, jogs, rings and the little marks all scale with it.
// Traces rise from the bottom edge with 45° jogs and end in a ring or a dot; small stacks of
// dashes, bars and ticks sit beside them. Returns { lines, accent, rings, dots, blocks }.

function rng(seed) {
    let a = (seed * 2654435761) >>> 0;
    return function () {
        a = (a + 0x6D2B79F5) >>> 0;
        let t = a;
        t = Math.imul(t ^ (t >>> 15), t | 1);
        t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
        return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
    };
}

function f(n) {
    return Math.round(n * 10) / 10;
}

function circle(cx, cy, r) {
    return "M" + f(cx - r) + " " + f(cy) + " A" + f(r) + " " + f(r) + " 0 1 0 " + f(cx + r) + " " + f(cy) + " A" + f(r) + " " + f(r) + " 0 1 0 " + f(cx - r) + " " + f(cy) + " Z ";
}

function rect(x, y, w, h) {
    return "M" + f(x) + " " + f(y) + " L" + f(x + w) + " " + f(y) + " L" + f(x + w) + " " + f(y + h) + " L" + f(x) + " " + f(y + h) + " Z ";
}

function build(w, h, u, seed) {
    const out = {
        "lines": "",
        "accent": "",
        "rings": "",
        "dots": "",
        "blocks": ""
    };
    if (w < 4 * u || h < 3 * u)
        return out;
    const r = rng(seed);
    const spacing = 2.8 * u;
    let accentLeft = 1;

    // marks beside a trace: stacked dashes, filled bars or ticks
    function marks(x, y) {
        const k = r();
        if (k < 0.4) {
            const n = 2 + Math.floor(r() * 3);
            for (let i = 0; i < n; i++)
                out.lines += "M" + f(x) + " " + f(y + i * 0.2 * u) + " L" + f(x + 0.6 * u) + " " + f(y + i * 0.2 * u) + " ";
        } else if (k < 0.75) {
            const n = 1 + Math.floor(r() * 3);
            for (let i = 0; i < n; i++)
                out.blocks += rect(x, y + i * 0.5 * u, 0.7 * u, 0.22 * u);
        } else {
            for (let i = 0; i < 3; i++)
                out.lines += "M" + f(x + i * 0.25 * u) + " " + f(y) + " L" + f(x + i * 0.25 * u) + " " + f(y + 0.5 * u) + " ";
        }
    }

    for (let x = spacing * (0.4 + r() * 0.4); x < w; x += spacing * (0.8 + r() * 0.8)) {
        const home = x;
        const top = h * (0.1 + r() * 0.6);
        const isAccent = accentLeft > 0 && r() < 0.06;
        let px = x, py = h + u;
        let d = "M" + f(px) + " " + f(py);
        while (py > top) {
            py = Math.max(top, py - u * (1.6 + r() * 3.2));
            d += " L" + f(px) + " " + f(py);
            if (py <= top)
                break;
            let dx = (r() < 0.5 ? -1 : 1) * u * (0.8 + r() * 1.4);
            if (Math.abs(px + dx - home) > 1.5 * u)
                dx = -dx;
            px += dx;
            py -= Math.abs(dx);
            d += " L" + f(px) + " " + f(py);
        }
        if (isAccent) {
            accentLeft--;
            out.accent += d + " ";
            out.dots += circle(px, py - 0.2 * u, 0.22 * u);
        } else {
            out.lines += d + " ";
            const node = r();
            if (node < 0.45)
                out.rings += circle(px, py - 0.3 * u, 0.28 * u);
            else if (node < 0.85)
                out.dots += circle(px, py - 0.2 * u, 0.2 * u);
        }
        if (r() < 0.85)
            marks(x + (r() < 0.5 ? -1 : 1) * u * (1.1 + r() * 0.8), h * (0.3 + r() * 0.6));
        // an occasional horizontal link between two dots, or a long thin diagonal
        const extra = r();
        if (extra < 0.12) {
            const y = h * (0.5 + r() * 0.4), len = u * (2 + r() * 3);
            out.lines += "M" + f(x) + " " + f(y) + " L" + f(x + len) + " " + f(y) + " ";
            out.dots += circle(x, y, 0.18 * u) + circle(x + len, y, 0.18 * u);
        } else if (extra < 0.2) {
            const y = h * (0.35 + r() * 0.4), len = u * (2 + r() * 3);
            out.lines += "M" + f(x) + " " + f(y) + " L" + f(x + len) + " " + f(y + len) + " ";
            out.dots += circle(x, y, 0.18 * u);
        }
    }
    return out;
}
