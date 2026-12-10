.pragma library

// Window rectangles for a workspace thumbnail, as fractions (0..1) of the screen.
// Hyprland reports real positions, so any layout is drawn as it is. mango doesn't, so
// they are laid out by the tag's layout name or symbol (see kindOf).
function cascade(n, x0, y0, w, h, step) {
    const out = [];
    for (let i = 0; i < n; i++)
        out.push({ x: x0 + i * step, y: y0 + i * step, w: w - (n - 1) * step, h: h - (n - 1) * step });
    return out;
}

// rows of near-equal count; the last row stretches to fill the width
function grid(n, transpose) {
    const a = Math.ceil(Math.sqrt(n)), lines = Math.ceil(n / a);
    const out = [];
    for (let i = 0; i < n; i++) {
        const line = Math.floor(i / a), inLine = line === lines - 1 ? n - line * a : a;
        const pos = i - line * a;
        const r = { x: pos / inLine, y: line / lines, w: 1 / inLine, h: 1 / lines };
        out.push(transpose ? { x: r.y, y: r.x, w: r.h, h: r.w } : r);
    }
    return out;
}

// one master plus a stack: side = "left" | "right" | "top" | "center"
function tile(n, side) {
    if (n === 1)
        return [{ x: 0, y: 0, w: 1, h: 1 }];
    const m = 0.5, out = [];
    if (side === "center" && n > 2) {
        out.push({ x: 0.25, y: 0, w: 0.5, h: 1 });
        const left = Math.ceil((n - 1) / 2), right = n - 1 - left;
        for (let i = 0; i < left; i++)
            out.push({ x: 0, y: i / left, w: 0.25, h: 1 / left });
        for (let i = 0; i < right; i++)
            out.push({ x: 0.75, y: i / right, w: 0.25, h: 1 / right });
        return out;
    }
    const rest = n - 1;
    if (side === "top") {
        out.push({ x: 0, y: 0, w: 1, h: m });
        for (let i = 0; i < rest; i++)
            out.push({ x: i / rest, y: m, w: 1 / rest, h: 1 - m });
        return out;
    }
    const mx = side === "right" ? 1 - m : 0, sx = side === "right" ? 0 : m;
    out.push({ x: mx, y: 0, w: m, h: 1 });
    for (let i = 0; i < rest; i++)
        out.push({ x: sx, y: i / rest, w: 1 - m, h: 1 / rest });
    return out;
}

// master plus stacked cards: vertical = master on top, cards below
function deck(n, vertical) {
    if (n === 1)
        return [{ x: 0, y: 0, w: 1, h: 1 }];
    const step = n > 2 ? 0.06 : 0;
    const cards = cascade(n - 1, vertical ? 0 : 0.5, vertical ? 0.5 : 0, vertical ? 1 : 0.5, vertical ? 0.5 : 1, step);
    const master = vertical ? { x: 0, y: 0, w: 1, h: 0.5 } : { x: 0, y: 0, w: 0.5, h: 1 };
    return [master].concat(cards);
}

// binary-tree splits: each window halves what is left of the screen, alternating direction.
// sideFirst: the first split puts the windows next to each other, otherwise on top of each other (mango's DW splits top/bottom first)
function dwindle(n, sideFirst) {
    const out = [];
    let r = { x: 0, y: 0, w: 1, h: 1 }, side = sideFirst;
    for (let i = 0; i < n; i++) {
        if (i === n - 1) {
            out.push(r);
            break;
        }
        if (side) {
            out.push({ x: r.x, y: r.y, w: r.w / 2, h: r.h });
            r = { x: r.x + r.w / 2, y: r.y, w: r.w / 2, h: r.h };
        } else {
            out.push({ x: r.x, y: r.y, w: r.w, h: r.h / 2 });
            r = { x: r.x, y: r.y + r.h / 2, w: r.w, h: r.h / 2 };
        }
        side = !side;
    }
    return out;
}

