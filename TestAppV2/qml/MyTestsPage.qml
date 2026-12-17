import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Page {
    id: myTestsPage

    Rectangle {
        anchors.fill: parent
        color: "#f9fafb"

        ColumnLayout {
            anchors.centerIn: parent
            spacing: 20

            Label {
                text: "📋 Мои тесты"
                font.pixelSize: 24
                font.bold: true
                color: "#1a3a8f"
                Layout.alignment: Qt.AlignHCenter
            }

            Label {
                text: "Здесь будет список созданных тестов"
                font.pixelSize: 16
                color: "#6b7280"
                Layout.alignment: Qt.AlignHCenter
            }

            Label {
                text: "Папка хранения: " + testManager.testsDir
                font.pixelSize: 12
                color: "#9ca3af"
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: 20
            }
        }
    }
}