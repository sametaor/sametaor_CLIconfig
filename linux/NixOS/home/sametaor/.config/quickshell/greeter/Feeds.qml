import QtQuick
import QtQml
import Quickshell
import Quickshell.Io

// Weather, quote of the day and headlines, fetched with curl. Everything falls back quietly offline.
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

    property var weather: null   // { city, temp, feels, desc, wind }
    property var quote: ({
            "text": "Simplicity is the ultimate sophistication.",
            "author": "Leonardo da Vinci"
        })
    property var news: []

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
                    if (q.q && q.a)
                        root.quote = {
                            "text": q.q,
                            "author": q.a
                        };
                } catch (e) {}
            }
        }
    }

    property var perFeed: ({})

    // headlines of every source, interleaved so each one gets a share of the pane
    function addNews(i, text) {
        const out = [];
        const re = /<(?:item|entry)[\s>][\s\S]*?<title[^>]*>(?:<!\[CDATA\[)?([\s\S]*?)(?:\]\]>)?<\/title>/g;
        let m;
        while ((m = re.exec(text)) !== null && out.length < 6)
            out.push(clean(m[1]));
        const all = Object.assign({}, perFeed);
        all[i] = out;
        perFeed = all;
        const merged = [];
        for (let n = 0; n < 6; n++)
            for (let k = 0; k < newsFeeds.length; k++)
                if (all[k] && all[k][n])
                    merged.push(all[k][n]);
        news = merged;
    }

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

    // retry quickly until the network is up, then slowly
    Timer {
        interval: root.weather ? 900000 : 20000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.get(weatherProc, "https://wttr.in/" + encodeURIComponent(root.location) + "?format=j1")
    }

    Timer {
        interval: root.news.length ? 1800000 : 20000
        running: root.newsFeeds.length > 0
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            for (let i = 0; i < newsProcs.count; i++)
                root.get(newsProcs.objectAt(i), root.newsFeeds[i]);
        }
    }

    Timer {
        interval: 3600000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.get(quoteProc, "https://zenquotes.io/api/today")
    }
}
