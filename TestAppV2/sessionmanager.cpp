#include "sessionmanager.h"
#include "questionfactory.h"
#include <QFile>
#include <QDir>
#include <QDateTime>
#include <QJsonDocument>
#include <QDebug>

SessionManager::SessionManager(QObject *parent)
    : QObject(parent), m_timer(new QTimer(this))
{
    connect(m_timer, &QTimer::timeout, this, &SessionManager::onTimerTick);
}

void SessionManager::setCurrentUserId(const QString &id) { m_userId = id; }

QString SessionManager::draftPath() const {
    return QDir::currentPath() + "/current_session_" + (m_userId.isEmpty() ? "guest" : m_userId) + ".json";
}

bool SessionManager::loadTestFile(const QString &fileName) {
    QFile f(QDir::currentPath() + "/tests/" + fileName + ".json");
    if (!f.exists() || !f.open(QIODevice::ReadOnly)) {
        emit errorOccurred("Не удалось открыть тест: " + fileName);
        return false;
    }
    const QJsonObject o = QJsonDocument::fromJson(f.readAll()).object();
    f.close();
    m_test = Test::fromJson(o, fileName);
    for (int i = 0; i < m_test.questions.size(); ++i)
        m_test.questions[i] = QuestionFactory::fromJson(m_test.questions[i].toJson());
    m_totalQuestions = m_test.questionCount();
    return m_totalQuestions > 0;
}

void SessionManager::startSession(const QString &testFileName) {
    m_timer->stop();
    m_isFinished = false;
    m_currentIndex = 0;
    m_answers.clear();
    if (!loadTestFile(testFileName)) {
        if (m_totalQuestions == 0) emit errorOccurred("Тест не содержит вопросов");
        return;
    }
    m_remainingSeconds = m_test.timeLimit * 60;
    m_timer->start(1000);
    emit sessionStarted();
    emit currentQuestionIndexChanged();
    saveDraft();
}

void SessionManager::onTimerTick() {
    if (m_remainingSeconds > 0) {
        m_remainingSeconds--;
        emit remainingSecondsChanged();
        if (m_remainingSeconds % 5 == 0) saveDraft();
    } else {
        finishTest();
    }
}

QJsonObject SessionManager::getCurrentQuestion() const {
    if (m_currentIndex < 0 || m_currentIndex >= m_test.questions.size()) return QJsonObject();
    return m_test.questions[m_currentIndex].toJson();
}

void SessionManager::submitAnswer(int questionIndex, const QString &answer) {
    if (questionIndex >= 0 && questionIndex < m_totalQuestions) {
        m_answers[questionIndex] = answer;
        saveDraft();
    }
}

QString SessionManager::getAnswer(int questionIndex) const { return m_answers.value(questionIndex, ""); }

void SessionManager::nextQuestion() {
    if (m_currentIndex < m_totalQuestions - 1) { m_currentIndex++; emit currentQuestionIndexChanged(); saveDraft(); }
}

void SessionManager::prevQuestion() {
    if (m_currentIndex > 0) { m_currentIndex--; emit currentQuestionIndexChanged(); saveDraft(); }
}

void SessionManager::finishTest() {
    if (m_isFinished) return;
    m_timer->stop();
    m_isFinished = true;
    saveSession();
    QFile::remove(draftPath());
    emit sessionFinished();
}

int SessionManager::calculateScore() const {
    int score = 0;
    for (int i = 0; i < m_test.questions.size(); ++i)
        if (m_test.questions[i].check(m_answers.value(i, ""))) score += m_test.questions[i].points;
    return score;
}

QString SessionManager::gradeFor(int pct) const {
    if (pct >= 90) return "Отлично";
    if (pct >= 75) return "Хорошо";
    if (pct >= 60) return "Удовлетворительно";
    return "Неудовлетворительно";
}

QJsonObject SessionManager::getResult() const {
    const int maxScore = m_test.maxScore();
    const int score = calculateScore();
    const int pct = maxScore > 0 ? qRound(score * 100.0 / maxScore) : 0;
    QJsonArray details;
    for (int i = 0; i < m_test.questions.size(); ++i) {
        const Question &q = m_test.questions[i];
        const QString ans = m_answers.value(i, "");
        QJsonObject d;
        d["index"] = i; d["text"] = q.text; d["type"] = q.type;
        d["studentAnswer"] = ans; d["correctAnswer"] = q.correctAnswer;
        d["isCorrect"] = q.check(ans); d["points"] = q.points;
        details.append(d);
    }
    QJsonObject r;
    r["testTitle"] = m_test.title; r["score"] = score; r["maxScore"] = maxScore;
    r["percentage"] = pct; r["grade"] = gradeFor(pct);
    r["passed"] = pct >= m_test.passingScore; r["passingScore"] = m_test.passingScore;
    r["details"] = details;
    return r;
}

