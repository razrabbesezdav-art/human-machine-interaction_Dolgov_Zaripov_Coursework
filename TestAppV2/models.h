#ifndef MODELS_H
#define MODELS_H

#include <QAbstractListModel>
#include <QAbstractTableModel>
#include <QList>
#include <QStringList>
#include <QVariantMap>
#include <QVariantList>

class TestListModel : public QAbstractListModel {
    Q_OBJECT
public:
    enum Roles {
        TitleRole = Qt::UserRole + 1, SubjectRole, TopicRole, TimeLimitRole,
        PassingScoreRole, DifficultyRole, QuestionsCountRole, FileNameRole,
        AttemptsRole, BestPercentRole
    };
    explicit TestListModel(QObject *parent = nullptr);
    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role) const override;
    QHash<int, QByteArray> roleNames() const override;
    Q_INVOKABLE void setFilters(const QString &subject, const QString &topic,
                                const QString &difficulty, const QString &search,
                                const QString &questionType);
    void setCurrentUserId(const QString &id);
public slots:
    void reload();
private:
    struct Row {
        QString title, subject, topic, difficulty, fileName;
        int timeLimit = 30, passingScore = 70, questionsCount = 0, attempts = 0, bestPercent = 0;
        QStringList types;
    };
    QList<Row> m_rows;
    QString m_subject, m_topic, m_difficulty, m_search, m_questionType;
    QString m_userId;
};

class SessionTableModel : public QAbstractTableModel {
    Q_OBJECT
public:
    enum Roles {
        TitleRole = Qt::UserRole + 1, SubjectRole, DateRole, TimeRole,
        ScoreRole, MaxScoreRole, PercentRole, GradeRole, PassedRole
    };
    explicit SessionTableModel(QObject *parent = nullptr);
    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    int columnCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role) const override;
    QVariant headerData(int section, Qt::Orientation orientation, int role) const override;
    QHash<int, QByteArray> roleNames() const override;
    Q_INVOKABLE QVariantMap summary() const;
    Q_INVOKABLE QVariantList progressPoints() const;
    Q_INVOKABLE QVariantList gradeCounts() const;
    void setCurrentUserId(const QString &id);
public slots:
    void reload();
private:
    struct Row {
        QString title, subject, date, timeText, grade;
        int score = 0, maxScore = 0, percentage = 0;
        bool passed = false;
    };
    QList<Row> m_rows;
    QString m_userId;
};

#endif // MODELS_H
