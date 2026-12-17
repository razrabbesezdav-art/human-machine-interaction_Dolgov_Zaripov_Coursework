import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Page {
    id: myTestsPage

    property var stack: null
    property var testsData: []

    Rectangle {
        anchors.fill: parent
        color: "#f9fafb"

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 15

            RowLayout {
                Layout.fillWidth: true
                Label { text: "📋 Мои тесты"; font.pixelSize: 24; font.bold: true; color: "#1a3a8f" }
                Item { Layout.fillWidth: true }
            }

            GroupBox {
                title: "Фильтры"
                Layout.fillWidth: true
                RowLayout {
                    anchors.fill: parent
                    spacing: 15
                    ComboBox {
                        id: subjectFilter
                        model: ["Все предметы"].concat(testManager.getUniqueSubjects())
                        currentIndex: 0
                        Layout.fillWidth: true
                    }
                    ComboBox {
                        id: topicFilter
                        model: ["Все темы"].concat(testManager.getUniqueTopics())
                        currentIndex: 0
                        Layout.fillWidth: true
                    }
                    ComboBox {
                        id: difficultyFilter
                        model: ["Все уровни", "easy", "medium", "hard"]
                        currentIndex: 0
                        Layout.fillWidth: true
                    }
                    Button {
                        text: "Сбросить"
                        onClicked: {
                            subjectFilter.currentIndex = 0
                            topicFilter.currentIndex = 0
                            difficultyFilter.currentIndex = 0
                            loadTests()
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                color: "transparent"

                ListView {
                    id: testsList
                    anchors.fill: parent
                    model: testsData
                    clip: true
                    spacing: 10

                    delegate: Rectangle {
                        width: testsList.width
                        height: 170
                        color: "#ffffff"
                        radius: 8
                        border.color: "#e5e7eb"
                        border.width: 1

                        ColumnLayout {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 15
                            spacing: 10

                            RowLayout {
                                Layout.fillWidth: true
                                Label {
                                    text: modelData.title || "Без названия"
                                    font.pixelSize: 18
                                    font.bold: true
                                    color: "#1a3a8f"
                                    Layout.fillWidth: true
                                }
                                Label {
                                    text: getDifficultyLabel(modelData.difficulty || "medium")
                                    font.pixelSize: 12
                                    color: getDifficultyColor(modelData.difficulty || "medium")
                                    background: Rectangle {
                                        color: getDifficultyColor(modelData.difficulty || "medium") + "20"
                                        radius: 4
                                    }
                                    padding: 5
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Label { text: "📚 " + (modelData.subject || ""); color: "#6b7280" }
                                Label { text: "📖 " + (modelData.topic || ""); color: "#6b7280" }
                                Label { text: "⏱️ " + (modelData.timeLimit || 30) + " мин"; color: "#6b7280" }
                                Label { text: "✅ Проходной: " + (modelData.passingScore || 70) + "%"; color: "#6b7280" }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Label { text: "Вопросов: " + (modelData.questions ? modelData.questions.length : 0); color: "#6b7280" }
                                Label { text: "Создан: " + (modelData.createdAt ? Qt.formatDate(new Date(modelData.createdAt), "dd.MM.yyyy") : ""); color: "#6b7280" }
                                Item { Layout.fillWidth: true }
                                Button {
                                    text: "Редактировать"
                                    onClicked: editTest(modelData)
                                }
                                Button {
                                    text: "Удалить"
                                    onClicked: deleteTest(modelData)
                                    background: Rectangle { color: parent.pressed ? "#dc2626" : "#ef4444"; radius: 4 }
                                    contentItem: Text { text: parent.text; color: "white"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                                }
                            }
                        }
                    }

                    Label {
                        anchors.centerIn: parent
                        text: testsData.length === 0 ? "Нет тестов. Создайте первый тест!" : "Тесты не найдены"
                        color: "#9ca3af"
                        font.pixelSize: 16
                        visible: testsData.length === 0
                    }
                }
            }

            Label {
                text: "Папка хранения: " + testManager.testsDir
                font.pixelSize: 11
                color: "#9ca3af"
                Layout.alignment: Qt.AlignHCenter
            }
        }
    }

    Component.onCompleted: loadTests()

    Connections { target: subjectFilter;    function onCurrentIndexChanged() { loadTests() } }
    Connections { target: topicFilter;      function onCurrentIndexChanged() { loadTests() } }
    Connections { target: difficultyFilter; function onCurrentIndexChanged() { loadTests() } }

    function loadTests() {
        var subject    = subjectFilter.currentIndex    > 0 ? subjectFilter.currentText    : ""
        var topic      = topicFilter.currentIndex      > 0 ? topicFilter.currentText      : ""
        var difficulty = difficultyFilter.currentIndex > 0 ? difficultyFilter.currentText : ""

        var raw = testManager.getFilteredTests(subject, topic, difficulty)
        console.log("getFilteredTests вернул элементов:", raw.length)

        var arr = []
        for (var i = 0; i < raw.length; i++) {
            var o = raw[i]
            arr.push({
                title:        (o["title"] || "").trim(),
                subject:      (o["subject"] || "").trim(),
                topic:        (o["topic"] || "").trim(),
                timeLimit:    o["timeLimit"] || 30,
                passingScore: o["passingScore"] || 70,
                difficulty:   (o["difficulty"] || "medium").trim(),
                questions:    o["questions"] || [],
                createdAt:    (o["createdAt"] || "").trim()
            })
        }

        // Принудительное обновление: сначала очищаем, потом заполняем
        testsData = []
        testsData = arr

        console.log("testsData обновлён, элементов:", testsData.length)
    }

    function getDifficultyLabel(d) {
        return d === "easy" ? "Лёгкий" : d === "medium" ? "Средний" : d === "hard" ? "Сложный" : d
    }
    function getDifficultyColor(d) {
        return d === "easy" ? "#10b981" : d === "medium" ? "#f59e0b" : d === "hard" ? "#ef4444" : "#6b7280"
    }

    function editTest(testData) {
        var fn = testData.title.replace(/ /g, "_").replace(/[^a-zA-Zа-яА-Я0-9_]/g, "")
        if (stack) {
            stack.push(Qt.resolvedUrl("CreateTestPage.qml"), { stack: stack, testFileName: fn })
        }
    }

    function deleteTest(t) { deleteConfirmDialog.testData = t; deleteConfirmDialog.open() }

    Dialog {
        id: deleteConfirmDialog
        title: "Подтверждение удаления"
        modal: true
        anchors.centerIn: parent
        property var testData: null
        ColumnLayout {
            anchors.fill: parent
            spacing: 15
            Label {
                text: "Удалить тест \"" + (deleteConfirmDialog.testData ? deleteConfirmDialog.testData.title : "") + "\"?"
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
            }
            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 10
                Button { text: "Отмена"; onClicked: deleteConfirmDialog.close() }
                Button {
                    text: "Удалить"
                    background: Rectangle { color: parent.pressed ? "#dc2626" : "#ef4444"; radius: 4 }
                    contentItem: Text { text: parent.text; color: "white"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    onClicked: {
                        if (deleteConfirmDialog.testData) {
                            var fn = deleteConfirmDialog.testData.title.replace(/ /g, "_").replace(/[^a-zA-Zа-яА-Я0-9_]/g, "")
                            if (testManager.deleteTest(fn)) loadTests()
                        }
                        deleteConfirmDialog.close()
                    }
                }
            }
        }
    }

    Connections {
        target: testManager
        function onTestCreated() { loadTests() }
        function onTestDeleted() { loadTests() }
        function onTestSaved()   { loadTests() }
    }
}