void SessionManager::saveSession() {
    const QString path = QDir::currentPath() + "/sessions.json";
    QJsonArray sessions;
    QFile f(path);
    if (f.exists() && f.open(QIODevice::ReadOnly)) {
        sessions = QJsonDocument::fromJson(f.readAll()).array();
        f.close();
    }
    int answered = 0;
    for (auto it = m_answers.constBegin(); it != m_answers.constEnd(); ++it)
        if (!it.value().trimmed().isEmpty()) answered++;

    const QJsonObject res = getResult();
    TestSession s;
    s.userId = m_userId;
    s.testFileName = m_test.fileName;
    s.testTitle = m_test.title;
    s.subject = m_test.subject;
    s.date = QDateTime::currentDateTime().toString(Qt::ISODate);
    s.score = res["score"].toInt();
    s.maxScore = res["maxScore"].toInt();
    s.percentage = res["percentage"].toInt();
    s.grade = res["grade"].toString();
    s.passed = res["passed"].toBool();
    s.totalQuestions = m_totalQuestions;
    s.answeredCount = answered;
    s.timeLimit = m_test.timeLimit;
    s.timeSpentSeconds = m_test.timeLimit * 60 - m_remainingSeconds;
    sessions.append(s.toJson());

    if (f.open(QIODevice::WriteOnly)) {
        f.write(QJsonDocument(sessions).toJson(QJsonDocument::Indented));
        f.close();
    }
}

void SessionManager::saveDraft() {
    QJsonObject o;
    o["testFileName"] = m_test.fileName;
    o["testTitle"] = m_test.title;
    o["currentIndex"] = m_currentIndex;
    o["remainingSeconds"] = m_remainingSeconds;
    o["userId"] = m_userId;
    QJsonObject a;
    for (auto it = m_answers.constBegin(); it != m_answers.constEnd(); ++it)
        a[QString::number(it.key())] = it.value();
    o["answers"] = a;
    QFile f(draftPath());
    if (f.open(QIODevice::WriteOnly)) { f.write(QJsonDocument(o).toJson(QJsonDocument::Compact)); f.close(); }
}

bool SessionManager::hasDraft() const { return QFile::exists(draftPath()); }

QVariantMap SessionManager::draftInfo() const {
    QVariantMap m;
    QFile f(draftPath());
    if (!f.open(QIODevice::ReadOnly)) return m;
    const QJsonObject o = QJsonDocument::fromJson(f.readAll()).object();
    f.close();
    m["testFileName"] = o["testFileName"].toString();
    m["testTitle"] = o["testTitle"].toString();
    m["remainingSeconds"] = o["remainingSeconds"].toInt();
    m["answered"] = o["answers"].toObject().size();
    return m;
}

bool SessionManager::resumeSession() {
    QFile f(draftPath());
    if (!f.open(QIODevice::ReadOnly)) return false;
    const QJsonObject o = QJsonDocument::fromJson(f.readAll()).object();
    f.close();
    const QString fn = o["testFileName"].toString();
    if (!loadTestFile(fn)) return false;
    m_isFinished = false;
    m_currentIndex = qBound(0, o["currentIndex"].toInt(), m_totalQuestions - 1);
    m_remainingSeconds = o["remainingSeconds"].toInt(m_test.timeLimit * 60);
    m_answers.clear();
    const QJsonObject a = o["answers"].toObject();
    for (auto it = a.constBegin(); it != a.constEnd(); ++it)
        m_answers[it.key().toInt()] = it.value().toString();
    m_timer->start(1000);
    emit sessionStarted();
    emit currentQuestionIndexChanged();
    return true;
}

void SessionManager::discardDraft() { QFile::remove(draftPath()); }

QJsonArray SessionManager::getSessionsHistory() const {
    QFile f(QDir::currentPath() + "/sessions.json");
    if (!f.exists() || !f.open(QIODevice::ReadOnly)) return QJsonArray();
    const QJsonArray arr = QJsonDocument::fromJson(f.readAll()).array();
    f.close();
    return arr;
}
