#include "testmanager.h"
#include <QStandardPaths>
#include <QDebug>
#include <QDir>
#include <QFile>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonArray>
#include <QDateTime>
#include <QRegularExpression>
#include <QSet>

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

QJsonObject TestManager::readTestFile(const QString &fileName) const
{
    QString filePath = m_testsDir + "/" + fileName + ".json";
    QFile file(filePath);
    if (!file.exists() || !file.open(QIODevice::ReadOnly)) {
        qWarning() << "Не удалось открыть файл:" << filePath;
        return QJsonObject();
    }
    QJsonDocument doc = QJsonDocument::fromJson(file.readAll());
    file.close();
    return doc.object();
}

bool TestManager::createTest(const QString &title, const QString &subject, const QString &topic)
{
    if (title.isEmpty()) {
        emit errorOccurred("Название теста не может быть пустым");
        return false;
    }

    QString fileName = title;
    fileName.replace(" ", "_");
    fileName.replace(QRegularExpression("[^a-zA-Zа-яА-Я0-9_]"), "");
    fileName += ".json";

    QString filePath = m_testsDir + "/" + fileName;
    if (QFile::exists(filePath)) {
        emit errorOccurred("Тест с таким названием уже существует");
        return false;
    }

    QJsonObject testObj;
    testObj["id"] = QDateTime::currentMSecsSinceEpoch();
    testObj["title"] = title;
    testObj["subject"] = subject;
    testObj["topic"] = topic;
    testObj["timeLimit"] = 30;
    testObj["passingScore"] = 70;
    testObj["difficulty"] = "medium";
    testObj["questions"] = QJsonArray();
    testObj["createdAt"] = QDateTime::currentDateTime().toString(Qt::ISODate);

    QJsonDocument doc(testObj);
    QFile file(filePath);
    if (!file.open(QIODevice::WriteOnly)) {
        emit errorOccurred("Не удалось создать файл теста");
        return false;
    }
    file.write(doc.toJson(QJsonDocument::Indented));
    file.close();

    emit testCreated(title);
    qDebug() << "Тест создан:" << filePath;
    return true;
}

QStringList TestManager::getTestList() const
{
    QStringList testList;
    QDir dir(m_testsDir);
    if (!dir.exists()) {
        return testList;
    }

    QStringList filters;
    filters << "*.json";
    dir.setNameFilters(filters);
    QFileInfoList fileList = dir.entryInfoList(QDir::Files);

    for (const QFileInfo &fileInfo : fileList) {
        testList.append(fileInfo.baseName());
    }
    return testList;
}

bool TestManager::deleteTest(const QString &fileName)
{
    QString filePath = m_testsDir + "/" + fileName + ".json";
    QFile file(filePath);
    if (!file.exists()) {
        emit errorOccurred("Файл теста не найден");
        return false;
    }

    if (file.remove()) {
        emit testDeleted(fileName);
        qDebug() << "Тест удалён:" << filePath;
        return true;
    }

    emit errorOccurred("Не удалось удалить файл теста");
    return false;
}

QJsonArray TestManager::getFilteredTests(const QString &subject,
                                         const QString &topic,
                                         const QString &difficulty) const
{
    QJsonArray result;
    QDir dir(m_testsDir);
    if (!dir.exists()) {
        return result;
    }

    QStringList filters;
    filters << "*.json";
    dir.setNameFilters(filters);
    QFileInfoList fileList = dir.entryInfoList(QDir::Files);

    for (const QFileInfo &fileInfo : fileList) {
        QJsonObject testObj = readTestFile(fileInfo.baseName());
        if (testObj.isEmpty()) {
            continue;
        }

        // Fallback на ключи с пробелами для старых файлов
        QString subj = testObj["subject"].toString().trimmed();
        if (subj.isEmpty()) subj = testObj["subject "].toString().trimmed();

        QString top = testObj["topic"].toString().trimmed();
        if (top.isEmpty()) top = testObj["topic "].toString().trimmed();

        QString diff = testObj["difficulty"].toString().trimmed();

        qDebug() << "Сравниваем:" << diff << "==" << difficulty.trimmed();
        if (diff.isEmpty()) diff = testObj["difficulty "].toString().trimmed();

        bool matchSubject = subject.isEmpty() || subj == subject.trimmed();
        bool matchTopic = topic.isEmpty() || top == topic.trimmed();
        bool matchDifficulty = difficulty.isEmpty() || diff == difficulty.trimmed();

        if (matchSubject && matchTopic && matchDifficulty) {
            result.append(testObj);
        }
    }

    return result;
}

QStringList TestManager::getUniqueSubjects() const
{
    QStringList subjects;
    QJsonArray tests = getFilteredTests();
    QSet<QString> uniqueSet;

    for (int i = 0; i < tests.size(); ++i) {
        QString subject = tests[i].toObject()["subject"].toString().trimmed();
        if (subject.isEmpty()) subject = tests[i].toObject()["subject "].toString().trimmed();
        if (!subject.isEmpty()) {
            uniqueSet.insert(subject);
        }
    }

    subjects = uniqueSet.values();
    subjects.sort();
    return subjects;
}

QStringList TestManager::getUniqueTopics() const
{
    QStringList topics;
    QJsonArray tests = getFilteredTests();
    QSet<QString> uniqueSet;

    for (int i = 0; i < tests.size(); ++i) {
        QString topic = tests[i].toObject()["topic"].toString().trimmed();
        if (topic.isEmpty()) topic = tests[i].toObject()["topic "].toString().trimmed();
        if (!topic.isEmpty()) {
            uniqueSet.insert(topic);
        }
    }

    topics = uniqueSet.values();
    topics.sort();
    return topics;
}

QStringList TestManager::getUniqueDifficulties() const
{
    QStringList difficulties;
    QJsonArray tests = getFilteredTests();
    QSet<QString> uniqueSet;

    for (int i = 0; i < tests.size(); ++i) {
        QString difficulty = tests[i].toObject()["difficulty"].toString().trimmed();
        if (difficulty.isEmpty()) difficulty = tests[i].toObject()["difficulty "].toString().trimmed();
        if (!difficulty.isEmpty()) {
            uniqueSet.insert(difficulty);
        }
    }

    difficulties = uniqueSet.values();
    difficulties.sort();
    return difficulties;
}

QJsonObject TestManager::loadTest(const QString &fileName) const
{
    return readTestFile(fileName);
}

bool TestManager::saveTestJson(const QString &jsonString, const QString &fileName)
{
    if (fileName.isEmpty()) {
        emit errorOccurred("Не задано имя файла");
        return false;
    }

    QJsonDocument doc = QJsonDocument::fromJson(jsonString.toUtf8());
    if (doc.isNull()) {
        emit errorOccurred("Невалидный JSON");
        return false;
    }

    QString filePath = m_testsDir + "/" + fileName + ".json";
    QFile file(filePath);
    if (!file.open(QIODevice::WriteOnly)) {
        emit errorOccurred("Не удалось сохранить файл теста");
        return false;
    }
    file.write(doc.toJson(QJsonDocument::Indented));
    file.close();
    emit testSaved(fileName);
    qDebug() << "Тест сохранён:" << filePath;
    return true;
}