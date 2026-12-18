import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Page {
    id: createTestPage

    property var stack: null
    property string testTitle: ""          // название редактируемого теста (пусто = новый)
    property bool isEditing: testTitle !== ""

    property var questionsData: []
    property var originalMeta: ({})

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
                    text: isEditing ? "✏️ Редактирование теста" : "➕ Новый тест"
                    font.pixelSize: 22; font.bold: true; color: "#1a3a8f"
                }
                Item { Layout.fillWidth: true }
                Button { text: "← Назад"; onClicked: if (stack) stack.pop() }
            }

            GroupBox {
                title: "Основная информация"
                Layout.fillWidth: true
                GridLayout {
                    columns: 2; Layout.fillWidth: true; rowSpacing: 10; columnSpacing: 10
                    Label { text: "Название *:" }
                    TextField { id: titleField; Layout.fillWidth: true; placeholderText: "Название теста" }
                    Label { text: "Предмет:" }
                    TextField { id: subjectField; Layout.fillWidth: true; placeholderText: "Напр. Математика" }
                    Label { text: "Тема:" }
                    TextField { id: topicField; Layout.fillWidth: true; placeholderText: "Напр. Алгебра" }
                    Label { text: "Время (мин):" }
                    SpinBox { id: timeLimitSpin; from: 5; to: 180; value: 30 }
                    Label { text: "Проходной балл (%):" }
                    SpinBox { id: passingScoreSpin; from: 0; to: 100; value: 70 }
                    Label { text: "Сложность:" }
                    ComboBox {
                        id: difficultyCombo
                        Layout.fillWidth: true
                        textRole: "label"
                        valueRole: "value"
                        model: [
                            { label: "Лёгкий",  value: "easy" },
                            { label: "Средний", value: "medium" },
                            { label: "Сложный", value: "hard" }
                        ]
                        currentIndex: 1
                    }
                }
            }

            GroupBox {
                title: "Вопросы (" + questionsData.length + ")"
                Layout.fillWidth: true
                Layout.fillHeight: true

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 8

                    ListView {
                        id: questionsList
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        model: questionsData
                        clip: true
                        spacing: 6

                        delegate: Rectangle {
                            width: questionsList.width
                            height: 70
                            color: index % 2 === 0 ? "#ffffff" : "#f3f4f6"
                            radius: 6
                            border.color: "#e5e7eb"

                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 10
                                spacing: 10
                                Label { text: (index + 1) + "."; font.bold: true; color: "#1a3a8f" }
                                ColumnLayout {
                                    Layout.fillWidth: true; spacing: 2
                                    Label {
                                        text: modelData.text
                                        font.bold: true
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }
                                    Label {
                                        text: "Тип: " + modelData.type + " | Ответ: " + modelData.correctAnswer + " | " + modelData.points + " б."
                                        font.pixelSize: 11; color: "#6b7280"
                                    }
                                }
                                Button { text: "✏️"; onClicked: openQuestionEditor(index) }
                                Button {
                                    text: "🗑️"
                                    onClicked: {
                                        var arr = questionsData.slice()
                                        arr.splice(index, 1)
                                        questionsData = arr
                                    }
                                }
                            }
                        }

                        Label {
                            anchors.centerIn: parent
                            text: "Пока нет вопросов — добавьте первый."
                            color: "#9ca3af"
                            visible: questionsData.length === 0
                        }
                    }

                    Button {
                        text: "+ Добавить вопрос"
                        Layout.alignment: Qt.AlignHCenter
                        onClicked: openQuestionEditor(-1)
                    }
                }
            }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter; spacing: 20
                Button { text: "Отмена"; onClicked: if (stack) stack.pop() }
                Button {
                    text: isEditing ? "Сохранить изменения" : "Создать тест"
                    highlighted: true
                    onClicked: saveTest()
                }
            }
        }
    }

    function jsonToQuestion(q) {
        var opts = []
        if (q["options"]) {
            var optsArray = q["options"]
            for (var k = 0; k < optsArray.length; k++) {
                opts.push(optsArray[k])
            }
        }
        return {
            text: q["text"] || "",
            type: q["type"] || "single",
            options: opts,
            correctAnswer: q["correctAnswer"] || "",
            points: q["points"] || 1
        }
    }

    Component.onCompleted: {
        if (!isEditing) return
        var t = testManager.getTest(testTitle)
        if (!t || !t["title"]) {
            errorDialog.text = "Не удалось загрузить тест"
            errorDialog.open()
            return
        }
        originalMeta = { id: t["id"], createdAt: t["createdAt"] }
        titleField.text        = t["title"] || ""
        subjectField.text      = t["subject"] || ""
        topicField.text        = t["topic"] || ""
        timeLimitSpin.value    = t["timeLimit"] || 30
        passingScoreSpin.value = t["passingScore"] || 70

        var diff = (t["difficulty"] || "medium").trim()
        var idx = 1
        for (var d = 0; d < difficultyCombo.model.length; d++) {
            if (difficultyCombo.model[d].value === diff) { idx = d; break }
        }
        difficultyCombo.currentIndex = idx

        var arr = []
        var questions = t["questions"]
        if (questions && questions.length > 0) {
            for (var i = 0; i < questions.length; i++) {
                arr.push(jsonToQuestion(questions[i]))
            }
        }
        questionsData = arr
        console.log("Загружено вопросов:", arr.length)
    }

    function openQuestionEditor(index) {
        var q = index >= 0 ? questionsData[index] : null
        editor.questionIndex = index
        editor.qText = q ? q.text : ""
        editor.qType = q ? q.type : "single"
        editor.qOptions = q ? q.options.join("\n") : ""
        editor.qCorrect = q ? q.correctAnswer : ""
        editor.qPoints = q ? q.points : 1
        editor.open()
    }

    function saveTest() {
        var title = titleField.text.trim()
        if (title === "") {
            errorDialog.text = "Укажите название теста"
            errorDialog.open()
            return
        }
        if (questionsData.length === 0) {
            errorDialog.text = "Добавьте хотя бы один вопрос"
            errorDialog.open()
            return
        }

        // Проверка уникальности названия для нового теста
        if (!isEditing) {
            var existing = testManager.getTest(title)
            if (existing && Object.keys(existing).length > 0) {
                errorDialog.text = "Тест с таким названием уже существует"
                errorDialog.open()
                return
            }
        }

        // Формируем QJsonArray-совместимый массив вопросов
        var questions = []
        for (var i = 0; i < questionsData.length; i++) {
            var q = questionsData[i]
            questions.push({
                text: q.text,
                type: q.type,
                options: q.options,
                correctAnswer: q.correctAnswer,
                points: q.points
            })
        }

        var difficulty = difficultyCombo.currentIndex >= 0
            ? difficultyCombo.model[difficultyCombo.currentIndex].value
            : "medium"

        var ok = testManager.saveFullTest(
            title,
            subjectField.text.trim(),
            topicField.text.trim(),
            timeLimitSpin.value,
            passingScoreSpin.value,
            difficulty,
            questions
        )

        if (ok) {
            successDialog.text = isEditing ? "Тест обновлён" : "Тест создан"
            successDialog.open()
        }
    }

    Dialog {
        id: editor
        title: "Вопрос"
        modal: true
        anchors.centerIn: parent
        width: 420

        property int questionIndex: -1
        property string qText: ""
        property string qType: "single"
        property string qOptions: ""
        property string qCorrect: ""
        property int qPoints: 1

        contentItem: ColumnLayout {
            spacing: 10
            Label { text: "Текст вопроса *" }
            TextArea { id: qTextArea; Layout.fillWidth: true; text: editor.qText; placeholderText: "Вопрос" }

            Label { text: "Тип" }
            ComboBox {
                id: qTypeCombo
                model: ["single", "multiple", "text"]
                currentIndex: ["single","multiple","text"].indexOf(editor.qType)
                Layout.fillWidth: true
            }

            Label { text: "Варианты (каждый с новой строки)"; visible: qTypeCombo.currentIndex !== 2 }
            TextArea {
                id: qOptionsArea
                Layout.fillWidth: true
                visible: qTypeCombo.currentIndex !== 2
                text: editor.qOptions
                placeholderText: "Вариант 1\nВариант 2\nВариант 3"
            }

            Label { text: "Правильный ответ *" }
            TextField { id: qCorrectField; Layout.fillWidth: true; text: editor.qCorrect }

            Label { text: "Баллы" }
            SpinBox { id: qPointsSpin; from: 1; to: 10; value: editor.qPoints }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                Button { text: "Отмена"; onClicked: editor.close() }
                Button {
                    text: "OK"
                    highlighted: true
                    onClicked: {
                        var text = qTextArea.text.trim()
                        var correct = qCorrectField.text.trim()
                        if (text === "" || correct === "") return

                        var opts = []
                        if (qTypeCombo.currentIndex !== 2) {
                            opts = qOptionsArea.text.split("\n").map(function(s){return s.trim()}).filter(function(s){return s !== ""})
                        }
                        var q = {
                            text: text,
                            type: qTypeCombo.currentText,
                            options: opts,
                            correctAnswer: correct,
                            points: qPointsSpin.value
                        }
                        var arr = questionsData.slice()
                        if (editor.questionIndex >= 0) arr[editor.questionIndex] = q
                        else arr.push(q)
                        questionsData = arr
                        editor.close()
                    }
                }
            }
        }
    }

    Popup {
        id: errorDialog
        anchors.centerIn: parent; modal: true
        property string text: ""
        ColumnLayout {
            Label { text: "⚠️ " + errorDialog.text; color: "#dc2626" }
            Button { text: "ОК"; onClicked: errorDialog.close() }
        }
    }

    Popup {
        id: successDialog
        anchors.centerIn: parent; modal: true
        property string text: ""
        ColumnLayout {
            Label { text: "✅ " + successDialog.text; color: "#10b981" }
            Button { text: "ОК"; onClicked: { successDialog.close(); if (stack) stack.pop() } }
        }
    }

    Connections {
        target: testManager
        function onErrorOccurred(message) { errorDialog.text = message; errorDialog.open() }
    }
}