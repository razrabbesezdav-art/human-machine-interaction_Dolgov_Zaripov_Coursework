import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Page {
    id: teacherPage

    property string activeSection: "myTests"

    Rectangle {
        anchors.fill: parent
        color: "#f5f5f5"

        // Боковая панель навигации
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
                    text: "Редактор тестов"
                    font.pixelSize: 18
                    font.bold: true
                    color: "white"
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: 20
                }

                Rectangle {
                    width: parent.width
                    height: 1
                    color: "white"
                    opacity: 0.3
                    Layout.topMargin: 10
                }

                Button {
                    text: "📋 Мои тесты"
                    Layout.fillWidth: true
                    implicitHeight: 45
                    font.pixelSize: 14
                    background: Rectangle {
                        color: teacherPage.activeSection === "myTests" ? "#2563eb" : "transparent"
                        radius: 6
                    }
                    contentItem: Text {
                        text: parent.text
                        color: "white"
                        font.pixelSize: 14
                        horizontalAlignment: Text.AlignLeft
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: 10
                    }
                    onClicked: {
                        teacherPage.activeSection = "myTests"
                        contentArea.source = Qt.resolvedUrl("MyTestsPage.qml")
                    }
                }

                Button {
                    text: "➕ Создать тест"
                    Layout.fillWidth: true
                    implicitHeight: 45
                    font.pixelSize: 14
                    background: Rectangle {
                        color: teacherPage.activeSection === "createTest" ? "#2563eb" : "transparent"
                        radius: 6
                    }
                    contentItem: Text {
                        text: parent.text
                        color: "white"
                        font.pixelSize: 14
                        horizontalAlignment: Text.AlignLeft
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: 10
                    }
                    onClicked: {
                        teacherPage.activeSection = "createTest"
                        contentArea.source = Qt.resolvedUrl("CreateTestPage.qml")
                    }
                }

                Button {
                    text: "📊 Статистика"
                    Layout.fillWidth: true
                    implicitHeight: 45
                    font.pixelSize: 14
                    background: Rectangle {
                        color: teacherPage.activeSection === "statistics" ? "#2563eb" : "transparent"
                        radius: 6
                    }
                    contentItem: Text {
                        text: parent.text
                        color: "white"
                        font.pixelSize: 14
                        horizontalAlignment: Text.AlignLeft
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: 10
                    }
                    onClicked: {
                        teacherPage.activeSection = "statistics"
                        contentArea.source = Qt.resolvedUrl("StatisticsPage.qml")
                    }
                }

                Item {
                    Layout.fillHeight: true
                }

                Button {
                    text: "🚪 Выйти"
                    Layout.fillWidth: true
                    implicitHeight: 45
                    font.pixelSize: 14
                    background: Rectangle {
                        color: "#dc2626"
                        radius: 6
                    }
                    contentItem: Text {
                        text: parent.text
                        color: "white"
                        font.pixelSize: 14
                        horizontalAlignment: Text.AlignLeft
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: 10
                    }
                    onClicked: {
                        userManager.logout()
                        stackView.pop()
                    }
                }
            }
        }

        // Верхняя панель
        Rectangle {
            anchors.left: sideMenu.right
            anchors.right: parent.right
            anchors.top: parent.top
            height: 60
            color: "white"

            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: 1
                color: "#e5e7eb"
            }

            Label {
                text: {
                    switch(teacherPage.activeSection) {
                        case "myTests": return "Мои тесты"
                        case "createTest": return "Создать тест"
                        case "statistics": return "Статистика"
                        default: return ""
                    }
                }
                font.pixelSize: 20
                font.bold: true
                color: "#1a3a8f"
                anchors.left: parent.left
                anchors.leftMargin: 30
                anchors.verticalCenter: parent.verticalCenter
            }

            Label {
                id: userNameLabel
                font.pixelSize: 14
                color: "#6b7280"
                anchors.right: parent.right
                anchors.rightMargin: 30
                anchors.verticalCenter: parent.verticalCenter

                Connections {
                    target: userManager
                    function onCurrentUserNameChanged() {
                        userNameLabel.text = userManager.currentUserName
                    }
                }

                Component.onCompleted: {
                    if (userManager) {
                        text = userManager.currentUserName
                    }
                }
            }
        }

        // Область контента
        Loader {
            id: contentArea
            anchors.left: sideMenu.right
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.topMargin: 60
            source: Qt.resolvedUrl("MyTestsPage.qml")
        }
    }
}