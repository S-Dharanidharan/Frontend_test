// FileUtils.qml with enhanced functionality and fixed automatic file creation
import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import QtQuick.Layouts
import Qt.labs.platform as Platform

Item {
    id: fileHandlingUtils

    // Properties that can be set from parent
    property var trajectoryPlanner: null   // Reference to the trajectory planner
    property var tableModel: null          // Reference to the table model
    property var excelTable: null          // Reference to the excel table component
    property var statusDialog: null        // Reference to the status dialog
    property bool isCartesianPath: true    // Path type flag

    // Input fields for syncing with parent
    property var j1Input: null
    property var j2Input: null
    property var j3Input: null
    property var j4Input: null
    property var j5Input: null
    property var j6Input: null
    property var xInput: null
    property var yInput: null
    property var zInput: null
    property var rInput: null
    property var pInput: null
    property var yawInput: null
    property var speedSlider: null

    // Signals for file operations
    signal fileOpened(string filePath)
    signal fileCreated(string filePath)
    signal fileSaved(string filePath)

    // Public method to show File Open Dialog
    function showOpenDialog() {
        openFileDialog.open();
    }

    // Public method to show Save Dialog
    function showSaveDialog() {
        saveFileDialog.open();
    }

    // Public method to show New File Dialog
    function showNewFileDialog() {
        newFileDialog.open();
    }

    // New File Dialog
    Dialog {
        id: newFileDialog
        title: "Create New Trajectory File"
        modal: true
        standardButtons: Dialog.Save | Dialog.Cancel

        onAccepted: {
            let filename = newFileNameInput.text.trim();
            if (!filename) {
                // Generate default filename if not provided
                let timestamp = new Date().toISOString().replace(/:/g, "-").replace("T", "_").split(".")[0];
                let pathType = isCartesianPath ? "cartesian" : "auto";
                filename = "trajectory_" + pathType + "_" + timestamp + ".h5";
            } else if (!filename.toLowerCase().endsWith(".h5")) {
                // Ensure extension is present
                filename += ".h5";
            }

            createNewFileWithName(filename);
        }

        contentItem: ColumnLayout {
            anchors.fill: parent
            spacing: 10

            Text {
                text: "Enter a name for the new trajectory file:"
                Layout.fillWidth: true
            }

            TextField {
                id: newFileNameInput
                placeholderText: "trajectory_name"
                Layout.fillWidth: true
                focus: true
            }

            Text {
                text: "Path Type:"
                Layout.fillWidth: true
            }

            RadioButton {
                id: cartesianPathRadio
                text: "Cartesian Path"
                checked: isCartesianPath
                visible: true
                onCheckedChanged: if (checked)
                    isCartesianPath = true
            }

            RadioButton {
                id: autoPathRadio
                text: "Auto Path"
                checked: !isCartesianPath
                visible: true
                onCheckedChanged: if (checked)
                    isCartesianPath = false
            }
        }
    }

    // File Dialog for opening H5 files
    Platform.FileDialog {
        id: openFileDialog
        title: "Open Trajectory File"
        nameFilters: ["HDF5 Files (*.h5 *.hdf5)", "All files (*)"]
        fileMode: Platform.FileDialog.OpenFile

        onAccepted: {
            var filePath = openFileDialog.file.toString();
            // Remove "file://" prefix
            if (filePath.startsWith("file://")) {
                filePath = filePath.substring(7);
            }
            loadTrajectoryFile(filePath);
        }
    }

    // File Dialog for saving H5 files
    Platform.FileDialog {
        id: saveFileDialog
        title: "Save Trajectory File"
        nameFilters: ["HDF5 Files (*.h5 *.hdf5)", "All files (*)"]
        fileMode: Platform.FileDialog.SaveFile

        onAccepted: {
            var filePath = saveFileDialog.file.toString();
            // Remove "file://" prefix
            if (filePath.startsWith("file://")) {
                filePath = filePath.substring(7);
            }

            // Ensure file has .h5 extension
            if (!filePath.toLowerCase().endsWith(".h5") && !filePath.toLowerCase().endsWith(".hdf5")) {
                filePath += ".h5";
            }

            // Open the description dialog with this filename
            descriptionDialog.suggestedFilename = filePath.split('/').pop();
            descriptionDialog.fullPath = filePath;

            // Pre-fill description based on path type
            let pathType = isCartesianPath ? "Cartesian" : "Auto";
            descriptionInput.text = pathType + " trajectory with " + (tableModel ? tableModel.count : 0) + " waypoints";

            descriptionDialog.open();
        }
    }

    // Description Dialog for saving trajectories
    Dialog {
        id: descriptionDialog
        title: "Save Trajectory"
        modal: true
        standardButtons: Dialog.Save | Dialog.Cancel
        property string suggestedFilename: ""
        property string fullPath: ""

        onAccepted: {
            if (!trajectoryPlanner) {
                showStatus("Trajectory planner not available");
                return;
            }

            // Generate default filename if not provided
            let filename = filenameInput.text.trim();
            if (!filename) {
                let timestamp = new Date().toISOString().replace(/:/g, "-").replace("T", "_").split(".")[0];
                let pathType = isCartesianPath ? "cartesian" : "auto";
                filename = "trajectory_" + pathType + "_" + timestamp + ".h5";
            }

            // Make sure filename has .h5 extension
            if (!filename.toLowerCase().endsWith(".h5")) {
                filename += ".h5";
            }

            // Determine the full path
            let fullFilePath;
            if (descriptionDialog.fullPath) {
                // If we have a full path from saveFileDialog, use it
                fullFilePath = descriptionDialog.fullPath;
            } else {
                // Otherwise use current directory + filename
                fullFilePath = Qt.resolvedUrl("file:///" + filename).toString();
                if (fullFilePath.startsWith("file://")) {
                    fullFilePath = fullFilePath.substring(7);
                }
            }

            // Save trajectory
            var success = trajectoryPlanner.saveTrajectory(fullFilePath, descriptionInput.text, isCartesianPath);

            // Emit signal if successful
            if (success) {
                fileSaved(fullFilePath);
            }

            // Reset fullPath after saving
            descriptionDialog.fullPath = "";

            // Close the dialog
            descriptionDialog.close();
        }

        contentItem: ColumnLayout {
            anchors.fill: parent
            spacing: 10

            Text {
                text: "Enter a description for this trajectory:"
                Layout.fillWidth: true
            }

            TextField {
                id: descriptionInput
                placeholderText: "Description"
                Layout.fillWidth: true
                focus: true
            }

            Text {
                text: "Filename:"
                Layout.fillWidth: true
            }

            TextField {
                id: filenameInput
                text: descriptionDialog.suggestedFilename
                placeholderText: "trajectory_name.h5"
                Layout.fillWidth: true
            }
        }
    }

    // Create a new file with a specific name
    function createNewFileWithName(filename) {
        console.log("Creating new file:", filename);
        if (!trajectoryPlanner) {
            showStatus("Trajectory planner not available");
            return false;
        }

        try {
            // Create new HDF5 file
            let success = trajectoryPlanner.openHDF5File(filename);

            if (success) {
                // Clear table model
                if (tableModel) {
                    tableModel.clear();
                }

                // Update path planning type in trajectory planner
                if (trajectoryPlanner) {
                    trajectoryPlanner.setCartesianPathPlanning(isCartesianPath);
                }

                showStatus("Created new trajectory file: " + filename);

                // Emit the fileCreated signal
                fileCreated(filename);

                return true;
            } else {
                showStatus("Failed to create new trajectory file");
                return false;
            }
        } catch (error) {
            console.error("Error creating new file:", error);
            showStatus("Error creating new file: " + error);
            return false;
        }
    }

    // Create a new empty project - never automatically creates a file
    function createNewProject() {
        console.log("Creating new project - showing dialog");
        // Only show the dialog if explicitly requested
        showNewFileDialog();
        return true;
    }

    // Load trajectory from file
    function loadTrajectoryFile(filePath) {
        console.log("Loading trajectory file:", filePath);
        if (!trajectoryPlanner) {
            showStatus("Trajectory planner not available");
            return false;
        }

        try {
            var success = trajectoryPlanner.loadTrajectory(filePath);

            if (success) {
                var waypoints = trajectoryPlanner.loadWaypointsFromFile(filePath);
                console.log("Loaded waypoints:", waypoints.length);

                // Clear existing data and populate table
                if (tableModel) {
                    tableModel.clear();
                    for (var i = 0; i < waypoints.length; i++) {
                        tableModel.append(waypoints[i]);
                    }
                }

                // Get trajectory info and update UI
                var info = trajectoryPlanner.getTrajectoryInfo();

                // Update path selection flag
                isCartesianPath = info.isCartesian;

                // Update path planning type in trajectory planner
                trajectoryPlanner.setCartesianPathPlanning(info.isCartesian);

                // Focus on first row if available
                if (excelTable && waypoints.length > 0) {
                    excelTable.selectRow(0);
                }

                // Get filename from path for display
                var filename = filePath.split('/').pop();

                showStatus("Loaded trajectory from " + filename + " (" + waypoints.length + " waypoints, " + (info.isCartesian ? "Cartesian" : "Auto") + " path)");

                // If we have joint values, update the input fields
                if (waypoints.length > 0 && waypoints[0].j1 !== undefined && waypoints[0].x !== undefined) {
                    updateInputFields(waypoints[0]);
                }

                // Emit the fileOpened signal
                fileOpened(filePath);

                return true;
            } else {
                showStatus("Failed to load trajectory file: " + filePath);
                return false;
            }
        } catch (error) {
            console.error("Error loading trajectory:", error);
            showStatus("Error loading trajectory: " + error);
            return false;
        }
    }

    // Update input fields from waypoint data
    function updateInputFields(waypoint) {
        if (!waypoint)
            return;

        try {
            // Update joint values if inputs exist
            if (j1Input)
                j1Input.value = parseFloat(waypoint.j1 || "0");
            if (j2Input)
                j2Input.value = parseFloat(waypoint.j2 || "0");
            if (j3Input)
                j3Input.value = parseFloat(waypoint.j3 || "0");
            if (j4Input)
                j4Input.value = parseFloat(waypoint.j4 || "0");
            if (j5Input)
                j5Input.value = parseFloat(waypoint.j5 || "0");
            if (j6Input)
                j6Input.value = parseFloat(waypoint.j6 || "0");

            // Update cartesian values if inputs exist
            if (xInput)
                xInput.value = parseFloat(waypoint.x || "0");
            if (yInput)
                yInput.value = parseFloat(waypoint.y || "0");
            if (zInput)
                zInput.value = parseFloat(waypoint.z || "0");
            if (rInput)
                rInput.value = parseFloat(waypoint.roll || "0");
            if (pInput)
                pInput.value = parseFloat(waypoint.pitch || "0");
            if (yawInput)
                yawInput.value = parseFloat(waypoint.yaw || "0");

            // Update speed if available
            if (speedSlider && waypoint.speed !== undefined) {
                speedSlider.value = parseFloat(waypoint.speed || "50");
            }
        } catch (error) {
            console.error("Error updating input fields:", error);
        }
    }

    // Delete all waypoints with confirmation
    function clearAllWaypoints() {
        if (!tableModel || tableModel.count === 0) {
            return;
        }

        var confirmDialog = Qt.createQmlObject('import QtQuick.Dialogs; Dialog {
                title: "Confirm Clear";
                modal: true;
                standardButtons: Dialog.Yes | Dialog.No;
                Text { text: "Are you sure you want to clear all waypoints?" }
                onAccepted: tableModel.clear()
            }', fileHandlingUtils, "confirmDialog");
        confirmDialog.open();
    }

    // Show status message
    function showStatus(message) {
        console.log("FileUtils status:", message);
        if (statusDialog) {
            statusDialog.message = message;
            statusDialog.open();
        } else {
            console.log("Status dialog not available");
        }
    }

    // Component initialization - explicitly log we're not creating a file automatically
    Component.onCompleted: {
        console.log("FileUtils component loaded - NO automatic file creation");
    }
}
