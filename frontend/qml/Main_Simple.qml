import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: mainWindow
    visible: true
    width: 1024
    height: 768
    title: "Enstein Robot Studio"

    Rectangle {
        anchors.fill: parent
        color: "#f0f0f0"

        ColumnLayout 
        
        {

            anchors.fill: parent
            anchors.margins: 20
            spacing: 10

            Text 
            
            {
                text: "Enstein Robot Studio"
                font.pixelSize: 28
                font.bold: true
                color: "#333333"
                Layout.alignment: Qt.AlignHCenter
            }

            Rectangle 
            
            {

                height: 2
                Layout.fillWidth: true
                color: "#cccccc"

            }

            Text 
            
            {
                text: "Qt6 UI Application"
                font.pixelSize: 16
                color: "#666666"
                Layout.alignment: Qt.AlignHCenter
            }

            RowLayout 
            
            {
                spacing: 10
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: 20

                Button {
                    text: "Start"
                    implicitWidth: 100
                    implicitHeight: 40
                    onClicked: {
                        console.log("Start button clicked")
                    }
                }

                Button {
                    text: "Stop"
                    implicitWidth: 100
                    implicitHeight: 40
                    onClicked: {
                        console.log("Stop button clicked")
                    }
                }

                Button {
                    text: "Quit"
                    implicitWidth: 100
                    implicitHeight: 40
                    onClicked: {
                        Qt.quit()
                    }
                }
            }

            Rectangle {
                Layout.fillHeight: true
                Layout.fillWidth: true
                color: "#ffffff"
                border.color: "#dddddd"
                border.width: 1

                Text {
                    anchors.centerIn: parent
                    text: "Robot Status: Ready"
                    font.pixelSize: 14
                    color: "#333333"
                }
            }
        }
    }
}
