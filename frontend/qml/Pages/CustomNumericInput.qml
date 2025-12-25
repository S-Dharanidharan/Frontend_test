// CustomNumericInput.qml - Replacement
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
    property double min: -Infinity
    property double max: Infinity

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
        let newValue = currentValue + increment;
        // Apply maximum limit
        if (newValue > max)
            newValue = max;
        textField.text = newValue.toFixed(decimals);
    }

    function decrementValue() {
        let currentValue = parseFloat(textField.text) || 0;
        let newValue = currentValue - increment;
        // Apply minimum limit
        if (newValue < min)
            newValue = min;
        textField.text = newValue.toFixed(decimals);
    }

    // Validate value on text change
    function validateValue() {
        let currentValue = parseFloat(textField.text);
        if (!isNaN(currentValue)) {
            if (currentValue < min)
                textField.text = min.toFixed(decimals);
            if (currentValue > max)
                textField.text = max.toFixed(decimals);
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
            onCanceled: updateTimer.stop()
        }

        TextField {
            id: textField
            Layout.preferredWidth: 75
            Layout.preferredHeight: 29

            text: initialValue.toFixed(decimals)
            horizontalAlignment: TextInput.AlignHCenter
            font.pixelSize: 14
            color: "#424242"

            onTextChanged: {
                if (textField.text === "") {
                    textField.text = initialValue.toFixed(decimals); // Set default text if field is cleared
                }
            }

            onEditingFinished: {
                validateValue();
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
            onCanceled: updateTimer.stop()
        }
    }
}
