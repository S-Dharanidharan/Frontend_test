
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import enstein 1.0

FocusScope {
    id: keyboardHandler
    focus: keyboardControlEnabled && !isEditingInput
    anchors.fill: parent

    // Control when keyboard focus is needed
    property bool keyboardControlEnabled: false
    property bool isEditingInput: motionControlPanel && motionControlPanel.isEditing

    // Reference to the motion control panel to access its inputs
    property var motionControlPanel: null

    // Reference to the trajectory planner
    property var trajectoryPlanner: null

    // ADD SAFETY FLAG: Track if we're currently processing a move operation
    property bool isMoving: false

    // Step sizes for movements
    property double jointStepSize: 0.01  // Default joint movement in radians
    property double cartesianStepSize: 0.01  // Default cartesian movement in meters
    property double angularStepSize: 0.01  // Default angular movement in radians

    // Currently active key for modifying values
    property string activeKey: ""

    // Handle editing state changes - simply disable during editing
    onIsEditingInputChanged: {
        if (isEditingInput) {
            // Editing started - disable keyboard control
            disableKeyboardControl();
            console.log("KeyboardHandler: Editing started, keyboard control disabled");
        } else {
            // Editing ended - user can press robot control key to re-enable
            console.log("KeyboardHandler: Editing ended, press robot control key to re-enable");
        }
    }


    // Show active mode in UI - only when keyboard control is enabled
    Text {
        id: modeText
        anchors {
            top: parent.top
            right: parent.right
            margins: 50
        }
        color: keyboardHandler.keyboardControlEnabled ? "#2196F3" : "#999999"
        text: {
            if (!keyboardHandler.keyboardControlEnabled) {
                return "Keyboard Control: Disabled (Press 1-6, X, Y, Z, R, P, U to enable)"
            } else if (activeKey) {
                return "Controlling: " + (activeKey >= "1" && activeKey <= "6" ? "Joint " + activeKey : activeKey.toUpperCase())
            } else {
                return "Keyboard Control: Active (Use arrow keys to move)"
            }
        }
        font.pixelSize: 12
        font.bold: keyboardHandler.keyboardControlEnabled
        visible: true
    }

    // Change the input item to use KeyNavigation
    Item {
        id: keyEventHandler
        anchors.fill: parent
        focus: keyboardHandler.keyboardControlEnabled && !keyboardHandler.isEditingInput

        Keys.onPressed: function (event) {
            // Add debug log for all key presses
            console.log("KeyboardHandler.Inner: Key pressed - keyCode: " + event.key);

            // Check for space key immediately before any other processing
            if (event.key === Qt.Key_Space) {
                console.log("SPACE KEY DETECTED - EMERGENCY STOP");
                keyboardHandler.stopMovement();
                keyboardHandler.activeKey = "space";
                event.accepted = true;
                return;  // Exit immediately, don't process any other keys
            }

            // Check for escape key to disable keyboard control
            if (event.key === Qt.Key_Escape) {
                console.log("ESCAPE KEY - DISABLING KEYBOARD CONTROL");
                keyboardHandler.disableKeyboardControl();
                event.accepted = true;
                return;
            }

            if (event.key === Qt.Key_Return) {
                console.log("TEACHING WAYPOINT");
                keyboardHandler.enterMovement(event);
                keyboardHandler.activeKey = "enter";
                event.accepted = true;
                return;  // Exit immediately, don't process any other keys
            }

            // Detect mode keys (joint or cartesian) - auto-enable keyboard control
            if (!event.isAutoRepeat) {
                var modeChanged = false;

                // Check for joint control keys
                if (event.key >= Qt.Key_1 && event.key <= Qt.Key_6) {
                    keyboardHandler.enableKeyboardControl(); // Auto-enable when user starts robot control
                    keyboardHandler.activeKey = String.fromCharCode(event.key);
                    modeChanged = true;
                }

                // Check for cartesian control keys
                switch (event.key) {
                case Qt.Key_X:
                    keyboardHandler.enableKeyboardControl(); // Auto-enable when user starts robot control
                    keyboardHandler.activeKey = "x";
                    modeChanged = true;
                    break;
                case Qt.Key_Y:
                    keyboardHandler.enableKeyboardControl();
                    keyboardHandler.activeKey = "y";
                    modeChanged = true;
                    break;
                case Qt.Key_Z:
                    keyboardHandler.enableKeyboardControl();
                    keyboardHandler.activeKey = "z";
                    modeChanged = true;
                    break;
                case Qt.Key_R:
                    keyboardHandler.enableKeyboardControl();
                    keyboardHandler.activeKey = "roll";
                    modeChanged = true;
                    break;
                case Qt.Key_P:
                    keyboardHandler.enableKeyboardControl();
                    keyboardHandler.activeKey = "pitch";
                    modeChanged = true;
                    break;
                case Qt.Key_U:
                    keyboardHandler.enableKeyboardControl();
                    keyboardHandler.activeKey = "yaw";
                    modeChanged = true;
                    break;
                }

                if (modeChanged) {
                    console.log("Active control key: " + keyboardHandler.activeKey);
                }
            }

            // Process arrow keys for movement - only if space isn't the active key
            if (keyboardHandler.activeKey !== "" && keyboardHandler.activeKey !== "space") {
                var step = keyboardHandler.determineStepSize(event);

                if (event.key === Qt.Key_Up) {
                    console.log("Processing UP arrow with step: " + step);
                    keyboardHandler.incrementValue(keyboardHandler.activeKey, step);
                    event.accepted = true;
                } else if (event.key === Qt.Key_Down) {
                    console.log("Processing DOWN arrow with step: " + step);
                    keyboardHandler.incrementValue(keyboardHandler.activeKey, -step);
                    event.accepted = true;
                }
            }
        }

        Keys.onReleased: function (event) {
            // Also detect space key on release to ensure it's processed
            if (event.key === Qt.Key_Space) {
                console.log("SPACE KEY RELEASED - ENSURING ROBOT STOPPED");
                keyboardHandler.stopMovement();
                event.accepted = true;
            }
        }
    }

    function stopMovement() {
        if (trajectoryPlanner) {
            console.log("EMERGENCY STOP CALLED");
            trajectoryPlanner.stopExecution();
        }
    }

    function enterMovement(event) {
        if (event.modifiers & Qt.ShiftModifier) {
            motionControlPanel.teachCurrentIndex();
        } else {
            motionControlPanel.teachCurrentPosition();
        }
    }

    function determineStepSize(event) {
        // Adjust step size based on modifier keys
        var multiplier = 0.5;

        if (event.modifiers & Qt.ShiftModifier) {
            multiplier = 5.0;  // Shift for larger movements
        }
        if (event.modifiers & Qt.ControlModifier) {
            multiplier = 0.1;   // Ctrl for finer movements
        }

        // Return appropriate step size based on active key
        if (activeKey >= "1" && activeKey <= "6") {
            return jointStepSize * multiplier;
        } else if (activeKey === "x" || activeKey === "y" || activeKey === "z" || activeKey === "roll" || activeKey === "pitch" || activeKey === "yaw") {
            return cartesianStepSize * multiplier;
        } else {
            return angularStepSize * multiplier;
        }
    }

    function incrementValue(key, step) {
        if (!motionControlPanel) {
            console.error("Motion control panel reference not set");
            return;
        }

        // Handle joint controls (1-6)
        if (key >= "1" && key <= "6") {
            jogJoint(parseInt(key) - 1, step);
        } else {
            // Handle cartesian controls (x,y,z,roll,pitch,yaw)
            jogCartesian(key, step);
        }
    }

    function jogJoint(jointIndex, amount) {
        if (!trajectoryPlanner) {
            console.error("Trajectory planner reference not set");
            return;
        }

        // Scale by speed setting (convert from 0-100% to 0.0-1.0)
        var scaleFactor = 50.0 / 100.0;

        // Apply speed scaling to the amount
        var scaledAmount = amount * scaleFactor;

        // Get current joint positions directly from current values
        var currentPositions = getCurrentJointPositions();

        var waypoints = [];

        currentPositions[jointIndex] = currentPositions[jointIndex] + scaledAmount;

        // Create start waypoint (current position)
        var targetWaypoint = {
            "no": 0,
            "j1": currentPositions[0],
            "j2": currentPositions[1],
            "j3": currentPositions[2],
            "j4": currentPositions[3],
            "j5": currentPositions[4],
            "j6": currentPositions[5],
            "speed": parseFloat(0.5),
            "isCartesian": true,
            "pathType": "cartesian"
        };

        waypoints.push(targetWaypoint);

        // Execute the joint movement using current values
        console.log("Jogging joint " + (jointIndex + 1) + " by " + scaledAmount + " radians from current position: " + currentPositions[jointIndex]);

        trajectoryPlanner.planAutoPath(waypoints, true);
    }

    function jogCartesian(axis, amount) {
        if (!trajectoryPlanner) {
            console.error("Trajectory planner reference not set");
            return;
        }
        // Create small increments with proper scaling
        var increment = amount * 0.5;

        // Initialize increment values
        var dx = 0.0;
        var dy = 0.0;
        var dz = 0.0;
        var droll = 0.0;
        var dpitch = 0.0;
        var dyaw = 0.0;

        // Apply the increment to the appropriate axis
        switch (axis) {
        case "x":
            dx = increment;
            console.log("Jogging X by " + dx + " meters");
            break;
        case "y":
            dy = increment * 1.25;
            console.log("Jogging Y by " + dy + " meters");
            break;
        case "z":
            dz = increment;
            console.log("Jogging Z by " + dz + " meters");
            break;
        case "roll":
            // Use even smaller increments for rotations
            droll = increment * 1.0;
            console.log("Jogging Roll by " + droll + " radians");
            break;
        case "pitch":
            dpitch = increment * 1.0;
            console.log("Jogging Pitch by " + dpitch + " radians");
            break;
        case "yaw":
            dyaw = increment * 1.0;
            console.log("Jogging Yaw by " + dyaw + " radians");
            break;
        }

        // Execute the cartesian jog movement with incremental values
        if (droll !== 0 || dpitch !== 0 || dyaw !== 0) {
            trajectoryPlanner.jogRobot(dx, dy, dz, droll, dpitch, dyaw);
        } else {
            trajectoryPlanner.jogRobot(dx, dy, dz, 0.0, 0.0, 0.0);
        }
    }

    // Function to get numeric current joint positions
    function getCurrentJointPositions() {
        var positions = [];

        if (trajectoryPlanner) {
            // Get joint positions directly from trajectory planner
            try {
                positions = trajectoryPlanner.jointAngles;
            } catch (e) {
                console.error("Error getting joint positions from trajectory planner:", e);
                // Return zeros as fallback
                positions = [0, 0, 0, 0, 0, 0];
            }
        } else {
            console.error("Trajectory planner not available for getting joint positions");
            positions = [0, 0, 0, 0, 0, 0];
        }

        return positions;
    }

    // Function to get current cartesian pose
    function getCurrentCartesianPose() {
        var pose = [];

        if (trajectoryPlanner) {
            // Get joint positions and calculate FK
            try {
                var jointPositions = trajectoryPlanner.jointAngles;
                pose = trajectoryPlanner.calculateFK(jointPositions);
            } catch (e) {
                console.error("Error calculating FK from joint positions:", e);
                pose = [0, 0, 0, 0, 0, 0];
            }
        } else {
            console.error("Trajectory planner not available for calculating cartesian pose");
            pose = [0, 0, 0, 0, 0, 0];
        }

        return pose;
    }

    // Reset active key when focus is lost - but don't auto-refocus
    onActiveFocusChanged: {
        if (!activeFocus) {
            activeKey = "";
            console.log("KeyboardHandler lost focus");
            disableKeyboardControl();
        } else {
            enableKeyboardControl();
            console.log("KeyboardHandler gained focus");
        }
    }

    // Enable keyboard control when user presses robot control keys
    function enableKeyboardControl() {
        if (!isEditingInput) {
            keyboardControlEnabled = true;
            keyboardHandler.forceActiveFocus();
            motionControlPanel.statusView.message = "Keyboard control enabled for robot movement";
            console.log("Keyboard control enabled for robot movement");
        }
    }

    // Disable keyboard control when not needed
    function disableKeyboardControl() {
        keyboardControlEnabled = false;
        activeKey = "";
        motionControlPanel.statusView.message = "Keyboard control disabled";
        console.log("Keyboard control disabled");
    }

    onMotionControlPanelChanged: {
        if (motionControlPanel) {
            // Update trajectoryPlanner reference
            if (motionControlPanel.trajectoryPlanner) {
                trajectoryPlanner = motionControlPanel.trajectoryPlanner;
                console.log("TrajectoryPlanner updated from new motionControlPanel");
            }
        }
    }

    // Component initialization - don't force focus immediately
    Component.onCompleted: {
        console.log("KeyboardHandler component completed - keyboard control disabled by default");

        // Log if trajectoryPlanner is available at startup
        console.log("trajectoryPlanner available at startup:", trajectoryPlanner !== null);

        // Check for trajectoryPlanner availability
        if (motionControlPanel && motionControlPanel.trajectoryPlanner) {
            trajectoryPlanner = motionControlPanel.trajectoryPlanner;
            console.log("TrajectoryPlanner connected from motionControlPanel");
        } else {
            console.log("TrajectoryPlanner not available at startup, will check later");
        }
    }

    // Function to connect input validation to each input component
    function connectInputValidation() {
        if (!motionControlPanel) {
            console.error("Cannot connect input validation: Motion control panel not available");
            return;
        }

        console.log("Using keyboard handler with current values only");
    }
}
