// src/qml/pages/SerialMonitor.qml
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle
{

    id: serialMonitorPage
    color: "#F5F5F5"

    property var serialHandler: null
    property var pathBuilderPage: null
    property var statusDialog: null

    // Model to store received messages
    ListModel
    {
        id: messagesModel
    }

    ColumnLayout
    {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 15

        // Title
        Label
        {
            text: "Serial Monitor"
            font.pixelSize: 24
            font.bold: true
            color: "#424242"
            Layout.fillWidth: true
        }

        // Connection settings
        GridLayout
        {
            columns: 4
            Layout.fillWidth: true
            Label
            {
                text: "Port:"
                Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
            }

            ComboBox
            {
                id: portSelector
                model: serialHandler ? serialHandler.availablePorts : []
                currentIndex: -1
                Layout.fillWidth: true
                onCurrentTextChanged:
                {
                    if (serialHandler && currentText !== "")
                    {
                        serialHandler.currentPort = currentText
                    }
                }

                // Update when available ports change
                Connections
                {
                    target: serialHandler
                    function onAvailablePortsChanged()
                    {
                        portSelector.model = serialHandler.availablePorts
                    }

                    function onCurrentPortChanged()
                    {
                        // Find and select the current port in the dropdown
                        for (let i = 0; i < portSelector.model.length; i++)
                        {
                            if (portSelector.model[i] === serialHandler.currentPort)
                            {
                                portSelector.currentIndex = i
                                break
                            }
                        }
                    }
                }
            }

            Label
            {
                text: "Baud Rate:"
                Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
            }

            ComboBox
            {
                id: baudRateSelector
                model: [9600, 19200, 38400, 57600, 115200]
                currentIndex: 4  // Default to 115200
                Layout.fillWidth: true
                onCurrentTextChanged:
                {
                    if (serialHandler)
                    {
                        serialHandler.baudRate = parseInt(currentText)
                    }
                }
            }
            Button
            {
                id: connectButton
                text: serialHandler && serialHandler.isConnected ? "Disconnect" : "Connect"
                Layout.columnSpan: 2
                Layout.preferredHeight: 36
                background: Rectangle
                {
                    color: connectButton.pressed ? (serialHandler && serialHandler.isConnected ? "#AA3300" : "#006E00") :
                                                  (serialHandler && serialHandler.isConnected ? "#CC4400" : "#009900")
                    radius: 4
                }
                contentItem: Text
                {
                    text: connectButton.text
                    font: connectButton.font
                    color: "white"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                onClicked:
                {
                    if (serialHandler)
                    {
                        if (serialHandler.isConnected)
                        {
                            serialHandler.disconnectFromPort()
                        }
                        else
                        {
                            serialHandler.connectToPort(portSelector.currentText)
                        }
                    }
                }

                // Update when connection status changes
                Connections
                {
                    target: serialHandler
                    function onIsConnectedChanged()
                    {
                        connectButton.text = serialHandler.isConnected ? "Disconnect" : "Connect"
                    }
                }
            }
            Button
            {
                text: "Refresh Ports"
                Layout.columnSpan: 2
                Layout.preferredHeight: 36
                background: Rectangle
                {
                    color: parent.pressed ? "#c41439" : "#E31837"
                    radius: 4
                }
                contentItem: Text
                {
                    text: parent.text
                    font: parent.font
                    color: "white"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                onClicked:

                {
                    if (serialHandler)
                    {
                        serialHandler.refreshPorts()
                    }
                }
            }
        }

        // Status indicator
        Rectangle
        {
            Layout.fillWidth: true
            height: 36
            color: serialHandler && serialHandler.isConnected ? "#E0F7E0" : "#FFE0E0"
            border.color: serialHandler && serialHandler.isConnected ? "#A0D0A0" : "#D0A0A0"
            radius: 4

            RowLayout
            {
                anchors.fill: parent
                anchors.margins: 10
                spacing: 10

                Rectangle
                {
                    width: 16
                    height: 16
                    radius: 8
                    color: serialHandler && serialHandler.isConnected ? "#00C000" : "#C00000"
                    Layout.alignment: Qt.AlignVCenter
                }

                Text
                {
                    text: serialHandler && serialHandler.isConnected ?
                          "Connected to " + serialHandler.currentPort + " at " + serialHandler.baudRate + " baud" :
                          "Not connected"
                    font.pixelSize: 14
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                }
            }
        }

        // Messages list
        Rectangle
        {
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: "white"
            border.color: "#DDDDDD"
            radius: 4

            ListView
            {
                id: messagesList
                anchors.fill: parent
                anchors.margins: 5
                clip: true
                model: messagesModel
                delegate: Rectangle
                {
                    width: messagesList.width
                    height: 30
                    color: index % 2 === 0 ? "#F8F8F8" : "white"

                    RowLayout
                    {
                        anchors.fill: parent
                        anchors.margins: 5
                        spacing: 10

                        Text
                        {
                            text: time
                            font.pixelSize: 12
                            color: "#666666"
                            Layout.preferredWidth: 80
                        }
                        Text
                        {
                            text: message
                            font.pixelSize: 14
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                            color: message === "Activated" ? "#009900" : "#000000"
                            font.bold: message === "Activated"
                        }
                    }
                }

                ScrollBar.vertical: ScrollBar {}

                // Empty state message
                Rectangle
                {
                    anchors.fill: parent
                    visible: messagesModel.count === 0
                    color: "transparent"

                    Text
                    {
                        anchors.centerIn: parent
                        text: "No messages received yet.\nConnect to Arduino to begin."
                        color: "#999999"
                        font.pixelSize: 16
                        horizontalAlignment: Text.AlignHCenter
                    }
                }
            }
        }

        // Manual send area
        RowLayout
        {
            Layout.fillWidth: true
            spacing: 10

            TextField
            {
                id: sendTextField
                Layout.fillWidth: true
                placeholderText: "Enter data to send..."

                // Enter key to send
                Keys.onReturnPressed:
                {
                    sendButton.clicked()
                }
            }

            Button
            {
                id: sendButton
                text: "Send"
                enabled: serialHandler && serialHandler.isConnected
                background: Rectangle
                {
                    color: parent.enabled ? (parent.pressed ? "#006E00" : "#009900") : "#CCCCCC"
                    radius: 4
                }
                contentItem: Text
                {
                    text: parent.text
                    font: parent.font
                    color: "white"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                onClicked:
                {
                    if (serialHandler && serialHandler.isConnected && sendTextField.text.length > 0)

                    {
                        serialHandler.sendData(sendTextField.text + "\n")
                        sendTextField.text = ""
                    }
                }
            }
        }
    }

    // Process activation signal
    Connections
    {
        target: serialHandler
        function onDataReceived(data)
        {
            // Add to messages model with timestamp
            var currentTime = new Date()
            var timeStr = Qt.formatTime(currentTime, "hh:mm:ss")
            messagesModel.append({ time: timeStr, message: data })

            // Keep the list at a reasonable size
            if (messagesModel.count > 100)
            {
                messagesModel.remove(0)
            }
            // Auto-scroll to bottom
            messagesList.positionViewAtEnd()
        }

        function onActivationReceived()
        {
            console.log("Activation signal received in SerialMonitor")

            // Show status message
            if (statusDialog)
            {
                statusDialog.message = "Arduino activation signal received!"
                statusDialog.open()
            }

            // Forward to Path Builder if available
            if (pathBuilderPage)
            {
                pathBuilderPage.handleActivationSignal()
            }
        }

        function onErrorOccurred(error)
        {
            // Add error to messages model with timestamp
            var currentTime = new Date()
            var timeStr = Qt.formatTime(currentTime, "hh:mm:ss")
            messagesModel.append({ time: timeStr, message: "ERROR: " + error })
            // Show status message for serious errors
            if (statusDialog && error.includes("disconnected"))
            {
                statusDialog.message = "Serial connection error: " + error
                statusDialog.open()
            }

            // Auto-scroll to bottom
            messagesList.positionViewAtEnd()
        }
    }

    component SimpleButton: Rectangle
    {
        property string name: "Btn"
        property bool active: false
        Layout.fillWidth: true
        height: 25
        radius: 3
        color: active ? activeColor : inactiveColor

        Label
        {
            anchors.centerIn: parent
            text: name
            font.pixelSize: 10
            font.bold: true
            color: "white"
        }
    }

    // Joystick testing overlay - appears as a floating panel

    Rectangle
    {
           id: joystickTestPanel
           width: 400
           height: 600
           x: parent.width - width - 20
           y: 20
           z: 1000  // Ensure it's on top
           visible: showJoystickTester

           property bool showJoystickTester: false

           JoystickTester
           {
               anchors.fill: parent
               gamepadHandler: typeof controller !== 'undefined' ? controller : null
           }

           // Close button
           Button
           {
               anchors.top: parent.top
               anchors.right: parent.right
               anchors.topMargin: 5
               anchors.rightMargin: 5
               width: 30
               height: 30
               text: "×"
               z: 1001

               background: Rectangle
               {
                   color: parent.pressed ? "#FF3030" : "#FF5555"
                   radius: 15
               }
               contentItem: Text
               {
                   text: parent.text
                   font.pixelSize: 16
                   font.bold: true
                   color: "white"
                   horizontalAlignment: Text.AlignHCenter
                   verticalAlignment: Text.AlignVCenter
               }
               onClicked: joystickTestPanel.showJoystickTester = false
           }
       }

       // Toggle button to show/hide joystick tester
       Button
       {
           anchors.bottom: parent.bottom
           anchors.right: parent.right
           anchors.bottomMargin: 20
           anchors.rightMargin: 20
           width: 60
           height: 60
           z: 999

           background: Rectangle {
               color: parent.pressed ? "#1976D2" : "#2196F3"
               radius: 30
               border.color: "#0D47A1"
               border.width: 2
           }

           contentItem: Text {

               text: "🎮"
               font.pixelSize: 24
               color: "white"
               horizontalAlignment: Text.AlignHCenter
               verticalAlignment: Text.AlignVCenter
            }

           onClicked: joystickTestPanel.showJoystickTester = !joystickTestPanel.showJoystickTester

           ToolTip.visible: hovered
           ToolTip.text: "Test Controller"
           ToolTip.delay: 500

        }


       // Component definition for JoystickTester (inline)

       component JoystickTester: Rectangle

       {

           id: joystickTester
           color: "#2C2C2C"
           radius: 10
           border.color: "#555555"
           border.width: 2

           property var gamepadHandler: null
           property color activeColor: "#4CAF50"
           property color inactiveColor: "#757575"

           ColumnLayout

           {
               anchors.fill: parent
               anchors.margins: 15
               spacing: 8

               // Title

               Label

               {

                   text: "Controller Test"
                   font.pixelSize: 16
                   font.bold: true
                   color: "white"
                   Layout.alignment: Qt.AlignHCenter

               }

               // Connection status

               Rectangle

                {
                   Layout.fillWidth: true
                   height: 30
                   color: "#424242"
                   radius: 5

                   RowLayout

                    {
                       anchors.fill: parent
                       anchors.margins: 8

                       Rectangle


                        {
                           width: 10
                           height: 10
                           radius: 5
                           color: (gamepadHandler && gamepadHandler.isConnected) ? activeColor : "#FF5722"
                        }

                       Label

                        {
                            text: (gamepadHandler && gamepadHandler.isConnected) ? "Connected" : "Disconnected"
                            color: "white"
                           font.pixelSize: 12
                        }
                    }
                }

               // Face buttons

               GridLayout
               {

                   Layout.fillWidth: true
                   columns: 2
                   rowSpacing: 5
                   columnSpacing: 5

                   SimpleButton { name: "Cross"; active: gamepadHandler ? gamepadHandler.buttonA : false }
                   SimpleButton { name: "Circle"; active: gamepadHandler ? gamepadHandler.buttonB : false }
                   SimpleButton { name: "Square"; active: gamepadHandler ? gamepadHandler.buttonX : false }
                   SimpleButton { name: "Triangle"; active: gamepadHandler ? gamepadHandler.buttonY : false }
               }

               // Shoulder buttons
               GridLayout
               {
                   Layout.fillWidth: true
                   columns: 2
                   rowSpacing: 5
                   columnSpacing: 5

                   SimpleButton { name: "L1"; active: gamepadHandler ? gamepadHandler.buttonL1 : false }
                   SimpleButton { name: "R1"; active: gamepadHandler ? gamepadHandler.buttonR1 : false }
                   SimpleButton { name: "L2"; active: gamepadHandler ? (gamepadHandler.buttonL2 > 0.5) : false }
                   SimpleButton { name: "R2"; active: gamepadHandler ? (gamepadHandler.buttonR2 > 0.5) : false }
               }

               // Control buttons
               GridLayout
               {
                   Layout.fillWidth: true
                   columns: 2
                   rowSpacing: 5
                   columnSpacing: 5

                   SimpleButton { name: "Select"; active: gamepadHandler ? gamepadHandler.buttonSelect : false }
                   SimpleButton { name: "Start"; active: gamepadHandler ? gamepadHandler.buttonStart : false }
                   SimpleButton { name: "L3"; active: gamepadHandler ? gamepadHandler.buttonL3 : false }
                   SimpleButton { name: "R3"; active: gamepadHandler ? gamepadHandler.buttonR3 : false }
               }

               // Stick values
               ColumnLayout
               {
                   Layout.fillWidth: true
                   spacing: 5
                   Label
                   {
                       text: "Left Stick: " +
                             (gamepadHandler ? gamepadHandler.leftStickX : "0.00") + ", " +
                             (gamepadHandler ? gamepadHandler.leftStickY : "0.00")
                       color: "white"
                       font.pixelSize: 10
                   }

                   Label
                   {
                       text: "Right Stick: " +
                             (gamepadHandler ? gamepadHandler.rightStickX : "0.00") + ", " +
                             (gamepadHandler ? gamepadHandler.rightStickY : "0.00")
                       color: "white"
                       font.pixelSize: 10

                   }
               }
           }
    }
}
