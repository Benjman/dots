import QtQuick
import QtQuick.Shapes

// A circular progress meter with an optional icon in the middle.
Item {
    id: root

    property real value: 0            // 0..1
    property color color: Theme.accent
    property string icon: ""
    property real thickness: 2.4

    property real shown: Math.max(0, Math.min(1, value))
    Behavior on shown {
        NumberAnimation { duration: Theme.animSlow; easing.type: Theme.easing }
    }

    implicitWidth: 22
    implicitHeight: 22

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: Theme.track
            strokeWidth: root.thickness
            fillColor: "transparent"

            PathAngleArc {
                centerX: root.width / 2
                centerY: root.height / 2
                radiusX: root.width / 2 - root.thickness / 2
                radiusY: radiusX
                startAngle: 0
                sweepAngle: 360
            }
        }

        ShapePath {
            strokeColor: root.color
            strokeWidth: root.thickness
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap

            PathAngleArc {
                centerX: root.width / 2
                centerY: root.height / 2
                radiusX: root.width / 2 - root.thickness / 2
                radiusY: radiusX
                startAngle: -90
                sweepAngle: 360 * root.shown
            }
        }
    }

    Icon {
        anchors.centerIn: parent
        visible: root.icon !== ""
        icon: root.icon
        size: 12
        color: root.color
    }
}
