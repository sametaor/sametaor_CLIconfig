import QtQuick
import QtQml
import Quickshell
import Quickshell.Io

// Weather, quote of the day and headlines, fetched with curl. Everything falls back quietly offline.
// Quotes can come from a JSON or TOML file instead (see quotesFile); each news source is fetched when its page is first opened.
Item {
    id: root

    readonly property string curl: Quickshell.env("SAMWAVE_CURL") || "curl"
    readonly property string location: Quickshell.env("SAMWAVE_LOCATION") || ""
    // space separated RSS/Atom urls; unset (e.g. a manual run) uses the defaults, "-" turns the news off
    readonly property var newsFeeds: {
        const v = Quickshell.env("SAMWAVE_NEWS_FEEDS");
        if (!v)
            return ["https://feeds.bbci.co.uk/news/rss.xml", "https://www.aljazeera.com/xml/rss/all.xml"];
        return v.split(/\s+/).filter(u => u && u !== "-");
    }

    // JSON ([{text, author}, ...]) or TOML ([[quotes]] tables with text and author); one is picked per day
    property string quotesFile: Quickshell.env("SAMWAVE_QUOTES") || ""
    property string quotesFallback: ""   // used when quotesFile gives nothing
    property bool customQuotes: false
    readonly property int pageSize: 10
    readonly property int maxItems: 50

    property var weather: null   // { city, temp, feels, desc, wind }
    property var quote: ({
            "text": "Simplicity is the ultimate sophistication.",
            "author": "Leonardo da Vinci"
        })
    // one entry per news feed: { name, items, shown, state: idle | loading | ready | error }
    property var sources: []

    function get(proc, url) {
        proc.command = [curl, "-sfL", "--max-time", "8", url];
        proc.running = true;
    }

    function clean(s) {
        return s.replace(/&amp;/g, "&").replace(/&quot;/g, "\"").replace(/&#0?39;|&apos;/g, "'").replace(/&lt;/g, "<").replace(/&gt;/g, ">").trim();
    }

    Process {
        id: weatherProc
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const j = JSON.parse(text);
                    const c = j.current_condition[0];
                    root.weather = {
                        "city": j.nearest_area[0].areaName[0].value,
                        "temp": c.temp_C,
                        "feels": c.FeelsLikeC,
                        "desc": c.weatherDesc[0].value,
                        "wind": (parseFloat(c.windspeedKmph) / 3.6).toFixed(1)
                    };
                } catch (e) {}
            }
        }
    }

    Process {
        id: quoteProc
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const q = JSON.parse(text)[0];
                    if (!root.customQuotes && q.q && q.a)
                        root.quote = {
                            "text": q.q,
                            "author": q.a
                        };
                } catch (e) {}
            }
        }
    }

    function setSource(i, patch) {
        const all = sources.slice();
        all[i] = Object.assign({}, all[i], patch);
        sources = all;
    }

    function host(url) {
        const m = url.match(/^[a-z]+:\/\/(?:www\.)?([^\/]+)/i);
        return m ? m[1] : url;
    }

    function ensure(i) {
        const src = sources[i];
        if (!src || src.state === "loading" || src.state === "ready")
            return;
        fetch(i);
    }

    function fetch(i) {
        setSource(i, {
            "state": sources[i].state === "ready" ? "ready" : "loading"
        });
        get(newsProcs.objectAt(i), newsFeeds[i]);
    }

    function more(i) {
        setSource(i, {
            "shown": sources[i].shown + pageSize
        });
    }

    function addNews(i, text) {
        const items = [];
        const re = /<(?:item|entry)[\s>][\s\S]*?<title[^>]*>(?:<!\[CDATA\[)?([\s\S]*?)(?:\]\]>)?<\/title>/g;
        let m;
        while ((m = re.exec(text)) !== null && items.length < maxItems)
            items.push(clean(m[1]));
        const head = text.split(/<(?:item|entry)[\s>]/)[0];
        const t = head.match(/<title[^>]*>(?:<!\[CDATA\[)?([\s\S]*?)(?:\]\]>)?<\/title>/);
        if (!items.length) {
            setSource(i, {
                "state": sources[i].items.length ? "ready" : "error"
            });
            return;
        }
        setSource(i, {
            "name": t && clean(t[1]) ? clean(t[1]).split(/\s[-\u2013|]\s/)[0] : host(newsFeeds[i]),
            "items": items,
            "state": "ready"
        });
    }

    function init() {
        sources = newsFeeds.map(u => ({
                    "name": host(u),
                    "items": [],
                    "shown": pageSize,
                    "state": "idle"
                }));
        if (sources.length)
            ensure(0);
    }

    Component.onCompleted: Qt.callLater(init)

    Instantiator {
        id: newsProcs
        model: root.newsFeeds

        delegate: Process {
            required property int index
            stdout: StdioCollector {
                onStreamFinished: root.addNews(index, text)
            }
        }
    }

    function parseQuotes(text) {
        let list;
        try {
            const j = JSON.parse(text);
            list = Array.isArray(j) ? j : (j.quotes || []);
        } catch (e) {
            list = parseToml(text);
        }
        return list.map(q => typeof q === "string" ? {
                    "text": q,
                    "author": ""
                } : {
                    "text": q.text || q.quote || "",
                    "author": q.author || ""
                }).filter(q => q.text);
    }

    // just enough TOML: [[quotes]] tables holding text = "..." and author = "..."
    function parseToml(text) {
        const out = [];
        let cur = null;
        for (const raw of text.split("\n")) {
            const line = raw.trim();
            if (/^\[\[.*\]\]$/.test(line)) {
                cur = {};
                out.push(cur);
                continue;
            }
            const m = line.match(/^([A-Za-z_]+)\s*=\s*(?:"((?:[^"\\]|\\.)*)"|'([^']*)')/);
            if (m && cur)
                cur[m[1]] = m[2] !== undefined ? m[2].replace(/\\(["\\])/g, "$1").replace(/\\n/g, " ") : m[3];
        }
        return out;
    }

    FileView {
        path: root.quotesFile
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            const list = root.parseQuotes(text());
            if (list.length) {
                root.customQuotes = true;
                root.quote = list[Math.floor(Date.now() / 86400000) % list.length];
            }
        }
    }

    FileView {
        path: root.quotesFallback
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            const list = root.parseQuotes(text());
            if (list.length && !root.customQuotes) {
                root.customQuotes = true;
                root.quote = list[Math.floor(Date.now() / 86400000) % list.length];
            }
        }
    }

    // retry quickly until the network is up, then slowly
    Timer {
        interval: root.weather ? 900000 : 20000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.get(weatherProc, "https://wttr.in/" + encodeURIComponent(root.location) + "?format=j1")
    }

    // refresh the sources that have been opened; failed ones are retried on the short interval
    Timer {
        interval: root.sources.some(x => x.state === "ready") ? 1800000 : 20000
        running: root.newsFeeds.length > 0
        repeat: true
        onTriggered: {
            for (let i = 0; i < root.sources.length; i++)
                if (root.sources[i].state !== "idle")
                    root.fetch(i);
        }
    }

    Timer {
        interval: 3600000
        running: !root.customQuotes
        repeat: true
        triggeredOnStart: true
        onTriggered: root.get(quoteProc, "https://zenquotes.io/api/today")
    }
}
