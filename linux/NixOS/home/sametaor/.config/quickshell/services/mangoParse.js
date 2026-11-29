.pragma library

const TAGS = 9;

function pick(o, keys, fallback) {
    if (o === null || typeof o !== "object")
        return fallback;
    for (const k of keys) {
        if (o[k] !== undefined && o[k] !== null)
            return o[k];
    }
    return fallback;
}

function truthy(v) {
    return v === true || v === 1 || v === "1" || v === "active" || v === "selected" || v === "true";
}

function bits(mask) {
    const out = [];
    const m = Number(mask) || 0;
    for (let i = 0; i < TAGS; i++) {
        if (m & (1 << i))
            out.push(i + 1);
    }
    return out;
}

function isMonitor(o) {
    return o && typeof o === "object" && !Array.isArray(o) && (o.tags !== undefined || o.occupied !== undefined || o.selected !== undefined);
}

// Normalises `mmsg get all-tags` into
// { monitor, tag, occupied: bool[9], urgent: bool[9] } for the focused monitor.
// Accepts a monitor->tags map, an array of monitors, or a flat tag list, with
// per-tag objects ({index, selected, urgent, clients}) or dwl-style bitmasks.
function parseTags(root) {
    const mons = [];

    function visit(v, name) {
        if (Array.isArray(v)) {
            const flat = v.length > 0 && v.every(x => x && typeof x === "object" && pick(x, ["tag", "index", "id", "idx"], undefined) !== undefined);
            if (flat) {
                mons.push({
                    "name": name,
                    "list": v,
                    "focused": false
                });
            } else {
                v.forEach(x => visit(x, pick(x, ["monitor", "output", "name"], name)));
            }
        } else if (v && typeof v === "object") {
            const list = pick(v, ["tags", "list"], undefined);
            if (Array.isArray(list)) {
                mons.push({
                    "name": pick(v, ["monitor", "output", "name"], name),
                    "list": list,
                    "focused": truthy(pick(v, ["focused", "selected", "active", "selmon"], false))
                });
            } else if (isMonitor(v) && !Array.isArray(list)) {
                mons.push({
                    "name": pick(v, ["monitor", "output", "name"], name),
                    "masks": v,
                    "focused": truthy(pick(v, ["focused", "selmon", "active"], false))
                });
            } else {
                for (const k of Object.keys(v))
                    visit(v[k], k);
            }
        }
    }
    visit(root, "");

    const res = [];
    for (const m of mons) {
        const occ = new Array(TAGS).fill(false);
        const urg = new Array(TAGS).fill(false);
        const lay = new Array(TAGS).fill("");
        let sel = 0;
        if (m.masks) {
            bits(pick(m.masks, ["occupied", "occ"], 0)).forEach(i => occ[i - 1] = true);
            bits(pick(m.masks, ["urgent", "urg"], 0)).forEach(i => urg[i - 1] = true);
            const s = bits(pick(m.masks, ["selected", "sel", "active"], 0));
            sel = s.length ? s[0] : 0;
        } else {
            // indices may be 0-based
            const base = m.list.some(t => t && Number(pick(t, ["tag", "index", "id", "idx"], 1)) === 0) ? 1 : 0;
            for (let i = 0; i < m.list.length; i++) {
                const t = m.list[i];
                const o = (t && typeof t === "object") ? t : {};
                let idx = Number(pick(o, ["tag", "index", "id", "idx", "name"], i + 1)) + base;
                if (!(idx >= 1 && idx <= TAGS))
                    idx = i + 1;
                if (truthy(pick(o, ["is_active", "is_selected", "is_focused", "selected", "active", "focused", "state"], false)) || pick(o, ["state"], 0) === 1)
                    sel = idx;
                if (truthy(pick(o, ["occupied"], false)) || Number(pick(o, ["clients", "client_count", "count", "windows"], 0)) > 0)
                    occ[idx - 1] = true;
                lay[idx - 1] = String(pick(o, ["layout", "layout_name", "layout_symbol"], ""));
                if (truthy(pick(o, ["is_urgent", "urgent"], false)) || pick(o, ["state"], 0) === 2)
                    urg[idx - 1] = true;
            }
        }
        res.push({
            "monitor": m.name,
            "tag": sel,
            "occupied": occ,
            "urgent": urg,
            "layouts": lay,
            "focused": m.focused
        });
    }
    if (!res.length)
        return null;
    return res.find(r => r.focused && r.tag > 0) || res.find(r => r.tag > 0) || res[0];
}

// A client's tag number (1-9) from a plain number, a bitmask (number, hex/binary string),
// or an array of tag numbers / per-tag flags.
function clientTag(c) {
    const v = pick(c, ["tag", "tag_index", "tag_id", "tags", "tagmask", "tag_mask", "workspace"], 0);
    if (Array.isArray(v)) {
        if (v.length === TAGS && v.every(x => x === 0 || x === 1 || typeof x === "boolean"))
            return v.findIndex(x => x === 1 || x === true) + 1;
        const n = v.map(Number).filter(x => x >= 1);
        return n.length ? Math.min.apply(null, n) : 0;
    }
    let n = Number(v);
    if (typeof v === "string") {
        if (/^[01]{9}$/.test(v))
            n = parseInt(v, 2);
        else if (/^0x/i.test(v))
            n = parseInt(v, 16);
    }
    const isMask = pick(c, ["tag", "tag_index", "tag_id", "workspace"], undefined) === undefined;
    if (!isMask)
        return n >= 1 && n <= TAGS ? n : 0;
    const b = bits(n);
    return b.length ? b[0] : 0;
}

// Normalises `mmsg get all-clients` into
// [{ id, title, appId, tag, monitor, focused, urgent }]
function parseClients(root) {
    let arr = root;
    if (!Array.isArray(arr))
        arr = pick(root, ["clients", "all_clients", "all-clients"], []);
    if (!Array.isArray(arr))
        arr = Object.values(root || {});
    const out = [];
    for (const c of arr) {
        if (!c || typeof c !== "object")
            continue;
        const tag = clientTag(c);
        out.push({
            "id": String(pick(c, ["id", "address", "client"], out.length)),
            "title": String(pick(c, ["title", "name"], "")),
            "appId": String(pick(c, ["appid", "app_id", "appId", "class"], "")),
            "tag": tag,
            "monitor": String(pick(c, ["monitor", "output"], "")),
            "focused": truthy(pick(c, ["is_focused", "focused", "focusing", "active", "is_active"], false)),
            "urgent": truthy(pick(c, ["is_urgent", "urgent"], false))
        });
    }
    return out;
}
