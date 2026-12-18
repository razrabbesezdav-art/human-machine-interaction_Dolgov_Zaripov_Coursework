#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickStyle>
#include "usermanager.h"
#include "testmanager.h"
#include "sessionmanager.h"
#include "statisticsmanager.h"   // ← ДОБАВИТЬ
#include "models.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    QQuickStyle::setStyle("Fusion");

    QQmlApplicationEngine engine;

    UserManager userManager;
    TestManager testManager;
    SessionManager sessionManager;
    StatisticsManager statisticsManager;   // ← ДОБАВИТЬ
    TestListModel testListModel;
    SessionTableModel sessionTableModel;

    engine.rootContext()->setContextProperty("userManager", &userManager);
    engine.rootContext()->setContextProperty("testManager", &testManager);
    engine.rootContext()->setContextProperty("sessionManager", &sessionManager);
    engine.rootContext()->setContextProperty("statisticsManager", &statisticsManager);   // ← ДОБАВИТЬ
    engine.rootContext()->setContextProperty("testListModel", &testListModel);
    engine.rootContext()->setContextProperty("sessionTableModel", &sessionTableModel);

    // Observer: при смене пользователя обновляем персональные данные
    QObject::connect(&userManager, &UserManager::currentUserIdChanged, &sessionManager,
                     [&userManager, &sessionManager]() { sessionManager.setCurrentUserId(userManager.currentUserId()); });
    QObject::connect(&userManager, &UserManager::currentUserIdChanged, &testListModel,
                     [&userManager, &testListModel]() { testListModel.setCurrentUserId(userManager.currentUserId()); });
    QObject::connect(&userManager, &UserManager::currentUserIdChanged, &sessionTableModel,
                     [&userManager, &sessionTableModel]() { sessionTableModel.setCurrentUserId(userManager.currentUserId()); });

    // Observer: модели обновляются при изменении данных
    QObject::connect(&testManager, &TestManager::testCreated, &testListModel, &TestListModel::reload);
    QObject::connect(&testManager, &TestManager::testDeleted, &testListModel, &TestListModel::reload);
    QObject::connect(&testManager, &TestManager::testSaved,   &testListModel, &TestListModel::reload);
    QObject::connect(&sessionManager, &SessionManager::sessionFinished, &testListModel, &TestListModel::reload);
    QObject::connect(&sessionManager, &SessionManager::sessionFinished, &sessionTableModel, &SessionTableModel::reload);

    testListModel.reload();
    sessionTableModel.reload();

    const QUrl url(QStringLiteral("qrc:/qml/Main.qml"));
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed,
                     &app, []() { QCoreApplication::exit(-1); }, Qt::QueuedConnection);
    engine.load(url);

    return app.exec();
}