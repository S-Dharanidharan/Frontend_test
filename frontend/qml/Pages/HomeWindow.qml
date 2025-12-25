// HomeWindow.qml
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import enstein 1.0

Rectangle 

{

    id: homeWindow
    anchors.fill: parent
    visible: true
    property var headerLayoutItem: null
    property color ensteinRed: EnsteinStyleSheet.ensteinRed
    property color accentGray: EnsteinStyleSheet.primaryTextColor
    property int currentViewIndex: 0 // 0 = Main view, 1 = Path Builder, 2 = Serial Monitor, 3 = I/O Setup, 4 = RViz
    property bool isRobotConnected: false // Local robot connection state

    Component.onCompleted: {
        console.log("HomeWindow completed - trajectoryPlanner available:", typeof trajectoryPlanner !== "undefined");
        
        if (typeof trajectoryPlanner !== "undefined") 
        
        {
            console.log("Trajectory planner type:", typeof trajectoryPlanner, "isRobotConnected:", trajectoryPlanner.isRobotConnected);
        }
    }

    // Function to update trajectory planner in all components
    
    function updateTrajectoryPlannerInComponents() 
    
    {

        if (typeof trajectoryPlanner !== "undefined" && trajectoryPlanner !== null) 
        
        {

            console.log("Updating trajectory planner in all components");

            // Update MotionControl
            if (motionControlLoader.item) {
                motionControlLoader.item.trajectoryPlanner = trajectoryPlanner;
                console.log("Trajectory planner updated in MotionControl");
            }

            // Update PathBuilder
            if (pathBuilderLoader.item) {
                pathBuilderLoader.item.trajectoryPlanner = trajectoryPlanner;
                console.log("Trajectory planner updated in PathBuilder");
            }

            // Update KeyboardHandler
            if (keyboardHandlerLoader.item) {
                keyboardHandlerLoader.item.trajectoryPlanner = trajectoryPlanner;
                console.log("Trajectory planner updated in KeyboardHandler");
            }

            // Update HeaderLayout
            if (headerLoader.item) {
                headerLoader.item.trajectoryPlanner = trajectoryPlanner;
                console.log("Trajectory planner updated in HeaderLayout");
            }

            if (excelTableLoader.item) {
                excelTableLoader.item.trajectoryPlanner = trajectoryPlanner;
                console.log("Trajectory planner updated in ExcelTable");
            }
        }
    }

    // Listen for robot launcher loaded state changes
    Connections {
        target: robotLauncher
        function onLoadedChanged(isLoaded) {
            console.log("Robot launcher loaded state changed:", isLoaded);
            if (isLoaded) {
                console.log("Backend loaded - trajectoryPlanner should now be available:", typeof trajectoryPlanner !== "undefined");
                if (typeof trajectoryPlanner !== "undefined") {
                    console.log("Trajectory planner is now available!");
                    Qt.callLater(homeWindow.updateTrajectoryPlannerInComponents);
                }
            }
        }
    }

    // Define all the component references
    
    Component 
    
    {
        id: headerLayoutComponent
        HeaderLayout 
        
        {
            tableModel: tableModel // Pass table model reference
        }
    }

    Component {
        id: statusViewDialog
        StatusViewDialog {}
    }

    Component {
        id: motionControlComponent
        MotionControl {}
    }

    Component {
        id: excelTableComponent
        ExcelTable {}
    }

    Component {
        id: pathBuilderComponent
        PathBuilder {}
    }

    // Keyboard handler for robot control
    Component {
        id: keyboardHandlerComponent
        KeyboardHandler {}
    }

    // SerialMonitor
    Component {
        id: serialMonitorComponent
        SerialMonitor {
            serialHandler: serialHandler
        }
    }

    // IO_setup
    Component {
        id: io_setupComponent
        IOSetup {
            serialHandler: serialHandler
        }
    }

    // Shared data models
    ListModel {
        id: tableModel
    }

    // Main content area with layout
    ColumnLayout {
        id: mainContentLayout
        anchors.fill: parent
        visible: true
        spacing: 0

        // Handle key events at the layout level
        // Keys.onPressed: function (event) {
        //     console.log("MainContentLayout: Key pressed - keyCode: " + event.key);

        //     // Forward to keyboard handler if it exists
        //     if (keyboardHandlerLoader.item) {
        //         keyboardHandlerLoader.forceActiveFocus();
        //         event.accepted = false; // Don't mark as accepted to let it propagate
        //     }
        // }
        focus: true

        // Header area - loads first
        Loader {
            id: headerLoader
            sourceComponent: headerLayoutComponent
            Layout.fillWidth: true
            Layout.preferredHeight: 60
            // Explicitly set to load first
            active: true

            onLoaded: {
                console.log("Header loader completed");
                if (item) {
                    // Set trajectory planner directly in the loaded component
                    if (typeof trajectoryPlanner !== "undefined" && trajectoryPlanner !== null) {
                        item.trajectoryPlanner = trajectoryPlanner;
                        console.log("TrajectoryPlanner connected to HeaderLayout");
                    } else {
                        console.log("HeaderLayout loaded but trajectoryPlanner not available yet");
                    }

                    // Connect to motion control for status dialog
                    if (motionControlLoader.item) {
                        var dialog = motionControlLoader.item.statusDialog;
                        Qt.callLater(function () {
                            item.statusDialog = dialog;
                        });
                        console.log("Status dialog connected to HeaderLayout");
                    }

                    // Set table model - make a direct copy to break binding
                    var model = tableModel;
                    Qt.callLater(function () {
                        item.tableModel = model;
                    });

                    // Store the headerLayoutItem for access from other components
                    homeWindow.headerLayoutItem = item;
                    console.log("HeaderLayoutItem explicitly set in mainWindow");

                    // finally activate the motion loader
                    motionControlLoader.active = true;
                }
            }
        }

        // Navigation tabs
        TabBar {
            id: navigationTabs
            Layout.fillWidth: true
            Layout.preferredHeight: 40
            
            TabButton {
                text: "Home"
                width: implicitWidth

                background: Rectangle {
                    color: navigationTabs.currentIndex === 0 ? "#F5F5F5" : "#E0E0E0"
                    border.width: navigationTabs.currentIndex === 0 ? 0 : 1
                    border.color: "#CCCCCC"
                }

                contentItem: Text {
                    text: "Home"
                    font.pixelSize: 14
                    color: navigationTabs.currentIndex === 0 ? homeWindow.ensteinRed : "#666666"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            TabButton {
                text: "Robot Control"
                width: implicitWidth

                background: Rectangle {
                    color: navigationTabs.currentIndex === 1 ? "#F5F5F5" : "#E0E0E0"
                    border.width: navigationTabs.currentIndex === 1 ? 0 : 1
                    border.color: "#CCCCCC"
                }

                contentItem: Text {
                    text: "Robot Control"
                    font.pixelSize: 14
                    color: navigationTabs.currentIndex === 1 ? homeWindow.ensteinRed : "#666666"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            TabButton {
                text: "Path Builder"
                width: implicitWidth

                background: Rectangle {
                    color: navigationTabs.currentIndex === 2 ? "#F5F5F5" : "#E0E0E0"
                    border.width: navigationTabs.currentIndex === 2 ? 0 : 1
                    border.color: "#CCCCCC"
                }

                contentItem: Text {
                    text: "Path Builder"
                    font.pixelSize: 14
                    color: navigationTabs.currentIndex === 2 ? homeWindow.ensteinRed : "#666666"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            // Tab button for the Serial Monitor
            TabButton {
                text: "Serial Monitor"
                width: implicitWidth

                background: Rectangle {
                    color: navigationTabs.currentIndex === 3 ? "#F5F5F5" : "#E0E0E0"
                    border.width: navigationTabs.currentIndex === 3 ? 0 : 1
                    border.color: "#CCCCCC"
                }

                contentItem: Text {
                    text: "Serial Monitor"
                    font.pixelSize: 14
                    color: navigationTabs.currentIndex === 3 ? homeWindow.ensteinRed : "#666666"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            TabButton {
                text: "I/O Setup"
                width: implicitWidth

                background: Rectangle {
                    color: navigationTabs.currentIndex === 4 ? "#F5F5F5" : "#E0E0E0"
                    border.width: navigationTabs.currentIndex === 4 ? 0 : 1
                    border.color: "#CCCCCC"
                }

                contentItem: Text {
                    text: "I/O Setup"
                    font.pixelSize: 14
                    color: navigationTabs.currentIndex === 4 ? homeWindow.ensteinRed : "#666666"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            onCurrentIndexChanged: {
                homeWindow.currentViewIndex = currentIndex;

                console.log("CurrentViewIndex------------", homeWindow.currentViewIndex);
                // Ensure IO_Setup gets serialHandler when tab is activated
                if (currentIndex === 4 && ioSetupLoader.item && typeof serialHandler !== "undefined") {
                    if (ioSetupLoader.item.hasOwnProperty("serialHandler")) {
                        ioSetupLoader.item.serialHandler = serialHandler;
                    }
                }

                // Ensure PathBuilder gets serialHandler when tab is activated
                if (currentIndex === 2 && pathBuilderLoader.item && typeof serialHandler !== "undefined") 
                
                {
                    if (pathBuilderLoader.item.hasOwnProperty("setSerialHandler")) {
                        pathBuilderLoader.item.setSerialHandler(serialHandler);
                        console.log("SerialHandler connected to PathBuilder on tab activation");
                    }
                }
            }
        }

       

        Rectangle 
         
        {
            id: robotStatusContainer
            Layout.fillWidth: true
            Layout.preferredHeight: 60
            color: "#F9F9F9"
            border.color: "#E0E0E0"
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 15

                // Status indicator circle
                Rectangle {
                    width: 16
                    height: 16
                    radius: 8
                    color: homeWindow.isRobotConnected ? EnsteinStyleSheet.greenprimaryColor : "#FF6B6B"
                    Layout.alignment: Qt.AlignVCenter
                }

                // Status text
                Column {
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 1

                    Text {
                        text: "Robot Status: " + (homeWindow.isRobotConnected ? "Connected" : "Disconnected")
                        color: homeWindow.isRobotConnected ? EnsteinStyleSheet.greenprimaryColor : "#FF6B6B"
                        font.pixelSize: 13
                        font.weight: Font.SemiBold
                    }
                }

                Item { Layout.fillWidth: true }

                // Connect and Disconnect buttons
                CustomButton {
                    customWidth: 110
                    customHeight: 40
                    customColor: EnsteinStyleSheet.ensteinRed
                    textColor: "white"
                    hoverColor: "#ff4757"
                    Layout.alignment: Qt.AlignVCenter

                    Text {
                        text: "Connect"
                        anchors.centerIn: parent
                        color: "white"
                        font.pixelSize: 12
                        font.weight: Font.SemiBold
                    }

                    onClicked: {
                        homeWindow.isRobotConnected = true
                    }
                }

                CustomButton {
                    customWidth: 110
                    customHeight: 40
                    customColor: EnsteinStyleSheet.ensteinRed
                    textColor: "white"
                    hoverColor: "#ff4757"
                    Layout.alignment: Qt.AlignVCenter
                    
                    Text {
                        text: "Disconnect"
                        anchors.centerIn: parent
                        color: "white"
                        font.pixelSize: 12
                        font.weight: Font.SemiBold
                    }

                    onClicked: {
                        homeWindow.isRobotConnected = false
                    }
                }
            }
        }
   

        // Main content with tabs
        StackLayout 
        
        {
             id: viewStack
             Layout.fillWidth: true
             Layout.fillHeight: true
             currentIndex: homeWindow.currentViewIndex

           
            // Home Page with Background Image and Buttons
            Item {
                
                Image 
                
                {
                    id: splashImage
                    anchors.fill: parent
                    source: "qrc: qml/EnsteinSplash.png"
                    smooth: true
                    fillMode: Image.PreserveAspectCrop

                    // Overlay Rectangle to darken background if needed
                    Rectangle {
                        anchors.fill: parent
                        color: "transparent"
                    }
                }

                // Buttons on top of the image
                Row {
                    spacing: 18
                    anchors.left: parent.left
                    anchors.leftMargin: 70
                    anchors.verticalCenter: parent.verticalCenter


                    GridLayout {
                        columns: 2
                        rowSpacing: 28
                        columnSpacing: 28
                        anchors.verticalCenter: parent.verticalCenter
                    Layout.preferredHeight: 100
                    Layout.preferredWidth: 300
    
                    CustomButton {
                        customWidth: 120
                        customColor: EnsteinStyleSheet.primaryLightColor
                        Text {
                            text: "Open Project"
                            anchors.centerIn: parent
                        }
                        
                    }

                    CustomButton {
                        customWidth: 120
                        customColor: EnsteinStyleSheet.primaryLightColor
                        
                        Text {
                            text: "Save Project"
                            anchors.centerIn: parent
                        }
                    }

                    CustomButton {
                        customWidth: 120
                        customColor: EnsteinStyleSheet.primaryLightColor
                        Text {
                            text: "Create New Path"
                            anchors.centerIn: parent
                        }
                        onClicked: {
                         
                        }
                    }
                   CustomButton {
                        customWidth: 120
                        customColor: EnsteinStyleSheet.primaryLightColor
                        Text 
                        
                        {
                            text: "Open Path"
                            anchors.centerIn: parent
                        }

                        onClicked: {
                          homeWindow.currentViewIndex = 0
                          navigationTabs.currentIndex = 0
                        }
                    }
                    CustomButton {

                        customWidth: 120
                        customColor: EnsteinStyleSheet.primaryLightColor
                        
                        Text 
                        
                        {
                            text: "Save Path"
                            anchors.centerIn: parent
                        }
                        onClicked: {
                         
                        }
                    }
                    
                    CustomButton {
                        customWidth: 120
                        customColor: EnsteinStyleSheet.primaryLightColor
                        Text {
                            text: "Monitor"
                            anchors.centerIn: parent
                        }
                        onClicked: {
                         
                        }
                    }

            
                    // CustomButton {
                    //     customWidth: 120
                    //     customColor: EnsteinStyleSheet.primaryLightColor
                    //     Text {
                    //         text: "Path Builder"
                    //         anchors.centerIn: parent
                    //     }
                    //     onClicked: {
                    //       homeWindow.currentViewIndex = 1
                    //       navigationTabs.currentIndex = 1
                    //     }
                    // }
                    // CustomButton {
                    //     customWidth: 120
                    //     customColor: EnsteinStyleSheet.primaryLightColor
                    //     Text {
                    //         text: "Logic Builder"
                    //         anchors.centerIn: parent
                    //     }
                    //     onClicked: {
                    //       homeWindow.currentViewIndex = 2
                    //       navigationTabs.currentIndex = 2
                    //     }
                    // }
                    // CustomButton {
                    //     customWidth: 120
                    //     customColor: EnsteinStyleSheet.primaryLightColor
                    //     Text {
                    //         text: "I/O Setup"
                    //         anchors.centerIn: parent
                    //     }
                    //     onClicked: {
                    //       homeWindow.currentViewIndex = 4
                    //       navigationTabs.currentIndex = 4
                    //     }
                    // }
                    // }
                 }
                }
            }

           
        

                


            // Main view with split layout - Table on top, controls below
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 0

                // Top panel - Excel table
                Loader {
                    id: excelTableLoader
                    sourceComponent: excelTableComponent
                    Layout.fillWidth: true
                    Layout.preferredHeight: 300
                    active: false
                    Layout.leftMargin: 5

                    onLoaded: {
                       
                        console.log("Excel table loader completed");
                        
                        if (item) 
                        
                        {
                            // Set table model
                            Qt.callLater(function () {
                                item.tableModel = tableModel;
                            });

                            // Connect to motion control
                            if (motionControlLoader.item) {
                                console.log("Connecting ExcelTable to MotionControl");
                                motionControlLoader.item.excelTable = item;
                            }
                            if (typeof trajectoryPlanner !== "undefined") {
                                item.trajectoryPlanner = trajectoryPlanner;
                                console.log("TrajectoryPlanner connected to ExcelTable");
                            }
                        }
                        pathBuilderLoader.active = true;
                    }
                }

                // Bottom panel - Motion control
                Loader {
                    id: motionControlLoader
                    sourceComponent: motionControlComponent
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    active: false

                    onLoaded: {
                        console.log("Motion control loader completed");

                        // Connect headerLayout
                        if (headerLoader.item) {
                            var headerItem = headerLoader.item;
                            Qt.callLater(function () {
                                item.headerLayout = headerItem;
                            });
                            console.log("Connecting HeaderLayout to MotionControl");
                        } else {
                            console.error("Cannot connect HeaderLayout to MotionControl");
                        }

                        // Set trajectory planner directly in the loaded component
                        if (typeof trajectoryPlanner !== "undefined" && trajectoryPlanner !== null) {
                            item.trajectoryPlanner = trajectoryPlanner;
                            console.log("TrajectoryPlanner connected to MotionControl");
                        } else {
                            console.log("MotionControl loaded but trajectoryPlanner not available yet");
                        }

                        if (item && typeof tableModel !== "undefined") {
                            // Use a variable to break direct binding
                            var model = tableModel;
                            Qt.callLater(function () {
                                item.tableModel = model;
                            });
                            console.log("Table model connected to MotionControl");
                        }

                        // Connect to keyboard handler
                        if (keyboardHandlerLoader.item) {
                            keyboardHandlerLoader.item.motionControlPanel = item;
                            item.keyboardHandler = keyboardHandlerLoader.item;
                            console.log("MotionControlPanel connected to KeyboardHandler");
                        }

                        if (statusViewDialogLoader.item) {
                            item.statusView = statusViewDialogLoader.item;
                            console.log("Status dialog connected to MotionControl");
                        }
                        excelTableLoader.active = true;
                    }
                }
            }

            // Path Builder view
            Loader {
                id: pathBuilderLoader
                sourceComponent: pathBuilderComponent
                Layout.fillWidth: true
                Layout.fillHeight: true
                active: false

                onLoaded: {
                    console.log("Path Builder loader completed");
                    // Set trajectory planner directly in the loaded component
                    if (typeof trajectoryPlanner !== "undefined" && trajectoryPlanner !== null) {
                        item.trajectoryPlanner = trajectoryPlanner;
                        console.log("TrajectoryPlanner connected to PathBuilder");
                    } else {
                        console.log("PathBuilder loaded but trajectoryPlanner not available yet");
                    }

                    if (item && motionControlLoader.item) {
                        var dialog = motionControlLoader.item.statusViewDialog;
                        Qt.callLater(function () {
                            item.statusDialog = dialog;
                        });
                        console.log("Status dialog connected to PathBuilder");
                    }

                    // Connect to IO_Setup for cross-reference
                    if (item && ioSetupLoader.item && item.hasOwnProperty("setIOSetupPage")) {
                        item.setIOSetupPage(ioSetupLoader.item);
                        console.log("PathBuilder connected to IO_Setup for IO selection");
                    }

                    // Connect main component references
                    if (item && item.hasOwnProperty("setMainComponentReferences")) {
                        item.setMainComponentReferences(navigationTabs, motionControlLoader);
                        console.log("PathBuilder connected to main component references");
                    }

                    // Connect serial handler for I/O trigger signals
                    if (item && typeof serialHandler !== "undefined" && serialHandler !== null && item.hasOwnProperty("setSerialHandler")) {
                        item.setSerialHandler(serialHandler);
                        console.log("SerialHandler connected to PathBuilder for I/O triggers");
                    }

                    keyboardHandlerLoader.active = true;
                }
            }

            // Serial Monitor view
            Loader {
                id: serialMonitorLoader
                sourceComponent: serialMonitorComponent
                Layout.fillWidth: true
                Layout.fillHeight: true
                active: true

                onLoaded: {
                    console.log("Serial Monitor loader completed");

                    if (item) {
                        item.serialHandler = serialHandler;
                        console.log("SerialHandler connected to SerialMonitor");

                        if (pathBuilderLoader.item) {
                            item.pathBuilderPage = pathBuilderLoader.item;
                            console.log("PathBuilder connected to SerialMonitor");
                        }

                        if (motionControlLoader.item) {
                            item.statusDialog = motionControlLoader.item.statusDialog;
                            console.log("Status dialog connected to SerialMonitor");
                        }
                    }
                }
            }

            // I/O Setup view
            Loader {
                id: ioSetupLoader
                sourceComponent: io_setupComponent
                Layout.fillWidth: true
                Layout.fillHeight: true
                active: true

                onLoaded: {
                    console.log("I/O Setup loader completed");

                    if (item) {
                        console.log("I/O Setup component loaded successfully");

                        Qt.callLater(function () {
                            item.serialHandler = serialHandler;
                        });
                        item.ioSetupRoot = item;

                        // Connect the serial handler to IO_Setup
                        if (typeof serialHandler !== "undefined" && serialHandler !== null) {
                            item.serialHandler = serialHandler;
                            console.log("SerialHandler connected to IO_Setup");
                        }

                        // Connect PathBuilder reference to IO_Setup
                        if (pathBuilderLoader.item && pathBuilderLoader.item.hasOwnProperty("setIOSetupPage")) {
                            pathBuilderLoader.item.setIOSetupPage(item);
                            console.log("IO_Setup reference connected to PathBuilder");
                        }
                    }
                }
            }
        }


        Loader 
        
        {
            id: statusViewDialogLoader
            sourceComponent: statusViewDialog
            active: true
            Layout.fillWidth: true
            Layout.preferredHeight: 50
            onLoaded: {
                console.log("StatusViewDialog loader completed");
            }
        }
    }

    // Keyboard handler loader - global to ensure it captures all key events
    Loader {
        id: keyboardHandlerLoader
        sourceComponent: keyboardHandlerComponent
        active: false

        onLoaded: {
            console.log("Keyboard handler loaded");
            if (item) {
                // First set the motionControlPanel if available
                if (item && motionControlLoader.item) {
                    item.motionControlPanel = motionControlLoader.item;
                    motionControlLoader.item.keyboardHandler = item;
                    console.log("Connected motionControlPanel to KeyboardHandler");
                }
            }
        }
    }

}