import QtQuick
import QtQuick.Controls

ApplicationWindow {
    id: root
    visible: true
    width: 1280
    height: 720
    title: "Редактор тестов"

    StackView {
        id: stackView
        anchors.fill: parent
        initialItem: LoginPage {}
    }

    Connections {
        target: userManager

        function onAuthenticationSuccess(role) {
            if (role === "teacher") {
                stackView.push(Qt.resolvedUrl("TeacherMainPage.qml"), {}, StackView.Immediate)
            } else if (role === "student") {
                stackView.push(Qt.resolvedUrl("StudentMainPage.qml"), {}, StackView.Immediate)
            }
        }
    }
}