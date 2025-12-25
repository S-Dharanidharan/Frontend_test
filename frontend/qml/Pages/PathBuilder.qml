import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Dialogs

//import EnsFileManager 1.0

Rectangle 

{
    id: pathBuilderPage

    color: "#F5F5F5"

    property var trajectoryPlanner: null

    property var statusDialog: null

    property string currentFilePath: ""

    property var fileLoaded: false

    property var folder

    property var currentFileIndex: 0

    property var fileIndex: 0

    property var index: 0

    // PathBuilder IO trigger properties

    property string selectedIO: "None"

    property bool pathBuilderIOEnabled: false

    property var ioSetupPage: null

    // I/O Configuration properties
    property var ioFileMapping: ({})  // Maps IO numbers to file paths
    property var configuredIOButtons: []  // List of configured I/O buttons
    property bool ioConfigurationMode: false  // Toggle for I/O configuration mode

    // References to main application components
    property var mainNavigationTabs: null
    property var mainMotionControlLoader: null

    // Serial handler for I/O trigger signals
    property var serialHandler: null

    // ExcelTable reference for filename display
    property var excelTable: null

    // Property to track which file is currently being configured for I/O
    property int currentFileIndexForIO: -1

    // Model to store the HDF5 files with added delay and cycle properties

    ListModel {
        id: filesModel
    }

    // SoundEffect {
    //     id: teach
    //     source: "qrc:/Teach.wav"
    // }

    // File Dialog for adding HDF5 files

    FileDialog {
        id: addFileDialog

        title: "Select H5 Trajectory File"

        nameFilters: ["HDF5 Files (*.h5 *.hdf5)", "All files (*)"]

        fileMode: FileDialog.OpenFile

        onAccepted: {

            // var filePath = addFileDialog.file.toString();

            var filePath = addFileDialog.selectedFile.toString();

            // Remove "file://" prefix

            if (filePath.startsWith("file://")) {
                filePath = filePath.substring(7);
            }

            if (!fileLoaded) {
                loadTrajectoryFile(filePath);

                fileLoaded = true;
            }

            // Add to model if not already present

            var found = false;

            for (var i = 0; i < filesModel.count; i++) 
            
            {
                if (filesModel.get(i).path === filePath) 
                
                {
                    found = true;

                    break;
                }
            }

            if (!found) {

                // Get filename from path for display

                var filename = filePath.split('/').pop();

                filesModel.append({
                    name: filename,
                    path: filePath,
                    filePath: filePath         //Full file path for I/O mapping
                    ,
                    delay: 0                  // Default delay in seconds
                    ,
                    cycles: 1                //  Default cycles (run once)
                    ,
                    io: 0                  //   Default cycles (run once)
                    ,
                    hasDelay: false        //    Flag to track if delay is set
                    ,
                    hasCycles: false       //     Flag to track if cycles > 1

                });
            }
        }
    }

    FileDialog {
        id: saveDialog
        title: "Save ENS File"
        nameFilters: ["ENS files (*.ens)", "All files (*)"]
        defaultSuffix: "ens"
        fileMode: FileDialog.SaveFile

        //currentFile: "untitled.ens"

        onAccepted: {
            var filePath = selectedFile.toString().replace("file://", "");

            if (!filePath.endsWith(".ens")) {
                filePath += ".ens";
            }

            if (ensFileManager.saveToEnsFile(filePath, getFilesArray())) {
                if (statusText) {
                    statusText.text = "Data saved to: " + filePath;
                    statusText.color = "green";
                }
                showStatus("Data saved to: " + filePath);
            } else {
                if (statusText) {
                    statusText.text = "Failed to save data";
                    statusText.color = "red";
                }
                showStatus("Failed to save data");
            }
        }
    }

    FileDialog {
        id: openEnsDialog
        title: "Open ENS File"
        nameFilters: ["ENS files (*.ens)", "All files (*)"]
        fileMode: FileDialog.OpenFile

        onAccepted: {
            var filePath = selectedFile.toString().replace("file://", "");
            var loadedFiles = ensFileManager.loadFromEnsFile(filePath);
            filesModel.clear();
            for (var i = 0; i < loadedFiles.length; ++i) {
                filesModel.append(loadedFiles[i]);
            }
        }
    }

    // Confirmation dialog

    Dialog {
        id: confirmDialog
        title: "Confirm Execution"
        modal: true
        standardButtons: Dialog.Yes | Dialog.No

        x: (parent.width - width) / 2
        y: (parent.height - height) / 2

        contentItem: Label {
            text: "Execute all " + filesModel.count + " trajectory files in sequence?"
            wrapMode: Text.WordWrap
        }

        onAccepted: {
            executePaths();
        }
    }

    // Input dialog for delay

    Dialog 
    {
        id: delayDialog

        title: "Set Delay"

        modal: true

        standardButtons: Dialog.Ok | Dialog.Cancel

        x: (parent.width - width) / 2

        y: (parent.height - height) / 2

        width: 300

        property int fileIndex: -1

        contentItem: ColumnLayout {
            spacing: 10

            Label {
                text: "Enter delay in seconds:"
                Layout.fillWidth: true
            }

            SpinBox {
                id: delaySpinBox
                from: 0
                to: 60
                value: fileIndex >= 0 && filesModel.get(fileIndex) ? (filesModel.get(fileIndex).delay || 0) : 0
                editable: true
                Layout.fillWidth: true
            }
        }

        onAccepted: {
            if (fileIndex >= 0 && fileIndex < filesModel.count) {
                filesModel.setProperty(fileIndex, "delay", delaySpinBox.value);
                filesModel.setProperty(fileIndex, "hasDelay", delaySpinBox.value > 0 ? true : false);
            }
        }
    }

    // Input dialog for cycles

    Dialog {
        id: cyclesDialog

        title: "Set Cycles"

        modal: true

        standardButtons: Dialog.Ok | Dialog.Cancel

        x: (parent.width - width) / 2
        y: (parent.height - height) / 2
        width: 300

        property int fileIndex: -1

        contentItem: ColumnLayout {
            spacing: 10

            Label {
                text: " Enter number of cycles: "
                Layout.fillWidth: true
            }

            SpinBox {
                id: cyclesSpinBox
                from: 1
                to: 500
                value: fileIndex >= 0 && filesModel.get(fileIndex) ? (filesModel.get(fileIndex).cycles || 1) : 1
                editable: true
                Layout.fillWidth: true
            }
        }

        onAccepted: 
        
        {
            if (fileIndex >= 0 && fileIndex < filesModel.count) 
            
            {
                filesModel.setProperty(fileIndex, "cycles", cyclesSpinBox.value);

                filesModel.setProperty(fileIndex, "hasCycles", cyclesSpinBox.value > 1);
            }
        }
    }

    // Context menu for files

    Menu 
    
    {
        id: fileContextMenu

        property int targetIndex: -1

        MenuItem {

            text: "Set Delay"

            onTriggered: {
                if (fileContextMenu.targetIndex >= 0) {
                    delayDialog.fileIndex = fileContextMenu.targetIndex;

                    delayDialog.open();
                }
            }
        }

        MenuItem {

            text: "Set Cycles"

            onTriggered: {
                if (fileContextMenu.targetIndex >= 0) {
                    cyclesDialog.fileIndex = fileContextMenu.targetIndex;

                    cyclesDialog.open();
                }
            }
        }

        MenuItem {

            text: "Set I/O"

            onTriggered: {
                if (fileContextMenu.targetIndex >= 0) {
                    currentFileIndexForIO = fileContextMenu.targetIndex;

                    ioPopup.open();
                }
            }
        }

        MenuItem {
            text: "Remove"

            onTriggered: {
                if (fileContextMenu.targetIndex >= 0) {
                    // Clean up I/O mapping before removing the file
                    var fileInfo = filesModel.get(fileContextMenu.targetIndex);

                    if (fileInfo && fileInfo.io && fileInfo.io > 0) {
                        delete ioFileMapping[fileInfo.io];
                        console.log("Cleaned up I/O mapping for IO" + fileInfo.io + " when removing file: " + fileInfo.name);
                    }

                    filesModel.remove(fileContextMenu.targetIndex);
                }
            }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 15

        // Title

        Label {
            text: "Path Builder"
            font.pixelSize: 24
            font.bold: true
            color: "#424242"
            Layout.fillWidth: true
        }

        // Buttons row

        RowLayout 
        
        {

            Layout.fillWidth: true
            spacing: 10

            Button {
                text: "Add H5 File"
                icon.name: "add"
                Layout.preferredHeight: 36

                background: Rectangle {
                    color: parent.pressed ? "#c41439" : "#E31837"
                    radius: 4
                }

                contentItem: Text {
                    text: parent.text
                    font: parent.font
                    color: "white"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                onClicked: {
                    addFileDialog.open();

                    //teach.play()
                }

                ToolTip.text: "Add an H5 trajectory file to the sequence"
                ToolTip.visible: hovered
                ToolTip.delay: 500
            }

            Button {

                text: "Run All"
                icon.name: "play"
                Layout.preferredHeight: 36
                enabled: filesModel.count > 0

                background: Rectangle {
                    color: parent.enabled ? (parent.pressed ? "#006E00" : "#009900") : "#CCCCCC"
                    radius: 4
                }

                contentItem: Text {
                    text: parent.text
                    font: parent.font
                    color: "white"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                onClicked: {
                    if (filesModel.count > 0) {
                        confirmDialog.open();
                    }
                }

                ToolTip.text: "Execute all trajectory files in sequence"

                ToolTip.visible: hovered

                ToolTip.delay: 500
            }

            Button {
                text: "Clear All"
                icon.name: "clear"
                Layout.preferredHeight: 36
                enabled: filesModel.count > 0

                background: Rectangle {
                    color: parent.enabled ? (parent.pressed ? "#AA3300" : "#CC4400") : "#CCCCCC"
                    radius: 4
                }

                contentItem: Text {

                    text: parent.text
                    font: parent.font
                    color: "white"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                onClicked: {
                    if (filesModel.count > 0) {
                        // Clean up all I/O mappings before clearing files
                        ioFileMapping = {};
                        console.log("Cleaned up all I/O mappings when clearing all files");
                        filesModel.clear();
                    }
                }

                ToolTip.text: "Remove all files from sequence"
                ToolTip.visible: hovered
                ToolTip.delay: 500
            }

            Button {

                text: "Store"
                icon.name: "store"
                Layout.preferredHeight: 36
                enabled: filesModel.count > 0

                background: Rectangle {
                    color: parent.enabled ? (parent.pressed ? "#AA3300" : "#CC4400") : "#CCCCCC"
                    radius: 4
                }

                contentItem: Text {

                    text: parent.text
                    font: parent.font
                    color: "white"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                onClicked: {
                    enabled: filesModel.count > 0;

                    if (ensFileManager.currentEnsFile) {
                        // Save to existing file

                        if (ensFileManager.saveToEnsFile(ensFileManager.currentEnsFile, getFilesArray())) {
                            if (statusText) {
                                statusText.text = "Data saved successfully!";
                                statusText.color = "green";
                            }
                            showStatus("Data saved successfully!");
                        } else {
                            if (statusText) {
                                statusText.text = "Failed to save data";
                                statusText.color = "red";
                            }
                            showStatus("Failed to save data");
                        }
                    } else {
                        // Open save dialog
                        saveDialog.open();
                    }
                }

                //ToolTip.text: "Remove all files from sequence"

                ToolTip.visible: hovered
                ToolTip.delay: 500
            }

            // Button {
            //     text: "Open File"
            //     icon.name: "open"
            //     Layout.preferredHeight: 36

            //     background: Rectangle {
            //         color: parent.pressed ? "#5a6c7d" : "#6c7b89"
            //         radius: 4
            //     }

            //     contentItem: Text {
            //         text: parent.text
            //         font: parent.font
            //         color: "white"
            //         horizontalAlignment: Text.AlignHCenter
            //         verticalAlignment: Text.AlignVCenter
            //     }

            //     onClicked: {
            //         addFileDialog.open();
            //     }

            //     ToolTip.text: "Open additional H5 trajectory files"
            //     ToolTip.visible: hovered
            //     ToolTip.delay: 500
            // }

            Button {

                text: "Open File"

                icon.name: "folder-open"
                Layout.preferredHeight: 36

                background: Rectangle {
                    color: parent.pressed ? "#5a6c7d" : "#6c7b89"
                    radius: 4
                }

                contentItem: Text {
                    text: parent.text
                    font: parent.font
                    color: "white"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                onClicked: {
                    openEnsDialog.open();
                }

                ToolTip.text: "Open stored ENS files"
                ToolTip.visible: hovered
                ToolTip.delay: 500
            }

            // Button

            // {
            //     text: "Set I/0"

            //     icon.name: "I/O Setup"

            //     Layout.preferredHeight: 36

            //     //enabled: filesModel.count > 0

            //     background: Rectangle

            //     {
            //         color: parent.enabled ? (parent.pressed ? "#AA3300" : "#CC4400") : "#CCCCCC"
            //         radius: 4
            //     }

            //     contentItem: Text

            //     {

            //         text: parent.text
            //         font: parent.font
            //         color: "white"
            //         horizontalAlignment: Text.AlignHCenter
            //         verticalAlignment: Text.AlignVCenter

            //     }

            //     onClicked:

            //     {

            //     }

            //     ToolTip.text: "I/0 Setup"
            //     ToolTip.visible: hovered
            //     ToolTip.delay: 500

            // }

            Button {
                id: ioButton
                text: {
                    var assignedCount = 0;
                    var totalFiles = filesModel.count;
                    for (var i = 0; i < totalFiles; i++) {
                        if (filesModel.get(i).io && filesModel.get(i).io > 0) {
                            assignedCount++;
                        }
                    }
                    return "I/O Status: " + assignedCount + "/" + totalFiles + " assigned";
                }
                width: 150
                height: 36

                background: Rectangle {
                    color: parent.enabled ? (parent.pressed ? "#AA3300" : "#CC4400") : "#CCCCCC"
                    radius: 4
                }

                contentItem: Row {

                    spacing: 30
                    anchors.centerIn: parent

                    Text {
                        text: ioButton.text
                        font: ioButton.font
                        color: "white"
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    // Down arrow indicator

                    Text {
                        text: "▼"
                        color: "white"
                        font.pixelSize: 10
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                onClicked: {
                    // Show a summary dialog or just open the I/O configuration

                    ioConfigurationDialog.open();
                }

                ToolTip.text: "Click to configure available I/O buttons. Right-click files to assign I/O."
                ToolTip.visible: hovered
                ToolTip.delay: 500
            }

            Button {
                id: ioConfigButton
                text: "Configure I/O"
                width: 100
                height: 36

                background: Rectangle {
                    color: parent.enabled ? (parent.pressed ? "#005599" : "#0066CC") : "#CCCCCC"
                    radius: 4
                }

                contentItem: Text {
                    text: ioConfigButton.text
                    font: ioConfigButton.font
                    color: "white"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                onClicked: {
                    ioConfigurationDialog.open();
                }

                ToolTip.text: "Configure which I/O buttons are available for file triggering"
                ToolTip.visible: hovered
                ToolTip.delay: 500
            }
        }

        // Status display area
        Rectangle 
        
        {
            Layout.fillWidth: true
            Layout.preferredHeight: 30
            color: "#EEEEEE"
            border.color: "#CCCCCC"
            radius: 4

            Text {
                id: statusText
                anchors.left: parent.left
                anchors.leftMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                text: "Ready"
                color: "black"
                font.pixelSize: 12
            }
        }

        // Files list

        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: "white"
            border.color: "#DDDDDD"
            radius: 4

            ListView {
                id: filesList
                anchors.fill: parent
                anchors.margins: 5
                clip: true
                model: filesModel

                delegate: Rectangle {

                    width: filesList.width
                    height: 60  // Increased height to fit extra info
                    color: index % 2 === 0 ? "#F8F8F8" : "white"

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 5
                        spacing: 10

                        Rectangle {
                            Layout.preferredWidth: 40
                            Layout.preferredHeight: 40
                            Layout.alignment: Qt.AlignVCenter
                            color: "#E31837"
                            radius: 4

                            Text {
                                anchors.centerIn: parent
                                text: (index + 1)
                                color: "white"
                                font.bold: true
                                font.pixelSize: 20
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            spacing: 2

                            Text {
                                text: name
                                font.pixelSize: 16
                                elide: Text.ElideMiddle
                                Layout.fillWidth: true
                            }

                            Text {
                                text: path
                                font.pixelSize: 12
                                color: "#666666"
                                elide: Text.ElideMiddle
                                Layout.fillWidth: true
                            }

                            // Display delay, cycles, and I/O info in a single row
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 15

                                // Delay info
                                Text {
                                    text: hasDelay ? ("Delay: " + delay + "s") : ""
                                    visible: hasDelay
                                    font.pixelSize: 12
                                    font.italic: true
                                    color: "#0066CC"
                                    Layout.fillWidth: false
                                }

                                // Cycles info
                                Text {
                                    text: hasCycles ? ("Cycles: " + cycles) : ""
                                    visible: hasCycles
                                    font.pixelSize: 12
                                    font.italic: true
                                    color: "#0066CC"
                                    Layout.fillWidth: false
                                }

                                // I/O assignment info

                                Text {

                                    text: io && io > 0 ? ("I/O: IO" + io) : "I/O: Not assigned"
                                    font.pixelSize: 12
                                    font.italic: true
                                    color: io && io > 0 ? "#009900" : "#999999"
                                    Layout.fillWidth: false
                                }
                            }
                        }

                        Button {
                            Layout.preferredWidth: 36
                            Layout.preferredHeight: 36
                            Layout.alignment: Qt.AlignVCenter

                            background: Rectangle {
                                color: "transparent"
                                radius: 18
                            }

                            contentItem: Text {
                                text: "✖"
                                color: "#CC4400"
                                font.pixelSize: 16
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }

                            onClicked: {

                                // filesModel.remove(index)

                                if (fileContextMenu.targetIndex >= 0) {
                                    // Clean up I/O mapping before removing the file

                                    var fileInfo = filesModel.get(fileContextMenu.targetIndex);

                                    if (fileInfo && fileInfo.io && fileInfo.io > 0) {
                                        delete ioFileMapping[fileInfo.io];
                                        console.log("Cleaned up I/O mapping for IO" + fileInfo.io + " when removing file: " + fileInfo.name);
                                    }

                                    filesModel.remove(fileContextMenu.targetIndex);
                                }
                            }

                            ToolTip.text: "Remove file from sequence"
                            ToolTip.visible: hovered
                            ToolTip.delay: 500
                        }
                    }

                    // Mouse area for right-click context menu

                    MouseArea {

                        anchors.fill: parent

                        acceptedButtons: Qt.LeftButton | Qt.RightButton

                        onClicked: {
                            if (mouse.button === Qt.RightButton) {
                                fileContextMenu.targetIndex = index;

                                fileContextMenu.popup();
                            }
                        }
                    }
                }

                ScrollBar.vertical: ScrollBar {}

                // Empty state message

                Rectangle {
                    anchors.fill: parent
                    visible: filesModel.count === 0
                    color: "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "No trajectory files added yet.\nClick 'Add File' to begin."
                        color: "#999999"
                        font.pixelSize: 16
                        horizontalAlignment: Text.AlignHCenter
                    }
                }
            }
        }
    }
    // I/O Configuration Dialog
    Dialog 
    
    {
        id: ioConfigurationDialog

        title: "Configure I/O Buttons"

        width: 400

        height: 300

        modal: true

        Column {

            anchors.fill: parent

            spacing: 10

            Text {

                text: "Configure which I/O buttons will be available:"

                font.bold: true
            }

            ScrollView 
            
            {

                width: parent.width

                height: 200

                Column 
                
                {

                    width: parent.width

                    spacing: 5

                    Repeater 
                    
                    {

                        model: 10

                        delegate: CheckBox 
                        
                        {

                            text: "IO" + (index + 1)

                            checked: configuredIOButtons.indexOf(index + 1) !== -1

                            onCheckedChanged: {
                                var ioNumber = index + 1;

                                var currentIndex = configuredIOButtons.indexOf(ioNumber);

                                if (checked && currentIndex === -1) {
                                    configuredIOButtons.push(ioNumber);
                                } else if (!checked && currentIndex !== -1) {
                                    configuredIOButtons.splice(currentIndex, 1);
                                }

                                configuredIOButtons = configuredIOButtons; // Trigger update

                            }
                        }
                    }
                }
            }

            Row {

                spacing: 10

                anchors.horizontalCenter: parent.horizontalCenter

                Button {

                    text: "OK"

                    onClicked: ioConfigurationDialog.close()
                }

                Button 
                
                {

                    text: "Clear All"

                    onClicked: 
                    
                    {
                        configuredIOButtons = [];

                        ioFileMapping = {};
                    }
                }
            }
        }
    }

    Popup {
        id: ioPopup
        x: 200
        y: 200
        width: 300
        height: contentColumn.height + 60

        modal: false
        focus: true
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

        onClosed: {
            // Reset the current file index for I/O configuration
            currentFileIndexForIO = -1;
        }

        background: Rectangle {
            color: "#2D2D2D"
            border.color: "#555555"
            border.width: 1
            radius: 4

            // Drop shadow effect

            Rectangle {
                anchors.fill: parent
                anchors.margins: -2
                color: "transparent"
                border.color: "#00000040"
                border.width: 2
                radius: 6
                z: -1
            }
        }

        Column {
            id: contentColumn
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 10
            spacing: 2

            // Header text

            Text {
                text: {
                    if (currentFileIndexForIO >= 0 && currentFileIndexForIO < filesModel.count) {
                        var fileName = filesModel.get(currentFileIndexForIO).name;

                        return "Select IO for file: " + fileName;
                    }

                    return "Select IO for PathBuilder Trigger";
                }

                color: "white"
                font.pixelSize: 12
                font.bold: true
                anchors.horizontalCenter: parent.horizontalCenter
            }

            // Status text

            Text {
                text: {
                    if (currentFileIndexForIO >= 0 && currentFileIndexForIO < filesModel.count) {
                        var fileInfo = filesModel.get(currentFileIndexForIO);
                        if (fileInfo.io && fileInfo.io > 0) {
                            return "✓ Current: IO" + fileInfo.io;
                        } else {
                            return "⚠ No IO assigned";
                        }
                    }
                    return pathBuilderIOEnabled ? "✓ Trigger Active on " + selectedIO : "⚠ Trigger Disabled";
                }

                color: {
                    if (currentFileIndexForIO >= 0 && currentFileIndexForIO < filesModel.count) {
                        var fileInfo = filesModel.get(currentFileIndexForIO);

                        return (fileInfo.io && fileInfo.io > 0) ? "#4CAF50" : "#FF9800";
                    }

                    return pathBuilderIOEnabled ? "#4CAF50" : "#FF9800";
                }

                font.pixelSize: 10
                anchors.horizontalCenter: parent.horizontalCenter
                topPadding: 5
                bottomPadding: 5
            }

            // Separator
            Rectangle {
                width: parent.width
                height: 1
                color: "#555555"
            }

            Repeater {

                model: {
                    var availableIOs = ["None"];

                    for (var i = 0; i < configuredIOButtons.length; i++) {
                        availableIOs.push("IO" + configuredIOButtons[i]);
                    }

                    return availableIOs;
                }

                delegate: Rectangle {

                    width: parent.width
                    height: 30
                    color: ioMouseArea.containsMouse ? "#444444" : "transparent"
                    radius: 2

                    // Selection indicator

                    Rectangle {
                        width: 3
                        height: parent.height
                        color: "#CC4400"
                        visible: {
                            if (currentFileIndexForIO >= 0 && currentFileIndexForIO < filesModel.count) {
                                var fileInfo = filesModel.get(currentFileIndexForIO);
                                return modelData === (fileInfo.io && fileInfo.io > 0 ? "IO" + fileInfo.io : "None");
                            }

                            return modelData === selectedIO;
                        }

                        anchors.left: parent.left
                    }

                    Row {
                        anchors.left: parent.left
                        anchors.leftMargin: 15
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 8

                        Text {
                            text: modelData
                            color: {
                                if (currentFileIndexForIO >= 0 && currentFileIndexForIO < filesModel.count) {
                                    var fileInfo = filesModel.get(currentFileIndexForIO);
                                    return modelData === (fileInfo.io && fileInfo.io > 0 ? "IO" + fileInfo.io : "None") ? "#CC4400" : "white";
                                }
                                return modelData === selectedIO ? "#CC4400" : "white";
                            }
                            font.pixelSize: 12
                            font.bold: {
                                if (currentFileIndexForIO >= 0 && currentFileIndexForIO < filesModel.count) {
                                    var fileInfo = filesModel.get(currentFileIndexForIO);
                                    return modelData === (fileInfo.io && fileInfo.io > 0 ? "IO" + fileInfo.io : "None");
                                }
                                return modelData === selectedIO;
                            }
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        // Show trigger ready status for configured IOs
                        Text {

                            text: {
                                if (modelData === "None")
                                    return "";

                                if (ioSetupPage && typeof ioSetupPage.ioConfigurations !== "undefined") {
                                    var ioIndex = parseInt(modelData.substring(2)) - 1;

                                    var configs = ioSetupPage.ioConfigurations;

                                    if (configs[ioIndex] && configs[ioIndex].enabled && configs[ioIndex].mode === "Input") {
                                        return "(Ready)";
                                    } else if (configs[ioIndex] && configs[ioIndex].enabled) {
                                        return "(Not Input)";
                                    } else {
                                        return "(Not Configured)";
                                    }
                                }
                                return "(Unknown)";
                            }

                            color: {
                                if (modelData === "None")
                                    return "transparent";

                                if (ioSetupPage && typeof ioSetupPage.ioConfigurations !== "undefined") {
                                    var ioIndex = parseInt(modelData.substring(2)) - 1;
                                    var configs = ioSetupPage.ioConfigurations;
                                    if (configs[ioIndex] && configs[ioIndex].enabled && configs[ioIndex].mode === "Input") {
                                        return "#4CAF50";
                                    } else {
                                        return "#FF9800";
                                    }
                                }

                                return "#666666";
                            }

                            font.pixelSize: 9
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    // Checkmark for selected item

                    Text {
                        text: "✓"
                        color: "#CC4400"
                        font.pixelSize: 12
                        visible: {
                            if (currentFileIndexForIO >= 0 && currentFileIndexForIO < filesModel.count) {
                                var fileInfo = filesModel.get(currentFileIndexForIO);
                                return modelData === (fileInfo.io && fileInfo.io > 0 ? "IO" + fileInfo.io : "None");
                            }
                            return modelData === selectedIO;
                        }
                        anchors.right: parent.right
                        anchors.rightMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    MouseArea {
                        id: ioMouseArea
                        anchors.fill: parent
                        hoverEnabled: true

                        onClicked: {

                            // Handle I/O assignment for the current file
                            if (currentFileIndexForIO >= 0 && currentFileIndexForIO < filesModel.count) {
                                var fileInfo = filesModel.get(currentFileIndexForIO);

                                // Remove previous I/O mapping for this file
                                if (fileInfo.io && fileInfo.io > 0 && ioFileMapping[fileInfo.io]) {
                                    delete ioFileMapping[fileInfo.io];
                                }

                                // Assign new I/O to the file
                                if (modelData !== "None") {
                                    var ioNumber = parseInt(modelData.substring(2));

                                    ioFileMapping[ioNumber] = fileInfo.filePath;

                                    filesModel.setProperty(currentFileIndexForIO, "io", ioNumber);

                                    console.log("Mapped IO" + ioNumber + " to file: " + fileInfo.filePath);
                                } else {
                                    filesModel.setProperty(currentFileIndexForIO, "io", 0);

                                    console.log("Removed I/O assignment from file: " + fileInfo.filePath);
                                }
                            } else

                            // Legacy PathBuilder IO handling (for backward compatibility)
                            {
                                selectedIO = modelData;

                                console.log("Selected IO for PathBuilder:", selectedIO);

                                // Enable/disable PathBuilder IO monitoring

                                pathBuilderIOEnabled = (selectedIO !== "None");

                                // Notify IO Setup page about the selection

                                if (ioSetupPage && typeof ioSetupPage.setPathBuilderIO === "function") {
                                    var ioNumber = selectedIO === "None" ? -1 : parseInt(selectedIO.substring(2));
                                    ioSetupPage.setPathBuilderIO(ioNumber, pathBuilderIOEnabled, pathBuilderPage);
                                }
                            }

                            ioPopup.close();
                        }
                    }
                }
            }
        }

        // Separator before buttons

        Rectangle {
            width: parent.width - 20
            height: 1
            color: "#555555"
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 35
        }

        // Help text

        Text {
            text: "Note: Selected IO must be configured as Input in IO Setup"
            color: "#AAAAAA"
            font.pixelSize: 8
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 40
            wrapMode: Text.WordWrap
            width: parent.width - 20
            horizontalAlignment: Text.AlignHCenter
        }

        Button {

            text: "Cancel"
            width: parent.width - 20
            height: 25
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 5

            background: Rectangle {
                color: parent.pressed ? "#555555" : "#444444"
                radius: 2
            }

            contentItem: Text {
                text: parent.text
                color: "white"
                font.pixelSize: 10
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }

            onClicked: ioPopup.close()
        }
    }

    // Listen for serial data

    Connections {
        target: serialHandler

        function onDataReceived(data) {

            // Handle INPUT_STATE messages for individual file I/O triggering
            if (data.startsWith("INPUT_STATE")) {
                console.log("PathBuilder: Received INPUT_STATE data:", data);
                var parts = data.split(" ");
                if (parts.length >= 3) {
                    var ioName = parts[1];
                    var state = parseInt(parts[2]);
                    var ioNumber = parseInt(ioName.substring(2));

                    console.log("PathBuilder: Parsed IO data - IO:", ioName, "State:", state, "IO Number:", ioNumber);
                    console.log("PathBuilder: Current I/O mappings:", JSON.stringify(ioFileMapping));

                    // Check if this IO has a file mapped and it went LOW (trigger condition)
                    if (state === 0 && ioFileMapping[ioNumber]) {
                        console.log("PathBuilder: File I/O trigger detected on " + ioName + " (HIGH to LOW)");

                        // Trigger file-specific action
                        triggerFileExecution(ioFileMapping[ioNumber]);
                        console.log("PathBuilder: File execution triggered via IO " + ioName + " for file: " + ioFileMapping[ioNumber]);
                    } else {
                        console.log("PathBuilder: No file mapped for IO" + ioNumber + " or state is not LOW (state=" + state + ")");
                    }
                }
            }

            // Handle INPUT_STATE messages for PathBuilder IO triggering (legacy support)
            if (pathBuilderIOEnabled && selectedIO !== "None" && data.startsWith("INPUT_STATE")) {
                var parts = data.split(" ");
                if (parts.length >= 3) {
                    var ioName = parts[1];
                    var state = parseInt(parts[2]);

                    // Check if this is our selected IO and it went LOW (trigger condition)
                    if (ioName === selectedIO && state === 0) {
                        console.log("PathBuilder IO trigger detected on " + ioName + " (HIGH to LOW)");

                        // Trigger PathBuilder activation
                        handleActivationSignal();
                        console.log("PathBuilder activation triggered via IO " + ioName);
                    }
                }
            }
        }

        function onActivationReceived() {
            // IMPORTANT: Unconditionally call handleActivationSignal when activation signal is received

            console.log("Activation signal received - calling handler directly");

            handleActivationSignal();
        }

        function onClearReceived() {
            console.log("Clear signal received - calling handler directly");
        }

        function onStopReceived() {
            console.log("Stop signal received  - calling handler directly");
        }

        function onE_StopReceived() {
            console.log("E-Stop signal received!");
        }
    }

    Connections {
        target: typeof ensFileManager !== "undefined" ? ensFileManager : null
        enabled: typeof ensFileManager !== "undefined" && ensFileManager !== null

        onErrorOccurred: function (error) {
            if (statusText) {
                statusText.text = "Error: " + error;
                statusText.color = "red";
            }
            showStatus("Error: " + error);
        }

        onFileSaved: function (filePath) {
            if (statusText) {
                statusText.text = "File saved: " + filePath;
                statusText.color = "green";
            }
            showStatus("File saved: " + filePath);
        }

        onFileLoaded: function (filePath) {
            if (statusText) {
                statusText.text = "File loaded: " + filePath;
                statusText.color = "green";
            }
            showStatus("File loaded: " + filePath);
        }

        onHasUnsavedChangesChanged: {
            if (ensFileManager.hasUnsavedChanges) {
                window.title = "ENS File Manager - *" + (ensFileManager.currentEnsFile || "Untitled");
            } else {
                window.title = "ENS File Manager - " + (ensFileManager.currentEnsFile || "Untitled");
            }
        }
    }

    // Function to set IO Setup page reference

    function setIOSetupPage(ioSetupRef) {
        ioSetupPage = ioSetupRef;
        console.log("PathBuilder: IO Setup page reference set");
    }

    // Function to set main application component references
    function setMainComponentReferences(navigationTabsRef, motionControlLoaderRef) {
        mainNavigationTabs = navigationTabsRef;
        mainMotionControlLoader = motionControlLoaderRef;
        console.log("PathBuilder: Main component references set");
    }

    // Function to set serial handler reference
    function setSerialHandler(serialHandlerRef) {
        serialHandler = serialHandlerRef;
        console.log("PathBuilder: Serial handler reference set");
    }

    //connections to trajectoryPlanner

    Connections {

        target: trajectoryPlanner

        function onpathPlanningCompleted(success, isCartesian) {
            executeTheNextFile();
        }
    }

    // Function to execute all trajectory files in sequence with delay and cycle support

    function executePaths() {
        if (!trajectoryPlanner) {
            showStatus("Trajectory planner not available");

            return;
        }

        if (filesModel.count === 0) {
            showStatus("No trajectory files to execute");

            return;
        }

        showStatus("Starting sequential execution of trajectory files");

        // Create the execution state object to track progress

        var executionState = {
            currentFileIndex: 0,
            cyclesCompleted: 0,
            totalFiles: filesModel.count,
            currentFilePath: ""
        };

    // Start with the first file

    // executeNextFile(executionState);

    //  executeTheNextFile(executionState);

    }

    function executeTheNextFile() {
        if (currentFileIndex >= filesModel.count - 2) {
            showStatus("Completed execution of all trajectory files");

            return;
        }

        console.log("currentFileIndex : ", currentFileIndex);

        if (fileIndex == 0) {
            index = currentFileIndex;
        } else {
            index = currentFileIndex + 1;
        }

        var fileInfo = filesModel.get(index);

        var indexValue = index;

        indexValue++;

        var fileIndexInfo = filesModel.get(indexValue);

        var filePath = fileIndexInfo.path;

        currentFileIndex = index;

        console.log("Loading file " + (currentFileIndex + 1) + "/" + filesModel.count + ": " + fileInfo.name);

        if (fileInfo.hasDelay && fileInfo.delay > 0) {
            showStatus("Waiting delay of " + fileInfo.delay + " seconds before loading next file...");

            executeNextFileTimer.targetFilePath = filePath;

            executeWithDelay(fileInfo.delay * 1000);
        } else {
            loadTrajectoryFile(filePath);
        }

        fileIndex++;
    }

    // function getFilesArray()

    // {
    //     var arr = [];

    //     for (var i = 0; i < filesModel.count; ++i)

    //     {
    //         arr.push(filesModel.get(i));
    //     }

    //     console.log("Exported files array:", JSON.stringify(arr));

    //     return arr;
    // }

    function getFilesArray() {
        var arr = [];

        for (var i = 0; i < filesModel.count; ++i) {
            arr.push(JSON.parse(JSON.stringify(filesModel.get(i))));
        }

        return arr;
    }

    function executeNextFile(state) {

        //   var cleanWaypoints = [];

        //     for (var i = 0; i < waypoints.length; i++)

        //     {

        //         cleanWaypoints.push({
        //             "index": i,
        //             "j1": userJoints[i][0],
        //             "j2": userJoints[i][1],
        //             "j3": userJoints[i][2],
        //             "j4": userJoints[i][3],
        //             "j5": userJoints[i][4],
        //             "j6": userJoints[i][5],
        //             "x": userCartesian[i][0],
        //             "y": userCartesian[i][1],
        //             "z": userCartesian[i][2],
        //             "roll": userCartesian[i][3],
        //             "pitch": userCartesian[i][4],
        //             "yaw": userCartesian[i][5],
        //             "speed": waypoints[i].speed,
        //             "isCartesian": waypoints[i].isCartesian,
        //             "pathType": waypoints[i].pathType
        //         });
        //     }

        // if (cleanWaypoints.length > 0)

        // {
        //     if(cleanWaypoints[0].isCartesian)

        //     {
        //         // planandsendcartesianpath

        //         var success = trajectoryPlanner.planAndSendCartesianPath(cleanWaypoints, 70);
        //     }

        //     else

        //     {
        //         // planandsendautopath

        //        var success = trajectoryPlanner.planAndSendAutoPath(cleanWaypoints, 70);
        //     }
        //
        //}

        // Check if we're done with all files

        if (state.currentFileIndex >= filesModel.count) {
            showStatus("Completed execution of all trajectory files");

            return;
        }

        var fileInfo = filesModel.get(state.currentFileIndex);

        var filePath = fileInfo.path;

        loadTrajectoryFile(filePath);

        var currentCycle = state.cyclesCompleted + 1;

        var totalCycles = fileInfo.cycles;

        // Store current file path in the state

        state.currentFilePath = filePath;

        // Display cycle info if file has multiple cycles

        var cycleText = fileInfo.hasCycles ? " (Cycle " + currentCycle + "/" + totalCycles + ")" : "";

        // Status message with file and cycle info

        showStatus("Loading file " + (state.currentFileIndex + 1) + "/" + state.totalFiles + cycleText + ": " + fileInfo.name);

        // IMPORTANT: Load the trajectory from file - this is the key function

        var success = trajectoryPlanner.loadTrajectory(filePath);

        var waypoints = trajectoryPlanner.getTableValuesFromH5(filePath);

        var pathType = trajectoryPlanner.getTrajectoryInfo(filePath);

        var isCartesian = pathType.isCartesian ? true : false;

        // if (waypoints[0].hasOwnProperty("isCartesian"))

        // {
        //    var isCartesian = waypoints[0].isCartesian ? true : false ;
        // }

        if (success) {

            // Status update before execution

            showStatus("Executing trajectory " + (state.currentFileIndex + 1) + "/" + state.totalFiles + cycleText + ": " + fileInfo.name);

            // IMPORTANT: Execute the trajectory - this is the key function

            //  var executionSuccess = trajectoryPlanner.executeTrajectory();

            // var executionSuccess = trajectoryPlanner.planAutopath(waypoints,isCartesian);

            if (executionSuccess) {
                showStatus("Completed trajectory " + (state.currentFileIndex + 1) + "/" + state.totalFiles + cycleText);

                // Process completion according to cycles and delay settings

                //  processCycleCompletion(state, fileInfo);

            } else {
                showStatus("Failed to execute trajectory " + (state.currentFileIndex + 1) + "/" + state.totalFiles + cycleText);

                // Even if execution fails, move to next file/cycle as appropriate

                processCycleCompletion(state, fileInfo);
            }
        } else {
            showStatus("Failed to load trajectory file " + (state.currentFileIndex + 1) + "/" + state.totalFiles);

            // Move to next file despite failure

            state.currentFileIndex++;

            state.cyclesCompleted = 0;

            executeWithDelay(state, 1000);   // Wait a bit after error

        }
    }

    // Helper function to process cycle completion and determine next steps

    function processCycleCompletion(state, fileInfo) {
        var totalCycles = fileInfo.cycles;

        // Check if we need to repeat this file (cycles) or move to the next

        if (fileInfo.hasCycles && state.cyclesCompleted < totalCycles - 1) {

            // Increment cycle count and repeat the same file

            state.cyclesCompleted++;

            // Apply delay if present

            if (fileInfo.hasDelay && fileInfo.delay > 0) {
                showStatus("Waiting delay of " + fileInfo.delay + " seconds before next cycle...");

                executeWithDelay(state, fileInfo.delay * 1000);
            } else {

                // Small delay between cycles even if no explicit delay set

                executeWithDelay(state, 500);
            }
        } else {
            // Move to next file

            state.currentFileIndex++;

            state.cyclesCompleted = 0;

            // Apply delay if present on the completed file

            if (fileInfo.hasDelay && fileInfo.delay > 0) {
                showStatus("Waiting delay of " + fileInfo.delay + " seconds before next file...");

                executeWithDelay(state, fileInfo.delay * 1000);
            } else {

                // Small delay between files even if no explicit delay set

                executeWithDelay(state, 500);
            }
        }
    }

    function loadTrajectoryFile(filePath) {
        console.log("Loading trajectory file:", filePath);

        if (!trajectoryPlanner) {
            showStatus("Trajectory planner not available");
            return false;
        }

        try {
            // Load the trajectory

            var success = trajectoryPlanner.loadTrajectory(filePath);

            if (success) {
                console.log("Trajectory loaded successfully");

                // Store the current file path

                currentFilePath = filePath;

                // Get table values from the HDF5 file

                var tableValues = trajectoryPlanner.getTableValuesFromH5(filePath);

                console.log("Loaded table values:", tableValues.length);

                // Clear existing data and populate table

                if (tableModel) {
                    tableModel.clear();

                    for (var i = 0; i < tableValues.length; i++) {
                        var entry = tableValues[i];

                        // Ensure it has all required properties

                        if (!entry.hasOwnProperty("no")) {
                            entry.no = i + 1;
                        }

                        // Add separator fields if not present

                        if (!entry.hasOwnProperty("separator1")) {
                            entry.separator1 = "";
                        }

                        if (!entry.hasOwnProperty("separator2")) {
                            entry.separator2 = "";
                        }

                        // Set pathType field based on isCartesian

                        if (entry.hasOwnProperty("isCartesian")) {
                            entry.pathType = entry.isCartesian ? "Cartesian" : "Auto";
                        }

                        // Fix the yaw vs y issue - ensure we use the yaw field

                        if (entry.hasOwnProperty("y") && !entry.hasOwnProperty("yaw")) {
                            entry.yaw = entry.y;
                        }

                        // Convert all number values to strings to ensure consistent type handling

                        var newEntry = {
                            no: entry.no,
                            j1: entry.j1 !== undefined ? entry.j1.toString() : "",
                            j2: entry.j2 !== undefined ? entry.j2.toString() : "",
                            j3: entry.j3 !== undefined ? entry.j3.toString() : "",
                            j4: entry.j4 !== undefined ? entry.j4.toString() : "",
                            j5: entry.j5 !== undefined ? entry.j5.toString() : "",
                            j6: entry.j6 !== undefined ? entry.j6.toString() : "",
                            separator1: entry.separator1 || "",
                            x: entry.x !== undefined ? entry.x.toString() : "",
                            y: entry.y !== undefined ? entry.y.toString() : "",
                            z: entry.z !== undefined ? entry.z.toString() : "",
                            roll: entry.roll !== undefined ? entry.roll.toString() : "",
                            pitch: entry.pitch !== undefined ? entry.pitch.toString() : "",
                            yaw: entry.yaw !== undefined ? entry.yaw.toString() : "",
                            separator2: entry.separator2 || "",
                            speed: entry.speed !== undefined ? entry.speed.toString() : "50",
                            isCartesian: entry.isCartesian,
                            pathType: entry.pathType || (entry.isCartesian ? "Cartesian" : "Auto")
                        };

                        // Add the entry to the table model

                        tableModel.append(newEntry);
                    }
                }

                // Get trajectory info

                var info = trajectoryPlanner.getTrajectoryInfo(filePath);

                // Get filename from path for display

                var filename = filePath.split('/').pop();

                // Update the filename display in ExcelTable
                if (excelTable) {
                    excelTable.currentFileName = filename;
                    console.log("PathBuilder: Updated ExcelTable filename to:", filename);
                }

                showStatus("Loaded trajectory from " + filename + " (" + tableValues.length + " waypoints, " + (info.isCartesian ? "Cartesian" : "Auto") + " path)");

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

    // Function to handle delay before next execution

    function executeWithDelay(delayMs) {

        // executeNextFileTimer.state = state;

        executeNextFileTimer.interval = delayMs;
        executeNextFileTimer.start();
    }

    Timer {
        id: executeNextFileTimer
        interval: 1000
        repeat: false
        property string targetFilePath: ""                          // Add this property

        onTriggered: {
            // Load the file after the delay has completed

            if (targetFilePath !== "") {
                loadTrajectoryFile(targetFilePath);

                targetFilePath = "";                          // Clear the path after use

            }
        }
    }

    // Function to handle activation signal from Arduino

    function handleActivationSignal() {
        if (filesModel.count === 0) {
            showStatus("Activation signal received, but no files to execute");
            return;
        }

        showStatus("Activation signal received - starting execution of files");

        // Execute all paths

        // executePaths();

        processCycleCompletion(state, fileInfo);
    }

    // Helper function to show status messages

    function showStatus(message) {
        console.log("PathBuilder: " + message);

        // Update status text if available
        if (statusText) {
            statusText.text = message;
            statusText.color = "blue";
        }

        if (statusDialog) {
            statusDialog.message = message;
            statusDialog.open();
        }
    }

    // Function to store all files

    function saveToFile(fileUrl, data) {
        var file = Qt.createQmlObject('import QtQuick.LocalStorage 2.0; QtQuick.LocalStorage.openDatabaseSync(fileUrl, data);');
        if (file) {
            file.write(data);
            file.close();
            console.log("Data successfully stored in " + fileUrl);
        } else {
            console.error("Failed to open file for writing: " + fileUrl);
        }
    }

    // Function to trigger execution of a specific file

    function triggerFileExecution(filePath) {
        console.log("PathBuilder: Triggering execution for file: " + filePath);

        showStatus("I/O triggered - loading file: " + filePath);

        // Switch to Robot Control tab (index 0)

        if (mainNavigationTabs) {
            console.log("PathBuilder: Switching to Robot Control tab (index 0)");
            mainNavigationTabs.currentIndex = 0;
        } else {
            console.log("PathBuilder: mainNavigationTabs not available");
        }

        // Load the file using the local loadTrajectoryFile function

        if (trajectoryPlanner) {
            console.log("PathBuilder: Loading trajectory file:", filePath);
            var success = loadTrajectoryFile(filePath);

            if (success) {
                showStatus("PathBuilder: Successfully loaded trajectory file: " + filePath);

                //showStatus("Trajectory loaded successfully - triggering Plan All");

                // Trigger Plan All functionality

                // We need to access the Motion Control component and call its planAllWaypoints function

                if (mainMotionControlLoader && mainMotionControlLoader.item) {
                    console.log("PathBuilder: Calling planAllWaypoints on MotionControl");
                    // Call the planAllWaypoints function from MotionControl

                    mainMotionControlLoader.item.planAllWaypoints();

                    console.log("PathBuilder: Plan All triggered successfully");
                } else {
                    console.log("PathBuilder: Motion Control not available for Plan All trigger");

                    showStatus("File loaded but Plan All not available");
                }
            } else {
                console.log("PathBuilder: Failed to load trajectory file: " + filePath);

                showStatus("Failed to load trajectory file");
            }
        } else {
            console.log("PathBuilder: Trajectory planner not available");

            showStatus("Trajectory planner not available");
        }
    }
}
