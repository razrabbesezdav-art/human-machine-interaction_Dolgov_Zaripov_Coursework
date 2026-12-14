#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include "usermanager.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    QQmlApplicationEngine engine;

    UserManager userManager;
    engine.rootContext()->setContextProperty("userManager", &userManager);

    const QUrl url(QStringLiteral("qrc:/TestEditor/qml/Main.qml"));
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed,
                     &app, []() { QCoreApplication::exit(-1); },
                     Qt::QueuedConnection);
    engine.load(url);

    return app.exec();
}