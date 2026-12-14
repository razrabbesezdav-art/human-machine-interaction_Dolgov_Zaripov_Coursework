import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Page {
    id: loginPage

    // Состояние выбранной роли
    property string selectedRole: ""

    ColumnLayout {
        anchors.centerIn: parent
        spacing: 30

        // Заголовок
        Label {
            text: "Войти как"
            font.pixelSize: 36
            font.bold: true
            color: "#1a3a8f"
            Layout.alignment: Qt.AlignHCenter
        }

        // Кнопки выбора роли
        RowLayout {
            spacing: 40
            Layout.alignment: Qt.AlignHCenter

            Button {
                id: btnTeacher
                text: "Преподаватель"
                implicitWidth: 200
                implicitHeight: 50
                font.pixelSize: 16

                background: Rectangle {
                    color: selectedRole === "teacher" ? "#1a3a8f" : "white"
                    border.color: "#1a3a8f"
                    border.width: 2
                    radius: 8
                }

                contentItem: Text {
                    text: parent.text
                    color: selectedRole === "teacher" ? "white" : "#1a3a8f"
                    font.pixelSize: 16
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                onClicked: {
                    selectedRole = "teacher"
                }
            }

            Button {
                id: btnStudent
                text: "Студент"
                implicitWidth: 200
                implicitHeight: 50
                font.pixelSize: 16

                background: Rectangle {
                    color: selectedRole === "student" ? "#1a3a8f" : "white"
                    border.color: "#1a3a8f"
                    border.width: 2
                    radius: 8
                }

                contentItem: Text {
                    text: parent.text
                    color: selectedRole === "student" ? "white" : "#1a3a8f"
                    font.pixelSize: 16
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                onClicked: {
                    selectedRole = "student"
                }
            }
        }

        // Поля ввода
        ColumnLayout {
            spacing: 15
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 20

            Label {
                text: "Логин"
                font.pixelSize: 16
            }

            TextField {
                id: loginField
                implicitWidth: 300
                implicitHeight: 40
                placeholderText: "Введите логин"
                font.pixelSize: 14
            }

            Label {
                text: "Пароль"
                font.pixelSize: 16
            }

            TextField {
                id: passwordField
                implicitWidth: 300
                implicitHeight: 40
                placeholderText: "Введите пароль"
                echoMode: TextField.Password
                font.pixelSize: 14
            }
        }

        // Кнопка авторизации — по центру
        Button {
            id: authButton
            text: "Авторизация"
            implicitWidth: 300
            implicitHeight: 50
            font.pixelSize: 18
            font.bold: true
            Layout.alignment: Qt.AlignHCenter  // ← выравнивание по центру
            Layout.topMargin: 30

            background: Rectangle {
                color: authButton.pressed ? "#0d2560" : "#1a3a8f"
                border.color: "#1a3a8f"
                border.width: 2
                radius: 8
            }

            contentItem: Text {
                text: parent.text
                color: "white"
                font.pixelSize: 18
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }

            onClicked: {
                if (selectedRole === "") {
                    errorDialog.errorText = "Выберите роль (Преподаватель или Студент)"
                    errorDialog.open()
                    return
                }

                if (userManager.authenticate(loginField.text, passwordField.text, selectedRole)) {
                    loginField.text = ""
                    passwordField.text = ""
                    selectedRole = ""
                } else {
                    errorDialog.errorText = "Неверный логин или пароль"
                    errorDialog.open()
                    loginField.text = ""
                    passwordField.text = ""
                }
            }
        }
    }

    Dialog {
        id: errorDialog
        property string errorText: ""

        anchors.centerIn: parent
        modal: true
        title: "Ошибка авторизации"
        standardButtons: Dialog.Ok

        width: 400
        height: 200

        Label {
            text: errorDialog.errorText
            font.pixelSize: 14
            wrapMode: Text.WordWrap
            width: 300
            anchors.centerIn: parent
        }

        onAccepted: {
            loginField.text = ""
            passwordField.text = ""
            loginField.forceActiveFocus()
        }
    }
}