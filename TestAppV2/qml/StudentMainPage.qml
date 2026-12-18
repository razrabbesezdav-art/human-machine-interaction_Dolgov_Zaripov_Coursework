import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Page {
    id: studentPage
    property var stack: null
    property string activeSection: "availableTests"

    Rectangle {
        anchors.fill: parent
        color: "#f5f5f5"

        Rectangle {
            id: sideMenu
            width: 220
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            color: "#1a3a8f"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 20
                spacing: 10

                Label {
                    text: "Студент"
                    font.pixelSize: 18
                    font.bold: true
                    color: "white"
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: 20
                }
                Rectangle { width: parent.width; height: 1; color: "white"; opacity: 0.3; Layout.topMargin: 10 }

                Button {
                    text: "📋 Доступные тесты"
                    Layout.fillWidth: true
                    implicitHeight: 45
                    background: Rectangle {
                        color: studentPage.activeSection === "availableTests" ? "#2563eb" : "transparent"
                        radius: 6
                    }
                    contentItem: Text {
                        text: parent.text; color: "white"; font.pixelSize: 14
                        horizontalAlignment: Text.AlignLeft; verticalAlignment: Text.AlignVCenter; leftPadding: 10
                    }
                    onClicked: {
                        studentPage.activeSection = "availableTests"
                        contentArea.setSource(Qt.resolvedUrl("AvailableTestsPage.qml"), { stack: studentPage.stack })
                    }
                }

                Button {
                    text: "🗂 Мои результаты"
                    Layout.fillWidth: true
                    implicitHeight: 45
                    background: Rectangle {
                        color: studentPage.activeSection === "results" ? "#2563eb" : "transparent"
                        radius: 6
                    }
                    contentItem: Text {
                        text: parent.text; color: "white"; font.pixelSize: 14
                        horizontalAlignment: Text.AlignLeft; verticalAlignment: Text.AlignVCenter; leftPadding: 10
                    }
                    onClicked: {
                        studentPage.activeSection = "results"
                        contentArea.setSource(Qt.resolvedUrl("StudentStatisticsPage.qml"), { stack: studentPage.stack })
                    }
                }

                Item { Layout.fillHeight: true }

                Button {
                    text: "🚪 Выйти"
                    Layout.fillWidth: true
                    implicitHeight: 45
                    background: Rectangle { color: "#dc2626"; radius: 6 }
                    contentItem: Text {
                        text: parent.text; color: "white"; font.pixelSize: 14
                        horizontalAlignment: Text.AlignLeft; verticalAlignment: Text.AlignVCenter; leftPadding: 10
                    }
                    onClicked: {
                        userManager.logout()
                        if (stack) stack.pop()
                    }
                }
            }
        }

        Rectangle {
            anchors.left: sideMenu.right
            anchors.right: parent.right
            anchors.top: parent.top
            height: 60
            color: "white"
            Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: "#e5e7eb" }

            Label {
                text: studentPage.activeSection === "results" ? "Мои результаты" : "Доступные тесты"
                font.pixelSize: 20; font.bold: true; color: "#1a3a8f"
                anchors.left: parent.left; anchors.leftMargin: 30; anchors.verticalCenter: parent.verticalCenter
            }
            Label {
                id: userNameLabel
                font.pixelSize: 14; color: "#6b7280"
                anchors.right: parent.right; anchors.rightMargin: 30; anchors.verticalCenter: parent.verticalCenter
                Connections {
                    target: userManager
                    function onCurrentUserNameChanged() { userNameLabel.text = userManager.currentUserName }
                }
                Component.onCompleted: text = userManager.currentUserName
            }
        }

        Loader {
            id: contentArea
            anchors.left: sideMenu.right
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.topMargin: 60
            source: Qt.resolvedUrl("AvailableTestsPage.qml")
            onLoaded: { if (item && stack) item.stack = stack }
        }
    }

    Dialog {
        id: resumeDialog
        title: "Незавершённый тест"
        modal: true
        anchors.centerIn: parent
        width: 440
        standardButtons: Dialog.Ok | Dialog.Cancel
        property var info: ({})

        ColumnLayout {
            anchors.fill: parent
            spacing: 8
            Label { text: "Вы не завершили тест:"; color: "#374151" }
            Label {
                text: resumeDialog.info.testTitle || ""
                font.bold: true; font.pixelSize: 16; color: "#1a3a8f"
                wrapMode: Text.WordWrap; Layout.fillWidth: true
            }
            Label { text: "Отвечено вопросов: " + (resumeDialog.info.answered || 0); color: "#374151" }
            Label { text: "Продолжить с того же места?"; color: "#374151" }
        }
        Component.onCompleted: {
            standardButton(Dialog.Ok).text = "Продолжить"
            standardButton(Dialog.Cancel).text = "Удалить черновик"
        }
        onAccepted: {
            if (stack) stack.push(Qt.resolvedUrl("TestTakingPage.qml"), {
                stack: stack,
                testFileName: resumeDialog.info.testFileName,
                testTitle: resumeDialog.info.testTitle,
                resumeMode: true
            })
        }
        onRejected: sessionManager.discardDraft()
    }

    Component.onCompleted: {
        if (sessionManager.hasDraft()) {
            resumeDialog.info = sessionManager.draftInfo()
            resumeDialog.open()
        }
    }
}