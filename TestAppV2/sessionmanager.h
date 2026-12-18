#ifndef SESSIONMANAGER_H
#define SESSIONMANAGER_H

#include <QObject>
#include <QString>
#include <QJsonArray>
#include <QJsonObject>
#include <QTimer>
#include <QMap>
#include <QVariantMap>
#include "domain.h"

class SessionManager : public QObject
{
    Q_OBJECT
    Q_PROPERTY(int currentQuestionIndex READ currentQuestionIndex NOTIFY currentQuestionIndexChanged)
    Q_PROPERTY(int totalQuestions READ totalQuestions NOTIFY sessionStarted)
    Q_PROPERTY(int remainingSeconds READ remainingSeconds NOTIFY remainingSecondsChanged)
    Q_PROPERTY(QString testTitle READ testTitle NOTIFY sessionStarted)
    Q_PROPERTY(bool isFinished READ isFinished NOTIFY sessionFinished)

public:
    explicit SessionManager(QObject *parent = nullptr);

    int currentQuestionIndex() const { return m_currentIndex; }
    int totalQuestions() const { return m_totalQuestions; }
    int remainingSeconds() const { return m_remainingSeconds; }
    QString testTitle() const { return m_test.title; }
    bool isFinished() const { return m_isFinished; }

    Q_INVOKABLE void startSession(const QString &testFileName);
    Q_INVOKABLE void submitAnswer(int questionIndex, const QString &answer);
    Q_INVOKABLE QString getAnswer(int questionIndex) const;
    Q_INVOKABLE void nextQuestion();
    Q_INVOKABLE void prevQuestion();
    Q_INVOKABLE void finishTest();
    Q_INVOKABLE QJsonObject getCurrentQuestion() const;
    Q_INVOKABLE QJsonObject getResult() const;
    Q_INVOKABLE QJsonArray getSessionsHistory() const;

    Q_INVOKABLE bool hasDraft() const;
    Q_INVOKABLE QVariantMap draftInfo() const;
    Q_INVOKABLE bool resumeSession();
    Q_INVOKABLE void discardDraft();

public slots:
    void setCurrentUserId(const QString &id);

signals:
    void currentQuestionIndexChanged();
    void sessionStarted();
    void remainingSecondsChanged();
    void sessionFinished();
    void errorOccurred(const QString &message);

private slots:
    void onTimerTick();

private:
    bool loadTestFile(const QString &fileName);
    void saveSession();
    void saveDraft();
    int calculateScore() const;
    QString gradeFor(int pct) const;
    QString draftPath() const;

    Test m_test;
    QMap<int, QString> m_answers;
    QTimer *m_timer;
    int m_currentIndex = 0;
    int m_totalQuestions = 0;
    int m_remainingSeconds = 0;
    bool m_isFinished = false;
    QString m_userId;
};

#endif // SESSIONMANAGER_H
