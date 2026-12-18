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

    // Создание нового теста (пустого)
    Q_INVOKABLE bool createTest(const QString &title, const QString &subject, const QString &topic);

    // Сохранение полного теста со всеми вопросами
    Q_INVOKABLE bool saveFullTest(const QString &title,
                                  const QString &subject,
                                  const QString &topic,
                                  int timeLimit,
                                  int passingScore,
                                  const QJsonArray &questions);

    // Получение полного JSON теста по названию
    Q_INVOKABLE QJsonObject getTest(const QString &title) const;

    // Удаление теста
    Q_INVOKABLE bool deleteTest(const QString &title);

    // Экспорт теста в файл
    Q_INVOKABLE bool exportTest(const QString &testTitle, const QString &filePath);

    // Импорт теста из файла
    Q_INVOKABLE bool importTest(const QString &filePath);

    // Получение отфильтрованного списка тестов
    Q_INVOKABLE QJsonArray getFilteredTests(const QString &subject,
                                            const QString &topic,
                                            const QString &difficulty) const;

    // Получение уникальных предметов
    Q_INVOKABLE QStringList getUniqueSubjects() const;

    // Получение уникальных тем
    Q_INVOKABLE QStringList getUniqueTopics() const;

signals:
    void testCreated(const QString &title);
    void testSaved(const QString &title);
    void testDeleted(const QString &title);
    void testsChanged();
    void errorOccurred(const QString &message);

private:
    void ensureTestsDirectory();
    QString m_testsDir;
};

#endif // TESTMANAGER_H