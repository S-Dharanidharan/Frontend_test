// CustomPathSelector.qml
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Effects

Dialog {
    id: pathSelectorDialog
    title: "Select Path Type"
    modal: true
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

    width: 500
    height: 340

    // Define signals for parent components to connect to
    signal pathTypeSelected(bool isCartesianPath)

    // Current selection
    property bool cartesianSelected: true

    background: Rectangle {
        color: "white"
        radius: 10

        // Enhanced shadow
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowBlur: 3.0
            shadowColor: "#50000000"
            shadowHorizontalOffset: 0
            shadowVerticalOffset: 3
        }
    }

    // Header
    header: Rectangle {
        height: 60
        color: "#e31837"  // Enstein red
        radius: 10

        // Only round the top corners
        Rectangle {
            anchors {
                left: parent.left
                right: parent.right
                bottom: parent.bottom
            }
            height: parent.radius
            color: parent.color
        }

        Text {
            anchors.centerIn: parent
            text: "Select Path Type for New Trajectory"
            font.pixelSize: 18
            font.weight: Font.DemiBold
            color: "white"
        }
    }

    // Main content
    contentItem: Item {
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 20

            Text {
                text: "Choose the path planning method for your robot trajectory:"
                Layout.fillWidth: true
                font.pixelSize: 14
                wrapMode: Text.WordWrap
            }

            // Path type options
            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 20

                // Cartesian Path Option
                Rectangle {
                    id: cartesianOption
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 8
                    border.width: cartesianSelected ? 3 : 1
                    border.color: cartesianSelected ? "#e31837" : "#d0d0d0"
                    color: cartesianSelected ? "#fff8f8" : "white"

                    // Selection indicator in corner
                    Rectangle {
                        anchors.right: parent.right
                        anchors.top: parent.top
                        width: 30
                        height: 30
                        color: "#e31837"
                        visible: cartesianSelected

                        // Create a diagonal corner
                        Canvas {
                            anchors.fill: parent
                            onPaint: {
                                var ctx = getContext("2d");
                                ctx.fillStyle = "#e31837";
                                ctx.beginPath();
                                ctx.moveTo(0, 0);
                                ctx.lineTo(width, 0);
                                ctx.lineTo(width, height);
                                ctx.closePath();
                                ctx.fill();
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            text: "✓"
                            color: "white"
                            font.pixelSize: 16
                            font.bold: true
                            anchors.horizontalCenterOffset: 2
                            anchors.verticalCenterOffset: -2
                        }
                    }

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 15
                        spacing: 10

                        Text {
                            text: "Linear Controlled Path"
                            font.pixelSize: 16
                            font.bold: true
                            color: "#333333"
                            Layout.alignment: Qt.AlignHCenter
                        }

                        // Icon/illustration
                        Rectangle {
                            Layout.preferredHeight: 80
                            Layout.alignment: Qt.AlignHCenter
                            Layout.preferredWidth: 80
                            color: "transparent"

                            Canvas {
                                anchors.fill: parent
                                onPaint: {
                                    var ctx = getContext("2d");
                                    ctx.strokeStyle = "#e31837";
                                    ctx.lineWidth = 3;

                                    // Draw a straight line path
                                    ctx.beginPath();
                                    ctx.moveTo(10, 70);
                                    ctx.lineTo(70, 10);
                                    ctx.stroke();

                                    // Draw points
                                    ctx.fillStyle = "#e31837";
                                    ctx.beginPath();
                                    ctx.arc(10, 70, 5, 0, 2 * Math.PI);
                                    ctx.fill();

                                    ctx.beginPath();
                                    ctx.arc(70, 10, 5, 0, 2 * Math.PI);
                                    ctx.fill();
                                }
                            }
                        }

                        Text {
                            text: "• Precise, straight-line motion between waypoints\n• Predictable, direct paths\n• Best for structured environments\n• Follows exact Cartesian coordinates"
                            font.pixelSize: 12
                            color: "#555555"
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            cartesianSelected = true;
                        }
                    }
                }

                // Auto Path Option
                Rectangle {
                    id: autoOption
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 8
                    border.width: !cartesianSelected ? 3 : 1
                    border.color: !cartesianSelected ? "#9933cc" : "#d0d0d0"
                    color: !cartesianSelected ? "#fcf8ff" : "white"

                    // Selection indicator in corner
                    Rectangle {
                        anchors.right: parent.right
                        anchors.top: parent.top
                        width: 30
                        height: 30
                        color: "#9933cc"
                        visible: !cartesianSelected

                        // Create a diagonal corner
                        Canvas {
                            anchors.fill: parent
                            onPaint: {
                                var ctx = getContext("2d");
                                ctx.fillStyle = "#9933cc";
                                ctx.beginPath();
                                ctx.moveTo(0, 0);
                                ctx.lineTo(width, 0);
                                ctx.lineTo(width, height);
                                ctx.closePath();
                                ctx.fill();
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            text: "✓"
                            color: "white"
                            font.pixelSize: 16
                            font.bold: true
                            anchors.horizontalCenterOffset: 2
                            anchors.verticalCenterOffset: -2
                        }
                    }

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 15
                        spacing: 10

                        Text {
                            text: "Auto Path"
                            font.pixelSize: 16
                            font.bold: true
                            color: "#333333"
                            Layout.alignment: Qt.AlignHCenter
                        }

                        // Icon/illustration
                        Rectangle {
                            Layout.preferredHeight: 80
                            Layout.alignment: Qt.AlignHCenter
                            Layout.preferredWidth: 80
                            color: "transparent"

                            Canvas {
                                anchors.fill: parent
                                onPaint: {
                                    var ctx = getContext("2d");
                                    ctx.strokeStyle = "#9933cc";
                                    ctx.lineWidth = 3;

                                    // Draw a curved path
                                    ctx.beginPath();
                                    ctx.moveTo(10, 70);
                                    ctx.bezierCurveTo(30, 30, 50, 60, 70, 10);
                                    ctx.stroke();

                                    // Draw points
                                    ctx.fillStyle = "#9933cc";
                                    ctx.beginPath();
                                    ctx.arc(10, 70, 5, 0, 2 * Math.PI);
                                    ctx.fill();

                                    ctx.beginPath();
                                    ctx.arc(70, 10, 5, 0, 2 * Math.PI);
                                    ctx.fill();
                                }
                            }
                        }

                        Text {
                            text: "• Automatically finds optimal joint path\n• Smoother motion and energy efficient\n• Avoids singularities and joint limits\n• Optimized for robot's full range of motion"
                            font.pixelSize: 12
                            color: "#555555"
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            cartesianSelected = false;
                        }
                    }
                }
            }

            // Action buttons
            RowLayout {
                Layout.alignment: Qt.AlignRight
                spacing: 10

                Button {
                    text: "Cancel"
                    implicitWidth: 100

                    onClicked: {
                        pathSelectorDialog.reject();
                    }
                }

                Button {
                    text: "Continue"
                    implicitWidth: 100
                    highlighted: true

                    background: Rectangle {
                        color: parent.down ? "#c41439" : "#e31837"
                        radius: 4

                        layer.enabled: true
                        layer.effect: MultiEffect {
                            shadowEnabled: true
                            shadowBlur: 1.0
                            shadowColor: "#40000000"
                            shadowHorizontalOffset: 0
                            shadowVerticalOffset: 2
                        }
                    }

                    contentItem: Text {
                        text: parent.text
                        font.pixelSize: 14
                        color: "white"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    onClicked: {
                        // Emit signal with selected path type
                        pathSelectorDialog.pathTypeSelected(cartesianSelected);
                        pathSelectorDialog.accept();
                    }
                }
            }
        }
    }
}
