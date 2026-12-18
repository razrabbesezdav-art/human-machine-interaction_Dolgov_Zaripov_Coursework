#include "models.h"
#include "domain.h"
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonArray>
#include <QMap>
#include <QPair>
#include <QDateTime>
#include <QtMath>

// ---------- TestListModel ----------
TestListModel::TestListModel(QObject *parent) : QAbstractListModel(parent) {}
int TestListModel::rowCount(const QModelIndex &) const { return m_rows.size(); }

void TestListModel::setCurrentUserId(const QString &id) { m_userId = id; reload(); }

QHash<int, QByteArray> TestListModel::roleNames() const {
    return {
        {TitleRole,"title"},{SubjectRole,"subject"},{TopicRole,"topic"},
        {TimeLimitRole,"timeLimit"},{PassingScoreRole,"passingScore"},
        {DifficultyRole,"difficulty"},{QuestionsCountRole,"questionsCount"},
        {FileNameRole,"fileName"},{AttemptsRole,"attempts"},{BestPercentRole,"bestPercent"}
    };
}

QVariant TestListModel::data(const QModelIndex &index, int role) const {
    if (index.row() < 0 || index.row() >= m_rows.size()) return QVariant();
    const Row &r = m_rows[index.row()];
    switch (role) {
    case TitleRole: return r.title;
    case SubjectRole: return r.subject;
    case TopicRole: return r.topic;
    case TimeLimitRole: return r.timeLimit;
    case PassingScoreRole: return r.passingScore;
    case DifficultyRole: return r.difficulty;
    case QuestionsCountRole: return r.questionsCount;
    case FileNameRole: return r.fileName;
    case AttemptsRole: return r.attempts;
    case BestPercentRole: return r.bestPercent;
    }
    return QVariant();
}

void TestListModel::setFilters(const QString &subject, const QString &topic,
                               const QString &difficulty, const QString &search,
                               const QString &questionType) {
    m_subject = subject; m_topic = topic; m_difficulty = difficulty;
    m_search = search; m_questionType = questionType;
    reload();
}

void TestListModel::reload() {
    beginResetModel();
    m_rows.clear();

    // Статистика попыток ТОЛЬКО текущего студента
    QMap<QString, QPair<int,int>> stats;
    QFile sf(QDir::currentPath() + "/sessions.json");
    if (sf.open(QIODevice::ReadOnly)) {
        const QJsonArray arr = QJsonDocument::fromJson(sf.readAll()).array();
        for (const QJsonValue &v : arr) {
            const QJsonObject o = v.toObject();
            if (o["userId"].toString() != m_userId) continue;
            const QString fn = o["testFileName"].toString();
            int pct = o["percentage"].toInt(-1);
            if (pct < 0) { const int ms = o["maxScore"].toInt(0); pct = ms > 0 ? qRound(o["score"].toInt(0)*100.0/ms) : 0; }
            QPair<int,int> &p = stats[fn];
            p.first++; if (pct > p.second) p.second = pct;
        }
        sf.close();
    }

    QDir dir(QDir::currentPath() + "/tests");
    const QFileInfoList files = dir.entryInfoList(QStringList() << "*.json", QDir::Files);
    for (const QFileInfo &fi : files) {
        QFile f(fi.absoluteFilePath());
        if (!f.open(QIODevice::ReadOnly)) continue;
        const QJsonObject o = QJsonDocument::fromJson(f.readAll()).object();
        f.close();
        const Test t = Test::fromJson(o, fi.baseName());
        Row r;
        r.title = t.title; r.subject = t.subject; r.topic = t.topic;
        r.difficulty = t.difficulty; r.timeLimit = t.timeLimit;
        r.passingScore = t.passingScore; r.fileName = t.fileName;
        r.questionsCount = t.questionCount();
        for (const Question &q : t.questions) if (!r.types.contains(q.type)) r.types.append(q.type);
        r.attempts = stats.value(t.fileName).first;
        r.bestPercent = stats.value(t.fileName).second;
        if (!m_subject.isEmpty() && r.subject != m_subject) continue;
        if (!m_topic.isEmpty() && r.topic != m_topic) continue;
        if (!m_difficulty.isEmpty() && r.difficulty != m_difficulty) continue;
        if (!m_search.isEmpty() && !r.title.contains(m_search, Qt::CaseInsensitive)) continue;
        if (!m_questionType.isEmpty() && !r.types.contains(m_questionType)) continue;
        m_rows.append(r);
    }
    endResetModel();
}

// ---------- SessionTableModel ----------
SessionTableModel::SessionTableModel(QObject *parent) : QAbstractTableModel(parent) {}
int SessionTableModel::rowCount(const QModelIndex &) const { return m_rows.size(); }
int SessionTableModel::columnCount(const QModelIndex &) const { return 8; }

void SessionTableModel::setCurrentUserId(const QString &id) { m_userId = id; reload(); }

