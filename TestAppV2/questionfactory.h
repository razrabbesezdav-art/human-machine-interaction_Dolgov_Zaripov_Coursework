#ifndef QUESTIONFACTORY_H
#define QUESTIONFACTORY_H

#include "domain.h"
#include <QJsonObject>

// Паттерн Factory: единая точка создания вопросов разных типов
// (одиночный выбор, множественный выбор, открытый ответ).
class QuestionFactory {
public:
    static Question create(const QString &type, const QJsonObject &data);
    static Question fromJson(const QJsonObject &o);
};

#endif // QUESTIONFACTORY_H
