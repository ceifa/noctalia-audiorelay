import QtQuick
import Quickshell
import qs.Widgets

NIconButtonHot {
    property ShellScreen screen
    property var pluginApi: null

    icon: pluginApi?.mainInstance?.isRunning ? "volume" : "volume-off"
    tooltipText: pluginApi?.mainInstance?.isRunning ? "AudioRelay — Running" : "AudioRelay — Stopped"
    onClicked: {
        if (pluginApi)
            pluginApi.togglePanel(screen, this)
    }
}
