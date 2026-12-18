import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Page {
    id: statisticsPage

    property var stack: null

    Component.onCompleted: {
        console.log("=== Открыт StatisticsPage ===")
        if (statisticsManager) {
            statisticsManager.refreshData()
        }
    }

    Rectangle {
        anchors.fill: parent
        color: "#f5f5f5"

        // Используем обычный Column вместо ColumnLayout для надёжности
        Column {
            anchors.fill: parent
            anchors.margins: 30
            spacing: 20

            // Заголовок
            Label {
                text: "📊 Статистика тестирования"
                font.pixelSize: 28
                font.bold: true
                color: "#1a3a8f"
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
            }

            // Кнопка обновления
            Button {
                text: "🔄 Обновить данные"
                font.pixelSize: 14
                width: 200
                height: 40
                anchors.horizontalCenter: parent.horizontalCenter
                background: Rectangle { color: parent.pressed ? "#1d4ed8" : "#2563eb"; radius: 6 }
                contentItem: Text { text: parent.text; color: "white"; font.pixelSize: 14; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                onClicked: statisticsManager.refreshData()
            }

            // Основная область
            Row {
                width: parent.width
                height: parent.height - 120
                spacing: 30

                // Левая часть — прогресс-бары
                Rectangle {
                    width: parent.width - 310
                    height: parent.height
                    color: "white"
                    radius: 8
                    border.color: "#e5e7eb"
                    border.width: 1

                    Column {
                        anchors.fill: parent
                        anchors.margins: 20
                        spacing: 25

                        Label {
                            text: "Распределение ответов"
                            font.pixelSize: 18
                            font.bold: true
                            color: "#1a3a8f"
                            width: parent.width
                        }

                        // Правильные
                        Column {
                            width: parent.width
                            spacing: 8

                            Row {
                                width: parent.width
                                Label { text: "Правильные"; font.pixelSize: 14; color: "#374151" }
                                Item { width: parent.width - 100; height: 1 }
                                Label {
                                    text: statisticsManager ? statisticsManager.correctCount : 0
                                    font.pixelSize: 14
                                    font.bold: true
                                    color: "#10b981"
                                }
                            }

                            Rectangle {
                                width: parent.width
                                height: 24
                                color: "#e5e7eb"
                                radius: 4

                                Rectangle {
                                    height: parent.height
                                    color: "#10b981"
                                    radius: 4
                                    width: {
                                        if (!statisticsManager) return 0
                                        var total = statisticsManager.correctCount + statisticsManager.wrongCount + statisticsManager.partialCount
                                        if (total === 0) return 0
                                        return parent.width * (statisticsManager.correctCount / total)
                                    }
                                }
                            }
                        }

                        // Неправильные
                        Column {
                            width: parent.width
                            spacing: 8

                            Row {
                                width: parent.width
                                Label { text: "Неправильные"; font.pixelSize: 14; color: "#374151" }
                                Item { width: parent.width - 120; height: 1 }
                                Label {
                                    text: statisticsManager ? statisticsManager.wrongCount : 0
                                    font.pixelSize: 14
                                    font.bold: true
                                    color: "#dc2626"
                                }
                            }

                            Rectangle {
                                width: parent.width
                                height: 24
                                color: "#e5e7eb"
                                radius: 4

                                Rectangle {
                                    height: parent.height
                                    color: "#dc2626"
                                    radius: 4
                                    width: {
                                        if (!statisticsManager) return 0
                                        var total = statisticsManager.correctCount + statisticsManager.wrongCount + statisticsManager.partialCount
                                        if (total === 0) return 0
                                        return parent.width * (statisticsManager.wrongCount / total)
                                    }
                                }
                            }
                        }

                        // Пропущенные
                        Column {
                            width: parent.width
                            spacing: 8

                            Row {
                                width: parent.width
                                Label { text: "Пропущенные"; font.pixelSize: 14; color: "#374151" }
                                Item { width: parent.width - 110; height: 1 }
                                Label {
                                    text: statisticsManager ? statisticsManager.partialCount : 0
                                    font.pixelSize: 14
                                    font.bold: true
                                    color: "#f59e0b"
                                }
                            }

                            Rectangle {
                                width: parent.width
                                height: 24
                                color: "#e5e7eb"
                                radius: 4

                                Rectangle {
                                    height: parent.height
                                    color: "#f59e0b"
                                    radius: 4
                                    width: {
                                        if (!statisticsManager) return 0
                                        var total = statisticsManager.correctCount + statisticsManager.wrongCount + statisticsManager.partialCount
                                        if (total === 0) return 0
                                        return parent.width * (statisticsManager.partialCount / total)
                                    }
                                }
                            }
                        }
                    }
                }

                // Правая часть — карточки
                Column {
                    width: 280
                    height: parent.height
                    spacing: 15

                    Rectangle {
                        width: parent.width
                        height: 80
                        color: "white"
                        radius: 8
                        border.color: "#e5e7eb"
                        border.width: 1

                        Row {
                            anchors.fill: parent
                            anchors.margins: 15
                            spacing: 15

                            Rectangle { width: 20; height: 20; color: "#10b981"; radius: 4 }

                            Column {
                                width: parent.width - 35
                                spacing: 4
                                y: 5

                                Label { text: "Правильные ответы"; font.pixelSize: 14; color: "#374151" }
                                Label {
                                    text: statisticsManager ? statisticsManager.correctCount : 0
                                    font.pixelSize: 24
                                    font.bold: true
                                    color: "#10b981"
                                }
                            }
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: 80
                        color: "white"
                        radius: 8
                        border.color: "#e5e7eb"
                        border.width: 1

                        Row {
                            anchors.fill: parent
                            anchors.margins: 15
                            spacing: 15

                            Rectangle { width: 20; height: 20; color: "#dc2626"; radius: 4 }

                            Column {
                                width: parent.width - 35
                                spacing: 4
                                y: 5

                                Label { text: "Неправильные ответы"; font.pixelSize: 14; color: "#374151" }
                                Label {
                                    text: statisticsManager ? statisticsManager.wrongCount : 0
                                    font.pixelSize: 24
                                    font.bold: true
                                    color: "#dc2626"
                                }
                            }
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: 80
                        color: "white"
                        radius: 8
                        border.color: "#e5e7eb"
                        border.width: 1

                        Row {
                            anchors.fill: parent
                            anchors.margins: 15
                            spacing: 15

                            Rectangle { width: 20; height: 20; color: "#f59e0b"; radius: 4 }

                            Column {
                                width: parent.width - 35
                                spacing: 4
                                y: 5

                                Label { text: "Пропущенные ответы"; font.pixelSize: 14; color: "#374151" }
                                Label {
                                    text: statisticsManager ? statisticsManager.partialCount : 0
                                    font.pixelSize: 24
                                    font.bold: true
                                    color: "#f59e0b"
                                }
                            }
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: 80
                        color: "white"
                        radius: 8
                        border.color: "#e5e7eb"
                        border.width: 1

                        Row {
                            anchors.fill: parent
                            anchors.margins: 15
                            spacing: 15

                            Rectangle { width: 20; height: 20; color: "#1a3a8f"; radius: 4 }

                            Column {
                                width: parent.width - 35
                                spacing: 4
                                y: 5

                                Label { text: "Всего сессий"; font.pixelSize: 14; color: "#374151" }
                                Label {
                                    text: statisticsManager ? statisticsManager.totalSessions : 0
                                    font.pixelSize: 24
                                    font.bold: true
                                    color: "#1a3a8f"
                                }
                            }
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: 60
                        color: "#f0fdf4"
                        radius: 8
                        border.color: "#10b981"
                        border.width: 1

                        Label {
                            anchors.centerIn: parent
                            text: {
                                if (!statisticsManager) return "Менеджер не доступен"
                                var total = statisticsManager.correctCount + statisticsManager.wrongCount + statisticsManager.partialCount
                                if (total === 0) return "Нет данных"
                                return "Процент правильных: " + Math.round(statisticsManager.correctCount / total * 100) + "%"
                            }
                            font.pixelSize: 16
                            font.bold: true
                            color: "#10b981"
                        }
                    }
                }
            }
        }
    }
}