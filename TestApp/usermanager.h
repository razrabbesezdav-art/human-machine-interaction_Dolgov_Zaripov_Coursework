#ifndef USERMANAGER_H
#define USERMANAGER_H

#include <QObject>
#include <QString>

class UserManager : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString currentRole READ currentRole NOTIFY currentRoleChanged)
    Q_PROPERTY(QString currentUserName READ currentUserName NOTIFY currentUserNameChanged)

public:
    explicit UserManager(QObject *parent = nullptr);

    QString currentRole() const;
    QString currentUserName() const;

    Q_INVOKABLE bool authenticate(const QString &login, const QString &password, const QString &role);
    Q_INVOKABLE void logout();

signals:
    void authenticationSuccess(const QString &role);
    void authenticationFailed(const QString &error);
    void currentRoleChanged();
    void currentUserNameChanged();

private:
    bool loadUsers();
    QString m_currentRole;
    QString m_currentUserName;

    struct User {
        QString id;
        QString login;
        QString password;
        QString role;
        QString fullName;
    };
    QList<User> m_users;
};

#endif // USERMANAGER_H