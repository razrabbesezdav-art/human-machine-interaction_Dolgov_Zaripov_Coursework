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
#include <QDateTime>
#include <QRegularExpression>

class TestManager : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString testsDir READ testsDir CONSTANT)
    Q_PROPERTY(QStringList testTitles READ testTitles NOTIFY testsChanged)

public:
    explicit TestManager(QObject *parent = nullptr);

    QString testsDir() const { return m_testsDir; }
    QStringList testTitles() const;

    Q_INVOKABLE bool createTest(const QString &title, const QString &subject, const QString &topic);

    Q_INVOKABLE bool saveFullTest(const QString &title,
                                  const QString &subject,
                                  const QString &topic,
                                  int timeLimit,
                                  int passingScore,
                                  const QString &difficulty,
                                  const QJsonArray &questions);

    Q_INVOKABLE QJsonObject getTest(const QString &title) const;
    Q_INVOKABLE bool deleteTest(const QString &title);
    Q_INVOKABLE bool exportTest(const QString &testTitle, const QString &filePath);
    Q_INVOKABLE bool importTest(const QString &filePath);

    Q_INVOKABLE QJsonArray getFilteredTests(const QString &subject,
                                            const QString &topic,
                                            const QString &difficulty) const;

    Q_INVOKABLE QStringList getUniqueSubjects() const;
    Q_INVOKABLE QStringList getUniqueTopics() const;

signals:
    void testCreated(const QString &title);
    void testSaved(const QString &title);
    void testDeleted(const QString &title);
    void testsChanged();
    void errorOccurred(const QString &message);

private:
    void ensureTestsDirectory();
    QString fileNameForTitle(const QString &title) const;
    QString m_testsDir;
};

#endif // TESTMANAGER_H