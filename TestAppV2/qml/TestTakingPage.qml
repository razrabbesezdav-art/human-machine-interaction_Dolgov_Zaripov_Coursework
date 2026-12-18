import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Page {
    id: testTakingPage
    property var stack: null
    property string testFileName: ""
    property string testTitle: ""
    property bool resumeMode: false

    property var answersMap: ({})
    property string questionMode: "single"
    property bool loadingUI: false

    Rectangle {
        anchors.fill: parent
        color: "#f5f5f5"

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 15

            RowLayout {
                Layout.fillWidth: true
                Label {
                    text: testTitle
                    font.pixelSize: 20
                    font.bold: true
                    color: "#1a3a8f"
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                }
                Label {
                    text: "⏱️ " + formatTime(sessionManager.remainingSeconds)
                    font.pixelSize: 18
                    font.bold: true
                    color: sessionManager.remainingSeconds < 60 ? "#dc2626" : "#374151"
                }
            }

            ProgressBar {
                Layout.fillWidth: true
                value: sessionManager.totalQuestions > 0
                       ? (sessionManager.currentQuestionIndex + 1) / sessionManager.totalQuestions
                       : 0
            }

            Label {
                text: "Вопрос " + (sessionManager.currentQuestionIndex + 1) + " из " + sessionManager.totalQuestions
                font.pixelSize: 12
                color: "#6b7280"
                Layout.alignment: Qt.AlignRight
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                color: "white"
                radius: 12
                border.color: "#e5e7eb"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 30
                    spacing: 16

                    Label {
                        id: questionTextLabel
                        text: "Загрузка..."
                        font.pixelSize: 18
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }

                    Label {
                        id: hintLabel
                        text: questionMode === "text" ? "Введите ответ в поле ниже"
                              : questionMode === "multiple" ? "Отметьте все правильные варианты"
                              : "Выберите один вариант ответа"
                        font.pixelSize: 13
                        color: "#6b7280"
                        Layout.fillWidth: true
                    }

                    ColumnLayout {
                        id: optionsContainer
                        visible: false
                        Layout.fillWidth: true
                        spacing: 8

                        Repeater {
                            id: radioRepeater
                            model: []
                            delegate: RadioButton {
                                text: modelData
                                font.pixelSize: 16
                                padding: 8
                                Layout.fillWidth: true
                                checked: testTakingPage.getSavedAnswer() === modelData
                                onClicked: testTakingPage.saveAnswer(modelData)
                            }
                        }

                        Repeater {
                            id: checkRepeater
                            model: []
                            delegate: CheckBox {
                                text: modelData
                                font.pixelSize: 16
                                padding: 8
                                Layout.fillWidth: true
                                checked: testTakingPage.getSavedAnswer().split(";").map(function(s){ return s.trim() }).indexOf(modelData) !== -1
                                onClicked: testTakingPage.saveMultiple()
                            }
                        }
                    }

                    Rectangle {
                        id: textInputContainer
                        visible: false
                        Layout.fillWidth: true
                        Layout.preferredHeight: 60
                        color: "white"
                        border.color: openAnswerField.activeFocus ? "#1a3a8f" : "#9ca3af"
                        border.width: 1
                        radius: 6

                        TextField {
                            id: openAnswerField
                            anchors.fill: parent
                            anchors.margins: 6
                            placeholderText: "Введите ваш ответ здесь..."
                            font.pixelSize: 16
                            background: Rectangle { color: "transparent" }
                            onTextChanged: {
                                if (!loadingUI && activeFocus)
                                    saveAnswer(text)
                            }
                        }
                    }

                    Item { Layout.fillHeight: true }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Button {
                    text: "← Назад"
                    enabled: sessionManager.currentQuestionIndex > 0
                    onClicked: sessionManager.prevQuestion()
                }
                Item { Layout.fillWidth: true }
                Button {
                    text: sessionManager.currentQuestionIndex === sessionManager.totalQuestions - 1
                          ? "Завершить тест" : "Далее →"
                    highlighted: true
                    onClicked: {
                        if (sessionManager.currentQuestionIndex === sessionManager.totalQuestions - 1)
                            finishDialog.open()
                        else
                            sessionManager.nextQuestion()
                    }
                }
            }
        }
    }

    Dialog {
        id: finishDialog
        title: "Завершение теста"
        modal: true
        anchors.centerIn: parent
        standardButtons: Dialog.Ok | Dialog.Cancel

        Label { id: finishDialogLabel; wrapMode: Text.WordWrap }

        onAboutToShow: {
            finishDialogLabel.text = "Вы ответили на " + answeredCount() + " из "
                    + sessionManager.totalQuestions + " вопросов.\n"
                    + "Завершить тест и отправить ответы на проверку?"
        }
        Component.onCompleted: {
            standardButton(Dialog.Ok).text = "Завершить"
            standardButton(Dialog.Cancel).text = "Отмена"
        }
        onAccepted: sessionManager.finishTest()
    }

    Connections {
        target: sessionManager
        function onCurrentQuestionIndexChanged() { updateUI() }
        function onSessionFinished() {
            if (stack && stack.currentItem === testTakingPage)
                stack.replace(Qt.resolvedUrl("TestResultPage.qml"), { stack: stack })
        }
    }

    Component.onCompleted: {
        if (resumeMode) sessionManager.resumeSession()
        else sessionManager.startSession(testFileName)
        initTimer.start()
    }

    Timer { id: initTimer; interval: 150; onTriggered: updateUI() }

    function formatTime(s) {
        var m = Math.floor(s / 60)
        var sec = s % 60
        return (m < 10 ? "0" : "") + m + ":" + (sec < 10 ? "0" : "") + sec
    }

    function answerAt(i) {
        return answersMap[i] !== undefined ? answersMap[i] : sessionManager.getAnswer(i)
    }
    function getSavedAnswer() { return answerAt(sessionManager.currentQuestionIndex) }

    function saveAnswer(ans) {
        var i = sessionManager.currentQuestionIndex
        answersMap[i] = ans
        sessionManager.submitAnswer(i, ans)
    }

    function saveMultiple() {
        var parts = []
        for (var i = 0; i < checkRepeater.count; i++) {
            var item = checkRepeater.itemAt(i)
            if (item && item.checked) parts.push(item.text)
        }
        saveAnswer(parts.join("; "))
    }

    function answeredCount() {
        var n = 0
        for (var i = 0; i < sessionManager.totalQuestions; i++) {
            var a = answerAt(i)
            if (a !== undefined && a !== "") n++
        }
        return n
    }

    function updateUI() {
        loadingUI = true
        var q = sessionManager.getCurrentQuestion()
        if (!q || Object.keys(q).length === 0) {
            questionTextLabel.text = "Ошибка: вопрос не загружен"
            optionsContainer.visible = false
            textInputContainer.visible = false
            loadingUI = false
            return
        }

        questionTextLabel.text = q["text"] || "Нет текста вопроса"
        var opts = q["options"] || []
        var type = q["type"] || "single"
        if (opts.length === 0) type = "text"
        questionMode = type
        var saved = getSavedAnswer()

        if (type === "text") {
            optionsContainer.visible = false
            radioRepeater.model = []
            checkRepeater.model = []
            textInputContainer.visible = true
            openAnswerField.text = saved
            openAnswerField.forceActiveFocus()
        } else {
            textInputContainer.visible = false
            openAnswerField.text = ""
            optionsContainer.visible = true
            radioRepeater.model = (type === "multiple") ? [] : opts
            checkRepeater.model = (type === "multiple") ? opts : []
        }
        loadingUI = false
    }
}
