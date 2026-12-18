#ifndef USERMANAGER_H
#define USERMANAGER_H

#include <QObject>
#include <QString>
#include <QList>
#include "domain.h"

class UserManager : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString currentRole READ currentRole NOTIFY currentRoleChanged)
    Q_PROPERTY(QString currentUserName READ currentUserName NOTIFY currentUserNameChanged)
    Q_PROPERTY(QString currentUserId READ currentUserId NOTIFY currentUserIdChanged)

public:
    explicit UserManager(QObject *parent = nullptr);
    QString currentRole() const { return m_currentRole; }
    QString currentUserName() const { return m_currentUserName; }
    QString currentUserId() const { return m_currentUserId; }

    Q_INVOKABLE bool authenticate(const QString &login, const QString &password, const QString &role);
    Q_INVOKABLE void logout();

signals:
    void authenticationSuccess(const QString &role);
    void authenticationFailed(const QString &error);
    void currentRoleChanged();
    void currentUserNameChanged();
    void currentUserIdChanged();

private:
    bool loadUsers();
    QString m_currentRole;
    QString m_currentUserName;
    QString m_currentUserId;
    QList<User> m_users;
};

#endif // USERMANAGER_H
