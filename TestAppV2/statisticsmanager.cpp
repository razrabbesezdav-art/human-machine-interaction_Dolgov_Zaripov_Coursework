#include "statisticsmanager.h"

StatisticsManager::StatisticsManager(QObject *parent)
    : QObject(parent)
{
    m_sessionsPath = QDir::currentPath() + "/sessions.json";
    loadData();
    qDebug() << "StatisticsManager: путь к sessions.json:" << m_sessionsPath;
}

void StatisticsManager::loadData()
{
    QFile file(m_sessionsPath);
    if (!file.exists()) {
        qWarning() << "StatisticsManager: файл sessions.json не найден";
        m_correctCount = m_partialCount = m_wrongCount = m_totalSessions = 0;
        emit dataChanged();
        return;
    }
    if (!file.open(QIODevice::ReadOnly)) {
        qWarning() << "StatisticsManager: не удалось открыть sessions.json";
        return;
    }

    QByteArray data = file.readAll();
    file.close();

    QJsonDocument doc = QJsonDocument::fromJson(data);
    if (!doc.isArray()) {
        qWarning() << "StatisticsManager: sessions.json не является массивом";
        return;
    }

    QJsonArray sessions = doc.array();
    m_correctCount = 0;
    m_partialCount = 0;   // пропущенные (неотвеченные)
    m_wrongCount = 0;
    m_totalSessions = sessions.size();

    for (const QJsonValue &value : sessions) {
        QJsonObject s = value.toObject();
        int score          = s["score"].toInt(0);
        int answeredCount  = s["answeredCount"].toInt(0);
        int totalQuestions = s["totalQuestions"].toInt(0);

        m_correctCount += score;                              // правильные
        m_wrongCount   += (answeredCount - score);            // отвечено, но неверно
        m_partialCount += (totalQuestions - answeredCount);   // пропущено
    }

    qDebug() << "StatisticsManager: сессий:" << m_totalSessions
             << "правильных:" << m_correctCount
             << "неправильных:" << m_wrongCount
             << "пропущенных:" << m_partialCount;

    emit dataChanged();
}

void StatisticsManager::refreshData() { loadData(); }

QJsonObject StatisticsManager::getStatistics() const
{
    QJsonObject stats;
    stats["correctCount"] = m_correctCount;
    stats["partialCount"] = m_partialCount;
    stats["wrongCount"]   = m_wrongCount;
    stats["totalSessions"] = m_totalSessions;
    return stats;
}