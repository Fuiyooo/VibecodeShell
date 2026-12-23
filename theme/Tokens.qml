pragma Singleton
import QtQuick

QtObject {
    readonly property QtObject font: QtObject {
        readonly property string ui: "Adwaita Sans"
        readonly property int caption: 11
        readonly property int body: 13
        readonly property int title: 15
        readonly property int display: 20
        readonly property int regular: 400
        readonly property int semibold: 600
    }

    readonly property QtObject spacing: QtObject {
        readonly property int xs: 4
        readonly property int sm: 8
        readonly property int md: 12
        readonly property int lg: 16
        readonly property int xl: 24
    }

    readonly property QtObject radius: QtObject {
        readonly property int control: 12
        readonly property int surface: 20
        readonly property int capsule: 9999
    }

    readonly property QtObject motion: QtObject {
        readonly property int fast: 120
        readonly property int base: 220
        readonly property int slow: 320
        readonly property int hudHold: 1200
    }

    readonly property QtObject size: QtObject {
        readonly property int edgeHeight: 44
        readonly property int capsuleHeight: 40
        readonly property int capsuleGap: 8
        readonly property int floatingInset: 8
        readonly property int notchClosedHeight: 30
    }
}
