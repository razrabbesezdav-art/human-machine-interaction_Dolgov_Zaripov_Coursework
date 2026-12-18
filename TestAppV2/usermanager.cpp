#include "usermanager.h"
#include <QFile>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonArray>
#include <QDebug>

UserManager::UserManager(QObject *parent) : QObject(parent) { loadUsers(); }

bool UserManager::loadUsers() {
    QFile file(":/users.json");
    if (!file.open(QIODevice::ReadOnly)) { qWarning() << "Не удалось открыть users.json"; return false; }
    const QJsonArray arr = QJsonDocument::fromJson(file.readAll()).object()["users"].toArray();
    file.close();
    m_users.clear();
    for (const QJsonValue &v : arr) m_users.append(User::fromJson(v.toObject()));
    return true;
}

bool UserManager::authenticate(const QString &login, const QString &password, const QString &role) {
    if (login.isEmpty() || password.isEmpty()) {
        emit authenticationFailed("Введите логин и пароль");
        return false;
    }
    for (const User &u : m_users) {
        if (u.login == login && u.password == password && u.role == role) {
            m_currentRole = role;
            m_currentUserName = u.fullName;
            m_currentUserId = u.id;
            emit currentRoleChanged();
            emit currentUserNameChanged();
            emit currentUserIdChanged();
            emit authenticationSuccess(role);
            return true;
        }
    }
    emit authenticationFailed("Неверный логин или пароль для выбранной роли");
    return false;
}

void UserManager::logout() {
    m_currentRole.clear();
    m_currentUserName.clear();
    m_currentUserId.clear();
    emit currentRoleChanged();
    emit currentUserNameChanged();
    emit currentUserIdChanged();
}
