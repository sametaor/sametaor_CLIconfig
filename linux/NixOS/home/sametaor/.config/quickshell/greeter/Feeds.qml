import QtQuick
import Quickshell
import Quickshell.Io

// Weather, quote of the day and headlines, fetched with curl. Everything falls back quietly offline.
Item {
    id: root

    readonly property string curl: Quickshell.env("SAMWAVE_CURL") || "curl"
    readonly property string location: Quickshell.env("SAMWAVE_LOCATION") || ""
    readonly property string newsFeed: Quickshell.env("SAMWAVE_NEWS_FEED") || ""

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

    Process {
        id: newsProc
        stdout: StdioCollector {
            onStreamFinished: {
                const out = [];
                const re = /<item>[\s\S]*?<title>(?:<!\[CDATA\[)?([\s\S]*?)(?:\]\]>)?<\/title>/g;
                let m;
                while ((m = re.exec(text)) !== null && out.length < 5)
                    out.push(root.clean(m[1]));
                root.news = out;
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
        running: root.newsFeed !== ""
        repeat: true
        triggeredOnStart: true
        onTriggered: root.get(newsProc, root.newsFeed)
    }

    Timer {
        interval: 3600000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.get(quoteProc, "https://zenquotes.io/api/today")
    }
}
