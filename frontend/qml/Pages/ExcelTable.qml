pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: excelTable
    color: "white"

    // Ensure minimum size to prevent collapse
    implicitWidth: 640
    implicitHeight: 400

    property var tableModel
    property var trajectoryPlanner: trajectoryPlanner
    property alias listView: listView

    property int selectedRow: -1
    property int currentRow: selectedRow // Add currentRow as an alias to selectedRow
    property int selectedCol: -1
    property int selectionStartRow: -1
    property int selectionStartCol: -1
    property int selectionEndRow: -1
    property int selectionEndCol: -1
    property bool isSelecting: false
    property string clipboard: ""
    property var selectedCells: []

    property bool isEditing: false

    // Add signal to notify when selection changes
    signal selectionChanged(int row, int column)

    // Add public method to select a row programmatically
    function selectRow(row) {
        if (row >= 0 && row < tableModel.count) {
            listView.currentIndex = row
            selectedRow = row
            selectionChanged(selectedRow, selectedCol) // notify only when changed
        }
    }

    // Column properties - Essential waypoint data
    property var columnWidths: [70 // Index
        , 120 // Path Type
        , 100 // Velocity
        , 100 // Acceleration
        , 200 // Comment
    ]

    property var columnHeaders: ["Index", "PathType", "Velocity", "Acceleration", "Comment"]
    property var columnFields: ["index", "pathType", "velocity", "acceleration", "comment"]

    // Action button component
    Component {
        id: editComponent
        Button {
            anchors.centerIn: parent
            text: "Edit"
            font.pixelSize: 10
            width: Math.min(parent.width - 4, 140)
            height: Math.min(parent.height - 4, 30)

            property int rowIndex: {
                var currentParent = parent;
                while (currentParent) {
                    if (currentParent.index !== undefined) {
                        return currentParent.index;
                    }
                    currentParent = currentParent.parent;
                }
                return -1;
            }

            onClicked: {
                if (excelTable.rowIndex >= 0) {
                    excelTable.executeUpdateWaypoint(excelTable.selectedRow);
                }
            }
        }
    }

    Popup {
        id: updateWaypointPopup
        anchors.centerIn: parent
        width: 600
        height: 340
        modal: true
        closePolicy: Popup.NoAutoClose

        property string selectedPathType: "PTP"
        property double velocityScaling: 0.5
        property double accelerationScaling: 0.3
        property string waypointComment: ""
        property int selectedRow: excelTable.selectedRow

        background: Rectangle {
            color: "white"
            radius: 10
        }

        contentItem: ColumnLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 10
            Text {
                text: "Edit Waypoint"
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
                    font.pixelSize: 14
                }

                ComboBox {
                    id: pathTypeCombo
                    Layout.fillWidth: true
                    model: ["LIN", "CIRC", "PTP"]
                    currentIndex: 2  // Default to PTP

                    onCurrentTextChanged: {
                        updateWaypointPopup.selectedPathType = currentText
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
                    font.pixelSize: 14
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
                            updateWaypointPopup.velocityScaling = value.toFixed(1)
                            velocityInput.text = value.toFixed(1)
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: 60
                        Layout.preferredHeight: 30
                        border.color: "#d0d0d0"
                        border.width: 1
                        radius: 5

                        TextInput {
                            id: velocityInput
                            anchors.centerIn: parent
                            text: updateWaypointPopup.velocityScaling.toFixed(1)
                            font.pixelSize: 12
                            validator: DoubleValidator { bottom: 0.1; top: 1.0; decimals: 1 }
                            selectByMouse: true

                            onEditingFinished: {
                                var newValue = parseFloat(text)
                                if (newValue >= 0.1 && newValue <= 1.0) {
                                    updateWaypointPopup.velocityScaling = newValue.toFixed(1)
                                    velocitySlider.value = newValue.toFixed(1)
                                } else {
                                    text = updateWaypointPopup.velocityScaling.toFixed(1)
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
                    font.pixelSize: 14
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
                            updateWaypointPopup.accelerationScaling = value.toFixed(1)
                            accelerationInput.text = value.toFixed(1)
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: 60
                        Layout.preferredHeight: 30
                        border.color: "#d0d0d0"
                        border.width: 1
                        radius: 5

                        TextInput {
                            id: accelerationInput
                            anchors.centerIn: parent
                            text: updateWaypointPopup.accelerationScaling.toFixed(1)
                            font.pixelSize: 12
                            validator: DoubleValidator { bottom: 0.1; top: 1.0; decimals: 1 }
                            selectByMouse: true

                            onEditingFinished: {
                                var newValue = parseFloat(text)
                                if (newValue >= 0.1 && newValue <= 1.0) {
                                    updateWaypointPopup.accelerationScaling = newValue.toFixed(1)
                                    accelerationSlider.value = newValue.toFixed(1)
                                } else {
                                    text = updateWaypointPopup.accelerationScaling.toFixed(1)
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
                    font.pixelSize: 14
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 60
                    border.color: commentTextArea.focus ? "#4CAF50" : "#d0d0d0"
                    border.width: 1
                    radius: 5

                    ScrollView {
                        anchors.fill: parent
                        anchors.margins: 5
                        clip: true

                        TextArea {
                            id: commentTextArea
                            placeholderText: "Enter waypoint description..."
                            font.pixelSize: 12
                            wrapMode: TextArea.WordWrap
                            selectByMouse: true

                            onTextChanged: {
                                updateWaypointPopup.waypointComment = text
                            }
                        }
                    }
                }
            }

            // Buttons
            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 10
                spacing: 10

                Button {
                    text: "Cancel"
                    Layout.preferredWidth: 100
                    onClicked: {
                        updateWaypointPopup.close()
                        excelTable.isEditing = false
                    }
                }

                Item {
                    Layout.fillWidth: true
                }

                Button {
                    text: "Edit Waypoint"
                    Layout.preferredWidth: 120
                    onClicked: {
                        excelTable.executeUpdateWaypoint(updateWaypointPopup.selectedRow)
                        excelTable.isEditing = false
                        updateWaypointPopup.close()
                    }
                }
            }
        }
    }

    Component {
        id: cellDelegate
        Rectangle {
            required property int index
            width: excelTable.columnWidths[index]
            height: 42

            color: {
                // Use the ListView's currentIndex to determine if this row is selected
                // The Row delegate has an index property from the ListView
                if (parent) {
                    var rowIndex = parent.index
                    if (rowIndex !== undefined) {
                        return excelTable.listView.currentIndex === rowIndex ? "#e8f0fe" : rowIndex % 2 === 0 ? "#ffffff" : "#fbf6f6"
                    }
                }
                // Fallback for safety
                return index % 2 === 0 ? "#ffffff" : "#fbf6f6"
            }
            border.color: "#e0e0e0"

            // Skip rendering for separators
            visible: true

            // Path type indicator for the pathtype column
            Rectangle {
                visible: excelTable.columnFields[index] === "pathType" && parent && parent.parent && parent.parent.model
                anchors.fill: parent
                anchors.margins: 5
                radius: 5

                color: {
                    if (!parent || !parent.parent || !parent.parent.model) {
                        return "#f0f0f0" // Default gray for undefined
                    }

                    var pathType = parent.parent.model.pathType
                    if (!pathType) {
                        return "#f0f0f0" // Default gray for undefined pathType
                    }

                    // Define industrial-grade color scheme for path types
                    switch (pathType.toString().toUpperCase()) {
                        case "LIN":
                            return "#4CAF50" // Green - Linear motion
                        case "CIRC":
                            return "#FF9800" // Orange - Circular motion
                        case "PTP":
                            return "#2196F3" // Blue - Point-to-point motion
                        default:
                            return "#F44336" // Red - Unknown/error state
                    }
                }

                // Add subtle border for better visibility
                border.color: {
                    var baseColor = color
                    // Darken the base color for border
                    return Qt.darker(baseColor, 1.3)
                }
                border.width: 1
            }

            // Display component (visible when not editing)
            Text {
                id: displayText
                visible: true
                anchors.fill: parent
                anchors.margins: 5
                clip: true
                horizontalAlignment: Text.AlignHCenter // center-align to preserve more significant digits
                verticalAlignment: Text.AlignVCenter
                color: "#333333"
                font.pixelSize: 17

                text: {
                    const field = excelTable.columnFields[index]

                    // Get the value
                    const value = parent && parent.parent
                        && parent.parent.model ? parent.parent.model[field] : undefined
                    return value !== undefined ? value.toString() : ""
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton

                // Function to handle mouse clicks
                function handleMouseClick(mouseButton, mouseX, mouseY) {
                    if (mouseButton === Qt.LeftButton) {
                        excelTable.listView.currentIndex = parent.parent.index
                        excelTable.selectedRow = parent.parent.index
                        excelTable.selectedCol = index
                        excelTable.selectionChanged(excelTable.selectedRow, excelTable.selectedCol)

                    } else if (mouseButton === Qt.RightButton) {
                        contextMenu.popup()
                    }
                }

                onClicked: function (mouse) {
                    handleMouseClick(mouse.button, mouse.x, mouse.y)
                }
            }
        }
    }

    // Main Column Layout
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 0
        spacing: 1  // Small spacing between header and content

        // Header Row
        Rectangle {
            id: headerRow
            visible: true
            Layout.fillWidth: true
            Layout.preferredHeight: 45  // Use Layout.preferredHeight instead of height
            Layout.minimumHeight: 45    // Ensure minimum height to prevent collapse
            Layout.maximumHeight: 45    // Fixed height
            color: "#f0f0f0"            // Light gray background
            border.color: "#c9c7c7"     // Black border for maximum visibility
            border.width: 2

            Row {
                visible: true
                anchors.fill: parent
                anchors.left: parent.left
                anchors.margins: 0
                spacing: 0

                Repeater {
                    model: excelTable.columnHeaders
                    delegate: Rectangle {
                        required property int index
                        required property string modelData
                        visible: true
                        width: excelTable.columnWidths[index]
                        height: parent.height
                        color: "#e8e8e8"        // Slightly darker light gray
                        border.color: "#bfbfbf"     // Black border for maximum visibility
                        border.width: 2

                        Text {
                            anchors.centerIn: parent
                            text: parent.modelData
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            color: "#000000"        // Black text for maximum contrast
                            font.bold: true
                            font.pixelSize: 14      // Slightly larger font
                            visible: true
                            elide: Text.ElideRight  // Handle text overflow
                        }

                        // Column resize handle
                        Rectangle {
                            width: 5
                            height: parent.height - 4
                            color: "transparent"        // Dark gray resize handle
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            visible: parent.index < excelTable.columnHeaders.length - 1  // Hide on last column

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.SplitHCursor
                                property int startX
                                property int originalWidth

                                onPressed: {
                                    startX = mouseX
                                    originalWidth = parent.parent.width
                                }

                                onPositionChanged: {
                                    if (pressed) {
                                        var newWidth = Math.max(
                                            50,
                                            originalWidth + (mouseX - startX))
                                        excelTable.columnWidths[index] = newWidth
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        // Table Content
        Rectangle {
            id: tableContent
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: "white"
            clip: true

            ListView {
                id: listView
                anchors.fill: parent
                model: excelTable.tableModel
                delegate: Row {
                    required property int index
                    required property var model
                    height: 40
                    spacing: 0

                    Component.onCompleted: {
                        // // Make sure our model has a pathType field derived from isCartesian
                        // if (model && model.isCartesian !== undefined) {
                        //     // Add a computed pathType field for display
                        //     var pathType = model.isCartesian ? "Cartesian" : "Auto"
                        //     // Check if pathType already exists and matches
                        //     try {
                        //         if (!model.pathType
                        //             || model.pathType !== pathType) {
                        //             tableModel.setProperty(index,
                        //                                    "pathType", pathType)
                        //         }
                        //     } catch (e) {
                        //         // Property might not exist yet, which is okay
                        //         console.debug("Could not set pathType:", e)
                        //     }
                        // }
                    }

                    Repeater {
                        model: excelTable.columnHeaders.length
                        delegate: cellDelegate
                    }
                }

                ScrollBar.vertical: ScrollBar {
                    active: true
                }

                // Ensure initial selection is visible
                onCurrentIndexChanged: {
                    if (currentIndex >= 0) {
                        positionViewAtIndex(currentIndex, ListView.Contain)
                    }
                }
            }
        }
    }

    // Context menu
    Menu {
        id: contextMenu

        MenuItem{
            text: "Update Waypoint"
            onTriggered: {
                if (excelTable.selectedRow >= 0) {
                    updateWaypointPopup.selectedRow = excelTable.selectedRow
                    excelTable.isEditing = true
                    updateWaypointPopup.open()
                }
            }
        }

        MenuItem {
            text: "Cut"
            onTriggered: {
                if (excelTable.selectedCol > 0
                    && excelTable.columnFields[excelTable.selectedCol] !== "edit") {
                    excelTable.clipboard = excelTable.tableModel.get(excelTable.selectedRow)[excelTable.columnFields[excelTable.selectedCol]]
                    excelTable.tableModel.setProperty(excelTable.selectedRow,
                                           excelTable.columnFields[excelTable.selectedCol], "")
                }
            }
        }

        MenuItem {
            text: "Copy"
            onTriggered: {
                if (excelTable.selectedCol > 0
                    && excelTable.columnFields[excelTable.selectedCol] !== "edit") {
                    excelTable.clipboard = excelTable.tableModel.get(excelTable.selectedRow)[excelTable.columnFields[excelTable.selectedCol]]
                }
            }
        }

        MenuItem {
            text: "Paste"
            onTriggered: {
                if (excelTable.clipboard !== "" && excelTable.selectedCol > 0
                    && excelTable.columnFields[excelTable.selectedCol] !== "edit") {
                    excelTable.tableModel.setProperty(excelTable.selectedRow,
                                           excelTable.columnFields[excelTable.selectedCol], excelTable.clipboard)
                }
            }
        }

        MenuSeparator {}

        MenuItem {
            text: "Insert Row Above"
            onTriggered: excelTable.insertRow(excelTable.selectedRow)
        }

        MenuItem {
            text: "Delete Current Row"
            onTriggered: excelTable.deleteRow(excelTable.selectedRow)
        }
    }

    // Row management functions
    function insertRow(index) {
        // TODO: Get data from the popup panel

        tableModel.insert(index, {
                              "index": String(index),
                              "pathType": "PTP",
                              "velocity": "0.5",
                              "acceleration": "0.3",
                              "comment": "Description.....",
                              "edit": editComponent // Add the edit component
                          })

        // Update subsequent row numbers
        for (var i = index + 1; i < tableModel.count; i++) {
            tableModel.setProperty(i, "index", String(i))
        }

        // Signal the change
        selectionChanged(selectedRow, selectedCol)
    }

    function deleteRow(index) {
        if (tableModel.count > 0) {
            tableModel.remove(index)

            // Update subsequent row numbers
            for (var i = index; i < tableModel.count; i++) {
                tableModel.setProperty(i, "index", String(i))
            }

            // Signal the change
            selectionChanged(selectedRow, selectedCol)
        }
    }

    // Function to update the table from external components
    function updateTable() {
        if (tableModel) {
            tableModel.sync()
        }
    }

    // Function to execute waypoint update
    function executeUpdateWaypoint(rowIndex) {
        if (rowIndex < 0 || rowIndex >= tableModel.count) {
            console.warn("ExcelTable: Invalid row index for waypoint update:", rowIndex)
            return
        }

        // Get current popup values
        var pathType = 0;
        switch (updateWaypointPopup.selectedPathType) {
            case "LIN":
                pathType = 1;
                break;
            case "CIRC":
                pathType = 2;
                break;
            case "PTP":
                pathType = 0;
                break;
            default:
                pathType = 0;
                break;
        }
        var plannerId = updateWaypointPopup.selectedPathType;
        var velocity = updateWaypointPopup.velocityScaling.toString()
        var acceleration = updateWaypointPopup.accelerationScaling.toString()
        var comment = updateWaypointPopup.waypointComment !== "" ? updateWaypointPopup.waypointComment : "updated waypoint_" + rowIndex;

        // Update the table model
        tableModel.setProperty(rowIndex, "pathType", plannerId)
        tableModel.setProperty(rowIndex, "velocity", velocity)
        tableModel.setProperty(rowIndex, "acceleration", acceleration)
        tableModel.setProperty(rowIndex, "comment", comment)

        if(typeof trajectoryPlanner !== "undefined") {
            var result = trajectoryPlanner.updateWaypoint(rowIndex, pathType, velocity, acceleration, comment);
            if (!result) {
                console.error("ExcelTable: Failed to update waypoint:", rowIndex, "with values:",
                            "pathType:", pathType, "velocity:", velocity, "acceleration:", acceleration, "comment:", comment)
            }
        } else {
            console.error("ExcelTable: Trajectory planner not available");
        }
        console.log("ExcelTable: Updated waypoint at row", rowIndex, "with values:",
                   "pathType:", pathType, "velocity:", velocity, "acceleration:", acceleration, "comment:", comment)

        // Signal the change
        selectionChanged(selectedRow, selectedCol)
    }
}

// pragma ComponentBehavior: Bound
// import QtQuick
// import QtQuick.Controls
// import QtQuick.Layouts

// Rectangle {
//     id: excelTable
//     color: "white"

//     property var tableModel
//     property alias listView: listView
//     property int selectedRow: -1
//     property int currentRow: selectedRow
//     property int selectedCol: -1
//     property bool isEditing: false

//     // Add signal to notify when selection changes
//     signal selectionChanged(int row, int column)
//     signal moveToSelectedRequested(int row)

//     // Add public method to select a row programmatically
//     function selectRow(row) {
//         if (row >= 0 && row < tableModel.count) {
//             listView.currentIndex = row;
//             selectedRow = row;
//             selectionChanged(selectedRow, selectedCol);
//         }
//     }

//     // Column properties - Essential waypoint data
//     property var columnWidths: [
//           70   // Index
//         , 120  // Path Type
//         , 100  // Velocity
//         , 100  // Acceleration
//         , 250  // Comment
//         , 140   // Action
//     ]

//     property var columnHeaders: ["Index", "Path Type", "Velocity", "Acceleration", "Comment", "Action"]
//     property var columnFields: ["index", "pathType", "velocity", "acceleration", "comment", "action"]

//     Component {
//         id: cellDelegate
//         Rectangle {
//             id: root
//             required property int index
//             property alias columnIndex: root.index
//             width: excelTable.columnWidths[index]
//             height: 42
//             color: {
//                 if (parent) {
//                     var rowIndex = parent.index;
//                     if (rowIndex !== undefined) {
//                         return listView.currentIndex === rowIndex ? "#e8f0fe" : rowIndex % 2 === 0 ? "#ffffff" : "#fbf6f6";
//                     }
//                 }
//                 return "#ffffff";
//             }
//             border.color: "#e0e0e0"

//             // Cell content based on column type
//             Loader {
//                 anchors.fill: parent
//                 anchors.margins: 4
//                 sourceComponent: {
//                     if (root.columnIndex >= excelTable.columnFields.length)
//                         return null;
//                     switch (excelTable.columnFields[root.columnIndex]) {
//                     case "index":
//                         return indexComponent;
//                     case "pathType":
//                         return pathTypeComponent;
//                     case "velocity":
//                         return speedComponent;
//                     case "acceleration":
//                         return accelerationComponent;
//                     case "comment":
//                         return commentComponent;
//                     case "action":
//                         return actionComponent;
//                     default:
//                         return textComponent;
//                     }
//                 }
//             }
//         }
//     }

//     // Index column component
//     Component {
//         id: indexComponent
//         Text {
//             anchors.centerIn: parent

//             text: {
//                 var rowIndex = -1;
//                 var currentParent = parent;
//                 // Walk up the parent chain to find the row index
//                 while (currentParent && rowIndex === -1) {
//                     if (currentParent.index !== undefined) {
//                         rowIndex = currentParent.index;
//                         break;
//                     }

//                     currentParent = currentParent.parent;
//                 }

//                 return rowIndex >= 0 ? (rowIndex + 1).toString() : "1";
//             }

//             font.pixelSize: 12
//             horizontalAlignment: Text.AlignHCenter
//             verticalAlignment: Text.AlignVCenter
//         }
//     }

//     // PathType column component

//     Component {
//         id: pathTypeComponent

//         ComboBox {

//             anchors.fill: parent
//             anchors.margins: 2
//             model: ["LIN", "CIRC", "PTP"]

//             property var rowModel: {
//                 var currentParent = parent;
//                 while (currentParent) {
//                     if (currentParent.model !== undefined) {
//                         return currentParent.model;
//                     }

//                     currentParent = currentParent.parent;
//                 }

//                 return null;
//             }

//             property int rowIndex: {
//                 var currentParent = parent;

//                 while (currentParent) {
//                     if (currentParent.index !== undefined) {
//                         return currentParent.index;
//                     }
//                     currentParent = currentParent.parent;
//                 }
//                 return -1;
//             }

//             currentIndex: {
//                 if (rowModel && rowModel.pathType !== undefined) {
//                     var idx = model.indexOf(rowModel.pathType);
//                     return idx >= 0 ? idx : 0;
//                 }
//                 return 0;
//             }

//             onActivated: {
//                 if (rowIndex >= 0 && excelTable.tableModel && index >= 0) {
//                     excelTable.tableModel.setProperty(rowIndex, "pathType", model[index]);
//                 }
//             }
//         }
//     }

//     // Speed column component
//     Component {
//         id: speedComponent
//         Rectangle {
//             anchors.fill: parent
//             anchors.margins: 2
//             color: "white"
//             border.color: speedInput.focus ? "#4CAF50" : "#e0e0e0"
//             border.width: 1

//             property var rowModel: {
//                 var currentParent = parent;
//                 while (currentParent) {
//                     if (currentParent.model !== undefined) {
//                         return currentParent.model;
//                     }
//                     currentParent = currentParent.parent;
//                 }
//                 return null;
//             }

//             property int rowIndex: {
//                 var currentParent = parent;
//                 while (currentParent) {
//                     if (currentParent.index !== undefined) {
//                         return currentParent.index;
//                     }
//                     currentParent = currentParent.parent;
//                 }
//                 return -1;
//             }

//             TextInput {
//                 id: speedInput
//                 anchors.fill: parent
//                 anchors.margins: 4
//                 text: parent.rowModel && parent.rowModel.velocity !== undefined ? parent.rowModel.velocity.toString() : "0"
//                 font.pixelSize: 12
//                 horizontalAlignment: Text.AlignHCenter
//                 verticalAlignment: Text.AlignVCenter
//                 validator: DoubleValidator {
//                     bottom: 0
//                     top: 1000
//                     decimals: 2
//                 }
//                 selectByMouse: true

//                 onEditingFinished: {
//                     if (parent.rowIndex >= 0 && excelTable.tableModel) {
//                         var value = parseFloat(text) || 0;
//                         excelTable.tableModel.setProperty(parent.rowIndex, "velocity", value);
//                     }
//                 }
//             }
//         }
//     }

//     // Acceleration column component
//     Component {
//         id: accelerationComponent
//         Rectangle {
//             anchors.fill: parent
//             anchors.margins: 2
//             color: "white"
//             border.color: accelInput.focus ? "#4CAF50" : "#e0e0e0"
//             border.width: 1

//             property var rowModel: {
//                 var currentParent = parent;
//                 while (currentParent) {
//                     if (currentParent.model !== undefined) {
//                         return currentParent.model;
//                     }
//                     currentParent = currentParent.parent;
//                 }
//                 return null;
//             }

//             property int rowIndex: {
//                 var currentParent = parent;
//                 while (currentParent) {
//                     if (currentParent.index !== undefined) {
//                         return currentParent.index;
//                     }
//                     currentParent = currentParent.parent;
//                 }
//                 return -1;
//             }

//             TextInput {
//                 id: accelInput
//                 anchors.fill: parent
//                 anchors.margins: 4
//                 text: parent.rowModel && parent.rowModel.acceleration !== undefined ? parent.rowModel.acceleration.toString() : "0"
//                 font.pixelSize: 12
//                 horizontalAlignment: Text.AlignHCenter
//                 verticalAlignment: Text.AlignVCenter
//                 validator: DoubleValidator {
//                     bottom: 0
//                     top: 1000
//                     decimals: 2
//                 }
//                 selectByMouse: true

//                 onEditingFinished: {
//                     if (parent.rowIndex >= 0 && excelTable.tableModel) {
//                         var value = parseFloat(text) || 0;
//                         excelTable.tableModel.setProperty(parent.rowIndex, "acceleration", value);
//                     }
//                 }
//             }
//         }
//     }

//     // Comment column component
//     Component {
//         id: commentComponent
//         Rectangle {
//             anchors.fill: parent
//             anchors.margins: 2
//             color: "white"
//             border.color: commentInput.focus ? "#4CAF50" : "#e0e0e0"
//             border.width: 1

//             property var rowModel: {
//                 var currentParent = parent;
//                 while (currentParent) {
//                     if (currentParent.model !== undefined) {
//                         return currentParent.model;
//                     }
//                     currentParent = currentParent.parent;
//                 }
//                 return null;
//             }

//             property int rowIndex: {
//                 var currentParent = parent;
//                 while (currentParent) {
//                     if (currentParent.index !== undefined) {
//                         return currentParent.index;
//                     }
//                     currentParent = currentParent.parent;
//                 }
//                 return -1;
//             }

//             TextEdit {
//                 id: commentInput
//                 anchors.fill: parent
//                 anchors.margins: 4
//                 text: parent.rowModel && parent.rowModel.comment !== undefined ? parent.rowModel.comment : ""
//                 font.pixelSize: 12
//                 wrapMode: TextEdit.WordWrap
//                 selectByMouse: true

//                 onEditingFinished: {
//                     if (parent.rowIndex >= 0 && excelTable.tableModel) {
//                         excelTable.tableModel.setProperty(parent.rowIndex, "comment", text);
//                     }
//                 }
//             }
//         }
//     }

//     // Action button component
//     Component {
//         id: actionComponent
//         Button {
//             anchors.centerIn: parent
//             text: "Move to Selected"
//             font.pixelSize: 10
//             width: Math.min(parent.width - 4, 140)
//             height: Math.min(parent.height - 4, 30)

//             property int rowIndex: {
//                 var currentParent = parent;
//                 while (currentParent) {
//                     if (currentParent.index !== undefined) {
//                         return currentParent.index;
//                     }
//                     currentParent = currentParent.parent;
//                 }
//                 return -1;
//             }

//             onClicked: {
//                 if (rowIndex >= 0) {
//                     excelTable.moveToSelectedRequested(rowIndex);
//                 }
//             }
//         }
//     }

//     // Fallback text component
//     Component {
//         id: textComponent
//         Text {
//             anchors.centerIn: parent
//             text: ""
//             font.pixelSize: 12
//             horizontalAlignment: Text.AlignHCenter
//             verticalAlignment: Text.AlignVCenter
//         }
//     }

//     ColumnLayout {
//         anchors.fill: parent
//         spacing: 0

//         // Header Row
//         Rectangle {
//             id: headerRow
//             Layout.fillWidth: true
//             Layout.preferredHeight: 41
//             color: "#f3f3f3"

//             Row {
//                 anchors.fill: parent
//                 spacing: 0

//                 Repeater {
//                     model: excelTable.columnHeaders
//                     delegate: Rectangle {
//                         required property int index
//                         required property string modelData
//                         width: excelTable.columnWidths[index]
//                         height: parent.height
//                         color: "transparent"
//                         border.color: "#e0e0e0"

//                         Text {
//                             anchors.centerIn: parent
//                             text: parent.modelData
//                             font.bold: true
//                             font.pixelSize: 12
//                         }

//                         // Column resize handle
//                         Rectangle {
//                             width: 5
//                             height: parent.height
//                             color: "transparent"
//                             anchors.right: parent.right

//                             MouseArea {
//                                 anchors.fill: parent
//                                 cursorShape: Qt.SplitHCursor
//                                 property int startX
//                                 property int originalWidth

//                                 onPressed: {
//                                     startX = mouseX;
//                                     originalWidth = parent.parent.width;
//                                 }

//                                 onPositionChanged: {
//                                     if (pressed) {
//                                         var newWidth = Math.max(50, originalWidth + (mouseX - startX));
//                                         excelTable.columnWidths[parent.parent.index] = newWidth;
//                                     }
//                                 }
//                             }
//                         }
//                     }
//                 }
//             }
//         }

//         // Table Content
//         Rectangle {
//             id: tableContent
//             Layout.fillWidth: true
//             Layout.fillHeight: true
//             color: "white"
//             clip: true

//             ListView {
//                 id: listView
//                 anchors.fill: parent
//                 model: excelTable.tableModel
//                 delegate: Row {
//                     required property int index
//                     required property var model
//                     height: 42
//                     spacing: 0

//                     // Initialize model properties if they don't exist

//                     Component.onCompleted: {
//                         if (model && excelTable.tableModel) {
//                             var needsUpdate = false;

//                             if (model.pathType === undefined) {
//                                 excelTable.tableModel.setProperty(index, "pathType", "PTP");
//                                 needsUpdate = true;
//                             }

//                             if (model.velocity === undefined) {
//                                 excelTable.tableModel.setProperty(index, "velocity", "0.5");
//                                 needsUpdate = true;
//                             }

//                             if (model.acceleration === undefined) {
//                                 excelTable.tableModel.setProperty(index, "acceleration", "0.3");
//                                 needsUpdate = true;
//                             }

//                             if (model.comment === undefined) {
//                                 excelTable.tableModel.setProperty(index, "comment", "");
//                                 needsUpdate = true;
//                             }
//                         }
//                     }

//                     MouseArea {
//                         anchors.fill: parent
//                         acceptedButtons: Qt.LeftButton
//                         onClicked: {
//                             listView.currentIndex = parent.index;
//                             excelTable.selectedRow = parent.index;
//                             excelTable.selectionChanged(parent.index, 0);
//                         }
//                     }

//                     Repeater {
//                         model: excelTable.columnHeaders.length
//                         delegate: cellDelegate
//                     }
//                 }

//                 ScrollBar.vertical: ScrollBar {
//                     active: true
//                 }

//                 // Ensure initial selection is visible

//                 onCurrentIndexChanged: {
//                     if (currentIndex >= 0) {
//                         positionViewAtIndex(currentIndex, ListView.Contain);
//                     }
//                 }
//             }
//         }
//     }
// }

