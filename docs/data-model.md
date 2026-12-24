# Модель данных CloudTasks

## Назначение

PostgreSQL используется для хранения пользователей и задач независимо от процесса FastAPI. На текущем этапе REST API продолжает использовать словарь Python в оперативной памяти.

## Таблица users

| Поле | Тип | Ограничения |
|---|---|---|
| id | INTEGER | GENERATED ALWAYS AS IDENTITY, PRIMARY KEY |
| name | TEXT | NOT NULL, CHECK длины от 1 до 120 после удаления крайних пробельных символов |
| email | TEXT | NOT NULL, UNIQUE, CHECK нормализованного адреса |
| role | TEXT | NOT NULL, DEFAULT 'user', CHECK user или admin |
| created_at | TIMESTAMPTZ | NOT NULL, DEFAULT CURRENT_TIMESTAMP |

## Таблица tasks

| Поле | Тип | Ограничения |
|---|---|---|
| id | INTEGER | GENERATED ALWAYS AS IDENTITY, PRIMARY KEY |
| title | TEXT | NOT NULL, CHECK длины от 1 до 120, без крайних пробельных символов |
| description | TEXT | NOT NULL, DEFAULT '', CHECK длины до 2000 |
| status | TEXT | NOT NULL, DEFAULT 'new', CHECK new, in_progress или done |
| priority | TEXT | NOT NULL, DEFAULT 'normal', CHECK low, normal или high |
| due_date | DATE | Допускает NULL |
| owner_id | INTEGER | NOT NULL, FOREIGN KEY REFERENCES users(id) ON DELETE RESTRICT |
| created_at | TIMESTAMPTZ | NOT NULL, DEFAULT CURRENT_TIMESTAMP |
| updated_at | TIMESTAMPTZ | NOT NULL, DEFAULT CURRENT_TIMESTAMP |

## Связь таблиц

Между users и tasks используется связь один ко многим. Один пользователь может иметь несколько задач или не иметь ни одной. Каждая задача имеет одного существующего владельца.

Первичные ключи id однозначно определяют записи. Внешний ключ tasks.owner_id ссылается на users.id.

Правило ON DELETE RESTRICT запрещает удаление пользователя, пока существуют связанные с ним задачи.

Название задачи не является уникальным, поскольку разные задачи могут иметь одинаковые названия. Email пользователя уникален, чтобы исключить повторяющиеся нормализованные адреса.

Имя и email владельца не дублируются в таблице tasks. Для получения этих данных используется JOIN.

## Целостность данных

NOT NULL обеспечивает обязательность значений. UNIQUE запрещает повторение email. CHECK ограничивает допустимые значения полей. DEFAULT задаёт значения при вставке, если соответствующие поля не указаны.

Проверка email является минимальной структурной проверкой и не подтверждает существование адреса.

Поле due_date допускает NULL, поскольку срок выполнения задачи может отсутствовать.

## Границы текущего этапа

Служебный пользователь PostgreSQL cloudtasks предназначен для работы с СУБД. Записи таблицы users являются профилями будущего приложения.

Поле password_hash будет добавлено на этапе реализации входа. Аутентификация и проверка прав доступа пока не реализованы.

Внешний ключ проверяет существование владельца, но не заменяет авторизацию.

DEFAULT CURRENT_TIMESTAMP устанавливает начальное значение updated_at при вставке. При UPDATE это поле автоматически не изменяется.

SQL-записи хранятся в постоянном томе lab_db. Перезапуск API не удаляет эти записи, но очищает словарь Python. Перезапуск PostgreSQL с сохранением тома также не должен удалять подтверждённые записи.

Подключение FastAPI к PostgreSQL предусмотрено на занятии 16.
