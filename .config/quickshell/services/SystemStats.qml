pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Polls CPU usage, memory usage and CPU temperature.
Singleton {
    id: root

    property int interval: 2000

    property real cpu: 0          // 0..1
    property real mem: 0          // 0..1
    property real memUsedGiB: 0
    property real memTotalGiB: 0
    property real temp: -1        // °C, -1 if no sensor was found

    property string tempPath: ""
    property var lastCpu: null

    function parseStat(text: string): void {
        const fields = text.split("\n")[0].trim().split(/\s+/).slice(1).map(Number);
        const idle = fields[3] + (fields[4] || 0);  // idle + iowait
        const total = fields.reduce((a, b) => a + b, 0);
        if (lastCpu) {
            const dTotal = total - lastCpu.total;
            if (dTotal > 0)
                cpu = 1 - (idle - lastCpu.idle) / dTotal;
        }
        lastCpu = { total, idle };
    }

    function parseMeminfo(text: string): void {
        const read = key => Number((text.match(new RegExp(`^${key}:\\s+(\\d+)`, "m")) || [0, 0])[1]);
        const total = read("MemTotal");
        const available = read("MemAvailable");
        if (total > 0) {
            mem = (total - available) / total;
            memUsedGiB = (total - available) / 1048576;
            memTotalGiB = total / 1048576;
        }
    }

    Timer {
        interval: root.interval
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            stat.reload();
            meminfo.reload();
            if (root.tempPath)
                tempFile.reload();
        }
    }

    FileView {
        id: stat

        path: "/proc/stat"
        onLoaded: root.parseStat(text())
    }

    FileView {
        id: meminfo

        path: "/proc/meminfo"
        onLoaded: root.parseMeminfo(text())
    }

    FileView {
        id: tempFile

        path: root.tempPath
        onLoaded: root.temp = Number(text().trim()) / 1000
    }

    // Find the CPU package sensor once at startup (AMD k10temp/zenpower, Intel coretemp, ARM).
    Process {
        running: true
        command: ["sh", "-c", `
            for want in k10temp zenpower coretemp cpu_thermal; do
                for d in /sys/class/hwmon/hwmon*; do
                    [ "$(cat "$d/name" 2>/dev/null)" = "$want" ] && { echo "$d/temp1_input"; exit; }
                done
            done`]
        stdout: StdioCollector {
            onStreamFinished: root.tempPath = text.trim()
        }
    }
}