// scrolling strip: the focused window sits in the middle, its neighbours peek in from
// the edges and are cut off by the screen. Windows further away are off screen (null).
function scroller(n, focus, vertical) {
    if (n === 1)
        return [{ x: 0, y: 0, w: 1, h: 1 }];
    const size = 0.68, gap = 0.03, start = (1 - size) / 2, out = [];
    for (let i = 0; i < n; i++) {
        const a = start + (i - focus) * (size + gap), b = a + size;
        if (b <= 0.02 || a >= 0.98) {
            out.push(null);
            continue;
        }
        const lo = Math.max(0, a), len = Math.min(1, b) - lo;
        out.push(vertical ? { x: 0, y: lo, w: 1, h: len } : { x: lo, y: 0, w: len, h: 1 });
    }
    return out;
}

// Normalises mango's layout name or symbol (T, VT, scroller, vertical_scroller ...) to a kind
function kindOf(layout) {
    const l = (layout || "").toLowerCase().trim().replace(/[\s-]+/g, "_");
    const codes = { s: "scroller", t: "tile", g: "grid", m: "monocle", k: "deck", ct: "center", rt: "right", vs: "vscroller", vt: "vtile", vg: "vgrid", vk: "vdeck", tg: "tgmix", dw: "dwindle", f: "grid", vf: "vgrid" };
    if (codes[l])
        return codes[l];
    const vertical = l.includes("vertical") || l.startsWith("v_");
    if (l.includes("scroll"))
        return vertical ? "vscroller" : "scroller";
    if (l.includes("dwindle"))
        return "dwindle";
    if (l.includes("monocle"))
        return "monocle";
    if (l.includes("tgmix"))
        return "tgmix";
    if (l.includes("grid") || l.includes("fair"))
        return vertical ? "vgrid" : "grid";
    if (l.includes("deck"))
        return vertical ? "vdeck" : "deck";
    if (l.includes("center"))
        return "center";
    if (l.includes("right"))
        return "right";
    if (l.includes("master"))
        return "tile";
    return vertical ? "vtile" : "tile";
}

function autoLayout(n, layout, focus) {
    if (n <= 0)
        return [];
    const f = Math.max(0, focus || 0);
    switch (kindOf(layout)) {
    case "monocle":
        return cascade(n, 0, 0, 1, 1, n > 1 ? 0.07 : 0);
    case "scroller":
        return scroller(n, f, false);
    case "vscroller":
        return scroller(n, f, true);
    case "grid":
        return grid(n, false);
    case "vgrid":
        return grid(n, true);
    case "tgmix":
        return n <= 2 ? tile(n, "left") : grid(n, false);
    case "deck":
        return deck(n, false);
    case "vdeck":
        return deck(n, true);
    case "center":
        return tile(n, "center");
    case "right":
        return tile(n, "right");
    case "vtile":
        return tile(n, "top");
    case "dwindle":
        return dwindle(n, false);
    default:
        return tile(n, "left");
    }
}

// windows: [{ focused, geom, ref }] -> [{ x, y, w, h, focused, appId }]
function rects(windows, layout) {
    const real = windows.length > 0 && windows.every(w => !!w.geom);
    const focus = windows.findIndex(w => w.focused);
    const base = real ? windows.map(w => w.geom) : autoLayout(windows.length, layout, focus);
    const out = [];
    base.forEach((g, i) => {
        if (!g)
            return;
        const x = Math.max(0, Math.min(1, g.x)), y = Math.max(0, Math.min(1, g.y));
        out.push({
            x: x,
            y: y,
            w: Math.max(0.05, Math.min(1 - x, g.w)),
            h: Math.max(0.05, Math.min(1 - y, g.h)),
            focused: !!windows[i].focused,
            appId: windows[i].ref ? windows[i].ref.appId : ""
        });
    });
    return out;
}

// Cut corners per switcher cell (1..10), row by row; the middle pair of each row forms an octagon.
const SHAPES = ["tl br", "tr bl", "tl tr", "tl br", "tr bl", "tr bl", "tl br", "bl br", "tr bl", "tl br"];

function shapeOf(cell) {
    return SHAPES[(cell - 1) % 10];
}
