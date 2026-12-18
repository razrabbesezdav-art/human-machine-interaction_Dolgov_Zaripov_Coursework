#include "questionfactory.h"

Question QuestionFactory::create(const QString &type, const QJsonObject &data) {
    Question q = Question::fromJson(data);

    if (type == "single") {
        q.type = q.options.isEmpty() ? "text" : "single";
    } else if (type == "multiple") {
        q.type = q.options.isEmpty() ? "text" : "multiple";
    } else if (type == "text") {
        q.type = "text";
        q.options.clear();
    } else {
        q.type = q.options.isEmpty() ? "text" : "single";
    }
    return q;
}

Question QuestionFactory::fromJson(const QJsonObject &o) {
    return create(o["type"].toString("single"), o);
}
