import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: root
    visible: false

    property var pluginApi: null
    property var pluginSettings: pluginApi?.pluginSettings ?? ({})

    property bool isRunning: false
    property string connectedDevice: ""
    property string connectedDeviceIp: ""
    property string senderDevice: ""
    property string receiverDevice: ""
    property bool isDefaultSink: false
    property string relaySinkName: ""

    readonly property int pollIntervalSec: pluginSettings?.pollIntervalSec ?? 5

    property string statusText: {
        if (!isRunning)
            return "Stopped"
        if (connectedDevice !== "")
            return connectedDevice
        return "Idle"
    }

    property string statusIcon: {
        if (!isRunning)
            return "volume-off"
        if (connectedDevice !== "")
            return "volume"
        return "volume-2"
    }

    Timer {
        interval: root.pollIntervalSec * 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    Process {
        id: processCheck
        command: ["pgrep", "-x", "audiorelay"]

        onExited: (exitCode, exitStatus) => {
            root.isRunning = exitCode === 0
            if (root.isRunning) {
                connectionCheck.running = true
                relaySinkFind.running = true
            } else {
                root.clearConnection()
                root.isDefaultSink = false
                root.relaySinkName = ""
            }
        }
    }

    Process {
        id: connectionCheck
        command: ["sh", "-c", "ss -tnp state established '( sport = :59100 or sport = :29150 )' | tail -n +2"]

        stdout: StdioCollector {
            onStreamFinished: {
                const hasConnection = text.trim() !== ""
                if (hasConnection)
                    connectionsFile.reload()
                else
                    root.clearConnection()
            }
        }
    }

    FileView {
        id: connectionsFile
        path: Quickshell.env("HOME") + "/.local/share/audiorelay/connections/specs.json"
        onLoaded: root.parseConnections(text())
        onLoadFailed: error => {
            root.clearConnection()
        }
    }

    Process {
        id: ipCheck
        command: ["sh", "-c", "ss -tnp state established '( sport = :59100 or sport = :29150 )' | awk 'NR==2{print $4}' | sed 's/:.*//' | sed 's/^\\[//;s/\\]$//'"]

        stdout: StdioCollector {
            onStreamFinished: {
                root.connectedDeviceIp = text.trim()
            }
        }
    }

    Process {
        id: defaultSinkCheck
        command: ["sh", "-c", "pactl info | grep 'Default Sink:' | cut -d: -f2 | tr -d ' '"]

        stdout: StdioCollector {
            onStreamFinished: {
                root.isDefaultSink = text.trim() === root.relaySinkName
            }
        }
    }

    Process {
        id: relaySinkFind
        command: ["sh", "-c", "pactl list sinks short | grep -i audiorelay | awk '{print $2}'"]

        stdout: StdioCollector {
            onStreamFinished: {
                root.relaySinkName = text.trim()
                if (root.relaySinkName !== "")
                    defaultSinkCheck.running = true
                else
                    root.isDefaultSink = false
            }
        }
    }

    Process {
        id: setDefaultSinkProcess
        onExited: (exitCode, exitStatus) => {
            if (exitCode === 0)
                root.isDefaultSink = true
        }
    }

    Process {
        id: startProcess
    }

    Process {
        id: stopProcess
        command: ["pkill", "-x", "audiorelay"]
    }

    function parseConnections(content) {
        try {
            const data = JSON.parse(content)
            const connections = data.connections ?? []
            if (connections.length > 0) {
                const conn = connections[0]
                root.connectedDevice = conn.remote?.name ?? ""
                const senders = conn.senders ?? []
                if (senders.length > 0) {
                    root.senderDevice = senders[0].senderDevice?.nameHint ?? ""
                    root.receiverDevice = senders[0].receiverDevice?.nameHint ?? ""
                }
                ipCheck.running = true
            } else {
                root.clearConnection()
            }
        } catch (e) {
            root.clearConnection()
        }
    }

    function refresh() {
        processCheck.running = true
    }

    function clearConnection() {
        connectedDevice = ""
        connectedDeviceIp = ""
        senderDevice = ""
        receiverDevice = ""
    }

    function start() {
        startProcess.startDetached()
        Qt.callLater(() => {
            root.isRunning = true
        })
    }

    function stop() {
        stopProcess.running = true
        Qt.callLater(() => {
            root.isRunning = false
            root.clearConnection()
        })
    }

    function toggle() {
        if (isRunning)
            stop()
        else
            start()
    }

    function setAsDefaultSink() {
        if (relaySinkName !== "") {
            setDefaultSinkProcess.command = ["pactl", "set-default-sink", relaySinkName]
            setDefaultSinkProcess.running = true
        }
    }

    Component.onCompleted: {
        startProcess.command = ["/usr/local/bin/audiorelay", "--minimized"]
    }

    IpcHandler {
        target: "plugin:audiorelay"
        function toggle() { root.toggle() }
        function start() { root.start() }
        function stop() { root.stop() }
    }
}
