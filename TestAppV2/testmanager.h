#ifndef TESTMANAGER_H
#define TESTMANAGER_H

#include <QObject>
#include <QString>
#include <QStringList>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonArray>
#include <QFile>
#include <QDir>

class TestManager : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString testsDir READ testsDir CONSTANT)

public:
    explicit TestManager(QObject *parent = nullptr);

    QString testsDir() const { return m_testsDir; }

    Q_INVOKABLE bool createTest(const QString &title, const QString &subject, const QString &topic);
    Q_INVOKABLE QStringList getTestList() const;
    Q_INVOKABLE bool deleteTest(const QString &fileName);

signals:
    void testCreated(const QString &title);
    void testDeleted(const QString &fileName);
    void errorOccurred(const QString &message);

private:
    void ensureTestsDirectory();
    QString m_testsDir;
};

#endif // TESTMANAGER_H