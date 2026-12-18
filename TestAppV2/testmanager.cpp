#include "testmanager.h"
#include <QDebug>
#include <algorithm>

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

QString TestManager::fileNameForTitle(const QString &title) const
{
    QString fileName = title.trimmed();
    fileName.replace(QRegularExpression("[^a-zA-Zа-яА-Я0-9_]"), "_");
    if (fileName.isEmpty()) fileName = "test";
    fileName += ".json";
    return fileName;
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
            const QString t = obj["title"].toString();
            if (!t.isEmpty()) titles.append(t);
        }
    }
    titles.sort(Qt::CaseInsensitive);
    return titles;
}

bool TestManager::createTest(const QString &title, const QString &subject, const QString &topic)
{
    const QString trimmedTitle = title.trimmed();
    if (trimmedTitle.isEmpty()) {
        emit errorOccurred("Название теста не может быть пустым");
        return false;
    }

    const QString fileName = fileNameForTitle(trimmedTitle);
    const QString filePath = m_testsDir + "/" + fileName;

    if (QFile::exists(filePath)) {
        emit errorOccurred("Тест с таким названием уже существует");
        return false;
    }

    QJsonObject testObj;
    testObj["id"] = QDateTime::currentMSecsSinceEpoch();
    testObj["title"] = trimmedTitle;
    testObj["subject"] = subject.trimmed().isEmpty() ? "Не указан" : subject.trimmed();
    testObj["topic"] = topic.trimmed().isEmpty() ? "Не указана" : topic.trimmed();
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

    emit testCreated(trimmedTitle);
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
    const QString trimmedTitle = title.trimmed();
    if (trimmedTitle.isEmpty()) {
        emit errorOccurred("Название теста не может быть пустым");
        return false;
    }

    const QString fileName = fileNameForTitle(trimmedTitle);
    const QString filePath = m_testsDir + "/" + fileName;

    QJsonObject testObj;

    QFile existing(filePath);
    if (existing.open(QIODevice::ReadOnly)) {
        QJsonObject old = QJsonDocument::fromJson(existing.readAll()).object();
        existing.close();
        if (old.contains("id") && !old["id"].isNull())
            testObj["id"] = old["id"];
        else
            testObj["id"] = QDateTime::currentMSecsSinceEpoch();

        if (old.contains("createdAt") && !old["createdAt"].toString().isEmpty())
            testObj["createdAt"] = old["createdAt"];
        else
            testObj["createdAt"] = QDateTime::currentDateTime().toString(Qt::ISODate);
    } else {
        testObj["id"] = QDateTime::currentMSecsSinceEpoch();
        testObj["createdAt"] = QDateTime::currentDateTime().toString(Qt::ISODate);
    }

    testObj["title"] = trimmedTitle;
    testObj["subject"] = subject.trimmed().isEmpty() ? "Не указан" : subject.trimmed();
    testObj["topic"] = topic.trimmed().isEmpty() ? "Не указана" : topic.trimmed();
    testObj["timeLimit"] = qMax(1, timeLimit);
    testObj["passingScore"] = qBound(0, passingScore, 100);
    testObj["difficulty"] = difficulty.trimmed().isEmpty() ? "medium" : difficulty.trimmed();
    testObj["questions"] = questions;

    QFile file(filePath);
    if (!file.open(QIODevice::WriteOnly)) {
        emit errorOccurred("Не удалось сохранить тест");
        return false;
    }
    file.write(QJsonDocument(testObj).toJson(QJsonDocument::Indented));
    file.close();

    emit testSaved(trimmedTitle);
    emit testsChanged();
    return true;
}

QJsonObject TestManager::getTest(const QString &title) const
{
    const QString wanted = title.trimmed();
    QDir dir(m_testsDir);
    dir.setNameFilters(QStringList() << "*.json");
    const QFileInfoList files = dir.entryInfoList(QDir::Files);

    // Сначала быстрый путь по имени файла
    const QString directPath = m_testsDir + "/" + fileNameForTitle(wanted);
    if (QFile::exists(directPath)) {
        QFile f(directPath);
        if (f.open(QIODevice::ReadOnly)) {
            QJsonObject obj = QJsonDocument::fromJson(f.readAll()).object();
            f.close();
            if (obj["title"].toString().trimmed() == wanted)
                return obj;
        }
    }

    // Fallback: полный перебор
    for (const QFileInfo &fi : files) {
        QFile f(fi.absoluteFilePath());
        if (!f.open(QIODevice::ReadOnly)) continue;
        QJsonObject obj = QJsonDocument::fromJson(f.readAll()).object();
        f.close();
        if (obj["title"].toString().trimmed() == wanted) {
            return obj;
        }
    }
    return QJsonObject();
}

bool TestManager::deleteTest(const QString &title)
{
    const QString wanted = title.trimmed();
    QDir dir(m_testsDir);
    dir.setNameFilters(QStringList() << "*.json");
    const QFileInfoList files = dir.entryInfoList(QDir::Files);

    for (const QFileInfo &fi : files) {
        QFile f(fi.absoluteFilePath());
        if (!f.open(QIODevice::ReadOnly)) continue;
        QJsonObject obj = QJsonDocument::fromJson(f.readAll()).object();
        f.close();
        if (obj["title"].toString().trimmed() == wanted) {
            if (QFile::remove(fi.absoluteFilePath())) {
                emit testDeleted(wanted);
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

    const QString title = testObj["title"].toString().trimmed();

    // Проверка дубликата по title
    QDir dir(m_testsDir);
    dir.setNameFilters(QStringList() << "*.json");
    const QFileInfoList files = dir.entryInfoList(QDir::Files);
    for (const QFileInfo &fi : files) {
        QFile f(fi.absoluteFilePath());
        if (!f.open(QIODevice::ReadOnly)) continue;
        QJsonObject existing = QJsonDocument::fromJson(f.readAll()).object();
        f.close();
        if (existing["title"].toString().trimmed() == title) {
            emit errorOccurred("Тест с названием \"" + title + "\" уже существует");
            return false;
        }
    }

    const QString fileName = fileNameForTitle(title);
    const QString destPath = m_testsDir + "/" + fileName;

    QFile destFile(destPath);
    if (!destFile.open(QIODevice::WriteOnly)) {
        emit errorOccurred("Не удалось создать файл теста");
        return false;
    }

    testObj["title"] = title;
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
        if (subject.isEmpty() || subject == "Не указан") continue;
        if (!subjects.contains(subject, Qt::CaseInsensitive)) {
            subjects.append(subject);
        }
    }

    std::sort(subjects.begin(), subjects.end(), [](const QString &a, const QString &b){
        return a.localeAwareCompare(b) < 0;
    });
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
        if (topic.isEmpty() || topic == "Не указана") continue;
        if (!topics.contains(topic, Qt::CaseInsensitive)) {
            topics.append(topic);
        }
    }

    std::sort(topics.begin(), topics.end(), [](const QString &a, const QString &b){
        return a.localeAwareCompare(b) < 0;
    });
    return topics;
}