#ifndef DOMAIN_H
#define DOMAIN_H

#include <QString>
#include <QStringList>
#include <QJsonObject>
#include <QJsonArray>
#include <QList>
#include <QSet>

class User {
public:
    QString id, login, password, role, fullName;
    static User fromJson(const QJsonObject &o);
    bool isStudent() const { return role == "student"; }
    bool isTeacher() const { return role == "teacher"; }
};

class Answer {
public:
    QString text;
    bool isCorrect = false;
    static Answer fromJson(const QJsonObject &o);
    QJsonObject toJson() const;
};

class Question {
public:
    QString text;
    QString type;
    QStringList options;
    QString correctAnswer;
    int points = 1;
    static Question fromJson(const QJsonObject &o);
    QJsonObject toJson() const;
    bool isOpen() const;
    bool check(const QString &studentAnswer) const;
};

class Test {
public:
    QString fileName, title, subject, topic, difficulty;
    int timeLimit = 30;
    int passingScore = 70;
    QList<Question> questions;
    static Test fromJson(const QJsonObject &o, const QString &fileName);
    int maxScore() const;
    int questionCount() const { return questions.size(); }
};

class TestSession {
public:
    QString userId, testFileName, testTitle, subject, date, grade;
    int score = 0, maxScore = 0, percentage = 0, totalQuestions = 0, answeredCount = 0;
    int timeSpentSeconds = -1;   // -1 = не записано (старые сессии)
    int timeLimit = 0;           // 0 = не записано, берём из теста
    bool passed = false;
    QJsonObject toJson() const;
    static TestSession fromJson(const QJsonObject &o);
};

#endif // DOMAIN_H
