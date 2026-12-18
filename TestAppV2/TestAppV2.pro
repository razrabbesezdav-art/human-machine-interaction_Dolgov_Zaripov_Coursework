QT += quick quickcontrols2 charts

CONFIG += c++17

SOURCES += \
    main.cpp \
    statisticsmanager.cpp \
    usermanager.cpp \
    testmanager.cpp \
    sessionmanager.cpp \
    domain.cpp \
    questionfactory.cpp \
    models.cpp

HEADERS += \
    statisticsmanager.h \
    usermanager.h \
    testmanager.h \
    sessionmanager.h \
    domain.h \
    questionfactory.h \
    models.h

RESOURCES += resources.qrc

DISTFILES += \
    users.json \
    qml/Main.qml \
    qml/LoginPage.qml \
    qml/TeacherMainPage.qml \
    qml/StudentMainPage.qml \
    qml/AvailableTestsPage.qml \
    qml/MyTestsPage.qml \
    qml/CreateTestPage.qml \
    qml/StatisticsPage.qml \
    qml/TestTakingPage.qml \
    qml/TestResultPage.qml \
    qml/StudentStatisticsPage.qml

TARGET = TestEditor
TEMPLATE = app
