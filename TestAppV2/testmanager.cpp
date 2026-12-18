#include "testmanager.h"
#include <QDebug>

TestManager::TestManager(QObject *parent)
    : QObject(parent)
{
    m_testsDir = QDir::currentPath() + "/tests";
    ensureTestsDirectory();
    qDebug() << "Папка тестов:" << m_testsDir;
}

void TestManager::ensureTestsDirectory()
{
    QDir dir(m_testsDir);
    if (!dir.exists()) {
        if (dir.mkpath(".")) {
            qDebug() << "Папка тестов создана успешно";
        } else {
            qWarning() << "Не удалось создать папку тестов:" << m_testsDir;
        }
    }
}

QStringList TestManager::testTitles() const
{
    QStringList titles;
    QDir dir(m_testsDir);
    if (!dir.exists()) return titles;

    dir.setNameFilters(QStringList() << "*.json");
    const QFileInfoList files = dir.entryInfoList(QDir::Files);
    for (const QFileInfo &fi : files) {
        QFile f(fi.absoluteFilePath());
        if (!f.open(QIODevice::ReadOnly)) continue;
        QJsonObject obj = QJsonDocument::fromJson(f.readAll()).object();
        f.close();
        if (!obj.isEmpty()) {
            titles.append(obj["title"].toString());
        }
    }
    return titles;
}

bool TestManager::createTest(const QString &title, const QString &subject, const QString &topic)
{
    if (title.trimmed().isEmpty()) {
        emit errorOccurred("Название теста не может быть пустым");
        return false;
    }

    QString fileName = title;
    fileName.replace(QRegularExpression("[^a-zA-Zа-яА-Я0-9_]"), "_");
    fileName += ".json";

    QString filePath = m_testsDir + "/" + fileName;

    if (QFile::exists(filePath)) {
        emit errorOccurred("Тест с таким названием уже существует");
        return false;
    }

    QJsonObject testObj;
    testObj["id"] = QDateTime::currentMSecsSinceEpoch();
    testObj["title"] = title;
    testObj["subject"] = subject.isEmpty() ? "Не указан" : subject;
    testObj["topic"] = topic.isEmpty() ? "Не указана" : topic;
    testObj["timeLimit"] = 30;
    testObj["passingScore"] = 70;
    testObj["difficulty"] = "medium";
    testObj["questions"] = QJsonArray();
    testObj["createdAt"] = QDateTime::currentDateTime().toString(Qt::ISODate);

    QFile file(filePath);
    if (!file.open(QIODevice::WriteOnly)) {
        emit errorOccurred("Не удалось создать файл теста");
        return false;
    }
    file.write(QJsonDocument(testObj).toJson(QJsonDocument::Indented));
    file.close();

    emit testCreated(title);
    emit testsChanged();
    qDebug() << "Тест создан:" << filePath;
    return true;
}

bool TestManager::saveFullTest(const QString &title,
                               const QString &subject,
                               const QString &topic,
                               int timeLimit,
                               int passingScore,
                               const QString &difficulty,
                               const QJsonArray &questions)
{
    if (title.trimmed().isEmpty()) {
        emit errorOccurred("Название теста не может быть пустым");
        return false;
    }

    QString fileName = title;
    fileName.replace(QRegularExpression("[^a-zA-Zа-яА-Я0-9_]"), "_");
    fileName += ".json";
    QString filePath = m_testsDir + "/" + fileName;

    QJsonObject testObj;

    QFile existing(filePath);
    if (existing.open(QIODevice::ReadOnly)) {
        QJsonObject old = QJsonDocument::fromJson(existing.readAll()).object();
        existing.close();
        testObj["id"] = old["id"];
        testObj["createdAt"] = old["createdAt"];
    } else {
        testObj["id"] = QDateTime::currentMSecsSinceEpoch();
        testObj["createdAt"] = QDateTime::currentDateTime().toString(Qt::ISODate);
    }

    testObj["title"] = title;
    testObj["subject"] = subject.isEmpty() ? "Не указан" : subject;
    testObj["topic"] = topic.isEmpty() ? "Не указана" : topic;
    testObj["timeLimit"] = timeLimit;
    testObj["passingScore"] = passingScore;
    testObj["difficulty"] = difficulty.isEmpty() ? "medium" : difficulty;
    testObj["questions"] = questions;

    QFile file(filePath);
    if (!file.open(QIODevice::WriteOnly)) {
        emit errorOccurred("Не удалось сохранить тест");
        return false;
    }
    file.write(QJsonDocument(testObj).toJson(QJsonDocument::Indented));
    file.close();

    emit testSaved(title);
    emit testsChanged();
    return true;
}

QJsonObject TestManager::getTest(const QString &title) const
{
    QDir dir(m_testsDir);
    dir.setNameFilters(QStringList() << "*.json");
    const QFileInfoList files = dir.entryInfoList(QDir::Files);

    for (const QFileInfo &fi : files) {
        QFile f(fi.absoluteFilePath());
        if (!f.open(QIODevice::ReadOnly)) continue;
        QJsonObject obj = QJsonDocument::fromJson(f.readAll()).object();
        f.close();
        if (obj["title"].toString() == title) {
            return obj;
        }
    }
    return QJsonObject();
}

bool TestManager::deleteTest(const QString &title)
{
    QDir dir(m_testsDir);
    dir.setNameFilters(QStringList() << "*.json");
    const QFileInfoList files = dir.entryInfoList(QDir::Files);

    for (const QFileInfo &fi : files) {
        QFile f(fi.absoluteFilePath());
        if (!f.open(QIODevice::ReadOnly)) continue;
        QJsonObject obj = QJsonDocument::fromJson(f.readAll()).object();
        f.close();
        if (obj["title"].toString() == title) {
            if (QFile::remove(fi.absoluteFilePath())) {
                emit testDeleted(title);
                emit testsChanged();
                return true;
            }
        }
    }
    emit errorOccurred("Тест не найден");
    return false;
}

