import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * @brief SpeedSlider - Industrial grade speed control slider component
 * @details Provides a reliable, reusable speed control slider with validation,
 *          visual feedback, and industrial-grade error handling
 */
Slider {
    id: root

    // Public properties for configuration
    property alias tooltipText: toolTip.text
    property alias tooltipDelay: toolTip.delay
    property real minimumValue: 1.0     // Minimum speed percentage
    property real maximumValue: 100.0   // Maximum speed percentage
    property real defaultValue: 50.0    // Default speed percentage
    property bool enableConsoleLogging: true  // Enable debug logging
    property color primaryColor: "#E31837"     // Primary brand color
    property color backgroundColor: "#bdbebf"  // Background track color
    property color handleColor: "#f6f6f6"      // Handle color
    property color handleBorderColor: "#bdbebf" // Handle border color
    
    // Expose the value property for external access
    property alias currentValue: root.value

    // Signals for external handling
    signal speedChanged(real newValue)
    signal speedValidationFailed(real attemptedValue, string reason)

    // Core slider properties
    Layout.fillWidth: true
    Layout.alignment: Qt.AlignVCenter
    from: minimumValue
    to: maximumValue
    value: defaultValue
    stepSize: 1 // Integer steps for precise control
    height: 20

    // Industrial-grade reliability settings
    enabled: true
    wheelEnabled: true
    live: true // Immediate feedback is critical for safety

    // Input validation and safety checks
    onValueChanged: {
        var clampedValue = value;
        var wasChanged = false;

        // Enforce minimum bounds
        if (value < minimumValue) {
            clampedValue = minimumValue;
            wasChanged = true;
            if (enableConsoleLogging) {
                console.warn("SpeedSlider: Value " + value + " below minimum " + minimumValue + ", clamped to minimum");
            }
            speedValidationFailed(value, "Below minimum threshold");
        }

        // Enforce maximum bounds
        if (value > maximumValue) {
            clampedValue = maximumValue;
            wasChanged = true;
            if (enableConsoleLogging) {
                console.warn("SpeedSlider: Value " + value + " above maximum " + maximumValue + ", clamped to maximum");
            }
            speedValidationFailed(value, "Above maximum threshold");
        }

        // Apply clamped value if needed
        if (wasChanged) {
            value = clampedValue;
            return; // Prevent recursive calls
        }

        // Log successful changes for debugging
        if (enableConsoleLogging) {
            console.log("SpeedSlider: Speed changed to " + value + "%");
        }

        // Emit signal for external handlers
        speedChanged(value);
    }

    // Tooltip for user guidance
    ToolTip {
        id: toolTip
        text: "Drag to adjust robot speed (1-100%)"
        delay: 1000
        visible: root.hovered
        timeout: 5000 // Auto-hide after 5 seconds
    }

    // Custom background styling for industrial appearance
    background: Rectangle {
        x: root.leftPadding
        y: root.topPadding + root.availableHeight / 2 - height / 2
        width: root.availableWidth
        height: 4
        radius: 2
        color: root.backgroundColor
        
        // Progress indicator
        Rectangle {
            width: root.visualPosition * parent.width
            height: parent.height
            color: root.primaryColor
            radius: 2

            // Smooth animation for visual feedback
            Behavior on width {
                NumberAnimation {
                    duration: 100
                    easing.type: Easing.OutQuad
                }
            }
        }
    }

    // Custom handle styling for precise control
    handle: Rectangle {
        x: root.leftPadding + root.visualPosition * (root.availableWidth - width)
        y: root.topPadding + root.availableHeight / 2 - height / 2
        width: 20
        height: 20
        radius: 10
        color: root.pressed ? "#d0d0d0" : root.handleColor
        border.color: root.pressed ? root.primaryColor : root.handleBorderColor
        border.width: root.pressed ? 2 : 1

        // Visual feedback animations
        Behavior on color {
            ColorAnimation {
                duration: 150
                easing.type: Easing.OutQuad
            }
        }

        Behavior on border.color {
            ColorAnimation {
                duration: 150
                easing.type: Easing.OutQuad
            }
        }

        // Hover effect for better user feedback
        scale: root.hovered ? 1.1 : 1.0
        Behavior on scale {
            NumberAnimation {
                duration: 100
                easing.type: Easing.OutQuad
            }
        }
    }

    // Public methods for external control
    function setSpeed(newSpeed) {
        if (newSpeed >= minimumValue && newSpeed <= maximumValue) {
            value = newSpeed;
            return true;
        } else {
            if (enableConsoleLogging) {
                console.error("SpeedSlider: setSpeed() failed - value " + newSpeed + " out of range [" + minimumValue + ", " + maximumValue + "]");
            }
            speedValidationFailed(newSpeed, "Value out of valid range");
            return false;
        }
    }

    function resetToDefault() {
        setSpeed(defaultValue);
    }

    function getCurrentSpeed() {
        return value;
    }

    // Component initialization
    Component.onCompleted: {
        if (enableConsoleLogging) {
            console.log("SpeedSlider: Component initialized with range [" + minimumValue + ", " + maximumValue + "], default: " + defaultValue);
        }
    }
}
