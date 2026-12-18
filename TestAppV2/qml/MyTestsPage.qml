import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt.labs.platform as Platform

Page {
    id: myTestsPage
    property var stack: null
    property var testsData: []
    property string pendingExportTitle: ""

    Rectangle {
        anchors.fill: parent
        color: "#f9fafb"

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 15

            RowLayout {
                Layout.fillWidth: true
                Label {
                    text: "📋 Мои тесты"
                    font.pixelSize: 24
                    font.bold: true
                    color: "#1a3a8f"
                }
                Item { Layout.fillWidth: true }
                Button {
                    text: "📥 Импорт теста"
                    font.pixelSize: 13
                    implicitHeight: 38
                    background: Rectangle { color: parent.pressed ? "#0d2560" : "#1a3a8f"; radius: 6 }
                    contentItem: Text { text: parent.text; color: "white"; font.pixelSize: 13; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    onClicked: importDialog.open()
                }
            }

            GroupBox {
                title: "Фильтры"
                Layout.fillWidth: true
                RowLayout {
                    anchors.fill: parent
                    spacing: 15

                    ComboBox {
                        id: subjectFilter
                        Layout.fillWidth: true
                        currentIndex: 0
                        textRole: "label"
                        valueRole: "value"
                        model: [{ label: "Все предметы", value: "" }].concat(
                            testManager.getUniqueSubjects().map(function(s) {
                                return { label: s, value: s }
                            })
                        )
                    }

                    ComboBox {
                        id: topicFilter
                        Layout.fillWidth: true
                        currentIndex: 0
                        textRole: "label"
                        valueRole: "value"
                        model: [{ label: "Все темы", value: "" }].concat(
                            testManager.getUniqueTopics().map(function(t) {
                                return { label: t, value: t }
                            })
                        )
                    }

                    ComboBox {
                        id: difficultyFilter
                        Layout.fillWidth: true
                        currentIndex: 0
                        textRole: "label"
                        valueRole: "value"
                        model: [
                            { label: "Все уровни", value: "" },
                            { label: "Лёгкий",     value: "easy" },
                            { label: "Средний",    value: "medium" },
                            { label: "Сложный",    value: "hard" }
                        ]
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

                        ColumnLayout {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 15
                            spacing: 10

                            RowLayout {
                                Layout.fillWidth: true
                                Label { text: modelData.title || "Без названия"; font.pixelSize: 18; font.bold: true; color: "#1a3a8f"; Layout.fillWidth: true }
                                Label {
                                    text: getDifficultyLabel(modelData.difficulty || "medium")
                                    font.pixelSize: 12
                                    color: getDifficultyColor(modelData.difficulty || "medium")
                                    padding: 5
                                    background: Rectangle { color: getDifficultyColor(modelData.difficulty || "medium") + "20"; radius: 4 }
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
                                    text: "📤 Экспорт"
                                    font.pixelSize: 12
                                    implicitHeight: 32
                                    background: Rectangle { color: parent.pressed ? "#1d4ed8" : "#2563eb"; radius: 4 }
                                    contentItem: Text { text: parent.text; color: "white"; font.pixelSize: 12; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                                    onClicked: {
                                        myTestsPage.pendingExportTitle = modelData.title
                                        exportDialog.open()
                                    }
                                }

                                Button {
                                    text: "✏️ Редактировать"
                                    font.pixelSize: 12
                                    implicitHeight: 32
                                    background: Rectangle { color: parent.pressed ? "#1d4ed8" : "#2563eb"; radius: 4 }
                                    contentItem: Text { text: parent.text; color: "white"; font.pixelSize: 12; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                                    onClicked: editTest(modelData)
                                }

                                Button {
                                    text: "🗑️ Удалить"
                                    font.pixelSize: 12
                                    implicitHeight: 32
                                    background: Rectangle { color: parent.pressed ? "#991b1b" : "#dc2626"; radius: 4 }
                                    contentItem: Text { text: parent.text; color: "white"; font.pixelSize: 12; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                                    onClicked: deleteTest(modelData)
                                }
                            }
                        }
                    }

                    Label {
                        anchors.centerIn: parent
                        text: testsData.length === 0 ? "Нет тестов. Создайте первый тест или импортируйте из файла!" : "Тесты не найдены"
                        color: "#9ca3af"
                        font.pixelSize: 16
                        visible: testsData.length === 0
                    }
                }
            }

            Label { text: "Папка хранения: " + testManager.testsDir; font.pixelSize: 11; color: "#9ca3af"; Layout.alignment: Qt.AlignHCenter }
        }
    }

    Platform.FileDialog {
        id: exportDialog
        title: "Экспорт теста \"" + myTestsPage.pendingExportTitle + "\""
        nameFilters: ["JSON файлы (*.json)", "Все файлы (*)"]
        fileMode: Platform.FileDialog.SaveFile
        defaultSuffix: "json"
        folder: "file:///" + testManager.testsDir

        onAccepted: {
            var urlStr = exportDialog.file.toString()
            var filePath = urlStr
            if (filePath.startsWith("file:///")) {
                filePath = filePath.substring(8)
            } else if (filePath.startsWith("file://")) {
                filePath = filePath.substring(7)
            }
            filePath = decodeURIComponent(filePath)
            if (testManager.exportTest(myTestsPage.pendingExportTitle, filePath)) {
                successMessage.text = "Тест \"" + myTestsPage.pendingExportTitle + "\" успешно экспортирован!"
                successMessage.visible = true
                fadeTimer.restart()
            }
        }
    }

    Platform.FileDialog {
        id: importDialog
        title: "Импорт теста из файла"
        nameFilters: ["JSON файлы (*.json)", "Все файлы (*)"]
        fileMode: Platform.FileDialog.OpenFile
        folder: "file:///" + testManager.testsDir

        onAccepted: {
            var urlStr = importDialog.file.toString()
            var filePath = urlStr
            if (filePath.startsWith("file:///")) {
                filePath = filePath.substring(8)
            } else if (filePath.startsWith("file://")) {
                filePath = filePath.substring(7)
            }
            filePath = decodeURIComponent(filePath)
            if (testManager.importTest(filePath)) {
                refreshFilters()
                loadTests()
                successMessage.text = "Тест успешно импортирован!"
                successMessage.visible = true
                fadeTimer.restart()
            }
        }
    }

    Rectangle {
        id: successMessage
        property alias text: successLabel.text
        visible: false
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 30
        width: 400
        height: 50
        color: "#10b981"
        radius: 8
        Label { id: successLabel; anchors.centerIn: parent; color: "white"; font.pixelSize: 14; font.bold: true }
        Timer { id: fadeTimer; interval: 2500; onTriggered: successMessage.visible = false }
    }

    Dialog {
        id: deleteConfirmDialog
        title: "Подтверждение удаления"
        modal: true
        anchors.centerIn: parent
        property var testData: null
        ColumnLayout {
            anchors.fill: parent
            spacing: 15
            Label { text: "Удалить тест \"" + (deleteConfirmDialog.testData ? deleteConfirmDialog.testData.title : "") + "\"?"; Layout.fillWidth: true; wrapMode: Text.WordWrap }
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
                            if (testManager.deleteTest(deleteConfirmDialog.testData.title)) {
                                refreshFilters()
                                loadTests()
                            }
                        }
                        deleteConfirmDialog.close()
                    }
                }
            }
        }
    }

    Dialog {
        id: errorDialog
        property string errorText: ""
        title: "Ошибка"
        modal: true
        anchors.centerIn: parent
        width: 400
        Label { text: errorDialog.errorText; font.pixelSize: 14; wrapMode: Text.WordWrap; width: parent.width - 40 }
    }

    Component.onCompleted: loadTests()

    Connections { target: subjectFilter; function onCurrentIndexChanged() { loadTests() } }
    Connections { target: topicFilter; function onCurrentIndexChanged() { loadTests() } }
    Connections { target: difficultyFilter; function onCurrentIndexChanged() { loadTests() } }
    Connections {
        target: testManager
        function onErrorOccurred(message) { errorDialog.errorText = message; errorDialog.open() }
        function onTestCreated() { refreshFilters(); loadTests() }
        function onTestDeleted() { refreshFilters(); loadTests() }
        function onTestSaved() { refreshFilters(); loadTests() }
    }

    function currentSubject() {
        var idx = subjectFilter.currentIndex
        if (idx <= 0) return ""
        var m = subjectFilter.model
        if (idx < m.length && m[idx] && m[idx].value !== undefined)
            return m[idx].value
        return ""
    }

    function currentTopic() {
        var idx = topicFilter.currentIndex
        if (idx <= 0) return ""
        var m = topicFilter.model
        if (idx < m.length && m[idx] && m[idx].value !== undefined)
            return m[idx].value
        return ""
    }

    function currentDifficulty() {
        var idx = difficultyFilter.currentIndex
        if (idx <= 0) return ""
        var m = difficultyFilter.model
        if (idx < m.length && m[idx] && m[idx].value !== undefined)
            return m[idx].value
        return ""
    }

    function refreshFilters() {
        var curSubj = currentSubject()
        var curTopic = currentTopic()

        subjectFilter.model = [{ label: "Все предметы", value: "" }].concat(
            testManager.getUniqueSubjects().map(function(s) { return { label: s, value: s } })
        )
        topicFilter.model = [{ label: "Все темы", value: "" }].concat(
            testManager.getUniqueTopics().map(function(t) { return { label: t, value: t } })
        )

        var subjIdx = 0
        for (var i = 1; i < subjectFilter.model.length; i++)
            if (subjectFilter.model[i].value === curSubj) { subjIdx = i; break }
        subjectFilter.currentIndex = subjIdx

        var topicIdx = 0
        for (var j = 1; j < topicFilter.model.length; j++)
            if (topicFilter.model[j].value === curTopic) { topicIdx = j; break }
        topicFilter.currentIndex = topicIdx
    }

    function loadTests() {
        var subject = currentSubject()
        var topic   = currentTopic()
        var difficulty = currentDifficulty()

        var raw = testManager.getFilteredTests(subject, topic, difficulty)
        var arr = []
        for (var i = 0; i < raw.length; i++) {
            var o = raw[i]
            arr.push({
                title: (o["title"] || "").trim(),
                subject: (o["subject"] || "").trim(),
                topic: (o["topic"] || "").trim(),
                timeLimit: o["timeLimit"] || 30,
                passingScore: o["passingScore"] || 70,
                difficulty: (o["difficulty"] || "medium").trim(),
                questions: o["questions"] || [],
                createdAt: (o["createdAt"] || "").trim()
            })
        }
        testsData = []; testsData = arr
    }

    function getDifficultyLabel(d) { return d === "easy" ? "Лёгкий" : d === "medium" ? "Средний" : d === "hard" ? "Сложный" : d }
    function getDifficultyColor(d) { return d === "easy" ? "#10b981" : d === "medium" ? "#f59e0b" : d === "hard" ? "#ef4444" : "#6b7280" }
    function editTest(t) { if (stack) stack.push(Qt.resolvedUrl("CreateTestPage.qml"), { stack: stack, testTitle: t.title }) }
    function deleteTest(t) { deleteConfirmDialog.testData = t; deleteConfirmDialog.open() }
}