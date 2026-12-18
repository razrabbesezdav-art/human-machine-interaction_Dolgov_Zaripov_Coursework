Текущая структура проекта:
TestAppV2/
├── Заголовочные/
│   ├── testmanager.h      # Менеджер тестов (C++)
│   └── usermanager.h      # Менеджер пользователей (C++)
├── Исходники/
│   ├── main.cpp           # Точка входа
│   ├── testmanager.cpp    # Реализация работы с тестами
│   └── usermanager.cpp    # Реализация авторизации
├── Ресурсы/
│   ├── resources.qrc      # Qt Resource файл
│   ├── qml/               # QML-интерфейс
│   │   ├── Main.qml           # Главное окно + навигация
│   │   ├── LoginPage.qml      # Экран авторизации
│   │   ├── TeacherMainPage.qml# Главный экран преподавателя
│   │   ├── StudentMainPage.qml# Главный экран студента
│   │   ├── MyTestsPage.qml    # Список тестов с фильтрами
│   │   ├── CreateTestPage.qml # Создание/редактирование теста
│   │   └── StatisticsPage.qml # Статистика (заготовка)
│   └── users.json         # База пользователей
└── tests/                 # Папка с JSON-файлами тестов (создаётся автоматически)
 
Форма JSON-файла теста:
{
  "id": 1797518014241,
  "title": "Цифры",
  "subject": "Математика",
  "topic": "Алгебра",
  "timeLimit": 30,
  "passingScore": 70,
  "difficulty": "medium",
  "questions": [
    {
      "text": "Какая из цифр 1",
      "type": "single",
      "options": ["1", "2", "3"],
      "correctAnswer": "1",
      "points": 1
    }
  ],
  "createdAt": "2026-12-17T21:33:34"
}
Непройденные тесты лежат и сохраняются по пути "human-machine-interaction_Dolgov_Zaripov_Coursework\TestAppV2\build\Desktop_Qt_6_11_2_MinGW_64_bit\debug\tests"

Файлы с данными пользователя лежат в "\human-machine-interaction_Dolgov_Zaripov_Coursework\TestAppV2\build\Desktop_Qt_6_11_2_MinGW_64_bit\debug\users.json"

## 🔧 Известные особенности

1. **Пробелы в ключах JSON** — старые файлы могут содержать ключи вида `"title "` с пробелом. Код обрабатывает оба варианта через fallback.
2. **ListModel vs JS-массив** — для работы с `QJsonObject` из C++ используется `property var` (JS-массив), так как `ListModel` в Qt 6 некорректно распаковывает поля JSON.
3. **Навигация** — используется `StackView` для перехода между экранами; `Loader` — для динамической загрузки страниц в `TeacherMainPage`.
