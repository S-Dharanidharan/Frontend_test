import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt.labs.platform as Platform
import enstein 1.0

Rectangle 

{
    
    id: headerLayout
    height: 50
    color: EnsteinStyleSheet.primaryLightColor                        // Enstein red color from your Main.qml

    property string title: "Enstein Robot Studio"
    property var trajectoryPlanner: null                              // Reference to trajectory planner
    property var tableModel: null                                     // Reference to table model
    property var statusDialog: null                                   // Reference to status dialog
    property var pendingSaveCallback: null                            // Callback to execute after save

    signal modeToggled(bool newMode)
    signal openFileRequested
    signal saveFileRequested(string filePath)
    signal saveCompleted(bool success, string filePath)

    // TODO:
    // To Implement 1) load trajectory file
    // 2) openJsonfile - parse data from the file to the json object
    // 3) 
    // File Dialog for opening H5 files
    Platform.FileDialog {
        id: openFileDialog
        title: "Open Trajectory File"
        nameFilters: ["Json Files (*.json)", "All files (*)"]
        fileMode: Platform.FileDialog.OpenFile

        onAccepted: {
            var filePath = openFileDialog.file.toString();

            // Remove "file://" prefix
            if (filePath.startsWith("file://")) {
                filePath = filePath.substring(7);
            }
            trajectoryPlanner.setFilePath(filePath);
            trajectoryPlanner.openjsonFile(filePath);
            headerLayout.loadTrajectoryFile();
        }
    }

    // File Dialog for saving H5 files
    Platform.FileDialog {
        id: saveFileDialog
        title: "Save Trajectory File"
        nameFilters: ["Json Files (*.json)", "All files (*)"]
        fileMode: Platform.FileDialog.SaveFile
        defaultSuffix: "json"

        onAccepted: {
            var filePath = saveFileDialog.file.toString();

            // Remove "file://" prefix
            if (filePath.startsWith("file://")) {
                filePath = filePath.substring(7);
            }

            // Ensure .h5 extension
            if (!filePath.toLowerCase().endsWith('.json')) {
                filePath += '.json';
            }

            // Store the path and perform the save
            headerLayout.trajectoryPlanner.setFilePath(filePath);
            console.log("Selected save path:", headerLayout.trajectoryPlanner.filePath);

            // Now perform the save operation
            return headerLayout.executeSaveOperation(filePath);
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 10

        // Logo or icon
        Image {
            source: "qrc:/EnsteinLogo.png"
            fillMode: Image.PreserveAspectFit
            Layout.preferredHeight: parent.height - 10
            Layout.preferredWidth: height
        }

        // Title
        Text {
            text: headerLayout.title
            color: "white"
            font.pixelSize: 22
            font.bold: true
            Layout.fillWidth: true
        }

        CustomButton{
            id: loadBackendButton
            visible: !robotLauncher.isLoaded && robotLauncher.isRobotLoaded
            text: "Load Backend"
            font.pixelSize: 14
            Layout.preferredHeight: 36

            onClicked: {
                if(typeof robotLauncher !== "undefined" && robotLauncher !== null) {
                    robotLauncher.loadBackend();
                }
            }

            ToolTip.text: "Load Backend"
            ToolTip.visible: hovered
            ToolTip.delay: 500
        }

        CustomButton{
            id: unloadBackendButton
            visible: false
            text: "Unload Backend"
            font.pixelSize: 14
            Layout.preferredHeight: 36

            onClicked: {
                if(typeof robotLauncher !== "undefined" && robotLauncher !== null) 
                
                {
                    robotLauncher.unloadBackend();
                }
            }

            ToolTip.text: "Unload Backend"
            ToolTip.visible: hovered
            ToolTip.delay: 500
        }

        // CustomButton{
        //     id: connectRobotButton
        //     visible: !robotLauncher.isRobotLoaded
        //     text: "Connect Robot"
        //     font.pixelSize: 14
        //     Layout.preferredHeight: 36

        //     onClicked: 
            
        //     {
        //         if(typeof robotLauncher !== "undefined" && robotLauncher !== null) 
                
        //         {
        //             robotLauncher.connectRobot();
        //         }
        //     }

        //     ToolTip.text: "Connect Robot"
        //     ToolTip.visible: hovered
        //     ToolTip.delay: 500
        // }

        // CustomButton{
        //     id: disconnectRobotButton
        //     visible: robotLauncher.isRobotLoaded
        //     text: "Disconnect Robot"
        //     font.pixelSize: 14
        //     Layout.preferredHeight: 36

        //     onClicked: {
        //         if(typeof robotLauncher !== "undefined" && robotLauncher !== null) {
        //             robotLauncher.disconnectRobot();
        //         }
        //     }

        //     ToolTip.text: "Disconnect Robot"
        //     ToolTip.visible: hovered
        //     ToolTip.delay: 500
        // }

        // Open File Button
        CustomButton {
            id: openButton
            text: "Open"
            font.pixelSize: 14
            Layout.preferredHeight: 36

            onClicked: {
                openFileDialog.open();
            }

            ToolTip.text: "Open trajectory file"
            ToolTip.visible: hovered
            ToolTip.delay: 500
        }

        //New Button
        CustomButton {
            id: newButton
            text: "New"
            font.pixelSize: 14
            Layout.preferredHeight: 36

            onClicked: {
                // clears the table
                if (headerLayout.tableModel) {
                    headerLayout.tableModel.clear();
                }

                // clears the current filePath
                headerLayout.trajectoryPlanner.setFilePath("");
                saveFileDialog.open();
            }

            ToolTip.text: "New trajectory file"
            ToolTip.visible: hovered
            ToolTip.delay: 500
        }

        // Save File Button
        CustomButton {
            id: saveButton
            text: "Save"
            font.pixelSize: 14
            Layout.preferredHeight: 36
            Layout.leftMargin: 10

            onClicked: {
                if (headerLayout.trajectoryPlanner.filePath === "") {
                    saveFileDialog.open();
                } else {
                    headerLayout.executeSaveOperation(headerLayout.trajectoryPlanner.filePath);
                }
            }

            ToolTip.text: "Save trajectory file"
            ToolTip.visible: hovered
            ToolTip.delay: 500
        }
    }

    // Load trajectory file function
    function loadTrajectoryFile() {
        if (!trajectoryPlanner) {
            showStatus("Trajectory planner not available");
            return false;
        }

        try {
            // Load the trajectory
            // this function must parse the data from the file to json object
            var success = trajectoryPlanner.loadAllWaypointsFromjsonFile();
            if (success) {
                // we need to parse from the json data to the table model
                var waypoints = trajectoryPlanner.getWaypointsAsQVariantList();
                // Get table values from the json file
                console.log("Loaded table values:", waypoints.length);

                // Clear existing data and populate table
                if (tableModel) {
                    tableModel.clear();

                    for (var i = 0; i < waypoints.length; i++) {
                        var entry = waypoints[i];

                        var path;
                        switch (entry.pathType) {
                            case 0:
                                path = "PTP";
                                break;
                            case 1:
                                path = "LIN";
                                break;
                            case 2:
                                path = "CIRC";
                                break;
                            default:
                                path = "PTP";
                                break;
                        }

                        var newEntry = {
                            index: String(entry.index),
                            pathType: String(path),
                            velocity: entry.vel_scaling,
                            acceleration: entry.acc_scaling,
                            comment: String(entry.comment),
                            j0: entry.j0,
                            j1: entry.j1,
                            j2: entry.j2,
                            j3: entry.j3,
                            j4: entry.j4,
                            j5: entry.j5,
                            x: entry.x,
                            y: entry.y,
                            z: entry.z,
                            roll: entry.roll,
                            pitch: entry.pitch,
                            yaw: entry.yaw
                        };

                        console.log("New entry: ", newEntry, "path: ", path, "vel_scaling: ", entry.vel_scaling, "acc_scaling: ",
                                entry.acc_scaling, "comment: ", entry.comment);

                        // Add the entry to the table model
                        tableModel.append(newEntry);
                    }
                }

                // Get cycle offsets
                var cycSuccess = trajectoryPlanner.loadCycleOffset();

                if (cycSuccess) {
                    console.log("Cycle offsets loaded successfully");
                } else {
                    console.log("Failed to load cycle offsets");
                }

                return true;
            } else {
                showStatus("Failed to load trajectory file");
                return false;
            }
        } catch (error) {
            console.error("Error loading trajectory:", error);
            showStatus("Error loading trajectory");
            return false;
        }
    }

    // Creating empty json file function
    function createEmptyjsonFile(filePath) {
        console.log("Creating empty json file:", filePath);
        if (!trajectoryPlanner) {
            showStatus("Trajectory planner not available");
            return false;
        }

        try {
            var success = trajectoryPlanner.createEmptyjsonFile(filePath);
            if (success) {
                showStatus("Empty json file created: " + filePath);
                return true;
            } else {
                showStatus("Failed to create empty json file: " + filePath);
                return false;
            }
        } catch (error) {
            console.error("Error creating empty json file:", error);
            showStatus("Error creating empty json file: " + error);
            return false;
        }
    }

    // Updated executeSaveOperation function
    function executeSaveOperation(savePath) {
        console.log("Executing save operation to:", savePath);

        if (!trajectoryPlanner) {
            showStatus("Trajectory planner not available");
            console.error("Trajectory planner not available");
            return false;
        }

        try {
            // Ensure we have a valid path
            if (!savePath || savePath.trim() === "") {
                showStatus("Invalid file path for saving");
                console.error("Invalid file path for saving");
                return false;
            }

            // Store the path for future use
            headerLayout.currentFilePath = savePath;
            console.log("Set currentFilePath to:", currentFilePath);

            // Create directory if it doesn't exist
            var dirPath = savePath.substring(0, savePath.lastIndexOf('/'));
            console.log("Directory path:", dirPath);

           // TODO: rudh
           // parsing the data from the tableModel to the JSON
           // json to file 
           // exit 
           var res = trajectoryPlanner.saveFile();
           if (res) {
             return true;
           } else {
             console.log("Failed to save file");
             return false;
           }
        } catch (error) {
            console.error("Error saving file:", error);
            showStatus("Error saving file: " + error);
            saveCompleted(false, "");
            return false;
        }
    }

    // Improved collectWaypointsFromTable function that makes sure
    // to handle both string and number formats
    // function collectWaypointsFromTable() {
    //     var waypoints = [];

    //     if (tableModel && tableModel.count > 0) {
    //         for (var i = 0; i < tableModel.count; i++) {
    //             var item = tableModel.get(i);
    //             // columnFields: ["index", "pathType", "velocity", "acceleration", "comment", "edit"]
    //             // Create waypoint object with joint and cartesian values
    //             // Convert strings to numbers for backend operations
    //             var waypoint = {
    //                 "index": i,
    //                 "pathType": item.pathType || "PTP",
    //                 "velocity": parseFloat(item.velocity || "0.5"),
    //                 "acceleration": parseFloat(item.acceleration || "0.3"),
    //                 "comment": item.comment || "Added waypoint_" + i,
    //             };
    //             waypoints.push(waypoint);
    //         }
    //     }
    //     return waypoints;
    // }

    function showStatus(message) {
        console.log("HeaderLayout status:", message);
        if (statusDialog) {
            statusDialog.message = message;
            statusDialog.open();
        } else {
            console.log("Status dialog not available");
        }
    }

    // Add function to prompt for save location and run a callback with the result
    function promptSaveAs(callback) {
        console.log("Prompting for save location with callback");
        // Store the callback for later execution
        pendingSaveCallback = callback;

        // Connect to the dialog accepted signal
        var acceptedConnection = function () {
            var filePath = saveNewFileDialog.file.toString();

            // Remove "file://" prefix
            if (filePath.startsWith("file://")) {
                filePath = filePath.substring(7);
            }

            // Ensure .json extension
            if (!filePath.toLowerCase().endsWith('.json')) {
                filePath += '.json';
            }

            // Store the path
            headerLayout.currentFilePath = filePath;
            trajectoryPlanner.setFilePath(filePath);
            console.log("Selected save path:", headerLayout.currentFilePath);

            // Execute the callback with success=true and the file path
            if (pendingSaveCallback) {
                pendingSaveCallback(true, filePath);
                pendingSaveCallback = null;
            }

            // Disconnect after handling
            saveNewFileDialog.accepted.disconnect(acceptedConnection);
        };

        // Connect to the dialog rejected signal
        var rejectedConnection = function () {
            // Execute the callback with success=false
            if (pendingSaveCallback) {
                pendingSaveCallback(false, "");
                pendingSaveCallback = null;
            }

            // Disconnect after handling
            saveFileDialog.rejected.disconnect(rejectedConnection);
        };

        // Connect the temporary handlers
        saveFileDialog.accepted.connect(acceptedConnection);
        saveFileDialog.rejected.connect(rejectedConnection);

        // Open the dialog
        saveFileDialog.open();
    }

    // Alias for promptSaveAs for compatibility
    function saveAs(callback) {
        promptSaveAs(callback);
    }
}
