// CustomSpeedInput.qml - Replacement
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root
    width: inputRow.width
    height: inputRow.height

    property alias value: textField.text
    property double increment: 1
    property double initialValue: 0
    property int decimals: 0

    // Long press timer for continuous increment/decrement
    Timer {
        id: updateTimer
        interval: 100
        repeat: true
        running: false

        onTriggered: {
            if (plusButton.pressed) {
                incrementValue();
            } else if (minusButton.pressed) {
                decrementValue();
            }
        }
    }

    function incrementValue() {
        let currentValue = parseFloat(textField.text) || 0;
        textField.text = (currentValue + increment).toFixed(decimals);
    }

    function decrementValue() {
        let currentValue = parseFloat(textField.text) || 0;
        if (currentValue > 0) {
            textField.text = (currentValue - increment).toFixed(decimals);
        }
    }

    RowLayout {
        id: inputRow
        spacing: 2

        Button {
            id: minusButton
            text: "-"
            Layout.preferredWidth: 30
            Layout.preferredHeight: 29

            background: Rectangle {
                color: parent.pressed ? "#d0d0d0" : "white"
                border.color: "lightgray"
                border.width: 1
                radius: 4
            }

            onPressed: {
                decrementValue();
                updateTimer.start();
            }
            onReleased: updateTimer.stop()
        }

        TextField {
            id: textField
            Layout.preferredWidth: 75
            Layout.preferredHeight: 29

            text: initialValue
            horizontalAlignment: TextInput.AlignHCenter
            font.pixelSize: 14
            color: "#424242"

            onTextChanged: {
                if (textField.text === "") {
                    textField.text = initialValue; // Set default text if field is cleared
                }
            }

            background: Rectangle {
                border.color: parent.focus ? "#E31837" : "lightgray"
                border.width: 1
                radius: 4
            }

            Keys.onUpPressed: incrementValue()
            Keys.onDownPressed: decrementValue()
        }

        Button {
            id: plusButton
            text: "+"
            Layout.preferredWidth: 30
            Layout.preferredHeight: 29

            background: Rectangle {
                color: parent.pressed ? "#d0d0d0" : "white"
                border.color: "lightgray"
                border.width: 1
                radius: 4
            }

            onPressed: {
                incrementValue();
                updateTimer.start();
            }
            onReleased: updateTimer.stop()
        }
    }
}
