#include "usermanager.h"
#include <QFile>
#include <QDir>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonArray>
#include <QDebug>

UserManager::UserManager(QObject *parent)
    : QObject(parent)
{
    loadUsers();
}

QString UserManager::currentRole() const { return m_currentRole; }
QString UserManager::currentUserName() const { return m_currentUserName; }

bool UserManager::loadUsers()
{
    QFile file("users.json");
    if (!file.open(QIODevice::ReadOnly)) {
        qWarning() << "Не удалось открыть users.json";
        return false;
    }

    QByteArray data = file.readAll();
    file.close();

    QJsonDocument doc = QJsonDocument::fromJson(data);
    QJsonObject root = doc.object();
    QJsonArray usersArray = root["users"].toArray();

    m_users.clear();
    for (const QJsonValue &value : usersArray) {
        QJsonObject obj = value.toObject();
        User user;
        user.id = obj["id"].toString();
        user.login = obj["login"].toString();
        user.password = obj["password"].toString();
        user.role = obj["role"].toString();
        user.fullName = obj["fullName"].toString();
        m_users.append(user);
    }

    qDebug() << "Загружено пользователей:" << m_users.size();
    return true;
}

bool UserManager::authenticate(const QString &login, const QString &password, const QString &role)
{
    if (login.isEmpty() || password.isEmpty()) {
        emit authenticationFailed("Введите логин и пароль");
        return false;
    }

    for (const User &user : m_users) {
        if (user.login == login && user.password == password && user.role == role) {
            m_currentRole = role;
            m_currentUserName = user.fullName;
            emit currentRoleChanged();
            emit currentUserNameChanged();
            emit authenticationSuccess(role);
            qDebug() << "Авторизация успешна:" << user.fullName << "роль:" << role;
            return true;
        }
    }

    emit authenticationFailed("Неверный логин или пароль для выбранной роли");
    return false;
}

void UserManager::logout()
{
    m_currentRole.clear();
    m_currentUserName.clear();
    emit currentRoleChanged();
    emit currentUserNameChanged();
}