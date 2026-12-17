import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Page {
    id: statisticsPage

    Rectangle {
        anchors.fill: parent
        color: "#f9fafb"

        ColumnLayout {
            anchors.centerIn: parent
            spacing: 20

            Label {
                text: "📊 Статистика"
                font.pixelSize: 24
                font.bold: true
                color: "#1a3a8f"
                Layout.alignment: Qt.AlignHCenter
            }

            Label {
                text: "Здесь будет статистика успеваемости группы"
                font.pixelSize: 16
                color: "#6b7280"
                Layout.alignment: Qt.AlignHCenter
            }
        }
    }
}