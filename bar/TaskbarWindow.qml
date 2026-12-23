import QtQuick
import Quickshell
import Quickshell.Wayland
import "../core"
import "../theme"
import "../widgets"
import "."

PanelWindow {
    id: win

    readonly property string state: Settings.taskbarState
    readonly property bool edge: Settings.taskbarMode === "edge"
    readonly property bool hiddenMode: state === "hidden"
    readonly property bool barShown: state === "edge" || state === "capsules" || (hiddenMode && revealed)
    readonly property int barHeight: edge ? Tokens.size.edgeHeight : Tokens.size.capsuleHeight
    readonly property int bottomGap: edge ? 0 : Tokens.size.floatingInset
    readonly property int windowHeight: barHeight + bottomGap
    readonly property bool hiddenNow: hiddenMode && !revealed

    property bool revealed: false

    visible: state !== "off"
    anchors.bottom: true
    anchors.left: true
    anchors.right: true
    implicitHeight: windowHeight
    color: "transparent"
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: (state === "edge" || state === "capsules") ? windowHeight : 0
    WlrLayershell.namespace: "vibeshell-taskbar"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    mask: Region {
        Region {
            x: 0
            y: win.height - 6
            width: win.hiddenNow ? win.width : 0
            height: 6
        }
        Region {
            item: (layout.item && win.edge && win.barShown) ? layout.item.edgePanel : null
        }
        Region {
            item: (layout.item && !win.edge && win.barShown) ? layout.item.leftCapsule : null
        }
        Region {
            item: (layout.item && !win.edge && win.barShown) ? layout.item.centerCapsule : null
        }
        Region {
            item: (layout.item && !win.edge && win.barShown) ? layout.item.rightCapsule : null
        }
    }

    onStateChanged: {
        if (state !== "hidden") {
            revealed = false;
            hideTimer.stop();
        }
    }

    Timer {
        id: hideTimer
        interval: 350
        onTriggered: win.revealed = false
    }

    MouseArea {
        id: edgeHover
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.NoButton
        enabled: win.hiddenMode && win.visible
        onContainsMouseChanged: {
            if (containsMouse) {
                hideTimer.stop();
                win.revealed = true;
            } else if (win.revealed) {
                hideTimer.restart();
            }
        }
    }

    Item {
        id: barRoot

        anchors.left: parent.left
        anchors.right: parent.right
        height: win.barHeight
        y: win.height - win.barHeight - win.bottomGap + (win.hiddenNow ? win.barHeight + win.bottomGap + 4 : 0)
        opacity: win.hiddenNow ? 0.0 : 1.0

        Behavior on y {
            enabled: win.hiddenMode
            NumberAnimation { duration: Tokens.motion.slow; easing.type: Easing.OutCubic }
        }

        Behavior on opacity {
            enabled: win.hiddenMode
            NumberAnimation { duration: Tokens.motion.fast; easing.type: Easing.OutCubic }
        }

        Loader {
            id: layout
            anchors.fill: parent
            active: win.state !== "off"
            sourceComponent: win.edge ? edgeComponent : capsuleComponent
        }
    }

    Rectangle {
        id: hiddenHandle
        visible: win.hiddenNow
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 2
        width: 28
        height: 4
        radius: 2
        color: Theme.alpha(Theme.surfaceContainer, 0.55)
    }

    Component {
        id: edgeComponent

        Item {
            id: edgeRoot
            property Item edgePanel: edgePanelItem

            anchors.fill: parent

            GlassSurface {
                id: edgePanelItem
                anchors.fill: parent
                radius: 0

                WorkspaceCluster {
                    anchors.left: parent.left
                    anchors.leftMargin: 14
                    anchors.verticalCenter: parent.verticalCenter
                }

                AppCluster {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter: parent.verticalCenter
                }

                SystemCluster {
                    anchors.right: parent.right
                    anchors.rightMargin: 14
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }
    }

    Component {
        id: capsuleComponent

        Item {
            id: capsuleRoot
            property Item leftCapsule: leftCapsuleItem
            property Item centerCapsule: centerCapsuleItem
            property Item rightCapsule: rightCapsuleItem

            anchors.fill: parent

            GlassSurface {
                id: leftCapsuleItem
                anchors.left: parent.left
                anchors.leftMargin: Tokens.size.floatingInset
                anchors.verticalCenter: parent.verticalCenter
                height: Tokens.size.capsuleHeight
                width: leftContent.width + 12

                WorkspaceCluster {
                    id: leftContent
                    anchors.centerIn: parent
                }
            }

            GlassSurface {
                id: centerCapsuleItem
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: parent.verticalCenter
                height: Tokens.size.capsuleHeight
                width: centerContent.width + 16

                AppCluster {
                    id: centerContent
                    anchors.centerIn: parent
                }
            }

            GlassSurface {
                id: rightCapsuleItem
                anchors.right: parent.right
                anchors.rightMargin: Tokens.size.floatingInset
                anchors.verticalCenter: parent.verticalCenter
                height: Tokens.size.capsuleHeight
                width: rightContent.width + 14

                SystemCluster {
                    id: rightContent
                    anchors.centerIn: parent
                }
            }
        }
    }
}
