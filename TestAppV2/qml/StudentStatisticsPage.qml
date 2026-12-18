import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Page {
    id: resultsPage
    property var stack: null
    property var progressPoints: []
    property int totalAttempts: 0
    property int avgPercent: 0
    property int bestPercent: 0

    Rectangle {
        anchors.fill: parent
        color: "#f9fafb"

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 12

            RowLayout {
                Layout.fillWidth: true
                Label { text: "🗂 Мои результаты"; font.pixelSize: 22; font.bold: true; color: "#1a3a8f" }
                Label { text: "Студент: " + userManager.currentUserName; font.pixelSize: 14; color: "#6b7280"; Layout.leftMargin: 15 }
                Item { Layout.fillWidth: true }
                Button { text: "⟳ Обновить"; onClicked: refresh() }
            }

            Label {
                visible: totalAttempts > 0
                text: "Попыток: " + totalAttempts + "   ·   Средний результат: " + avgPercent + "%   ·   Лучший: " + bestPercent + "%"
                font.pixelSize: 13
                color: "#6b7280"
            }

            // Личная динамика прогресса (только свои попытки)
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 220
                color: "white"; radius: 12; border.color: "#e5e7eb"
                visible: totalAttempts > 0
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 14; spacing: 8
                    RowLayout {
                        Layout.fillWidth: true
                        Label { text: "Динамика моих результатов"; font.pixelSize: 14; font.bold: true; color: "#1a3a8f" }
                        Item { Layout.fillWidth: true }
                        Rectangle { width: 14; height: 3; radius: 1; color: "#10b981" }
                        Label { text: "результат попытки, %"; font.pixelSize: 11; color: "#6b7280" }
                    }
                    Canvas {
                        id: lineCanvas
                        Layout.fillWidth: true; Layout.fillHeight: true
                        onWidthChanged: requestPaint(); onHeightChanged: requestPaint()
                        onPaint: {
                            var ctx = getContext("2d"); ctx.reset()
                            var w = width, h = height
                            var padL = 40, padR = 14, padT = 14, padB = 24
                            var iw = w - padL - padR, ih = h - padT - padB
                            if (iw <= 0 || ih <= 0) return
                            ctx.strokeStyle = "#e5e7eb"; ctx.lineWidth = 1
                            ctx.fillStyle = "#6b7280"; ctx.font = "10px sans-serif"
                            for (var v = 0; v <= 100; v += 25) {
                                var gy = padT + ih - ih * v / 100
                                ctx.beginPath(); ctx.moveTo(padL, gy); ctx.lineTo(w - padR, gy); ctx.stroke()
                                ctx.fillText(v + "%", 6, gy + 3)
                            }
                            ctx.fillText("№ попытки", w - 70, h - 8)
                            var pts = progressPoints, n = pts.length
                            if (n === 0) return
                            function px(i) { return n === 1 ? padL + iw / 2 : padL + iw * i / (n - 1) }
                            function py(val) { return padT + ih - ih * val / 100 }
                            ctx.strokeStyle = "#10b981"; ctx.lineWidth = 2
                            ctx.beginPath()
                            for (var i = 0; i < n; i++) { if (i === 0) ctx.moveTo(px(i), py(pts[i])); else ctx.lineTo(px(i), py(pts[i])) }
                            ctx.stroke()
                            for (i = 0; i < n; i++) {
                                ctx.fillStyle = "#10b981"; ctx.beginPath(); ctx.arc(px(i), py(pts[i]), 4, 0, Math.PI * 2); ctx.fill()
                                ctx.fillStyle = "#374151"; ctx.fillText(pts[i] + "%", px(i) - 12, py(pts[i]) - 8)
                                ctx.fillStyle = "#6b7280"; ctx.fillText(String(i + 1), px(i) - 3, h - 8)
                            }
                        }
                    }
                }
            }

            Label { text: "История моих попыток"; font.pixelSize: 16; font.bold: true; color: "#1a3a8f"; visible: totalAttempts > 0 }

            Rectangle {
                Layout.fillWidth: true; Layout.preferredHeight: 36
                color: "#1a3a8f"; radius: 6; visible: totalAttempts > 0
                RowLayout {
                    anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12; spacing: 10
                    Label { text: "Тест"; color: "white"; font.bold: true; Layout.fillWidth: true }
                    Label { text: "Предмет"; color: "white"; font.bold: true; Layout.preferredWidth: 150 }
                    Label { text: "Дата"; color: "white"; font.bold: true; Layout.preferredWidth: 160 }
                    Label { text: "Время"; color: "white"; font.bold: true; Layout.preferredWidth: 90 }
                    Label { text: "Балл"; color: "white"; font.bold: true; Layout.preferredWidth: 60 }
                    Label { text: "%"; color: "white"; font.bold: true; Layout.preferredWidth: 50 }
                    Label { text: "Оценка"; color: "white"; font.bold: true; Layout.preferredWidth: 150 }
                    Label { text: "Статус"; color: "white"; font.bold: true; Layout.preferredWidth: 100 }
                }
            }

            ListView {
                id: historyList
                Layout.fillWidth: true; Layout.fillHeight: true
                model: sessionTableModel
                clip: true; spacing: 4; visible: totalAttempts > 0
                ScrollBar.vertical: ScrollBar {
                    policy: ScrollBar.AsNeeded
                    contentItem: Rectangle { implicitWidth: 8; radius: 4; color: "#1a3a8f"; opacity: 0.5 }
                }
                delegate: Rectangle {
                    width: historyList.width; height: 44
                    color: index % 2 === 0 ? "white" : "#f3f4f6"
                    radius: 6; border.color: "#e5e7eb"
                    RowLayout {
                        anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12; spacing: 10
                        Label { text: model.title; font.bold: true; color: "#111827"; elide: Text.ElideRight; Layout.fillWidth: true }
                        Label { text: model.subject; color: "#6b7280"; elide: Text.ElideRight; Layout.preferredWidth: 150 }
                        Label { text: model.date; color: "#6b7280"; Layout.preferredWidth: 160 }
                        Label { text: model.timeText; color: "#374151"; Layout.preferredWidth: 90 }
                        Label { text: model.score + "/" + model.maxScore; color: "#374151"; Layout.preferredWidth: 60 }
                        Label { text: model.percentage + "%"; font.bold: true; color: gradeColor(model.percentage); Layout.preferredWidth: 50 }
                        Label { text: model.grade; color: gradeColor(model.percentage); elide: Text.ElideRight; Layout.preferredWidth: 150 }
                        Rectangle {
                            Layout.preferredWidth: 100; Layout.preferredHeight: 26; radius: 13
                            color: model.passed ? "#ecfdf5" : "#fef2f2"
                            Label { anchors.centerIn: parent; text: model.passed ? "Пройден" : "Не пройден"; font.pixelSize: 12; font.bold: true; color: model.passed ? "#059669" : "#dc2626" }
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true; Layout.fillHeight: true
                color: "white"; radius: 12; border.color: "#e5e7eb"
                visible: totalAttempts === 0
                ColumnLayout {
                    anchors.centerIn: parent; spacing: 10
                    Label { text: "📭"; font.pixelSize: 48; Layout.alignment: Qt.AlignHCenter }
                    Label { text: "Пока нет результатов"; font.pixelSize: 18; font.bold: true; color: "#1a3a8f"; Layout.alignment: Qt.AlignHCenter }
                    Label { text: "Пройдите первый тест — здесь появятся ваша история и график прогресса."; color: "#6b7280"; Layout.alignment: Qt.AlignHCenter }
                }
            }
        }
    }

    Connections { target: sessionManager; function onSessionFinished() { refresh() } }
    Component.onCompleted: refresh()
    onProgressPointsChanged: lineCanvas.requestPaint()

    function gradeColor(pct) { return pct >= 90 ? "#059669" : pct >= 75 ? "#1a3a8f" : pct >= 60 ? "#f59e0b" : "#dc2626" }

    function refresh() {
        sessionTableModel.reload()
        var s = sessionTableModel.summary()
        totalAttempts = s.total
        avgPercent = s.avg
        bestPercent = s.best
        progressPoints = sessionTableModel.progressPoints()
    }
}