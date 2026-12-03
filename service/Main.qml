pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Io

// Logic only: run the read-only stats script and expose its JSON as properties.
Item {
    id: svc

    property var pluginApi
    readonly property var settings: (pluginApi && pluginApi.pluginSettings)
        ? pluginApi.pluginSettings : ({})

    function setting(key, fallback) {
        var v = settings[key];
        return (v === undefined || v === null || v === "") ? fallback : v;
    }

    function getScriptPath() {
        return pluginApi ? String(pluginApi.pluginDir || "") + "/bin/maktabati-stats" : "";
    }

    readonly property string dbPath: String(setting("dbPath", ""))
    readonly property int refreshMs: Math.max(30, Number(setting("refreshSeconds", 60))) * 1000

    property var stats: ({})
    property string errorText: ""
    property bool ready: false

    // Declare curQuoteIndex as a property so QML doesn't throw "Cannot assign to non-existent"
    property int curQuoteIndex: -1

    readonly property int total: Number(svc.stats.total || 0)
    readonly property int reading: Number(svc.stats.reading || 0)
    readonly property int finished: Number(svc.stats.finished || 0)
    readonly property int pages: Number(svc.stats.pages || 0)
    readonly property int streak: Number(svc.stats.streak || 0)
    readonly property var recent: Array.isArray(svc.stats.recent) ? svc.stats.recent : []

    // Exposed as real QML properties so the UI text bindings re-evaluate.
    property var quotes: (svc.stats && Array.isArray(svc.stats.quotes)) ? svc.stats.quotes : []
    property string quoteText: ""
    property string quoteSource: ""
    // a window of up to three consecutive quotes starting at curQuoteIndex
    // (wrapping at the end of the list), so the tile can show three at once.
    property var quoteWindow: []

    function quoteIndex() {
        if (!svc.ready || quotes.length === 0)
            return -1;
        // 4-hour window index: stable for the full 4h, then the next entry.
        var seconds = Math.floor(Date.now() / 1000);
        var window = 4 * 60 * 60;
        return (Math.floor(seconds / window) % quotes.length);
    }

    function setQuote(index) {
        if (!svc.ready || quotes.length === 0) {
            svc.curQuoteIndex = -1;
            svc.quoteText = "";
            svc.quoteSource = "";
            svc.quoteWindow = [];
            return;
        }
        svc.curQuoteIndex = index;
        svc.quoteText = quotes[index].text;
        svc.quoteSource = quotes[index].source;
        var win = [];
        var n = Math.min(3, quotes.length);
        for (var k = 0; k < n; k++)
            win.push(quotes[(index + k) % quotes.length]);
        svc.quoteWindow = win;
    }

    function refresh() {
        var scriptPath = getScriptPath();
        if (!scriptPath || statsProcess.running)
            return;
        var args = [scriptPath];
        if (svc.dbPath !== "")
            args.push(svc.dbPath);
        statsProcess.command = args;
        statsProcess.running = true;
    }

    function apply(raw) {
        try {
            var next = JSON.parse(raw);
            if (!next || typeof next !== "object")
                throw new Error("bad payload");
            svc.stats = next;
            svc.quotes = (next.quotes && Array.isArray(next.quotes)) ? next.quotes : [];
            svc.errorText = next.error ? String(next.error) : "";
            svc.ready = true;
            svc.setQuote(svc.quoteIndex());
        } catch (error) {
            svc.errorText = "Could not read the Maktabati library";
            svc.ready = false;
        }
    }

    Process {
        id: statsProcess
        stdout: StdioCollector {
            waitForEnd: true
            onStreamFinished: svc.apply(this.text)
        }
        stderr: StdioCollector { waitForEnd: true }
        onExited: function(exitCode) {
            if (exitCode !== 0 && !svc.ready)
                svc.errorText = "Maktabati stats script failed";
        }
    }

    Timer {
        id: quoteTimer
        running: true
        repeat: false
        onTriggered: {
            svc.setQuote(svc.quoteIndex());
            quoteTimer.interval = svc.nextBoundaryMs() - Date.now();
        }
    }

    Timer {
        id: pluginApiReadyTimer
        interval: 200
        running: true
        repeat: false
        onTriggered: {
            if (pluginApi) {
                svc.refresh();
                svc.setQuote(svc.quoteIndex());
                pluginApiReadyTimer.running = false;
            }
        }
    }

    // We need a method to compute the next 4-h boundary.
    function nextBoundaryMs() {
        var window = 4 * 60 * 60;
        var seconds = Math.floor(Date.now() / 1000);
        return ((Math.floor(seconds / window) + 1) * window) * 1000;
    }

    Component.onCompleted: {
        svc.refresh();
        svc.setQuote(svc.quoteIndex());
        quoteTimer.interval = svc.nextBoundaryMs() - Date.now();
    }
    onDbPathChanged: svc.refresh()
    onRefreshMsChanged: svc.refresh()
}
