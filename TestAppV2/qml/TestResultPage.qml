import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Page {
    id: testResultPage
    property var stack: null

    property string testTitle: ""
    property int score: 0
    property int maxScore: 0
    property int percentage: 0
    property string grade: ""
    property bool passed: false
    property int passingScore: 70
    property int correctCount: 0
    property var detailsData: []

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
                    text: "📊 Результаты теста"
                    font.pixelSize: 22
                    font.bold: true
                    color: "#1a3a8f"
                    Layout.fillWidth: true
                }
                Button { text: "← К списку тестов"; onClicked: goBack() }
            }

            // Итоговая карточка
            Rectangle {
                id: summaryCard
                Layout.fillWidth: true
                Layout.preferredHeight: 150
                color: "white"
                radius: 12
                border.color: "#e5e7eb"
                opacity: 0

                NumberAnimation on opacity { id: fadeIn; from: 0; to: 1; duration: 350; easing.type: Easing.OutCubic; running: false }

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 20
                    spacing: 25

                    Rectangle {
                        Layout.preferredWidth: 110
                        Layout.preferredHeight: 110
                        radius: 55
                        color: passed ? "#ecfdf5" : "#fef2f2"
                        border.color: passed ? "#10b981" : "#ef4444"
                        border.width: 3

                        Label {
                            anchors.centerIn: parent
                            text: percentage + "%"
                            font.pixelSize: 26
                            font.bold: true
                            color: passed ? "#059669" : "#dc2626"
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        Label {
                            text: testTitle
                            font.pixelSize: 18
                            font.bold: true
                            color: "#111827"
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                        Label {
                            text: "Баллы: " + score + " из " + maxScore
                            font.pixelSize: 16
                            color: "#374151"
                        }
                        Label {
                            text: "Правильных ответов: " + correctCount + " из " + detailsData.length
                            font.pixelSize: 14
                            color: "#6b7280"
                        }

                        RowLayout {
                            spacing: 10
                            Rectangle {
                                color: "#eff6ff"
                                radius: 6
                                implicitWidth: gradeLabel.implicitWidth + 20
                                implicitHeight: 28
                                Label {
                                    id: gradeLabel
                                    anchors.centerIn: parent
                                    text: "Оценка: " + grade
                                    font.bold: true
                                    color: "#1a3a8f"
                                }
                            }
                            Rectangle {
                                color: passed ? "#ecfdf5" : "#fef2f2"
                                radius: 6
                                implicitWidth: passLabel.implicitWidth + 20
                                implicitHeight: 28
                                Label {
                                    id: passLabel
                                    anchors.centerIn: parent
                                    text: passed ? "✓ Тест пройден" : "✗ Тест не пройден (нужно " + passingScore + "%)"
                                    font.bold: true
                                    color: passed ? "#059669" : "#dc2626"
                                }
                            }
                        }
                    }

                    Label {
                        text: "✓ Результат сохранён\nв историю"
                        font.pixelSize: 12
                        color: "#10b981"
                        horizontalAlignment: Text.AlignRight
                        Layout.alignment: Qt.AlignTop
                    }
                }
            }

            Label {
                text: "Разбор ответов"
                font.pixelSize: 16
                font.bold: true
                color: "#1a3a8f"
            }

            // Детальный разбор
            ListView {
                id: reviewList
                Layout.fillWidth: true
                Layout.fillHeight: true
                model: detailsData
                clip: true
                spacing: 8

                ScrollBar.vertical: ScrollBar {
                    policy: ScrollBar.AsNeeded
                    contentItem: Rectangle { implicitWidth: 8; radius: 4; color: "#1a3a8f"; opacity: 0.5 }
                }

                delegate: Rectangle {
                    width: reviewList.width
                    height: reviewCol.implicitHeight + 24
                    radius: 8
                    color: modelData.isCorrect ? "#f0fdf4" : "#fef2f2"
                    border.color: modelData.isCorrect ? "#bbf7d0" : "#fecaca"

                    RowLayout {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 12
                        spacing: 12

                        Rectangle {
                            Layout.preferredWidth: 32
                            Layout.preferredHeight: 32
                            Layout.alignment: Qt.AlignTop
                            radius: 16
                            color: modelData.isCorrect ? "#10b981" : "#ef4444"
                            Label {
                                anchors.centerIn: parent
                                text: modelData.isCorrect ? "✓" : "✗"
                                color: "white"
                                font.bold: true
                                font.pixelSize: 16
                            }
                        }

                        ColumnLayout {
                            id: reviewCol
                            Layout.fillWidth: true
                            spacing: 4

                            Label {
                                text: (modelData.index + 1) + ". " + modelData.text
                                font.bold: true
                                font.pixelSize: 14
                                color: "#111827"
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }
                            Label {
                                text: "Ваш ответ: " + (modelData.studentAnswer !== "" ? modelData.studentAnswer : "— без ответа —")
                                font.pixelSize: 13
                                color: modelData.isCorrect ? "#059669" : "#dc2626"
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }
                            Label {
                                visible: !modelData.isCorrect
                                text: "Правильный ответ: " + modelData.correctAnswer
                                font.pixelSize: 13
                                color: "#059669"
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }
                        }

                        Label {
                            Layout.alignment: Qt.AlignTop
                            text: (modelData.isCorrect ? modelData.points : 0) + " / " + modelData.points + " б."
                            font.bold: true
                            font.pixelSize: 13
                            color: modelData.isCorrect ? "#059669" : "#dc2626"
                        }
                    }
                }
            }

            Button {
                text: "Вернуться к списку тестов"
                highlighted: true
                Layout.alignment: Qt.AlignHCenter
                onClicked: goBack()
            }
        }
    }

    Component.onCompleted: {
        var r = sessionManager.getResult()
        testTitle = r["testTitle"] || ""
        score = r["score"] !== undefined ? r["score"] : 0
        maxScore = r["maxScore"] !== undefined ? r["maxScore"] : 0
        percentage = r["percentage"] !== undefined ? r["percentage"] : 0
        grade = r["grade"] || ""
        passed = r["passed"] === true
        passingScore = r["passingScore"] !== undefined ? r["passingScore"] : 70
        detailsData = r["details"] || []

        var n = 0
        for (var i = 0; i < detailsData.length; i++)
            if (detailsData[i].isCorrect) n++
        correctCount = n

        fadeIn.start()
    }

    function goBack() {
        if (stack)
            while (stack.depth > 2) stack.pop()
    }
}