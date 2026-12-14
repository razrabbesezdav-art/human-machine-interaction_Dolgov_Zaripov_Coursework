import QtQuick
import QtQuick.Controls

Page {
    id: teacherPage

    Rectangle {
        anchors.fill: parent
        color: "#f5f5f5"

        Label {
            text: "Главный экран преподавателя"
            font.pixelSize: 32
            font.bold: true
            color: "#1a3a8f"
            anchors.centerIn: parent
        }

        Button {
            text: "Выйти"
            anchors.bottom: parent.bottom
            anchors.right: parent.right
            anchors.margins: 20
            onClicked: {
                userManager.logout()
                stackView.pop()
            }
        }
    }
}