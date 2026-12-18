import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Page {
    id: availableTestsPage
    property var stack: null
    property var selectedTest: null

    Rectangle {
        anchors.fill: parent
        color: "#f9fafb"

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 15

            GroupBox {
                title: "Поиск и фильтры"
                Layout.fillWidth: true
                ColumnLayout {
                    anchors.fill: parent
                    spacing: 10
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10
                        TextField {
                            id: searchField
                            Layout.fillWidth: true
                            placeholderText: "🔍 Поиск по названию теста..."
                            onTextChanged: applyFilters()
                        }
                        Button {
                            text: "Сбросить"
                            onClicked: {
                                searchField.text = ""
                                subjectFilter.currentIndex = 0
                                topicFilter.currentIndex = 0
                                difficultyFilter.currentIndex = 0
                                typeFilter.currentIndex = 0
                                applyFilters()
                            }
                        }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10
                        ComboBox { id: subjectFilter; model: ["Все предметы"].concat(testManager.getUniqueSubjects()); Layout.fillWidth: true; onCurrentIndexChanged: applyFilters() }
                        ComboBox { id: topicFilter; model: ["Все темы"].concat(testManager.getUniqueTopics()); Layout.fillWidth: true; onCurrentIndexChanged: applyFilters() }
                        ComboBox { id: difficultyFilter; model: ["Все уровни", "easy", "medium", "hard"]; Layout.fillWidth: true; onCurrentIndexChanged: applyFilters() }
                        ComboBox { id: typeFilter; model: ["Все типы вопросов", "Одиночный выбор", "Множественный выбор", "Открытый ответ"]; Layout.fillWidth: true; onCurrentIndexChanged: applyFilters() }
                    }
                }
            }

            ListView {
                id: testsList
                Layout.fillWidth: true
                Layout.fillHeight: true
                model: testListModel
                clip: true
                spacing: 10
                ScrollBar.vertical: ScrollBar {
                    policy: ScrollBar.AsNeeded
                    contentItem: Rectangle { implicitWidth: 8; radius: 4; color: "#1a3a8f"; opacity: 0.5 }
                }

                delegate: Rectangle {
                    width: testsList.width
                    height: 130
                    color: "white"
                    radius: 8
                    border.color: "#e5e7eb"
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 14
                        spacing: 6
                        RowLayout {
                            Layout.fillWidth: true
                            Label { text: model.title; font.pixelSize: 17; font.bold: true; color: "#1a3a8f"; elide: Text.ElideRight; Layout.fillWidth: true }
                            Rectangle {
                                color: diffColor(model.difficulty); opacity: 0.15; radius: 4
                                implicitWidth: diffLabel.implicitWidth + 14; implicitHeight: 24
                                Label { id: diffLabel; anchors.centerIn: parent; text: diffName(model.difficulty); font.pixelSize: 12; font.bold: true; color: diffColor(model.difficulty) }
                            }
                        }
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 15
                            Label { text: "📚 " + (model.subject || "Без предмета"); color: "#6b7280"; font.pixelSize: 13 }
                            Label { text: "📖 " + (model.topic || "Без темы"); color: "#6b7280"; font.pixelSize: 13; elide: Text.ElideRight; Layout.maximumWidth: 220 }
                            Label { text: "⏱️ " + model.timeLimit + " мин"; color: "#6b7280"; font.pixelSize: 13 }
                            Label { text: "❓ " + model.questionsCount + " вопр."; color: "#6b7280"; font.pixelSize: 13 }
                            Label { text: "✅ Проходной: " + model.passingScore + "%"; color: "#6b7280"; font.pixelSize: 13 }
                        }
                        RowLayout {
                            Layout.fillWidth: true
                            Label {
                                text: model.attempts > 0 ? "Попыток: " + model.attempts + " · Лучший: " + model.bestPercent + "%" : "Ещё не пройден"
                                font.pixelSize: 13; font.bold: model.attempts > 0
                                color: model.attempts > 0 ? "#059669" : "#9ca3af"
                            }
                            Item { Layout.fillWidth: true }
                            Button {
                                text: "Начать тест"
                                highlighted: true
                                onClicked: {
                                    selectedTest = {
                                        fileName: model.fileName, title: model.title,
                                        subject: model.subject, topic: model.topic,
                                        timeLimit: model.timeLimit, passingScore: model.passingScore,
                                        questionsCount: model.questionsCount
                                    }
                                    startDialog.open()
                                }
                            }
                        }
                    }
                }

                Label {
                    anchors.centerIn: parent
                    visible: testsList.count === 0
                    text: "Тесты не найдены.\nИзмените фильтры или дождитесь, пока преподаватель создаст тест."
                    horizontalAlignment: Text.AlignHCenter
                    color: "#9ca3af"; font.pixelSize: 15
                }
            }
        }
    }

    Dialog {
        id: startDialog
        title: "Начать тест?"
        modal: true
        anchors.centerIn: parent
        width: 440
        standardButtons: Dialog.Ok | Dialog.Cancel
        ColumnLayout {
            anchors.fill: parent
            spacing: 8
            Label { text: selectedTest ? selectedTest.title : ""; font.pixelSize: 16; font.bold: true; color: "#1a3a8f"; wrapMode: Text.WordWrap; Layout.fillWidth: true }
            Label { text: "Предмет: " + (selectedTest ? selectedTest.subject : ""); color: "#374151" }
            Label { text: "Тема: " + (selectedTest ? selectedTest.topic : ""); color: "#374151" }
            Label { text: "⏱️ Время: " + (selectedTest ? selectedTest.timeLimit : 0) + " минут"; color: "#374151" }
            Label { text: "❓ Вопросов: " + (selectedTest ? selectedTest.questionsCount : 0); color: "#374151" }
            Label { text: "✅ Проходной балл: " + (selectedTest ? selectedTest.passingScore : 0) + "%"; color: "#374151" }
            Label { text: "Таймер запустится сразу после подтверждения."; font.pixelSize: 12; color: "#f59e0b"; Layout.topMargin: 5 }
        }
        Component.onCompleted: {
            standardButton(Dialog.Ok).text = "Начать"
            standardButton(Dialog.Cancel).text = "Отмена"
        }
        onAccepted: {
            if (stack && selectedTest)
                stack.push(Qt.resolvedUrl("TestTakingPage.qml"), { stack: stack, testFileName: selectedTest.fileName, testTitle: selectedTest.title })
        }
    }

    Component.onCompleted: applyFilters()

    function applyFilters() {
        var types = ["", "single", "multiple", "text"]
        testListModel.setFilters(
            subjectFilter.currentIndex > 0 ? subjectFilter.currentText : "",
            topicFilter.currentIndex > 0 ? topicFilter.currentText : "",
            difficultyFilter.currentIndex > 0 ? difficultyFilter.currentText : "",
            searchField.text.trim(),
            types[typeFilter.currentIndex] || ""
        )
    }

    function diffName(d) { return d === "easy" ? "Лёгкий" : d === "hard" ? "Сложный" : "Средний" }
    function diffColor(d) { return d === "easy" ? "#10b981" : d === "hard" ? "#ef4444" : "#f59e0b" }
}
