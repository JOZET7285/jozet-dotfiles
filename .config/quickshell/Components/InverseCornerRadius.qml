import QtQuick
import QtQuick.Shapes
import "../Components"
import Jozet.System 1.0
Shape {
    property bool shinyEdge: SystemManager.getSetting("theme.panel.shiny_edge")
    property int xi: 0
    property int yi: 0 
    property int x1: 0
    property int x2: 0
    property int y1: 0
    property int y2: 0
    property int customWidth: 25
    property int customHeight: 25

    Connections {
        target: SystemManager

        function onRiceSettingsChanged() {
            shinyEdge = SystemManager.getSetting("theme.panel.shiny_edge")
        }
    }

    height: customHeight
    width: customWidth

    antialiasing: true
    layer.enabled: true
    layer.smooth: true
    layer.samples: 8

    ShapePath {
        fillColor: Theme.color_1_solid
        strokeColor: "transparent"

        Behavior on fillColor { ColorAnimation { duration: 250 } }

        startX: xi
        startY: yi

        PathLine { x: x1; y: y1 }
        PathArc {
            x: x2
            y: y2
            radiusX: Math.max(x1, x2, xi) 
            radiusY: Math.max(y1, y2, yi)
            direction: PathArc.Counterclockwise
        }
        PathLine { x: xi; y: yi }
    }

    ShapePath {
        fillColor: "transparent"
        strokeColor: shinyEdge ? Theme.color_a_text : Theme.color_2_solid
        strokeWidth: 2
        capStyle: ShapePath.RoundCap 

        startX: x1
        startY: y1

        Behavior on strokeColor { ColorAnimation { duration: 250 } }

        PathArc {
            x: x2
            y: y2
            radiusX: Math.max(x1, x2, xi) 
            radiusY: Math.max(y1, y2, yi)
            direction: PathArc.Counterclockwise
        }
    }
}