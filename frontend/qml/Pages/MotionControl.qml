import QtQuick
import QtQuick.Controls.Material
import QtQuick.Layouts
import enstein 1.0

Rectangle {
    id: motionControlPanel
    visible: true

    color: "white"

    // References to other components
    property var headerLayout: null
    property var trajectoryPlanner: null
    property var excelTable: null
    property var tableModel: excelTable.tableModel
    property var keyboardHandler: null
    property var statusView: null

    // Add a property to prevent recursive updates
    property bool updatingUI: false
    property var cycleOffsets: [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
    property bool isEditing: false
    property bool setCycleOffsetMode: true

    property var jointAngles: [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]

// ****************************************Main Layout starts here************************************************************//

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 0
        spacing: 0

        // Main content area (scrollable) - Excel table
        ScrollView {
            Layout.fillWidth: true
            Layout.preferredHeight: 220     // 380  .. 270
            contentWidth: parent.width
            clip: true

            ColumnLayout {
                width: parent.width - 20
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 10

                // Top margin
                Item 
                
                {
                    implicitHeight: 10
                    Layout.fillWidth: true
                }

                // Current Joint Positions from Hardware
                /*
                GroupBox {
                    id: jointHardwarePositions
                    title: "Current Joint Positions (Hardware)"
                    visible: true
                    Layout.fillWidth: true

                    GridLayout {
                        columns: 2
                        Layout.fillWidth: true
                        columnSpacing: 20
                        rowSpacing: 10

                        // Connection status
                        Text {
                            text: "Connection: "
                            font.bold: true
                            font.pointSize: 14
                            color: EnsteinStyleSheet.primaryTextColor
                        }
                        RowLayout {
                            spacing: 5

                            Rectangle {
                                implicitWidth: 12
                                implicitHeight: 12
                                radius: 6
                                color: motionControlPanel.trajectoryPlanner.isRobotConnected ? EnsteinStyleSheet.greenprimaryColor : EnsteinStyleSheet.ensteinRed
                            }

                            Text {
                                text: motionControlPanel.trajectoryPlanner.isRobotConnected ? "Connected" : "Disconnected"
                                color: EnsteinStyleSheet.primaryTextColor
                            }
                        }

                        // J1-J3 Current Values
                        Text {
                            text: "J1:"
                            font.bold: true
                            color: EnsteinStyleSheet.primaryTextColor
                        }
                        Text {
                            id: j1Current
                            text: "Connecting..."
                            color: EnsteinStyleSheet.primaryTextColor
                        }

                        Text {
                            text: "J2:"
                            font.bold: true
                            color: EnsteinStyleSheet.primaryTextColor
                        }
                        Text {
                            id: j2Current
                            text: "Connecting..."
                            color: EnsteinStyleSheet.primaryTextColor
                        }

                        Text {
                            text: "J3:"
                            font.bold: true
                            color: EnsteinStyleSheet.primaryTextColor
                        }
                        Text {
                            id: j3Current
                            text: "Connecting..."
                            color: EnsteinStyleSheet.primaryTextColor
                        }

                        Text {
                            text: "J4:"
                            font.bold: true
                            color: EnsteinStyleSheet.primaryTextColor
                        }
                        Text {
                            id: j4Current
                            text: "Connecting..."
                            color: EnsteinStyleSheet.primaryTextColor
                        }

                        Text {
                            text: "J5:"
                            font.bold: true
                            color: EnsteinStyleSheet.primaryTextColor
                        }
                        Text {
                            id: j5Current
                            text: "Connecting..."
                            color: EnsteinStyleSheet.primaryTextColor
                        }

                        Text {
                            text: "J6:"
                            font.bold: true
                            color: EnsteinStyleSheet.primaryTextColor
                        }
                        Text {
                            id: j6Current
                            text: "Connecting..."
                            color: EnsteinStyleSheet.primaryTextColor
                        }
                    }
                }
                

                // Fill the remaining space
                Item {
                    Layout.fillHeight: true
                    Layout.fillWidth: true
                }

                // Bottom margin
                Item {
                    implicitHeight: 20
                    Layout.fillWidth: true
                }*/
            }
        }

        // Bottom section with Motion Actions - 2 rows x 4 columns
        Rectangle 
        
        {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.margins: 0
            color: "#fafafa"
            border.color: "#e0e0e0"
            border.width: 1

            ColumnLayout 
            
            {
                anchors.fill: parent
                anchors.margins: 15
                spacing: 12

                Text 
                
                {
                    text: "Motion Actions"      
                    font.bold: true
                    font.pixelSize: 14
                    color: "#333333"
                    Layout.topMargin: 5
                }
                
                RowLayout{

                     
                     CheckBox{
                        text:"J1"
                        checkable: false
                        onClicked:{

                        }

                     }
                        CheckBox{
                        text:"J2"
                        onClicked:{
                            
                        }


                     }
                        CheckBox{
                        text:"J3"
                        onClicked:{
                            
                        }


                     }
                     CheckBox{
                        text:"J4"
                        onClicked:{
                            
                        }


                     }
                        CheckBox{
                        text:"J5"
                        onClicked:{
                            
                        }


                     }
                        CheckBox
                        
                        {
                        text:"J6"
                        onClicked:{
                            
                        }


                     }

                      
                     CheckBox{
                        text:"X"
                        onClicked:{

                        }

                     }
                        CheckBox{
                        text:"Y"
                        onClicked:{
                            
                        }


                     }
                        CheckBox{
                        text:"Z"
                        onClicked:{
                            
                        }


                     }
                     CheckBox{
                        text:"R"
                        onClicked:{
                            
                        }


                     }
                        CheckBox{
                        text:"P"
                        onClicked:{
                            
                        }


                     }
                        CheckBox
                        
                        {
                        text:"Y"
                        onClicked:{
                            
                        }


                     }


                }


                // Buttons grid - 2 rows x 4 columns
                GridLayout 
                
                {

                    columns: 4
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    columnSpacing: 10
                    rowSpacing: 10

                    // Row 1 - 4 buttons
                    CustomButton 
                    
                    {
                        text: "Teach"
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        onClicked: motionControlPanel.teachCurrentPosition()
                    }

                    CustomButton {
                        text: "Teach Current"
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        onClicked: motionControlPanel.teachCurrentIndex()
                    }

                    CustomButton {
                        text: "Save & Run All"
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        onClicked: motionControlPanel.planAllWaypoints()
                    }

                    CustomButton {
                        text: "Edit Selected"
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        enabled: motionControlPanel.excelTable && motionControlPanel.excelTable.selectedRow >= 0
                        onClicked: motionControlPanel.editSelectedWaypoint()
                    }

                    // Row 2 - 4 buttons
                    CustomButton {
                        text: "Move Selected"
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        enabled: motionControlPanel.excelTable && motionControlPanel.excelTable.selectedRow >= 0
                        onClicked: motionControlPanel.moveToSelectedWaypoint()
                    }

                    CustomButton 
                    
                    {
                        id: setCycleOffsetButton
                        text: "Set Offset"
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        onClicked: motionControlPanel.setCycleOffset()
                    }

                    CustomButton {
                        text: motionControlPanel.setCycleOffsetMode ? "Offset ON" : "Offset OFF"
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        customColor: motionControlPanel.setCycleOffsetMode ? EnsteinStyleSheet.greenprimaryColor : EnsteinStyleSheet.primaryLightColor
                        onClicked: {
                            motionControlPanel.setCycleOffsetMode = !motionControlPanel.setCycleOffsetMode
                        }
                    }

                    CustomButton {
                        text: !motionControlPanel.keyboardHandler.keyboardControlEnabled ? "Enable Keyboard" : "Keyboard ON"
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        customColor: !motionControlPanel.keyboardHandler.keyboardControlEnabled ? EnsteinStyleSheet.primaryLightColor : EnsteinStyleSheet.greenprimaryColor
                        onClicked:{
                            motionControlPanel.keyboardHandler.enableKeyboardControl();
                            motionControlPanel.statusView.openStatusDialog();
                        }
                    }
                }

                // Emergency Stop button
                CustomButton 
                
                {
                    text: "Emergency Stop"
                    Layout.fillWidth: true
                    Layout.preferredHeight: 50
                    customColor: EnsteinStyleSheet.ensteinRed
                    onClicked: motionControlPanel.emergencyStop()
                }
            }
        }
    }

    // Busy indicator for planning/execution
    
    BusyIndicator 
    
    {
        id: busyIndicator
        anchors.centerIn: parent
        width: 80
        height: 80
        visible: motionControlPanel.trajectoryPlanner ? motionControlPanel.trajectoryPlanner.isPlanning : false
        running: visible

        Item 
        
        {
            implicitHeight: 20
            Layout.fillWidth: true
        }

        Rectangle 
        
        {
            anchors.fill: parent
            color: '#27929292'
            radius: 10
            visible: parent.visible

            Text 
            
            {
                anchors.centerIn: parent
                text: motionControlPanel.trajectoryPlanner && motionControlPanel.trajectoryPlanner.isPlanning ? "Planning..." : "Executing..."
                color: "white"
                font.bold: true
            }

        }
    }

// ****************************************Dialogs and Functions ************************************************************//

    // Teach Waypoint Dialog
    
    Popup 
    
    {

        id: teachDialog
        width: 500
        height: 800
        modal: true
        anchors.centerIn: Overlay.overlay
        closePolicy: Popup.NoAutoClose

        property string selectedPathType: "PTP"
        property double velocityScaling: 0.3
        property double accelerationScaling: 0.1
        property string waypointComment: ""

        background: Rectangle {
            color: "white"
            border.color: "#d0d0d0"
            border.width: 2
            radius: 10
        }

        contentItem: ColumnLayout 
        
        {
            anchors.fill: parent
            anchors.margins: 15
            spacing: 15

            Text 
            
            {
                text: "Teach Current Position"
                font.bold: true
                font.pixelSize: 18
                Layout.alignment: Qt.AlignHCenter
                color: "#333333"
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1
                color: "#e0e0e0"
            }

            // Path Type Selection
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: "Path Type:"
                    font.bold: true
                    font.pointSize: 14
                }

                ComboBox {
                    id: pathTypeCombo
                    Layout.fillWidth: true
                    model: ["PTP", "LIN", "CIRC"]
                    currentIndex: 0  // Default to PTP

                    onCurrentTextChanged: {
                        teachDialog.selectedPathType = currentText;
                    }
                }
            }

            // Velocity Scaling
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: "Velocity Scaling (0.1 - 1.0):"
                    font.bold: true
                    font.pointSize: 14
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Slider {
                        id: velocitySlider
                        Layout.fillWidth: true
                        from: 0.1
                        to: 1.0
                        value: 0.5
                        stepSize: 0.1

                        onValueChanged: {
                            teachDialog.velocityScaling = value.toFixed(1);
                            velocityInput.text = value.toFixed(1);
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: 60
                        Layout.preferredHeight: 30
                        border.color: "#d0d0d0"
                        border.width: 1
                        radius: 3

                        TextInput {
                            id: velocityInput
                            anchors.centerIn: parent
                            text: teachDialog.velocityScaling.toFixed(1)
                            font.pointSize: 12
                            validator: DoubleValidator {
                                bottom: 0.1
                                top: 1.0
                                decimals: 1
                            }
                            selectByMouse: true

                            onEditingFinished: {
                                var newValue = parseFloat(text);
                                if (newValue >= 0.1 && newValue <= 1.0) {
                                    teachDialog.velocityScaling = newValue.toFixed(1);
                                    velocitySlider.value = newValue.toFixed(1);
                                } else {
                                    text = teachDialog.velocityScaling.toFixed(1);
                                }
                            }
                        }
                    }
                }
            }

            // Acceleration Scaling
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: "Acceleration Scaling (0.1 - 1.0):"
                    font.bold: true
                    font.pointSize: 14
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Slider {
                        id: accelerationSlider
                        Layout.fillWidth: true
                        from: 0.1
                        to: 1.0
                        value: 0.3
                        stepSize: 0.1

                        onValueChanged: {
                            teachDialog.accelerationScaling = value.toFixed(1);
                            accelerationInput.text = value.toFixed(1);
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: 60
                        Layout.preferredHeight: 30
                        border.color: "#d0d0d0"
                        border.width: 1
                        radius: 3

                        TextInput {
                            id: accelerationInput
                            anchors.centerIn: parent
                            text: teachDialog.accelerationScaling.toFixed(1)
                            font.pointSize: 12
                            validator: DoubleValidator {
                                bottom: 0.1
                                top: 1.0
                                decimals: 1
                            }
                            selectByMouse: true

                            onEditingFinished: {
                                var newValue = parseFloat(text);
                                if (newValue >= 0.1 && newValue <= 1.0) {
                                    teachDialog.accelerationScaling = newValue.toFixed(1);
                                    accelerationSlider.value = newValue.toFixed(1);
                                } else {
                                    text = teachDialog.accelerationScaling.toFixed(1);
                                }
                            }
                        }
                    }
                }
            }

            // Comment
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: "Comment (optional):"
                    font.bold: true
                    font.pointSize: 14
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 60

                    TextArea {
                        id: commentTextArea
                        Layout.fillWidth: true
                        placeholderText: "Enter waypoint description..."
                        font.pointSize: 12
                        wrapMode: TextArea.WordWrap
                        selectByMouse: true


                        onTextChanged: {
                            teachDialog.waypointComment = text;
                        }
                    }

                }
            }
            // Buttons
            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 10
                spacing: 10

                CustomButton {
                    text: "Cancel"
                    Layout.preferredWidth: 100
                    Layout.leftMargin: 20
                    onClicked: teachDialog.close()
                }

                Item {
                    Layout.fillWidth: true
                }

                CustomButton {
                    text: "Teach"
                    Layout.preferredWidth: 100
                    Layout.rightMargin: 20
                    onClicked: {
                        motionControlPanel.executeTeachPosition();
                        teachDialog.close();

                    }
                }
            }
        }
    }

    // Add connection to trajectoryPlanner for actual available signals
    Connections {
        target: motionControlPanel.trajectoryPlanner
        enabled: motionControlPanel.trajectoryPlanner !== null

        function onWaypointUpdated() {
            console.log("Waypoint updated signal received");
        // Refresh waypoint display if needed
        }

        function onNumWaypointsChanged(numWaypoints) {
            console.log("Number of waypoints changed:", numWaypoints);
        // Update UI based on waypoint count changes
        }

        function onJointAnglesChanged() {
            updateCurrentJointPositions();
        }

        function onIsRobotConnectedChanged() {
            console.log("Connection status changed: " + (motionControlPanel.trajectoryPlanner.isRobotConnected ? "Connected" : "Disconnected"));

            // Update UI elements that depend on connection status
            if (motionControlPanel.trajectoryPlanner.isRobotConnected) {
                motionControlPanel.showStatus("Connected to robot hardware");
                motionControlPanel.updateCurrentJointPositions();
            } else {
                motionControlPanel.showStatus("Disconnected from robot hardware");
            }
        }
    }

    function emergencyStop() {
        if (trajectoryPlanner) {
            trajectoryPlanner.stopExecution();
        }
    }

    function updateUI() {
        if (trajectoryPlanner) {
            trajectoryPlanner.setJointAngles();
        }
        updateCurrentJointPositions();
    }

    // Extract common waypoint preparation functionality
    function prepareWaypoints() {
        var waypoints = [];

        // Extract all waypoints from the table model

        return waypoints;
    }

    function planAllWaypoints() {
        if (!trajectoryPlanner) {
            showStatus("Trajectory planner not available");
            return false;
        }

        if (!tableModel || tableModel.count === 0) {
            showStatus("No waypoints available to plan");
            return false;
        }

        try {
            showStatus("Planning trajectory...");

            // Get waypoints with full precision
            var waypoints = prepareWaypoints();

            console.log("Current file path in trajectoryPlanner: '" + trajectoryPlanner.currentTrajectoryFile + "'");

            // Check if headerLayout has a path

            if (headerLayout) {
                console.log("HeaderLayout currentFilePath: '" + headerLayout.currentFilePath + "'");
            } else {
                console.log("HeaderLayout not found");
            }

            // Check if the trajectory file has been saved yet

            if (trajectoryPlanner.currentTrajectoryFile === '') {
                console.log("No current trajectory file, need to prompt for save location");

                showStatus("Choose a file location to save the trajectory...");

                // Only show busy indicator during actual planning, not during file dialog

                busyIndicator.visible = false;

                // Define save callback

                var saveCallback = function (success, filename) {
                    console.log("SaveCallback called with success: " + success + ", filename: '" + filename + "'");

                    if (success) {

                        // Show busy indicator now that we're actually planning
                        busyIndicator.visible = true;

                        // Save the trajectory first
                        var saveSuccess = trajectoryPlanner.saveTrajectoryUserGroup(filename, waypoints);

                        if (!saveSuccess) {
                            showStatus("Failed to save trajectory to file");
                            busyIndicator.visible = false;
                            return false;
                        }

                        // Now plan the trajectory
                        var planSuccess = trajectoryPlanner.planAutoPath(waypoints, isCartesian);

                        if (!planSuccess) {
                            showStatus("Failed to plan " + planType + " path");
                        }
                    } else {
                        showStatus("Path planning canceled: No file selected");
                    }

                    busyIndicator.visible = false;
                    return planSuccess;
                };

                // Prompt user to save file first
                if (headerLayout) {
                    console.log("Prompting for save location with callback");
                    headerLayout.promptSaveAs(saveCallback);
                } else {
                    showStatus("Error: Cannot open save dialog");
                    busyIndicator.visible = false;
                    return false;
                }
            } else {
                // File already exists, save and plan directly
                busyIndicator.visible = true;
                var saveSuccess = trajectoryPlanner.saveTrajectoryUserGroup(trajectoryPlanner.currentTrajectoryFile, waypoints);
                if (!saveSuccess) {
                    showStatus("Failed to save trajectory to file");
                    busyIndicator.visible = false;
                    return false;
                }
                // Now plan the trajectory
                // TODO update to current setup
                var planSuccess = trajectoryPlanner.planAutoPath(waypoints, true);
            }
            return true;
        } catch (error) {
            console.error("Error planning trajectory:", error);
            showStatus("Error planning trajectory: " + error);
            busyIndicator.visible = false;
            return false;
        }
    }

    // Extracts joint values from waypoints into a 2D array
    function extractUserJointValues(waypoints) {
        var result = [];
        for (var i = 0; i < waypoints.length; i++) {
            var waypoint = waypoints[i];
            result.push([waypoint.j1, waypoint.j2, waypoint.j3, waypoint.j4, waypoint.j5, waypoint.j6]);
        }
        return result;
    }

    // Extracts cartesian values from waypoints into a 2D array
    function extractUserCartesianValues(waypoints) {
        var result = [];
        for (var i = 0; i < waypoints.length; i++) {
            var waypoint = waypoints[i];
            result.push([waypoint.x, waypoint.y, waypoint.z, waypoint.roll, waypoint.pitch, waypoint.yaw]);
        }
        return result;
    }

    function loadTableValuesFromH5(filePath) {
        if (!trajectoryPlanner) {
            motionControlPanel.showStatus("Trajectory planner not available");
            return false;
        }

        try {
            // Get table values from H5 file
            var tableValues = trajectoryPlanner.getTableValuesFromH5(filePath);

            if (!tableValues || tableValues.length === 0) {
                motionControlPanel.showStatus("No table values found in file");
                return false;
            }

            // Clear existing table and add new values

            if (tableModel) {
                tableModel.clear();

                for (var i = 0; i < tableValues.length; i++) {
                    var entry = tableValues[i];

                    // Create simplified table entry with only essential visible fields
                    var newEntry = {
                        // Essential visible fields for simplified table
                        no: String(entry.no || (i + 1)),
                        pathType: entry.pathType || 0,
                        velocity: String(entry.velocity || "0.5"),
                        acceleration: String(entry.acceleration || "30.0"),
                        comment: entry.comment || ""

                        // Store complete data for backend compatibility (hidden from table view)
                        // j1: String(entry.j1 || "0.0000"),
                        // j2: String(entry.j2 || "0.0000"),
                        // j3: String(entry.j3 || "0.0000"),
                        // j4: String(entry.j4 || "0.0000"),
                        // j5: String(entry.j5 || "0.0000"),
                        // j6: String(entry.j6 || "0.0000"),
                        // separator1: entry.separator1 || "",
                        // x: String(entry.x || "0.0000"),
                        // y: String(entry.y || "0.0000"),
                        // z: String(entry.z || "0.0000"),
                        // roll: String(entry.roll || "0.0000"),
                        // pitch: String(entry.pitch || "0.0000"),
                        // yaw: String(entry.yaw || "0.0000"),
                        // separator2: entry.separator2 || "",
                        // isCartesian: entry.isCartesian !== undefined ? entry.isCartesian : (entry.pathType === "Linear" || entry.pathType === "Circular")
                    };
                    tableModel.append(newEntry);
                }

                motionControlPanel.showStatus("Loaded " + tableValues.length + " waypoints from file");
                return true;
            }

            return false;
        } catch (error) {
            console.error("Error loading table values:", error);
            motionControlPanel.showStatus("Error loading table values: " + error);
            return false;
        }
    }

    function teachCurrentIndex() {
        console.log("teachCurrentIndex");
        var result = true;

        if (!trajectoryPlanner.isRobotConnected) {
            motionControlPanel.showStatus("Robot not connected");
            return;
        }

        if (!excelTable || excelTable.selectedRow < 0) {
            motionControlPanel.showStatus("Please select a waypoint in the table first");
            return;
        }

        if (!tableModel || excelTable.selectedRow >= tableModel.count) {
            motionControlPanel.showStatus("Invalid waypoint selection");
            return;
        }

        try {
            var selectedIndex = excelTable.selectedRow;
            var currentItem = tableModel.get(selectedIndex);
            teachDialog.selectedPathType = currentItem.pathType || "PTP";
            teachDialog.velocityScaling = currentItem.velocity ? Number(currentItem.velocity) : 0.5;
            teachDialog.accelerationScaling = currentItem.acceleration ? Number(currentItem.acceleration) : 0.1;
            teachDialog.waypointComment = currentItem.comment || "";

            var plannerId = 0; // Default PTP
            switch (currentItem.pathType) {
            case "LIN":
                plannerId = 1;
                break;
            case "CIRC":
                plannerId = 2;
                break;
            case "PTP":
            default:
                plannerId = 0;
                break;
            }
            pathTypeCombo.currentIndex = plannerId; // PTP by default
            velocitySlider.value = Number(currentItem.velocity) || 0.5;
            accelerationSlider.value = Number(currentItem.acceleration) || 0.1;
            commentTextArea.text = currentItem.comment || "";

            // Open the teach dialog
            teachDialog.open();
            isEditing = true;

        } catch (error) {
            console.error("Error teaching current position to selected index:", error);
            motionControlPanel.showStatus("Error: " + error);
        }
    }

    function teachCurrentPosition() {
        console.log("teachCurrentPosition");

        // Reset dialog values to defaults
        teachDialog.selectedPathType = "PTP";
        teachDialog.velocityScaling = 0.5;
        teachDialog.accelerationScaling = 0.1;
        teachDialog.waypointComment = "";

        // Reset the UI elements
        pathTypeCombo.currentIndex = 0; // PTP by default
        velocitySlider.value = 0.5;
        accelerationSlider.value = 0.1;
        commentTextArea.text = "";

        // Open the teach dialog
        teachDialog.open();
        isEditing = true;
    }

    function executeTeachPosition() {

        try {
            if (trajectoryPlanner === null || !trajectoryPlanner.isRobotConnected) {
                motionControlPanel.showStatus("Robot not connected");
            }

            if (!tableModel) {
                motionControlPanel.showStatus("Table model not available");
            }

            var plannerId = 0; // Default to PTP
            switch (teachDialog.selectedPathType) {
            case "PTP":
                plannerId = 0; // PTP
                break;
            case "LIN":
                plannerId = 1; // LIN
                break;
            case "CIRC":
                plannerId = 2; // CIRC
                break;
            default:
                plannerId = 0; // Default to PTP
                break;
            }

            var result = true;

            var waypointIndex = tableModel.count; // Use count as index for new waypoint (append)
            var velScaling = Number(teachDialog.velocityScaling);
            var accScaling = Number(teachDialog.accelerationScaling);
            var comment = teachDialog.waypointComment.length > 0 ? teachDialog.waypointComment : "waypoint_" + waypointIndex;

            console.log("Comment value:", comment, "Type:", typeof comment, "Length:", comment.length);
            console.log("addWaypoint parameters:", waypointIndex, plannerId, velScaling, accScaling, comment);
            console.log("Parameter types:", typeof waypointIndex, typeof plannerId, typeof velScaling, typeof accScaling, typeof comment);

            var cartesianPose = trajectoryPlanner.calculateFK(motionControlPanel.jointAngles);
            console.log("Current joint values:", jointAngles);

            if (result) {
                var newWaypoint = {
                    // Essential visible fields for simplified table
                    "index": String(waypointIndex),// Display number is 0-based
                    "pathType": teachDialog.selectedPathType,
                    "velocity": String(teachDialog.velocityScaling), // 0.0-1.0
                    "acceleration": String(teachDialog.accelerationScaling), // 0.0-1.0
                    "comment": teachDialog.waypointComment !== "" ? teachDialog.waypointComment : "waypoint_" + (waypointIndex),
                    "j0": jointAngles[0].toFixed(10).toString() || "0.0",
                    "j1": jointAngles[1].toFixed(10).toString() || "0.0",
                    "j2": jointAngles[2].toFixed(10).toString() || "0.0",
                    "j3": jointAngles[3].toFixed(10).toString() || "0.0",
                    "j4": jointAngles[4].toFixed(10).toString() || "0.0",
                    "j5": jointAngles[5].toFixed(10).toString() || "0.0",
                    "x": cartesianPose[0].toFixed(10).toString() || "0.0",
                    "y": cartesianPose[1].toFixed(10).toString() || "0.0",
                    "z": cartesianPose[2].toFixed(10).toString() || "0.0",
                    "roll": cartesianPose[3].toFixed(10).toString() || "0.0",
                    "pitch": cartesianPose[4].toFixed(10).toString() || "0.0",
                    "yaw": cartesianPose[5].toFixed(10).toString() || "0.0"
                };
                console.log("New waypoint to append:", newWaypoint);

                tableModel.append(newWaypoint);

                motionControlPanel.showStatus("Waypoint " + (waypointIndex) + " taught successfully");
                isEditing = false;
                return true;
            } else {
                motionControlPanel.showStatus("Failed to teach waypoint - check robot connection and parameters");
                return false;
            }
        } catch (error) {
            console.error("Error teaching waypoint:", error);
            motionControlPanel.showStatus("Error teaching waypoint: " + error);
            return false;
        }
    }

    function editSelectedWaypoint() {
        if (!motionControlPanel.trajectoryPlanner || !excelTable) {
            motionControlPanel.showStatus("Trajectory planner or table not available");
            return;
        }

        if (excelTable.selectedRow < 0 || !excelTable.tableModel || excelTable.selectedRow >= tableModel.count) {
            motionControlPanel.showStatus("Please select a waypoint in the table to edit");
            return;
        }

        try {
            var item = tableModel.get(excelTable.selectedRow);
            var index = excelTable.selectedRow;
            /*
            var jointValues = getCurrentJointValues();
            var cartesianValues = getCurrentCartesianValues();*/
            var velocity = speedSlider.currentValue / 100.0; // Convert percentage to scaling factor
            var isCartesian = true;

            var success = trajectoryPlanner.updateWaypoint(index, velocity, isCartesian);

            if (success) {
                // Update the table model with full precision string values
                // excelTable.tableModel.setProperty(index, "j1", jointValues[0].toString());
                // excelTable.tableModel.setProperty(index, "j2", jointValues[1].toString());
                // excelTable.tableModel.setProperty(index, "j3", jointValues[2].toString());
                // excelTable.tableModel.setProperty(index, "j4", jointValues[3].toString());
                // excelTable.tableModel.setProperty(index, "j5", jointValues[4].toString());
                // excelTable.tableModel.setProperty(index, "j6", jointValues[5].toString());

                // excelTable.tableModel.setProperty(index, "x", cartesianValues[0].toString());
                // excelTable.tableModel.setProperty(index, "y", cartesianValues[1].toString());
                // excelTable.tableModel.setProperty(index, "z", cartesianValues[2].toString());
                // excelTable.tableModel.setProperty(index, "roll", cartesianValues[3].toString());
                // excelTable.tableModel.setProperty(index, "pitch", cartesianValues[4].toString());
                // excelTable.tableModel.setProperty(index, "yaw", cartesianValues[5].toString());

                // excelTable.tableModel.setProperty(index, "velocity", velocity.toString());
                // excelTable.tableModel.setProperty(index, "isCartesian", isCartesian);
                // excelTable.tableModel.setProperty(index, "pathType", isCartesian ? "cartesian" : "auto");

                motionControlPanel.showStatus("Waypoint updated with current position");
            } else {
                motionControlPanel.showStatus("Failed to update waypoint");
            }
        } catch (error) {
            console.error("Error editing waypoint:", error);
            motionControlPanel.showStatus("Error: " + error);
        }
    }

    function deleteWaypoint(index) {
        if (!trajectoryPlanner) {
            motionControlPanel.showStatus("Trajectory planner not available");
            return;
        }

        try {
            var success = trajectoryPlanner.deleteWaypoint(index);

            if (success) {
                // Update will happen via signal connections
                motionControlPanel.showStatus("Waypoint deleted successfully");
            } else {
                motionControlPanel.showStatus("Failed to delete waypoint");
            }
        } catch (error) {
            console.error("Error deleting waypoint:", error);
            motionControlPanel.showStatus("Error deleting waypoint: " + error);
        }
    }

    function setCycleOffset() {
        if (!trajectoryPlanner || !trajectoryPlanner.connected) {
            motionControlPanel.showStatus("Robot not connected");
            return;
        }

        // Check if headerLayout is available
        console.log("HeaderLayout search result:", headerLayout ? "Found" : "Not found");

        if (!headerLayout) {
            motionControlPanel.showStatus("Error: File operations not ready. Please wait for initialization to complete.");
            return;
        }

        // Check if we already have a file opened/saved
        console.log("HeaderLayout currentFilePath:", headerLayout.currentFilePath);

        if (headerLayout.currentFilePath && headerLayout.currentFilePath !== "") {
            console.log("Using existing file path for saving cycle offset:", headerLayout.currentFilePath);
            executeSaveCycleOffset(headerLayout.currentFilePath);
        } else {
            console.log("No file path yet, prompting user to save");

            // Use the promptSaveAs function to get a file path

            if (headerLayout.promptSaveAs) {
                headerLayout.promptSaveAs(function (success, filePath) {
                    if (success) {
                        console.log("User selected file path:", filePath);
                        executeSaveCycleOffset(filePath);
                    } else {
                        console.log("User cancelled save operation");
                        motionControlPanel.showStatus("Save operation cancelled");
                    }
                });
            } else {
                console.log("No promptSaveAs function available");
                motionControlPanel.showStatus("Error: Cannot access save dialog. Please save the file first using the header buttons.");
            }
        }
    }

    // Function to execute saving cycle offset to a file
    function executeSaveCycleOffset(filePath) {
        try {
            // Validate file path
            if (!filePath || filePath.trim() === "") {
                console.error("Cannot save cycle offset: Empty file path");
                motionControlPanel.showStatus("Cannot save cycle offset: No valid file path provided");
                return false;
            }

            // Log the actual file path being used
            console.log("Saving cycle offset to file:", filePath);

            // Save current robot position as cycle offset
            var success = trajectoryPlanner.saveCycleOffset();

            if (success) {
                motionControlPanel.showStatus("Cycle offset saved successfully");

                // Update the cycle offsets property with the new values
                var newOffsets = trajectoryPlanner.cycleOffset();
                if (newOffsets && newOffsets.length === 6) {
                    cycleOffsets = newOffsets;
                }

                console.log("Updated cycle offsets:", cycleOffsets);
                return true;
            } else {
                motionControlPanel.showStatus("Failed to save cycle offset");
                return false;
            }
        } catch (error) {
            console.error("Error setting cycle offset:", error);
            motionControlPanel.showStatus("Error setting cycle offset: " + error);
            return false;
        }
    }

    function moveToSelectedWaypoint() {
        if (!trajectoryPlanner || !excelTable) {
            motionControlPanel.showStatus("Trajectory planner or table not available");
            return;
        }

        if (excelTable.selectedRow < 0 || !tableModel || excelTable.selectedRow >= tableModel.count) {
            motionControlPanel.showStatus("Please select a waypoint in the table");
            return;
        }

        try {
            var index = excelTable.selectedRow;
            var item = tableModel.get(index);

            // TODO implement this function

            // Get joint values and enforce limits
            // var jointValues = [parseFloat(item.j1), parseFloat(item.j2), parseFloat(item.j3), parseFloat(item.j4), parseFloat(item.j5), parseFloat(item.j6)];
            // var limitedJointValues = enforceJointLimits(jointValues);

            // If values were limited, update the table
            // if (jointValues.some((val, idx) => val !== limitedJointValues[idx])) {
            //     tableModel.setProperty(index, "j1", String(limitedJointValues[0]));
            //     tableModel.setProperty(index, "j2", String(limitedJointValues[1]));
            //     tableModel.setProperty(index, "j3", String(limitedJointValues[2]));
            //     tableModel.setProperty(index, "j4", String(limitedJointValues[3]));            //     tableModel.setProperty(index, "j5", String(limitedJointValues[4]));
            //     tableModel.setProperty(index, "j6", String(limitedJointValues[5]));
            //     motionControlPanel.showStatus("Joint values were limited to stay within allowed ranges");
            // }

            // Apply cycle offsets
            // var offsetValues = limitedJointValues;
            motionControlPanel.showStatus("Using cycle offsets: " + cycleOffsets.join(", "));
            // console.log("Original values:", limitedJointValues.join(", "));
            // console.log("With offsets applied:", offsetValues.join(", "));

            // Create waypoints for planAutoPath
            var waypoints = [];

            var currentJointAngles = trajectoryPlanner.jointAngles;

            // Create start waypoint (current position)
            var startWaypoint = {
                "no": 0,
                "j1": cycleOffsets[0],
                "j2": cycleOffsets[1],
                "j3": cycleOffsets[2],
                "j4": cycleOffsets[3],
                "j5": cycleOffsets[4],
                "j6": cycleOffsets[5],
                "speed": parseFloat(item.speed),
                "isCartesian": false,
                "pathType": "auto"
            };

            // // Create target waypoint
            // var targetWaypoint = {
            //     "no": 1,
            //     "j1": limitedJointValues[0],
            //     "j2": limitedJointValues[1],
            //     "j3": limitedJointValues[2],
            //     "j4": limitedJointValues[3],
            //     "j5": limitedJointValues[4],
            //     "j6": limitedJointValues[5],
            //     "speed": parseFloat(item.speed),
            //     "isCartesian": false,
            //     "pathType": "auto"
            // };
            if(motionControlPanel.setCycleOffsetMode){
                waypoints.push(startWaypoint);
            } else {
                waypoints.push(currentJointAngles);
            }
            // waypoints.push(targetWaypoint);

            // Plan and execute path
            var success = trajectoryPlanner.planAutoPath(waypoints, false);

            if (success) {
                motionControlPanel.showStatus("Moving to waypoint " + (index + 1));
            } else {
                motionControlPanel.showStatus("Failed to move to waypoint");
            }
        } catch (error) {
            console.error("Error moving to waypoint:", error);
            motionControlPanel.showStatus("Error moving to waypoint: " + error);
        }
    }

    function showStatus(message) {
        if (!message || message.length === 0)
            return;

        // Log to console for debugging
        console.log("Status: " + message);

        // Update dialog message
        motionControlPanel.statusView.message = message;

        // Always show dialog for errors
        // For other messages, only show if they're important (planning completion, etc.)
        if (message.toLowerCase().includes("error") || message.toLowerCase().includes("fail") || message.toLowerCase().includes("completed") || message.toLowerCase().includes("success")) {
            statusView.openStatusDialog();
        }
    }

    // Initialize UI when component is complete
    Component.onCompleted: {
        // Initialize with current joint states if available
        if (trajectoryPlanner && trajectoryPlanner.isRobotConnected) {
            // Note: jointPositions property not available in current TrajectoryPlanner interface
            console.log("Robot connected - joint position display needs backend implementation");
            var positions = trajectoryPlanner.jointAngles;
            if (positions.length === 6) {
                j1Current.text = positions[0];
                j2Current.text = positions[1];
                j3Current.text = positions[2];
                j4Current.text = positions[3];
                j5Current.text = positions[4];
                j6Current.text = positions[5];
            }
        } else {
            console.log("Planner not available");
        }
    }

    function updateCurrentJointPositions() {
        // Guard against recursive calls
        if (updatingUI) {
            return;
        }

        if (!trajectoryPlanner) {
            console.log("No trajectoryPlanner available - typeof:", typeof trajectoryPlanner, "robotLauncher:", typeof robotLauncher);
            return;
        }

        try {
            updatingUI = true;  // Prevent recursive calls
            jointAngles = trajectoryPlanner.jointAngles;

            if (jointAngles.length === 6) {
                j1Current.text = jointAngles[0];
                j2Current.text = jointAngles[1];
                j3Current.text = jointAngles[2];
                j4Current.text = jointAngles[3];
                j5Current.text = jointAngles[4];
                j6Current.text = jointAngles[5];
            } else {
                console.log("Invalid positions array");
                j1Current.text = "Invalid";
                j2Current.text = "Invalid";
                j3Current.text = "Invalid";
                j4Current.text = "Invalid";
                j5Current.text = "Invalid";
                j6Current.text = "Invalid";
            }
        } catch (e) {
            console.error("Error accessing joint positions: " + e);
            j1Current.text = "Error";
            j2Current.text = "Error";
            j3Current.text = "Error";
            j4Current.text = "Error";
            j5Current.text = "Error";
            j6Current.text = "Error";
        } finally {
            updatingUI = false;
        }
    }

    // Function to load cycle offsets from the current file
    function loadCycleOffsets() {
        if (!trajectoryPlanner) {
            motionControlPanel.showStatus("Trajectory planner not available");
            return;
        }

        try {
            // Load cycle offsets from the current file
            var loadedOffsets = trajectoryPlanner.loadCycleOffset();

            if (loadedOffsets && loadedOffsets.length === 6) {
                cycleOffsets = loadedOffsets;
                motionControlPanel.showStatus("Cycle offsets loaded: " + cycleOffsets);
                return true;
            } else {
                motionControlPanel.showStatus("No valid cycle offsets found in file");
                return false;
            }
        } catch (error) {
            console.error("Error loading cycle offsets:", error);
            motionControlPanel.showStatus("Error loading cycle offsets: " + error);
            return false;
        }
    }
}
