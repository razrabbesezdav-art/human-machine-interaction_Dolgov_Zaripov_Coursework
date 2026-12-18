#include "domain.h"

User User::fromJson(const QJsonObject &o) {
    User u;
    u.id = o["id"].toString();
    u.login = o["login"].toString();
    u.password = o["password"].toString();
    u.role = o["role"].toString();
    u.fullName = o["fullName"].toString();
    return u;
}

Answer Answer::fromJson(const QJsonObject &o) {
    Answer a;
    a.text = o["text"].toString();
    a.isCorrect = o["isCorrect"].toBool();
    return a;
}

QJsonObject Answer::toJson() const {
    QJsonObject o;
    o["text"] = text;
    o["isCorrect"] = isCorrect;
    return o;
}

Question Question::fromJson(const QJsonObject &o) {
    Question q;
    q.text = o["text"].toString();
    q.type = o["type"].toString("single");
    q.correctAnswer = o["correctAnswer"].toString();
    q.points = o["points"].toInt(1);
    const QJsonArray opts = o["options"].toArray();
    for (const QJsonValue &v : opts) q.options.append(v.toString());
    if (q.options.isEmpty()) q.type = "text";
    return q;
}

QJsonObject Question::toJson() const {
    QJsonObject o;
    o["text"] = text;
    o["type"] = type;
    o["correctAnswer"] = correctAnswer;
    o["points"] = points;
    QJsonArray opts;
    for (const QString &s : options) opts.append(s);
    o["options"] = opts;
    return o;
}

bool Question::isOpen() const { return type == "text" || options.isEmpty(); }

bool Question::check(const QString &studentAnswer) const {
    const QString given = studentAnswer.trimmed();
    if (given.isEmpty()) return false;
    const QString correct = correctAnswer.trimmed();
    if (isOpen()) return given.compare(correct, Qt::CaseInsensitive) == 0;
    if (type == "multiple") {
        QSet<QString> c, g;
        for (const QString &p : correct.split(";", Qt::SkipEmptyParts)) c.insert(p.trimmed());
        for (const QString &p : given.split(";", Qt::SkipEmptyParts)) g.insert(p.trimmed());
        return !c.isEmpty() && c == g;
    }
    return given == correct;
}

Test Test::fromJson(const QJsonObject &o, const QString &fileName) {
    Test t;
    t.fileName = fileName;
    t.title = o["title"].toString();
    t.subject = o["subject"].toString();
    t.topic = o["topic"].toString();
    t.difficulty = o["difficulty"].toString("medium");
    t.timeLimit = o["timeLimit"].toInt(30);
    t.passingScore = o["passingScore"].toInt(70);
    const QJsonArray qs = o["questions"].toArray();
    for (const QJsonValue &v : qs) t.questions.append(Question::fromJson(v.toObject()));
    return t;
}

int Test::maxScore() const {
    int s = 0;
    for (const Question &q : questions) s += q.points;
    return s;
}

QJsonObject TestSession::toJson() const {
    QJsonObject o;
    o["userId"] = userId;
    o["testFileName"] = testFileName;
    o["testTitle"] = testTitle;
    o["subject"] = subject;
    o["date"] = date;
    o["grade"] = grade;
    o["score"] = score;
    o["maxScore"] = maxScore;
    o["percentage"] = percentage;
    o["totalQuestions"] = totalQuestions;
    o["answeredCount"] = answeredCount;
    o["timeSpentSeconds"] = timeSpentSeconds;
    o["timeLimit"] = timeLimit;
    o["passed"] = passed;
    return o;
}

TestSession TestSession::fromJson(const QJsonObject &o) {
    TestSession s;
    s.userId = o["userId"].toString();
    s.testFileName = o["testFileName"].toString();
    s.testTitle = o["testTitle"].toString();
    s.subject = o["subject"].toString();
    s.date = o["date"].toString();
    s.grade = o["grade"].toString();
    s.score = o["score"].toInt();
    s.maxScore = o["maxScore"].toInt();
    s.percentage = o["percentage"].toInt();
    s.totalQuestions = o["totalQuestions"].toInt();
    s.answeredCount = o["answeredCount"].toInt();
    s.timeSpentSeconds = o["timeSpentSeconds"].toInt(-1);
    s.timeLimit = o["timeLimit"].toInt(0);
    s.passed = o["passed"].toBool();
    return s;
}
