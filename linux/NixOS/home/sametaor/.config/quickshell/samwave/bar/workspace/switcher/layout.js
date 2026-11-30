.pragma library

// Window rectangles for a workspace thumbnail, as fractions (0..1) of the screen.
// Hyprland reports real positions, so any layout is drawn as it is. mango doesn't, so
// they are laid out by the tag's layout name (tile, scroller, monocle, grid, deck, ...).
function cascade(n, x0, y0, w, h, step) {
    const out = [];
    for (let i = 0; i < n; i++)
        out.push({ x: x0 + i * step, y: y0 + i * step, w: w - (n - 1) * step, h: h - (n - 1) * step });
    return out;
}

function grid(n, transpose) {
    const a = Math.ceil(Math.sqrt(n)), b = Math.ceil(n / a);
    const cols = transpose ? b : a, rows = transpose ? a : b;
    const out = [];
    for (let i = 0; i < n; i++)
        out.push({ x: (i % cols) / cols, y: Math.floor(i / cols) / rows, w: 1 / cols, h: 1 / rows });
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

function autoLayout(n, layout) {
    if (n <= 0)
        return [];
    const l = (layout || "").toLowerCase();
    if (l === "m" || l.includes("monocle"))
        return cascade(n, 0, 0, 1, 1, n > 1 ? 0.07 : 0);
    if (l.includes("scroller") || l === "s" || l === "vs") {
        // equal columns, at most three visible
        const cols = Math.min(n, 3), out = [];
        for (let i = 0; i < cols; i++)
            out.push({ x: i / cols, y: 0, w: 1 / cols, h: 1 });
        return out;
    }
    if (l.includes("grid") || l === "g" || l === "vg")
        return grid(n, l.includes("vertical") || l === "vg");
    if (l.includes("deck") || l === "k") {
        if (n === 1)
            return [{ x: 0, y: 0, w: 1, h: 1 }];
        return [{ x: 0, y: 0, w: 0.5, h: 1 }].concat(cascade(n - 1, 0.5, 0, 0.5, 1, n > 2 ? 0.06 : 0));
    }
    if (l.includes("center") || l === "ct")
        return tile(n, "center");
    if (l.includes("vertical") || l === "vt")
        return tile(n, "top");
    if (l.includes("right") || l === "rt")
        return tile(n, "right");
    return tile(n, "left");
}

// windows: [{ focused, geom }] -> [{ x, y, w, h, focused }]
function rects(windows, layout) {
    const real = windows.length > 0 && windows.every(w => !!w.geom);
    const base = real ? windows.map(w => w.geom) : autoLayout(windows.length, layout);
    return base.map((g, i) => {
        const x = Math.max(0, Math.min(1, g.x)), y = Math.max(0, Math.min(1, g.y));
        return {
            x: x,
            y: y,
            w: Math.max(0.05, Math.min(1 - x, g.w)),
            h: Math.max(0.05, Math.min(1 - y, g.h)),
            focused: !!windows[i].focused,
            appId: windows[i].ref ? windows[i].ref.appId : ""
        };
    });
}
