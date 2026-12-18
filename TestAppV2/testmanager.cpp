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

TestManager::TestManager(QObject *parent) : QObject(parent)
{
    m_testsDir = QDir::currentPath() + "/tests";
    ensureTestsDirectory();
}

void TestManager::ensureTestsDirectory()
{
    QDir dir(m_testsDir);
    if (!dir.exists()) dir.mkpath(".");
}

QJsonObject TestManager::readTestFile(const QString &fileName) const
{
    QFile file(m_testsDir + "/" + fileName + ".json");
    if (!file.exists() || !file.open(QIODevice::ReadOnly)) return QJsonObject();
    QJsonDocument doc = QJsonDocument::fromJson(file.readAll());
    file.close();
    return doc.object();
}

bool TestManager::createTest(const QString &title, const QString &subject, const QString &topic)
{
    if (title.isEmpty()) { emit errorOccurred("Название теста не может быть пустым"); return false; }
    QString fileName = title;
    fileName.replace(" ", "_").replace(QRegularExpression("[^a-zA-Zа-яА-Я0-9_]"), "");
    fileName += ".json";
    QString filePath = m_testsDir + "/" + fileName;
    if (QFile::exists(filePath)) { emit errorOccurred("Тест с таким названием уже существует"); return false; }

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

    QFile file(filePath);
    if (!file.open(QIODevice::WriteOnly)) { emit errorOccurred("Не удалось создать файл теста"); return false; }
    file.write(QJsonDocument(testObj).toJson(QJsonDocument::Indented));
    file.close();
    emit testCreated(title);
    return true;
}

QStringList TestManager::getTestList() const
{
    QStringList testList;
    QDir dir(m_testsDir);
    if (!dir.exists()) return testList;
    dir.setNameFilters(QStringList() << "*.json");
    const QFileInfoList fileList = dir.entryInfoList(QDir::Files);
    for (const QFileInfo &fi : fileList) testList.append(fi.baseName());
    return testList;
}

bool TestManager::deleteTest(const QString &fileName)
{
    QFile file(m_testsDir + "/" + fileName + ".json");
    if (!file.exists()) { emit errorOccurred("Файл теста не найден"); return false; }
    if (file.remove()) { emit testDeleted(fileName); return true; }
    emit errorOccurred("Не удалось удалить файл теста");
    return false;
}

QJsonArray TestManager::getFilteredTests(const QString &subject, const QString &topic, const QString &difficulty) const
{
    QJsonArray result;
    QDir dir(m_testsDir);
    if (!dir.exists()) return result;
    dir.setNameFilters(QStringList() << "*.json");
    const QFileInfoList fileList = dir.entryInfoList(QDir::Files);
    for (const QFileInfo &fi : fileList) {
        QJsonObject o = readTestFile(fi.baseName());
        if (o.isEmpty()) continue;
        QString subj = o["subject"].toString().trimmed();
        QString top = o["topic"].toString().trimmed();
        QString diff = o["difficulty"].toString().trimmed();
        bool ms = subject.isEmpty() || subj == subject.trimmed();
        bool mt = topic.isEmpty() || top == topic.trimmed();
        bool md = difficulty.isEmpty() || diff == difficulty.trimmed();
        if (ms && mt && md) result.append(o);
    }
    return result;
}

QStringList TestManager::getUniqueSubjects() const
{
    QSet<QString> s;
    const QJsonArray tests = getFilteredTests();
    for (int i = 0; i < tests.size(); ++i) { const QString v = tests[i].toObject()["subject"].toString().trimmed(); if (!v.isEmpty()) s.insert(v); }
    QStringList l = s.values(); l.sort(); return l;
}

QStringList TestManager::getUniqueTopics() const
{
    QSet<QString> s;
    const QJsonArray tests = getFilteredTests();
    for (int i = 0; i < tests.size(); ++i) { const QString v = tests[i].toObject()["topic"].toString().trimmed(); if (!v.isEmpty()) s.insert(v); }
    QStringList l = s.values(); l.sort(); return l;
}

QStringList TestManager::getUniqueDifficulties() const
{
    QSet<QString> s;
    const QJsonArray tests = getFilteredTests();
    for (int i = 0; i < tests.size(); ++i) { const QString v = tests[i].toObject()["difficulty"].toString().trimmed(); if (!v.isEmpty()) s.insert(v); }
    QStringList l = s.values(); l.sort(); return l;
}

QJsonObject TestManager::loadTest(const QString &fileName) const { return readTestFile(fileName); }

bool TestManager::saveTestJson(const QString &jsonString, const QString &fileName)
{
    if (fileName.isEmpty()) { emit errorOccurred("Не задано имя файла"); return false; }
    QJsonDocument doc = QJsonDocument::fromJson(jsonString.toUtf8());
    if (doc.isNull()) { emit errorOccurred("Невалидный JSON"); return false; }
    QFile file(m_testsDir + "/" + fileName + ".json");
    if (!file.open(QIODevice::WriteOnly)) { emit errorOccurred("Не удалось сохранить файл теста"); return false; }
    file.write(doc.toJson(QJsonDocument::Indented));
    file.close();
    emit testSaved(fileName);
    return true;
}
