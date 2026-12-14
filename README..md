Реализован механизм экрана авторизации.
Текущая архитектура проекта
TestEditor/
├── CMakeLists.txt
├── main.cpp
├── usermanager.h
├── usermanager.cpp
├── qml/
│   ├── Main.qml            # Главный контейнер с StackView
│   ├── LoginPage.qml       # Экран авторизации
│   ├── TeacherMainPage.qml # Главный экран преподавателя
│   └── StudentMainPage.qml # Главный экран студента
├── build/
│   ├── Desktop_Qt_6_11_2_MinGW_64_bit_Debug/
│   │   └──users.json              # Файл с пользователями