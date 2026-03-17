import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.Commons
import qs.Services.UI
import qs.Widgets

Item {
    id: root

    property var pluginApi: null
    property ShellScreen screen
    property string widgetId: ""
    property string section: ""

    property var mainInstance: pluginApi?.mainInstance

    readonly property string screenName: screen ? screen.name : ""
    readonly property string barPosition: Settings.getBarPositionForScreen(screenName)
    readonly property bool isBarVertical: barPosition === "left" || barPosition === "right"
    readonly property real capsuleHeight: Style.getCapsuleHeightForScreen(screenName)
    readonly property real barFontSize: Style.getBarFontSizeForScreen(screenName)

    readonly property bool isRunning: mainInstance?.isRunning ?? false
    readonly property string statusText: mainInstance?.statusText ?? "?"
    readonly property string statusIcon: mainInstance?.statusIcon ?? "volume-off"

    readonly property real contentWidth: isBarVertical ? capsuleHeight : content.implicitWidth + Style.marginM * 2
    readonly property real contentHeight: isBarVertical ? content.implicitHeight + Style.marginM * 2 : capsuleHeight

    implicitWidth: contentWidth
    implicitHeight: contentHeight

    property string tooltipText: {
        if (!isRunning)
            return "AudioRelay — Stopped"
        const device = mainInstance?.connectedDevice ?? ""
        if (device !== "")
            return "AudioRelay — Connected: " + device
        return "AudioRelay — Running (no connection)"
    }

    NPopupContextMenu {
        id: contextMenu
        screen: root.screen

        model: [
            {
                "label": root.isRunning ? "Stop" : "Start",
                "action": "toggle",
                "icon": root.isRunning ? "player-stop" : "player-play"
            },
            {
                "label": "Refresh",
                "action": "refresh",
                "icon": "refresh"
            }
        ]

        onTriggered: (action, item) => {
            contextMenu.close()
            PanelService.closeContextMenu(root.screen)
            if (action === "toggle")
                mainInstance?.toggle()
            else if (action === "refresh")
                mainInstance?.refresh()
        }
    }

    Rectangle {
        id: visualCapsule
        x: Style.pixelAlignCenter(parent.width, width)
        y: Style.pixelAlignCenter(parent.height, height)
        width: root.contentWidth
        height: root.contentHeight
        radius: Style.radiusL
        color: mouseArea.containsMouse ? Color.mHover : Style.capsuleColor
        border.color: Style.capsuleBorderColor
        border.width: Style.capsuleBorderWidth

        Item {
            id: content
            anchors.centerIn: parent
            implicitWidth: rowLayout.visible ? rowLayout.implicitWidth : colLayout.implicitWidth
            implicitHeight: rowLayout.visible ? rowLayout.implicitHeight : colLayout.implicitHeight

            RowLayout {
                id: rowLayout
                visible: !root.isBarVertical
                spacing: Style.marginS

                NIcon {
                    icon: root.statusIcon
                    pointSize: root.barFontSize
                    applyUiScale: false
                    color: root.isRunning ? Color.mPrimary : Color.mOnSurfaceVariant
                    Layout.alignment: Qt.AlignVCenter
                }

                NText {
                    text: root.statusText
                    pointSize: root.barFontSize
                    applyUiScale: false
                    font.weight: Style.fontWeightSemiBold
                    color: Color.mOnSurface
                    Layout.alignment: Qt.AlignVCenter
                }
            }

            ColumnLayout {
                id: colLayout
                visible: root.isBarVertical
                spacing: Style.marginXS

                NIcon {
                    icon: root.statusIcon
                    pointSize: root.barFontSize
                    applyUiScale: false
                    color: root.isRunning ? Color.mPrimary : Color.mOnSurfaceVariant
                    Layout.alignment: Qt.AlignHCenter
                }

                NText {
                    text: root.statusText
                    pointSize: root.barFontSize
                    applyUiScale: false
                    font.weight: Style.fontWeightSemiBold
                    color: Color.mOnSurface
                    Layout.alignment: Qt.AlignHCenter
                }
            }
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton

        onClicked: mouse => {
            if (mouse.button === Qt.LeftButton) {
                TooltipService.hide()
                pluginApi?.togglePanel(root.screen, root)
            } else if (mouse.button === Qt.RightButton) {
                TooltipService.hide()
                PanelService.showContextMenu(contextMenu, root, root.screen)
            }
        }

        onEntered: {
            TooltipService.show(root, root.tooltipText, BarService.getTooltipDirection(root.screenName))
        }

        onExited: {
            TooltipService.hide()
        }
    }
}
