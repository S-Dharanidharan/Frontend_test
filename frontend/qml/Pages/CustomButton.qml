// CustomButton.qml
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import enstein 1.0

Button {
    id: control

    property color customColor: "white"
    property color ensteinRed: EnsteinStyleSheet.ensteinRed
    property color hoverColor: "#eb4444"
    property color textColor: EnsteinStyleSheet.primaryTextColor
    
    property int customWidth: 80
    property int customHeight: 40

    // Enhanced mouse area
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        hoverEnabled: true
        onClicked: control.clicked()
        onPressed: control.down = true
        onReleased: control.down = false
    }

    contentItem: Text {
        text: control.text
        font.pixelSize: 14
        font.weight: Font.Medium
        color: control.down ? "white" : (control.hovered ? "white" : control.textColor)
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    background: Rectangle {
        id: buttonBg
        implicitWidth: control.customWidth
        implicitHeight: control.customHeight
        color: control.down ? control.ensteinRed : (control.hovered ? control.hoverColor : control.customColor)
        border.color: control.down ? control.ensteinRed : (control.hovered ? control.hoverColor : "#e0e0e0")
        border.width: control.down || control.hovered ? 2 : 1
        radius: 6

        // Enhanced shadow with MultiEffect
        layer.enabled: true
        layer.effect: MultiEffect {
            source: buttonBg
            shadowEnabled: true
            shadowBlur: control.down ? 0.8 : 1.5
            shadowColor: control.down || control.hovered ? "#40E31837" : "#30000000"
            shadowHorizontalOffset: 0
            shadowVerticalOffset: control.down ? 1 : 2
        }

        // Subtle gradients
        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: 5
            color: "transparent"

            gradient: Gradient {
                GradientStop {
                    position: 0.0
                    color: control.down ? "#00ffffff" : "#15ffffff"
                }
                GradientStop {
                    position: 1.0
                    color: control.down ? "#10000000" : "#00ffffff"
                }
            }
        }
    }

    // Scale animation on press
    states: State {
        name: "pressed"
        when: control.down
        PropertyChanges {
            target: control
            scale: 0.95
        }
    }

    transitions: Transition {
        from: ""
        to: "pressed"
        reversible: true
        NumberAnimation {
            properties: "scale"
            duration: 80
            easing.type: Easing.OutQuad
        }
    }
}
