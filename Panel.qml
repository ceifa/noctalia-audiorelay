import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.Commons
import qs.Services.UI
import qs.Widgets

Item {
    id: root

    property var pluginApi: null
    property var mainInstance: pluginApi?.mainInstance

    readonly property var geometryPlaceholder: panelContainer
    readonly property bool allowAttach: true
    property real contentPreferredWidth: 360 * Style.uiScaleRatio
    property real contentPreferredHeight: 350 * Style.uiScaleRatio

    readonly property bool isRunning: mainInstance?.isRunning ?? false
    readonly property string connectedDevice: mainInstance?.connectedDevice ?? ""
    readonly property string connectedDeviceIp: mainInstance?.connectedDeviceIp ?? ""
    readonly property string senderDevice: mainInstance?.senderDevice ?? ""
    readonly property string receiverDevice: mainInstance?.receiverDevice ?? ""
    readonly property bool isDefaultSink: mainInstance?.isDefaultSink ?? false
    readonly property bool hasSink: (mainInstance?.relaySinkName ?? "") !== ""

    anchors.fill: parent

    Rectangle {
        id: panelContainer
        anchors.fill: parent
        color: "transparent"

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Style.marginL
            spacing: 0

            RowLayout {
                Layout.fillWidth: true
                spacing: Style.marginM

                NIcon {
                    icon: root.isRunning ? "volume" : "volume-off"
                    pointSize: Style.fontSizeXXXL
                    color: root.isRunning ? Color.mPrimary : Color.mOnSurfaceVariant
                }

                ColumnLayout {
                    spacing: Style.marginXXS

                    NText {
                        text: "AudioRelay"
                        pointSize: Style.fontSizeXL
                        font.weight: Style.fontWeightBold
                        color: Color.mOnSurface
                    }

                    NText {
                        text: root.isRunning ? "Running" : "Stopped"
                        pointSize: Style.fontSizeS
                        color: root.isRunning ? Color.mPrimary : Color.mOnSurfaceVariant
                    }
                }

                Item { Layout.fillWidth: true }

                NIconButton {
                    icon: root.isRunning ? "player-stop" : "player-play"
                    tooltipText: root.isRunning ? "Stop AudioRelay" : "Start AudioRelay"
                    onClicked: mainInstance?.toggle()
                }
            }

            Item { height: Style.marginL; Layout.fillWidth: true }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: Color.mOutline
            }

            Item { height: Style.marginL; Layout.fillWidth: true }

            Flickable {
                Layout.fillWidth: true
                Layout.fillHeight: true
                contentHeight: contentLayout.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                ColumnLayout {
                    id: contentLayout
                    width: parent.width
                    spacing: Style.marginL

                    NText {
                        visible: !root.isRunning
                        text: "AudioRelay is not running."
                        pointSize: Style.fontSizeM
                        color: Color.mOnSurfaceVariant
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        Layout.topMargin: Style.marginXL
                    }

                    Rectangle {
                        visible: root.isRunning && root.connectedDevice !== ""
                        Layout.fillWidth: true
                        color: Color.mSurfaceVariant
                        radius: Style.radiusS
                        implicitHeight: connectionColumn.implicitHeight + Style.marginL * 2

                        ColumnLayout {
                            id: connectionColumn
                            anchors {
                                fill: parent
                                margins: Style.marginL
                            }
                            spacing: Style.marginM

                            NText {
                                text: "Connection"
                                pointSize: Style.fontSizeL
                                font.weight: Style.fontWeightSemiBold
                                color: Color.mPrimary
                            }

                            GridLayout {
                                Layout.fillWidth: true
                                columns: 2
                                columnSpacing: Style.marginL
                                rowSpacing: Style.marginS

                                NText {
                                    text: "Device"
                                    pointSize: Style.fontSizeS
                                    color: Color.mOnSurfaceVariant
                                }
                                NText {
                                    text: root.connectedDevice
                                    pointSize: Style.fontSizeS
                                    font.weight: Style.fontWeightSemiBold
                                    color: Color.mOnSurface
                                }

                                NText {
                                    visible: root.connectedDeviceIp !== ""
                                    text: "IP"
                                    pointSize: Style.fontSizeS
                                    color: Color.mOnSurfaceVariant
                                }
                                NText {
                                    visible: root.connectedDeviceIp !== ""
                                    text: root.connectedDeviceIp
                                    pointSize: Style.fontSizeS
                                    font.weight: Style.fontWeightSemiBold
                                    color: Color.mOnSurface
                                }
                            }
                        }
                    }

                    Rectangle {
                        visible: root.isRunning && root.senderDevice !== ""
                        Layout.fillWidth: true
                        color: Color.mSurfaceVariant
                        radius: Style.radiusS
                        implicitHeight: streamColumn.implicitHeight + Style.marginL * 2

                        ColumnLayout {
                            id: streamColumn
                            anchors {
                                fill: parent
                                margins: Style.marginL
                            }
                            spacing: Style.marginM

                            NText {
                                text: "Audio Stream"
                                pointSize: Style.fontSizeL
                                font.weight: Style.fontWeightSemiBold
                                color: Color.mPrimary
                            }

                            GridLayout {
                                Layout.fillWidth: true
                                columns: 2
                                columnSpacing: Style.marginL
                                rowSpacing: Style.marginS

                                NText {
                                    text: "Source"
                                    pointSize: Style.fontSizeS
                                    color: Color.mOnSurfaceVariant
                                }
                                NText {
                                    text: root.senderDevice
                                    pointSize: Style.fontSizeS
                                    font.weight: Style.fontWeightSemiBold
                                    color: Color.mOnSurface
                                    Layout.fillWidth: true
                                    elide: Text.ElideRight
                                }

                                NText {
                                    text: "Output"
                                    pointSize: Style.fontSizeS
                                    color: Color.mOnSurfaceVariant
                                }
                                NText {
                                    text: root.receiverDevice
                                    pointSize: Style.fontSizeS
                                    font.weight: Style.fontWeightSemiBold
                                    color: Color.mOnSurface
                                    Layout.fillWidth: true
                                    elide: Text.ElideRight
                                }
                            }
                        }
                    }

                    Rectangle {
                        visible: root.isRunning && root.hasSink
                        Layout.fillWidth: true
                        color: root.isDefaultSink ? Qt.alpha(Color.mPrimary, 0.12) : Color.mSurfaceVariant
                        radius: Style.radiusS
                        implicitHeight: sinkRow.implicitHeight + Style.marginL * 2

                        RowLayout {
                            id: sinkRow
                            anchors {
                                fill: parent
                                margins: Style.marginL
                            }
                            spacing: Style.marginM

                            NIcon {
                                icon: root.isDefaultSink ? "circle-check" : "circle-x"
                                pointSize: Style.fontSizeXL
                                color: root.isDefaultSink ? Color.mPrimary : Color.mOnSurfaceVariant
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: Style.marginXXS

                                NText {
                                    text: "Default Output"
                                    pointSize: Style.fontSizeM
                                    font.weight: Style.fontWeightSemiBold
                                    color: Color.mOnSurface
                                }

                                NText {
                                    text: root.isDefaultSink ? "AudioRelay is the default sink" : "AudioRelay is not the default sink"
                                    pointSize: Style.fontSizeXS
                                    color: Color.mOnSurfaceVariant
                                }
                            }

                            NIconButton {
                                visible: !root.isDefaultSink
                                icon: "switch-horizontal"
                                tooltipText: "Set as default output"
                                onClicked: mainInstance?.setAsDefaultSink()
                            }
                        }
                    }

                    Rectangle {
                        visible: root.isRunning && root.connectedDevice === ""
                        Layout.fillWidth: true
                        color: Color.mSurfaceVariant
                        radius: Style.radiusS
                        implicitHeight: idleColumn.implicitHeight + Style.marginL * 2

                        ColumnLayout {
                            id: idleColumn
                            anchors {
                                fill: parent
                                margins: Style.marginL
                            }
                            spacing: Style.marginS

                            NIcon {
                                icon: "wifi"
                                pointSize: Style.fontSizeXXXL
                                color: Color.mOnSurfaceVariant
                                Layout.alignment: Qt.AlignHCenter
                            }

                            NText {
                                text: "Waiting for connection..."
                                pointSize: Style.fontSizeM
                                color: Color.mOnSurfaceVariant
                                Layout.fillWidth: true
                                horizontalAlignment: Text.AlignHCenter
                            }
                        }
                    }
                }
            }
        }
    }
}
