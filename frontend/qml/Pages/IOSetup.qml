// src/qml/pages/IO_Setup.qml
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: ioSetupRoot
    color: "#F5F5F5"

    property var ioConfigurations: []
    property var serialHandler: null

    // PathBuilder integration properties
    property int selectedPathBuilderIO: -1  // -1 means no IO selected for PathBuilder
    property var pathBuilderPage: null      // Reference to PathBuilder page
    property bool pathBuilderEnabled: false // Enable/disable PathBuilder IO monitoring

    // Status properties
    property bool configurationApplied: false
    property string statusMessage: ""
    property bool isTestingIO: false

    // Initialize IO configurations
    Component.onCompleted: {
        initializeIOConfigurations();
    }

    // Connect to serialHandler when it becomes available
    onSerialHandlerChanged: {
        if (serialHandler) {
            serialHandler.dataReceived.connect(handleSerialResponse);
            console.log("IO_Setup: Connected to serialHandler");
        }
    }

    // Function to set PathBuilder IO selection (called from PathBuilder page)
    function setPathBuilderIO(ioNumber, enabled, pathBuilderRef) {
        selectedPathBuilderIO = ioNumber;
        pathBuilderEnabled = enabled;
        pathBuilderPage = pathBuilderRef;
        console.log("IO_Setup: PathBuilder IO set to", ioNumber === -1 ? "None" : ("IO" + ioNumber));
        console.log("IO_Setup: PathBuilder monitoring", enabled ? "enabled" : "disabled");

        // Validate selected IO configuration
        if (enabled && ioNumber > 0) {
            var ioIndex = ioNumber - 1;

            if (ioConfigurations[ioIndex] && ioConfigurations[ioIndex].enabled && ioConfigurations[ioIndex].mode !== "Input") {
                statusMessage = "Warning: IO" + ioNumber + " must be configured as Input for PathBuilder trigger";
                clearStatusMessage.start();
            }
        }
    }

    function initializeIOConfigurations() {
        var configs = [];
        for (var i = 1; i <= 10; i++) {
            configs.push({
                name: "IO" + i,
                enabled: false,
                mode: "Input",
                type: "Digital",
                value: 0,
                pinNumber: i,
                testStatus: "Not Tested",
                lastResponse: ""
            });
        }

        ioConfigurations = configs;
        ioRepeater.model = configs;
    }

    // Header
    Rectangle {
        id: header
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 80
        color: "#FFFFFF"
        border.color: "#CCCCCC"
        border.width: 1
        radius: 5

        ColumnLayout {
            anchors.centerIn: parent
            spacing: 5
            Text {
                text: "I/O Setup Configuration"
                font.pixelSize: 18
                font.bold: true
                color: "#333333"
                horizontalAlignment: Text.AlignHCenter
                Layout.alignment: Qt.AlignHCenter
            }
            Text {
                text: ioSetupRoot.serialHandler && ioSetupRoot.serialHandler.isConnected ? "Connected to: " + ioSetupRoot.serialHandler.currentPort : "Not Connected"
                font.pixelSize: 12
                color: ioSetupRoot.serialHandler && ioSetupRoot.serialHandler.isConnected ? "#4CAF50" : "#F44336"
                horizontalAlignment: Text.AlignHCenter
                Layout.alignment: Qt.AlignHCenter
            }
        }
    }

    // Status message bar
    Rectangle {
        id: statusBar
        anchors.top: header.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        height: 40
        color: "#FFF3CD"
        border.color: "#FFEAA7"
        border.width: 1
        visible: ioSetupRoot.statusMessage

        Text {

            anchors.centerIn: parent
            text: ioSetupRoot.statusMessage
            font.pixelSize: 12
            color: "#856404"
        }

        Behavior on height {
            NumberAnimation {
                duration: 200
            }
        }
    }

    // Main content area

    ScrollView {
        id: scrollView
        anchors.top: statusBar.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: controlButtons.top
        anchors.margins: 20

        ColumnLayout {
            width: scrollView.width - 40
            spacing: 15

            // Instructions
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 100
                color: "#FFFFFF"
                border.color: "#CCCCCC"
                border.width: 1
                radius: 5
                Text {
                    anchors.centerIn: parent
                    text: "Configure your I/O pins below. Enable each pin and set its mode (Input/Output) and type (Digital). " +
                      "Click 'Apply Configuration' to send settings via serial "
                    font.pixelSize: 14
                    color: "#666666"
                    wrapMode: Text.WordWrap
                    horizontalAlignment: Text.AlignHCenter
                    width: parent.width - 20
                }
            }

            // IO Configuration Grid
            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: 20
                rowSpacing: 15

                Repeater {
                    id: ioRepeater
                    delegate: Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 280                         //280
                        color: "#FFFFFF"
                        border.color: modelData.enabled ? "#E31837" : "#CCCCCC"
                        border.width: modelData.enabled ? 2 : 1
                        radius: 8

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 15
                            spacing: 10

                            // Pin Header
                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: 40
                                color: modelData.enabled ? "#E31837" : "#EEEEEE"
                                radius: 4

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.margins: 10
                                    Text {
                                        text: modelData.name
                                        color: modelData.enabled ? "white" : "#666666"
                                        font.pixelSize: 16
                                        font.bold: true
                                        Layout.fillWidth: true
                                    }

                                    Switch {
                                        id: enableSwitch
                                        checked: modelData.enabled
                                        onCheckedChanged: {
                                            ioSetupRoot.ioConfigurations[index].enabled = checked;
                                            if (!checked) {
                                                ioSetupRoot.ioConfigurations[index].testStatus = "Not Tested";
                                            }
                                            ioRepeater.model = ioSetupRoot.ioConfigurations;
                                        }
                                    }
                                }
                            }

                            // Configuration options (only visible when enabled)
                            ColumnLayout {
                                Layout.fillWidth: true
                                visible: modelData.enabled
                                spacing: 8

                                // Mode selection (Input/Output)
                                RowLayout {
                                    Layout.fillWidth: true
                                    Text {
                                        text: "Mode:"
                                        font.pixelSize: 12
                                        color: "#333333"
                                        Layout.minimumWidth: 60
                                    }
                                    ButtonGroup {
                                        id: modeGroup
                                    }
                                    RadioButton {
                                        text: "Input"
                                        checked: modelData.mode === "Input"
                                        ButtonGroup.group: modeGroup
                                        font.pixelSize: 11
                                        onCheckedChanged: {
                                            if (checked) {
                                                ioSetupRoot.ioConfigurations[index].mode = "Input";
                                                ioSetupRoot.ioConfigurations[index].testStatus = "Not Tested";
                                                ioRepeater.model = ioSetupRoot.ioConfigurations;
                                            }
                                        }
                                    }

                                    RadioButton {
                                        text: "Output"
                                        checked: modelData.mode === "Output"
                                        ButtonGroup.group: modeGroup
                                        font.pixelSize: 11
                                        onCheckedChanged: {
                                            if (checked) {
                                                ioSetupRoot.ioConfigurations[index].mode = "Output";
                                                ioSetupRoot.ioConfigurations[index].testStatus = "Not Tested";
                                                ioRepeater.model = ioSetupRoot.ioConfigurations;
                                            }
                                        }
                                    }
                                }

                                // Type selection (Digital only for now)
                                RowLayout {
                                    Layout.fillWidth: true

                                    Text {
                                        text: "Type:"
                                        font.pixelSize: 12
                                        color: "#333333"
                                        Layout.minimumWidth: 60
                                    }

                                    RadioButton {
                                        text: "Digital"
                                        checked: true
                                        enabled: false
                                        font.pixelSize: 11
                                    }
                                }

                                // Value control (for Output mode)
                                RowLayout {
                                    Layout.fillWidth: true
                                    visible: modelData.mode === "Output"
                                    Text {
                                        text: "Value:"
                                        font.pixelSize: 12
                                        color: "#333333"
                                        Layout.minimumWidth: 60
                                    }

                                    Switch {
                                        checked: modelData.value > 0
                                        onCheckedChanged: {
                                            ioSetupRoot.ioConfigurations[index].value = checked ? 1 : 0;
                                            ioSetupRoot.ioConfigurations[index].testStatus = "Not Tested";
                                            ioRepeater.model = ioSetupRoot.ioConfigurations;
                                        }
                                    }

                                    Text {
                                        text: modelData.value > 0 ? "HIGH" : "LOW"
                                        font.pixelSize: 11
                                        color: "#333333"
                                    }
                                }

                                // Current status (for Input mode)
                                RowLayout {
                                    Layout.fillWidth: true
                                    visible: modelData.mode === "Input"
                                    Text {
                                        text: "Status:"
                                        font.pixelSize: 12
                                        color: "#333333"
                                        Layout.minimumWidth: 60
                                    }

                                    Rectangle {
                                        implicitWidth: 20
                                        implicitHeight: 20
                                        radius: 10
                                        color: modelData.value > 0 ? "#4CAF50" : "#F44336"
                                        border.color: "#CCCCCC"
                                        border.width: 1
                                    }

                                    Text {
                                        text: modelData.value > 0 ? "HIGH" : "LOW"
                                        font.pixelSize: 11
                                        color: "#333333"
                                    }
                                }

                                // Test status
                                RowLayout {
                                    Layout.fillWidth: true
                                    Text {
                                        text: "Test:"
                                        font.pixelSize: 12
                                        color: "#333333"
                                        Layout.minimumWidth: 60
                                    }

                                    Rectangle {
                                        implicitWidth: 15
                                        implicitHeight: 15
                                        radius: 7
                                        color: {
                                            switch (modelData.testStatus) {
                                            case "Passed":
                                                return "#4CAF50";
                                            case "Failed":
                                                return "#F44336";
                                            case "Testing":
                                                return "#FF9800";
                                            default:
                                                return "#CCCCCC";
                                            }
                                        }
                                    }

                                    Text {
                                        text: modelData.testStatus
                                        font.pixelSize: 11
                                        color: "#333333"
                                    }

                                    Button {
                                        text: "Test"
                                        font.pixelSize: 10
                                        enabled: !ioSetupRoot.isTestingIO && ioSetupRoot.configurationApplied

                                        background: Rectangle {
                                            color: parent.enabled ? (parent.pressed ? "#1976D2" : "#2196F3") : "#CCCCCC"
                                            radius: 3
                                        }

                                        contentItem: Text {
                                            text: parent.text
                                            color: "white"
                                            horizontalAlignment: Text.AlignHCenter
                                            verticalAlignment: Text.AlignVCenter
                                            font: parent.font
                                        }

                                        onClicked: {
                                            ioSetupRoot.testSingleIO(index);
                                        }
                                    }
                                }

                                // Last response
                                Text {
                                    Layout.fillWidth: true
                                    text: "Response: " + (modelData.lastResponse || "None")
                                    font.pixelSize: 10
                                    color: "#666666"
                                    wrapMode: Text.WordWrap
                                    visible: modelData.lastResponse
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // Control buttons - Vertical layout at bottom
    Rectangle {
        id: controlButtons
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        height: 300
        color: "#FFFFFF"
        border.color: "#CCCCCC"
        border.width: 1

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 15
            spacing: 15

            Text {
                text: "More Actions"
                font.pixelSize: 16
                font.bold: true
                color: "#333333"
                Layout.alignment: Qt.AlignHCenter
            }

            Button {
                text: "Apply Configuration"
                font.pixelSize: 14
                enabled: ioSetupRoot.serialHandler && ioSetupRoot.serialHandler.isConnected && ioSetupRoot.hasEnabledPins()
                Layout.fillWidth: true
                Layout.preferredHeight: 50
                
                background: Rectangle {
                    color: parent.enabled ? (parent.pressed ? "#C41230" : "#E31837") : "#CCCCCC"
                    radius: 4
                }
                contentItem: Text {
                    text: parent.text
                    color: "white"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    font: parent.font
                }

                onClicked: {
                    ioSetupRoot.applyConfiguration();
                }
            }

            Button {
                text: "Reset All"
                font.pixelSize: 14
                Layout.fillWidth: true
                Layout.preferredHeight: 50

                background: Rectangle {
                    color: parent.pressed ? "#555555" : "#666666"
                    radius: 4
                }

                contentItem: Text {
                    text: parent.text
                    color: "white"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    font: parent.font
                }

                onClicked: {
                    ioSetupRoot.resetAllConfigurations();
                }
            }

            Button {
                text: "Test All I/O"
                font.pixelSize: 14
                enabled: !ioSetupRoot.isTestingIO && ioSetupRoot.configurationApplied
                Layout.fillWidth: true
                Layout.preferredHeight: 50

                background: Rectangle {
                    color: parent.enabled ? (parent.pressed ? "#388E3C" : "#4CAF50") : "#CCCCCC"
                    radius: 4
                }

                contentItem: Text {
                    text: parent.text
                    color: "white"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    font: parent.font
                }

                onClicked: {
                    ioSetupRoot.testAllIO();
                }
            }

            Item {
                Layout.fillHeight: true
            }
        }
    }

    // Timer for testing timeouts
    Timer {
        id: testTimer
        interval: 3000
        repeat: false

        onTriggered: {
            ioSetupRoot.isTestingIO = false;
            ioSetupRoot.statusMessage = "Test timeout - check serial connection";
            clearStatusMessage.start();
        }
    }

    Timer {
        id: clearStatusMessage
        interval: 5000
        repeat: false
        onTriggered: {
            ioSetupRoot.statusMessage = "";
        }
    }

    // Functions
    function hasEnabledPins() {
        for (var i = 0; i < ioConfigurations.length; i++) {
            if (ioConfigurations[i].enabled) {
                return true;
            }
        }
        return false;
    }

    function applyConfiguration() {
        if (!serialHandler || !serialHandler.isConnected) {
            statusMessage = "Error: Serial port not connected";
            clearStatusMessage.start();
            return;
        }

        console.log("Applying I/O configuration...");
        statusMessage = "Applying configuration...";
        var commands = [];
        var enabledCount = 0;
        for (var i = 0; i < ioConfigurations.length; i++) {
            var config = ioConfigurations[i];
            if (config.enabled) {
                enabledCount++;
                var suffix = config.mode === "Input" ? "_I" : "_O";
                commands.push(config.name + suffix);
                console.log("Configuring " + config.name + ": " + config.mode + " " + config.type);

                // Reset test status
                ioConfigurations[i].testStatus = "Not Tested";
                ioConfigurations[i].lastResponse = "";
            }
        }

        if (commands.length === 0) {
            statusMessage = "Error: No pins enabled";
            clearStatusMessage.start();
            return;
        }

        // Send all commands as a single space-separated string
        var commandString = commands.join(" ");
        console.log("Sending command:", commandString);
        if (serialHandler.sendData(commandString + "\n")) {
            statusMessage = "Configuration sent (" + enabledCount + " pins configured)";
            configurationApplied = true;
            ioRepeater.model = ioConfigurations;
            clearStatusMessage.start();
        } else {
            statusMessage = "Error: Failed to send configuration";
            configurationApplied = false;
            clearStatusMessage.start();
        }
    }

    function resetAllConfigurations() {
        console.log("Resetting all I/O configurations...");
        statusMessage = "All configurations reset";
        configurationApplied = false;
        initializeIOConfigurations();
        clearStatusMessage.start();
    }

    function testAllIO() {
        if (!serialHandler || !serialHandler.isConnected) {
            statusMessage = "Error: Serial port not connected";
            clearStatusMessage.start();
            return;
        }

        if (!configurationApplied) {
            statusMessage = "Error: Apply configuration first";
            clearStatusMessage.start();
            return;
        }

        console.log("Testing all I/O pins...");
        isTestingIO = true;
        statusMessage = "Testing all I/O pins...";

        // Reset all test statuses
        for (var i = 0; i < ioConfigurations.length; i++) {
            if (ioConfigurations[i].enabled) {
                ioConfigurations[i].testStatus = "Testing";
                ioConfigurations[i].lastResponse = "";
            }
        }

        ioRepeater.model = ioConfigurations;

        // Send test command
        if (serialHandler.sendData("TEST_ALL\n")) {
            testTimer.start();
        } else {
            statusMessage = "Error: Failed to send test command";
            isTestingIO = false;
            clearStatusMessage.start();
        }
    }

    function testSingleIO(pinIndex) {
        if (!serialHandler || !serialHandler.isConnected) {
            statusMessage = "Error: Serial port not connected";
            clearStatusMessage.start();
            return;
        }

        if (!configurationApplied) {
            statusMessage = "Error: Apply configuration first";
            clearStatusMessage.start();
            return;
        }

        var config = ioConfigurations[pinIndex];
        console.log("Testing single I/O pin:", config.name);

        isTestingIO = true;
        ioConfigurations[pinIndex].testStatus = "Testing";
        ioConfigurations[pinIndex].lastResponse = "";
        ioRepeater.model = ioConfigurations;

        statusMessage = "Testing " + config.name + "...";

        // Send test command for specific pin
        var testCommand = "TEST_" + config.name;

        if (serialHandler.sendData(testCommand + "\n")) {
            testTimer.start();
        } else {
            statusMessage = "Error: Failed to send test command";
            isTestingIO = false;
            ioConfigurations[pinIndex].testStatus = "Failed";
            ioRepeater.model = ioConfigurations;
            clearStatusMessage.start();
        }
    }

    // Function to update input values (called from external sources)
    function updateInputValue(pinIndex, value) {
        if (pinIndex >= 0 && pinIndex < ioConfigurations.length) {
            ioConfigurations[pinIndex].value = value;

            ioRepeater.model = ioConfigurations;
        }
    }

    // Function to handle serial responses
    function handleSerialResponse(data) {
        console.log("IO Setup received:", data);

        // Stop test timer if running
        testTimer.stop();

        // Handle configuration acknowledgment
        if (data.startsWith("CONFIG_OK")) {
            statusMessage = "Configuration applied successfully";
            configurationApplied = true;
            clearStatusMessage.start();
            return;
        }

        // Handle configuration error
        if (data.startsWith("CONFIG_ERROR")) {
            statusMessage = "Configuration error: " + data.substring(13);
            configurationApplied = false;
            clearStatusMessage.start();
            return;
        }

        // Handle test responses
        if (data.startsWith("TEST_RESULT")) {
            var parts = data.split(" ");
            if (parts.length >= 3) {
                var pinName = parts[1];
                var result = parts[2];
                var message = parts.length > 3 ? parts.slice(3).join(" ") : "";

                // Find the pin and update its status
                for (var i = 0; i < ioConfigurations.length; i++) {
                    if (ioConfigurations[i].name === pinName) {
                        ioConfigurations[i].testStatus = result === "PASS" ? "Passed" : "Failed";
                        ioConfigurations[i].lastResponse = message;
                        break;
                    }
                }

                ioRepeater.model = ioConfigurations;
                statusMessage = "Test completed for " + pinName + ": " + result;
                isTestingIO = false;

                clearStatusMessage.start();
            }

            return;
        }

        // Handle input state updates
        if (data.startsWith("INPUT_STATE")) {
            var parts = data.split(" ");

            if (parts.length >= 3) {
                var pinName = parts[1];
                var state = parseInt(parts[2]);
                var previousState = -1;

                // Find the pin and update its value

                for (var i = 0; i < ioConfigurations.length; i++) {
                    if (ioConfigurations[i].name === pinName && ioConfigurations[i].mode === "Input") {
                        previousState = ioConfigurations[i].value;
                        ioConfigurations[i].value = state;

                        // Check if this is the selected PathBuilder IO and if it went from HIGH to LOW

                        if (pathBuilderEnabled && selectedPathBuilderIO === (i + 1) && previousState === 1 && state === 0 && pathBuilderPage) {
                            console.log("PathBuilder IO trigger detected on " + pinName + " (HIGH to LOW)");

                            // Trigger PathBuilder activation

                            if (typeof pathBuilderPage.handleActivationSignal === "function") {
                                pathBuilderPage.handleActivationSignal();
                                console.log("PathBuilder activation triggered via IO " + pinName);
                            } else {
                                console.log("PathBuilder handleActivationSignal function not found");
                            }
                        }

                        break;
                    }
                }
                ioRepeater.model = ioConfigurations;
            }
            return;
        }

        // Handle test completion
        if (data === "TEST_COMPLETE") {
            statusMessage = "All tests completed";
            isTestingIO = false;
            clearStatusMessage.start();
            return;
        }
    }

    // Function to get current configuration
    function getConfiguration() {
        return ioConfigurations;
    }
}
