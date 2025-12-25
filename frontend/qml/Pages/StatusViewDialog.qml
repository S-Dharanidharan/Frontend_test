import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import enstein 1.0

Rectangle {
    id: statusDialog
    property string message: "Ok...!"

    width: parent.width
    height: 40

    color:EnsteinStyleSheet.secondaryLightColor

    onMessageChanged: {
        statusTimer.start()
    }

    Text {
        text: "STATUS: " + statusDialog.message
        anchors.left: parent.left
        anchors.leftMargin: 20
        anchors.verticalCenter: parent.verticalCenter
        color: EnsteinStyleSheet.blueprimaryColor
        font.pointSize: 12
        font.weight: Font.Bold
    }

    function openStatusDialog() {
        statusViewDialog.open()
    }

    Timer {
        id: statusTimer
            interval: 5000
            running: false
            repeat: false
            onTriggered: {
                statusDialog.message = "Ok...!";
                statusTimer.stop();
                if(statusViewDialog.opened){
                    statusViewDialog.close();
                }
            }
        }

    // Status Dialog
    Popup {
        id: statusViewDialog
        width: 350
        height: 200
        modal: true
        anchors.centerIn: Overlay.overlay
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside


        background: Rectangle {
            color: statusDialog.message.toLowerCase().includes("error") || statusDialog.message.toLowerCase().includes("fail") ? EnsteinStyleSheet.secondaryLightColor: EnsteinStyleSheet.secondaryDarkColor
            border.color: statusDialog.message.toLowerCase().includes("error") || statusDialog.message.toLowerCase().includes("fail") ? EnsteinStyleSheet.primaryLightColor : EnsteinStyleSheet.greenprimaryColor
            border.width: 2
            radius: 5
        }

        contentItem: ColumnLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 10

            Text {
                text: statusDialog.message.toLowerCase().includes("error") || statusDialog.message.toLowerCase().includes("fail") ? "Error" : "Status"
                font.bold: true
                font.pointSize: 12
                Layout.alignment: Qt.AlignHCenter
                color: EnsteinStyleSheet.primaryTextColor
            }

            // Simple scrollable text area for the message
            ScrollView {
                id: scrollView
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true

                background: Rectangle {
                color: EnsteinStyleSheet.secondaryDarkColor
                border.color: EnsteinStyleSheet.amberprimaryColor
                border.width: 2
                radius: 5
                anchors.centerIn: parent
                width: parent.width * 0.95
                height: parent.height * 0.95
                }

                TextArea {
                    text: statusDialog.message
                    wrapMode: Text.WordWrap
                    readOnly: true
                    background: null
                    selectByMouse: true
                    color: statusDialog.message.toLowerCase().includes("error") || statusDialog.message.toLowerCase().includes("fail") ? EnsteinStyleSheet.primaryColor : EnsteinStyleSheet.primaryTextColor
                    leftPadding: 20
                    font.weight: Font.DemiBold
                    font.pointSize: 12
                    topPadding: 30
                }
            }

            Button {
                text: "OK"
                Layout.alignment: Qt.AlignHCenter
                onClicked: statusViewDialog.close()
            }
        }
    }
}