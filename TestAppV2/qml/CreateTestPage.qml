import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Page {
    id: createTestPage

    Rectangle {
        anchors.fill: parent
        color: "#f9fafb"

        ColumnLayout {
            anchors.centerIn: parent
            spacing: 20

            Label {
                text: "➕ Создать новый тест"
                font.pixelSize: 24
                font.bold: true
                color: "#1a3a8f"
                Layout.alignment: Qt.AlignHCenter
            }

            Label {
                text: "Здесь будет форма создания теста"
                font.pixelSize: 16
                color: "#6b7280"
                Layout.alignment: Qt.AlignHCenter
            }

            // Демонстрация работы TestManager
            Button {
                text: "Создать тест (демо)"
                implicitWidth: 200
                implicitHeight: 45
                font.pixelSize: 14

                background: Rectangle {
                    color: parent.pressed ? "#0d2560" : "#1a3a8f"
                    radius: 6
                }

                contentItem: Text {
                    text: parent.text
                    color: "white"
                    font.pixelSize: 14
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                onClicked: {
                    testManager.createTest("Демо тест", "Математика", "Алгебра")
                }
            }

            Connections {
                target: testManager

                function onTestCreated(title) {
                    console.log("Тест создан:", title)
                    // TODO: показать уведомление
                }

                function onErrorOccurred(message) {
                    console.log("Ошибка:", message)
                    // TODO: показать ошибку
                }
            }
        }
    }
}