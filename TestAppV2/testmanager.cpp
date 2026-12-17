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

bool TestManager::createTest(const QString &title, const QString &subject, const QString &topic)
{
    if (title.isEmpty()) {
        emit errorOccurred("Название теста не может быть пустым");
        return false;
    }

    // Формируем имя файла: убираем пробелы и спецсимволы
    QString fileName = title;
    fileName.replace(" ", "_");
    // Qt 6: используем QRegularExpression вместо QRegExp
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