QHash<int, QByteArray> SessionTableModel::roleNames() const {
    return {
        {TitleRole,"title"},{SubjectRole,"subject"},{DateRole,"date"},{TimeRole,"timeText"},
        {ScoreRole,"score"},{MaxScoreRole,"maxScore"},{PercentRole,"percentage"},
        {GradeRole,"grade"},{PassedRole,"passed"}
    };
}

QVariant SessionTableModel::data(const QModelIndex &index, int role) const {
    if (index.row() < 0 || index.row() >= m_rows.size()) return QVariant();
    const Row &r = m_rows[index.row()];
    switch (role) {
    case TitleRole: return r.title;
    case SubjectRole: return r.subject;
    case DateRole: return r.date;
    case TimeRole: return r.timeText;
    case ScoreRole: return r.score;
    case MaxScoreRole: return r.maxScore;
    case PercentRole: return r.percentage;
    case GradeRole: return r.grade;
    case PassedRole: return r.passed;
    case Qt::DisplayRole:
        switch (index.column()) {
        case 0: return r.title;
        case 1: return r.subject;
        case 2: return r.date;
        case 3: return r.timeText;
        case 4: return QString("%1/%2").arg(r.score).arg(r.maxScore);
        case 5: return QString("%1%").arg(r.percentage);
        case 6: return r.grade;
        case 7: return r.passed ? "Пройден" : "Не пройден";
        }
    }
    return QVariant();
}

QVariant SessionTableModel::headerData(int section, Qt::Orientation orientation, int role) const {
    if (orientation != Qt::Horizontal || role != Qt::DisplayRole) return QVariant();
    switch (section) {
    case 0: return "Тест";
    case 1: return "Предмет";
    case 2: return "Дата";
    case 3: return "Время";
    case 4: return "Балл";
    case 5: return "%";
    case 6: return "Оценка";
    case 7: return "Статус";
    }
    return QVariant();
}

void SessionTableModel::reload() {
    beginResetModel();
    m_rows.clear();

    QMap<QString,int> limits;
    QDir td(QDir::currentPath() + "/tests");
    const QFileInfoList tf = td.entryInfoList(QStringList() << "*.json", QDir::Files);
    for (const QFileInfo &fi : tf) {
        QFile f(fi.absoluteFilePath());
        if (!f.open(QIODevice::ReadOnly)) continue;
        limits[fi.baseName()] = QJsonDocument::fromJson(f.readAll()).object()["timeLimit"].toInt(30);
        f.close();
    }

    QFile f(QDir::currentPath() + "/sessions.json");
    if (f.open(QIODevice::ReadOnly)) {
        const QJsonArray arr = QJsonDocument::fromJson(f.readAll()).array();
        for (const QJsonValue &v : arr) {
            const TestSession s = TestSession::fromJson(v.toObject());
            if (s.userId != m_userId) continue;   // только свои попытки
            Row r;
            r.title = s.testTitle.isEmpty() ? s.testFileName : s.testTitle;
            r.subject = s.subject.isEmpty() ? "—" : s.subject;
            const QDateTime dt = QDateTime::fromString(s.date, Qt::ISODate);
            r.date = dt.isValid() ? dt.toString("dd.MM.yyyy - hh:mm:ss") : s.date;
            const int limit = s.timeLimit > 0 ? s.timeLimit : limits.value(s.testFileName, 30);
            if (s.timeSpentSeconds >= 0) {
                const int spentMin = (s.timeSpentSeconds + 59) / 60;
                r.timeText = QString("%1 / %2 мин").arg(spentMin).arg(limit);
            } else {
                r.timeText = QString("— / %1 мин").arg(limit);
            }
            r.score = s.score; r.maxScore = s.maxScore; r.percentage = s.percentage;
            r.grade = s.grade; r.passed = s.passed;
            m_rows.append(r);
        }
        f.close();
    }
    endResetModel();
}

QVariantMap SessionTableModel::summary() const {
    int sum = 0, best = 0, pc = 0;
    for (const Row &r : m_rows) { sum += r.percentage; if (r.percentage > best) best = r.percentage; if (r.passed) pc++; }
    QVariantMap m;
    m["total"] = m_rows.size();
    m["avg"] = m_rows.isEmpty() ? 0 : qRound(sum / double(m_rows.size()));
    m["best"] = best;
    m["passed"] = pc;
    return m;
}

QVariantList SessionTableModel::progressPoints() const {
    QVariantList l; for (const Row &r : m_rows) l.append(r.percentage); return l;
}

QVariantList SessionTableModel::gradeCounts() const {
    int g[4] = {0,0,0,0};
    for (const Row &r : m_rows) g[r.percentage >= 90 ? 0 : r.percentage >= 75 ? 1 : r.percentage >= 60 ? 2 : 3]++;
    return QVariantList{g[0],g[1],g[2],g[3]};
}
