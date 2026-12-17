import QtQuick
import QtQuick.Controls

Page {
    id: statisticsPage

    Rectangle {
        anchors.fill: parent
        color: "#f5f5f5"

        Label {
            text: "📊 Статистика"
            font.pixelSize: 32
            font.bold: true
            color: "#1a3a8f"
            anchors.centerIn: parent
        }
    }
}