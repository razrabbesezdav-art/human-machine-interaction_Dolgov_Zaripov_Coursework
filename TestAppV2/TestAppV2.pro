QT += quick quickcontrols2

CONFIG += c++17

SOURCES += \
    main.cpp \
    usermanager.cpp \
    testmanager.cpp

HEADERS += \
    usermanager.h \
    testmanager.h

RESOURCES += resources.qrc

DISTFILES += \
    users.json \
    qml/Main.qml \
    qml/LoginPage.qml \
    qml/TeacherMainPage.qml \
    qml/StudentMainPage.qml \
    qml/MyTestsPage.qml \
    qml/CreateTestPage.qml \
    qml/StatisticsPage.qml

TARGET = TestEditor
TEMPLATE = app