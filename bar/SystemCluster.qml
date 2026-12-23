import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import "../core"
import "../theme"
import "../widgets"

Item {
    id: root

    readonly property var trayItems: SystemTray.items
    property int trayCount: 0

    readonly property bool batteryAvailable: {
        const d = UPower.displayDevice;
        return !!(d && d.ready && d.percentage > 0.0);
    }
    readonly property int batteryPercent: {
        const d = UPower.displayDevice;
        return d && d.ready ? Math.round(d.percentage * 100) : 0;
    }
    readonly property bool batteryCharging: {
        const d = UPower.displayDevice;
        if (!d || !d.ready) return false;
        return d.state === UPowerDeviceState.Charging || d.state === UPowerDeviceState.FullyCharged;
    }
    readonly property bool batteryLow: batteryAvailable && batteryPercent <= 15 && !batteryCharging
    readonly property string batteryIcon: {
        const d = UPower.displayDevice;
        return Apps.resolveIcon(d && d.iconName ? d.iconName : "battery-good-symbolic");
    }

    property string timeText: ""
    property string dateText: ""

    implicitWidth: row.width
    implicitHeight: 28
    width: implicitWidth
    height: implicitHeight

    function tick() {
        const now = new Date();
        timeText = Qt.formatDateTime(now, "HH:mm");
        dateText = Qt.formatDateTime(now, "ddd d");
    }

    Component.onCompleted: tick()

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.tick()
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 2

        Repeater {
            id: trayRepeater
            model: root.trayItems
            onCountChanged: root.trayCount = count

            delegate: PillButton {
                id: trayButton
                required property var modelData
                visible: modelData !== null && modelData !== undefined
                width: visible ? buttonWidth : 0
                buttonWidth: 26
                buttonHeight: 26
                activeColor: Theme.alpha(Theme.primary, 0.16)
                onClicked: {
                    if (modelData && typeof modelData.activate === "function") modelData.activate();
                }

                Icon {
                    anchors.centerIn: parent
                    iconSize: 16
                    source: Apps.resolveIcon(modelData && modelData.icon ? modelData.icon : "")
                    color: trayButton.hovered ? Theme.text : Theme.textMuted
                }
            }
        }

        Hairline {
            visible: root.trayCount > 0
            width: visible ? 1 : 0
            anchors.verticalCenter: parent.verticalCenter
        }

        Item {
            visible: root.batteryAvailable
            width: visible ? batteryRow.width : 0
            height: 28

            Row {
                id: batteryRow
                anchors.centerIn: parent
                spacing: 6

                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    iconSize: 16
                    source: root.batteryIcon
                    color: root.batteryLow ? Theme.error : Theme.text
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.batteryPercent + "%"
                    color: root.batteryLow ? Theme.error : Theme.text
                    font.family: Tokens.font.ui
                    font.pixelSize: 12
                }
            }
        }

        Hairline {
            visible: root.batteryAvailable
            width: visible ? 1 : 0
            anchors.verticalCenter: parent.verticalCenter
        }

        Item {
            width: clockRow.width
            height: 28

            Row {
                id: clockRow
                anchors.centerIn: parent
                spacing: 6

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.timeText
                    color: Theme.text
                    font.family: Tokens.font.ui
                    font.pixelSize: Tokens.font.body
                    font.weight: Tokens.font.semibold
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.dateText
                    color: Theme.textMuted
                    font.family: Tokens.font.ui
                    font.pixelSize: Tokens.font.caption
                }
            }
        }
    }
}