bool TestManager::exportTest(const QString &testTitle, const QString &filePath)
{
    QJsonObject test = getTest(testTitle);
    if (test.isEmpty()) {
        emit errorOccurred("Тест \"" + testTitle + "\" не найден");
        return false;
    }

    QFile file(filePath);
    if (!file.open(QIODevice::WriteOnly)) {
        emit errorOccurred("Не удалось записать файл: " + filePath);
        return false;
    }

    file.write(QJsonDocument(test).toJson(QJsonDocument::Indented));
    file.close();

    qDebug() << "Тест экспортирован:" << filePath;
    return true;
}

bool TestManager::importTest(const QString &filePath)
{
    QFile file(filePath);
    if (!file.exists()) {
        emit errorOccurred("Файл не найден: " + filePath);
        return false;
    }

    if (!file.open(QIODevice::ReadOnly)) {
        emit errorOccurred("Не удалось открыть файл: " + filePath);
        return false;
    }

    QByteArray data = file.readAll();
    file.close();

    QJsonDocument doc = QJsonDocument::fromJson(data);
    if (doc.isNull() || !doc.isObject()) {
        emit errorOccurred("Некорректный формат JSON в файле");
        return false;
    }

    QJsonObject testObj = doc.object();

    if (!testObj.contains("title") || testObj["title"].toString().trimmed().isEmpty()) {
        emit errorOccurred("В файле отсутствует название теста (поле 'title')");
        return false;
    }

    QString title = testObj["title"].toString().trimmed();

    QDir dir(m_testsDir);
    dir.setNameFilters(QStringList() << "*.json");
    const QFileInfoList files = dir.entryInfoList(QDir::Files);
    for (const QFileInfo &fi : files) {
        QFile f(fi.absoluteFilePath());
        if (!f.open(QIODevice::ReadOnly)) continue;
        QJsonObject existing = QJsonDocument::fromJson(f.readAll()).object();
        f.close();
        if (existing["title"].toString() == title) {
            emit errorOccurred("Тест с названием \"" + title + "\" уже существует");
            return false;
        }
    }

    QString fileName = title;
    fileName.replace(QRegularExpression("[^a-zA-Zа-яА-Я0-9_]"), "_");
    fileName += ".json";

    QString destPath = m_testsDir + "/" + fileName;

    QFile destFile(destPath);
    if (!destFile.open(QIODevice::WriteOnly)) {
        emit errorOccurred("Не удалось создать файл теста");
        return false;
    }

    testObj["createdAt"] = QDateTime::currentDateTime().toString(Qt::ISODate);
    testObj["id"] = QDateTime::currentMSecsSinceEpoch();

    destFile.write(QJsonDocument(testObj).toJson(QJsonDocument::Indented));
    destFile.close();

    emit testCreated(title);
    emit testsChanged();
    qDebug() << "Тест импортирован:" << destPath;
    return true;
}

QJsonArray TestManager::getFilteredTests(const QString &subject,
                                         const QString &topic,
                                         const QString &difficulty) const
{
    QJsonArray result;
    QDir dir(m_testsDir);
    dir.setNameFilters(QStringList() << "*.json");
    const QFileInfoList files = dir.entryInfoList(QDir::Files);

    const QString sFilter = subject.trimmed().toLower();
    const QString tFilter = topic.trimmed().toLower();
    const QString dFilter = difficulty.trimmed().toLower();

    for (const QFileInfo &fi : files) {
        QFile f(fi.absoluteFilePath());
        if (!f.open(QIODevice::ReadOnly)) continue;
        QJsonObject obj = QJsonDocument::fromJson(f.readAll()).object();
        f.close();

        if (obj.isEmpty()) continue;

        bool matchSubject = sFilter.isEmpty()
                            || obj["subject"].toString().trimmed().toLower() == sFilter;
        bool matchTopic = tFilter.isEmpty()
                          || obj["topic"].toString().trimmed().toLower() == tFilter;
        bool matchDifficulty = dFilter.isEmpty()
                               || obj["difficulty"].toString().trimmed().toLower() == dFilter;

        if (matchSubject && matchTopic && matchDifficulty) {
            result.append(obj);
        }
    }

    return result;
}

QStringList TestManager::getUniqueSubjects() const
{
    QStringList subjects;
    QDir dir(m_testsDir);
    dir.setNameFilters(QStringList() << "*.json");
    const QFileInfoList files = dir.entryInfoList(QDir::Files);

    for (const QFileInfo &fi : files) {
        QFile f(fi.absoluteFilePath());
        if (!f.open(QIODevice::ReadOnly)) continue;
        QJsonObject obj = QJsonDocument::fromJson(f.readAll()).object();
        f.close();

        QString subject = obj["subject"].toString().trimmed();
        if (!subject.isEmpty() && !subjects.contains(subject)) {
            subjects.append(subject);
        }
    }

    return subjects;
}

QStringList TestManager::getUniqueTopics() const
{
    QStringList topics;
    QDir dir(m_testsDir);
    dir.setNameFilters(QStringList() << "*.json");
    const QFileInfoList files = dir.entryInfoList(QDir::Files);

    for (const QFileInfo &fi : files) {
        QFile f(fi.absoluteFilePath());
        if (!f.open(QIODevice::ReadOnly)) continue;
        QJsonObject obj = QJsonDocument::fromJson(f.readAll()).object();
        f.close();

        QString topic = obj["topic"].toString().trimmed();
        if (!topic.isEmpty() && !topics.contains(topic)) {
            topics.append(topic);
        }
    }

    return topics;
}