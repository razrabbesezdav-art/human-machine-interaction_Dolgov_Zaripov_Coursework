import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Page {
    id: availableTestsPage
    property var stack: null
    property var selectedTest: null
    property var testsData: []
    property bool resetFilters: false

    Rectangle {
        anchors.fill: parent
        color: "#f9fafb"

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 15

            // ===== ФИЛЬТРЫ =====
            GroupBox {
                title: "Поиск и фильтры"
                Layout.fillWidth: true
                Layout.preferredHeight: implicitHeight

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
                            onTextChanged: loadTests()
                        }

                        Button {
                            text: "Сбросить"
                            Layout.preferredWidth: 100
                            onClicked: {
                                resetFilters = true
                                searchField.text = ""
                                subjectFilter.currentIndex = 0
                                topicFilter.currentIndex = 0
                                difficultyFilter.currentIndex = 0
                                typeFilter.currentIndex = 0
                                resetFilters = false
                                loadTests()
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        ComboBox {
                            id: subjectFilter
                            Layout.fillWidth: true
                            textRole: "label"
                            valueRole: "value"
                            model: [{ label: "Все предметы", value: "" }].concat(
                                testManager.getUniqueSubjects().map(function(s) {
                                    return { label: s, value: s }
                                })
                            )
                            onCurrentIndexChanged: if (!resetFilters) loadTests()
                        }

                        ComboBox {
                            id: topicFilter
                            Layout.fillWidth: true
                            textRole: "label"
                            valueRole: "value"
                            model: [{ label: "Все темы", value: "" }].concat(
                                testManager.getUniqueTopics().map(function(t) {
                                    return { label: t, value: t }
                                })
                            )
                            onCurrentIndexChanged: if (!resetFilters) loadTests()
                        }

                        ComboBox {
                            id: difficultyFilter
                            Layout.fillWidth: true
                            textRole: "label"
                            valueRole: "value"
                            model: [
                                { label: "Все уровни", value: "" },
                                { label: "Лёгкий",     value: "easy" },
                                { label: "Средний",    value: "medium" },
                                { label: "Сложный",    value: "hard" }
                            ]
                            onCurrentIndexChanged: if (!resetFilters) loadTests()
                        }

                        ComboBox {
                            id: typeFilter
                            Layout.fillWidth: true
                            textRole: "label"
                            valueRole: "value"
                            model: [
                                { label: "Все типы вопросов",   value: "" },
                                { label: "Одиночный выбор",     value: "single" },
                                { label: "Множественный выбор", value: "multiple" },
                                { label: "Открытый ответ",      value: "text" }
                            ]
                            onCurrentIndexChanged: if (!resetFilters) loadTests()
                        }
                    }
                }
            }

            // ===== СПИСОК + ПУСТОЕ СОСТОЯНИЕ =====
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                ListView {
                    id: testsList
                    anchors.fill: parent
                    model: testsData
                    clip: true
                    spacing: 10

                    ScrollBar.vertical: ScrollBar {
                        policy: ScrollBar.AsNeeded
                        contentItem: Rectangle {
                            implicitWidth: 8
                            radius: 4
                            color: "#1a3a8f"
                            opacity: 0.5
                        }
                    }

                    delegate: Rectangle {
                        width: testsList.width
                        height: delegateContent.implicitHeight + 28
                        color: "white"
                        radius: 8
                        border.color: "#e5e7eb"

                        ColumnLayout {
                            id: delegateContent
                            x: 14
                            y: 14
                            width: parent.width - 28
                            spacing: 8

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 10

                                Label {
                                    text: modelData.title || "Без названия"
                                    font.pixelSize: 17
                                    font.bold: true
                                    color: "#1a3a8f"
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }

                                Rectangle {
                                    color: diffColor(modelData.difficulty)
                                    opacity: 0.15
                                    radius: 4
                                    implicitWidth: diffLabel.implicitWidth + 14
                                    implicitHeight: 24

                                    Label {
                                        id: diffLabel
                                        anchors.centerIn: parent
                                        text: diffName(modelData.difficulty)
                                        font.pixelSize: 12
                                        font.bold: true
                                        color: diffColor(modelData.difficulty)
                                    }
                                }
                            }

                            Flow {
                                Layout.fillWidth: true
                                spacing: 15

                                Label { text: "📚 " + (modelData.subject || "Без предмета"); color: "#6b7280"; font.pixelSize: 13 }
                                Label { text: "📖 " + (modelData.topic || "Без темы"); color: "#6b7280"; font.pixelSize: 13 }
                                Label { text: "⏱️ " + (modelData.timeLimit || 30) + " мин"; color: "#6b7280"; font.pixelSize: 13 }
                                Label { text: "❓ " + (modelData.questions ? modelData.questions.length : 0) + " вопр."; color: "#6b7280"; font.pixelSize: 13 }
                                Label { text: "✅ Проходной: " + (modelData.passingScore || 70) + "%"; color: "#6b7280"; font.pixelSize: 13 }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 10

                                Label {
                                    text: modelData.attempts > 0
                                          ? "Попыток: " + modelData.attempts + " · Лучший: " + modelData.bestPercent + "%"
                                          : "Ещё не пройден"
                                    font.pixelSize: 13
                                    font.bold: modelData.attempts > 0
                                    color: modelData.attempts > 0 ? "#059669" : "#9ca3af"
                                    Layout.fillWidth: true
                                    elide: Text.ElideRight
                                }

                                Button {
                                    text: "Начать тест"
                                    highlighted: true
                                    onClicked: {
                                        selectedTest = {
                                            fileName: modelData.fileName,
                                            title: modelData.title,
                                            subject: modelData.subject,
                                            topic: modelData.topic,
                                            timeLimit: modelData.timeLimit,
                                            passingScore: modelData.passingScore,
                                            questionsCount: modelData.questions ? modelData.questions.length : 0
                                        }
                                        startDialog.open()
                                    }
                                }
                            }
                        }
                    }
                }

                Label {
                    anchors.centerIn: parent
                    visible: testsData.length === 0
                    text: "Тесты не найдены.\nИзмените фильтры или дождитесь, пока преподаватель создаст тест."
                    horizontalAlignment: Text.AlignHCenter
                    color: "#9ca3af"
                    font.pixelSize: 15
                }
            }
        }
    }

    // ===== ДИАЛОГ ЗАПУСКА ТЕСТА =====
    Dialog {
        id: startDialog
        title: "Начать тест?"
        modal: true
        anchors.centerIn: parent
        width: 440
        standardButtons: Dialog.Ok | Dialog.Cancel

        ColumnLayout {
            width: parent.width
            spacing: 8

            Label {
                text: selectedTest ? selectedTest.title : ""
                font.pixelSize: 16
                font.bold: true
                color: "#1a3a8f"
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }
            Label { text: "Предмет: " + (selectedTest ? selectedTest.subject : ""); color: "#374151"; Layout.fillWidth: true }
            Label { text: "Тема: " + (selectedTest ? selectedTest.topic : ""); color: "#374151"; Layout.fillWidth: true }
            Label { text: "⏱️ Время: " + (selectedTest ? selectedTest.timeLimit : 0) + " минут"; color: "#374151"; Layout.fillWidth: true }
            Label { text: "❓ Вопросов: " + (selectedTest ? selectedTest.questionsCount : 0); color: "#374151"; Layout.fillWidth: true }
            Label { text: "✅ Проходной балл: " + (selectedTest ? selectedTest.passingScore : 0) + "%"; color: "#374151"; Layout.fillWidth: true }
            Label {
                text: "Таймер запустится сразу после подтверждения."
                font.pixelSize: 12
                color: "#f59e0b"
                Layout.topMargin: 5
                Layout.fillWidth: true
            }
        }

        Component.onCompleted: {
            standardButton(Dialog.Ok).text = "Начать"
            standardButton(Dialog.Cancel).text = "Отмена"
        }

        onAccepted: {
            if (stack && selectedTest) {
                stack.push(Qt.resolvedUrl("TestTakingPage.qml"), {
                    stack: stack,
                    testFileName: selectedTest.fileName,
                    testTitle: selectedTest.title
                })
            }
        }
    }

    Component.onCompleted: loadTests()

    Connections {
        target: testManager
        function onTestsChanged() { loadTests() }
    }

    // ===== ХЕЛПЕРЫ ДЛЯ ЗНАЧЕНИЙ ФИЛЬТРОВ =====
    function currentSubject() {
        var idx = subjectFilter.currentIndex
        if (idx <= 0) return ""
        var m = subjectFilter.model
        if (idx < m.length && m[idx] && m[idx].value !== undefined) return m[idx].value
        return ""
    }

    function currentTopic() {
        var idx = topicFilter.currentIndex
        if (idx <= 0) return ""
        var m = topicFilter.model
        if (idx < m.length && m[idx] && m[idx].value !== undefined) return m[idx].value
        return ""
    }

    function currentDifficulty() {
        var idx = difficultyFilter.currentIndex
        if (idx <= 0) return ""
        var m = difficultyFilter.model
        if (idx < m.length && m[idx] && m[idx].value !== undefined) return m[idx].value
        return ""
    }

    function currentQuestionType() {
        var idx = typeFilter.currentIndex
        if (idx <= 0) return ""
        var m = typeFilter.model
        if (idx < m.length && m[idx] && m[idx].value !== undefined) return m[idx].value
        return ""
    }

    // ===== ЗАГРУЗКА И ФИЛЬТРАЦИЯ =====
    function loadTests() {
        var subject = currentSubject()
        var topic   = currentTopic()
        var difficulty = currentDifficulty()
        var qType = currentQuestionType()
        var search = searchField.text.trim().toLowerCase()

        var raw = testManager.getFilteredTests(subject, topic, difficulty)
        var arr = []
        for (var i = 0; i < raw.length; i++) {
            var o = raw[i]

            // Фильтр по типу вопроса (если выбран)
            if (qType !== "") {
                var qs = o.questions || []
                var hasType = false
                for (var k = 0; k < qs.length; k++) {
                    if ((qs[k].type || "") === qType) { hasType = true; break }
                }
                if (!hasType) continue
            }

            // Поиск по названию
            var title = (o["title"] || "").trim()
            if (search !== "" && title.toLowerCase().indexOf(search) === -1) continue

            arr.push({
                title: title,
                subject: (o["subject"] || "").trim(),
                topic: (o["topic"] || "").trim(),
                timeLimit: o["timeLimit"] || 30,
                passingScore: o["passingScore"] || 70,
                difficulty: (o["difficulty"] || "medium").trim(),
                questions: o["questions"] || [],
                createdAt: (o["createdAt"] || "").trim(),
                fileName: title.replace(/[^a-zA-Zа-яА-Я0-9_]/g, "_") + ".json",
                attempts: o["attempts"] || 0,
                bestPercent: o["bestPercent"] || 0
            })
        }
        testsData = []
        testsData = arr
    }

    function diffName(d) { return d === "easy" ? "Лёгкий" : d === "hard" ? "Сложный" : "Средний" }
    function diffColor(d) { return d === "easy" ? "#10b981" : d === "hard" ? "#ef4444" : "#f59e0b" }
}