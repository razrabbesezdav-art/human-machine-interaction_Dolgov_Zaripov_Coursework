#ifndef STATISTICSMANAGER_H
#define STATISTICSMANAGER_H

#include <QObject>
#include <QJsonObject>
#include <QJsonArray>
#include <QJsonDocument>
#include <QFile>
#include <QDir>
#include <QDebug>

class StatisticsManager : public QObject
{
    Q_OBJECT
    Q_PROPERTY(int correctCount READ correctCount NOTIFY dataChanged)
    Q_PROPERTY(int partialCount READ partialCount NOTIFY dataChanged)
    Q_PROPERTY(int wrongCount READ wrongCount NOTIFY dataChanged)
    Q_PROPERTY(int totalSessions READ totalSessions NOTIFY dataChanged)

public:
    explicit StatisticsManager(QObject *parent = nullptr);

    int correctCount() const { return m_correctCount; }
    int partialCount() const { return m_partialCount; }
    int wrongCount() const { return m_wrongCount; }
    int totalSessions() const { return m_totalSessions; }

    Q_INVOKABLE void refreshData();
    Q_INVOKABLE QJsonObject getStatistics() const;

signals:
    void dataChanged();

private:
    void loadData();
    QString m_sessionsPath;
    int m_correctCount = 0;
    int m_partialCount = 0;
    int m_wrongCount = 0;
    int m_totalSessions = 0;
};

#endif // STATISTICSMANAGER_H