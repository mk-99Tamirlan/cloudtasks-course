# Практическая работа № 8. Постоянное хранение задач CloudTasks

Учебный псевдоним: mk-99Tamirlan

Дата выполнения: 24.12.2026

Репозиторий: https://github.com/mk-99Tamirlan/cloudtasks-course

Рабочая ветвь: feature/module03-db-api

## 1. Цель работы

Подключить FastAPI к PostgreSQL через SQLAlchemy, принять существующую схему под управление Alembic, реализовать постоянное хранение задач, проверить CRUD, валидацию и сохранность данных после перезапуска приложения и базы данных.

## 2. Исходное состояние и рабочая среда

Работа продолжена в прежнем репозитории CloudTasks.

Рабочий каталог: /workspaces/cloudtasks-course.

Среда разработки: GitHub Codespaces.

Исходная ветвь: feature/module03-schema.

Исходный коммит: e76f567.

Создана ветвь feature/module03-db-api.

Python: 3.12.11.

FastAPI: 0.115.6.

Uvicorn: 0.34.0.

PostgreSQL: 16.16.

SQLAlchemy: 2.0.36.

Alembic: 1.14.0.

psycopg: 3.2.3.

greenlet: 3.5.6.

Mako: 1.4.3.

MarkupSafe: 3.0.4.

Адрес базы данных: 127.0.0.1.

Порт PostgreSQL: 5432.

Имя базы данных: cloudtasks.

Пользователь базы данных: cloudtasks.

Пароль передаётся через переменную окружения LAB_DB_PASSWORD и не сохраняется в исходных файлах.

Контейнер PostgreSQL: cloudtasks-course-db-1.

Постоянный том: cloudtasks-course_lab_db.

Проверка python -m pip check завершилась результатом No broken requirements found.

Исходная версия приложения 0.2.0 использовала словарь Python для хранения задач.

После выполнения работы версия приложения изменена на 0.3.0.

## 3. Исходные записи занятия 14

Перед изменением приложения проверено состояние PostgreSQL.

В таблице users находился один учебный пользователь с id=1, именем Учебный пользователь, адресом student01@example.invalid и ролью user.

В таблице tasks находились две задачи с id=1 и id=2.

Полный снимок исходных данных:

```text
id | name | email | role | created_at
1 | Учебный пользователь | student01@example.invalid | user | 2026-12-24 10:12:53.705076+00
(1 row)
id | title | description | status | priority | due_date | owner_id | created_at | updated_at
1 | Спроектировать базу CloudTasks | Занятие 14 | new | normal |  | 1 | 2026-12-24 10:12:53.705076+00 | 2026-12-24 10:12:53.705076+00
2 | Проверить связь таблиц |  | in_progress | high |  | 1 | 2026-12-24 10:12:53.705076+00 | 2026-12-24 10:12:53.705076+00
(2 rows)
```

Исходные данные сохранены для последующего сравнения. Таблицы и постоянный том не удалялись.

## 4. Подготовка каркаса и зависимостей

Использован архив преподавателя CloudTasks-practice16-scaffold.zip.

Перед импортом проверено соответствие исходного SQL файла эталону преподавателя.

Получен результат:

PASS: Original SQL matches teacher scaffold

Импортированы 15 файлов каркаса, включая ORM модели, настройки соединения, миграцию Alembic и скрипты проверки.

Исходный db/01-schema.sql не перезаписывался.

Файл requirements-db.txt содержит дополнительные зависимости. В requirements-lock.txt добавлена ссылка на requirements-db.txt.

Установка завершилась успешно.

PASS: Scaffold imported

PASS: Stage 14 files are unchanged

No broken requirements found.

## 5. ORM модели и подключение

Модель User соответствует таблице users и содержит поля id, name, email, role и created_at.

Модель Task соответствует таблице tasks и содержит id, title, description, status, priority, due_date, owner_id, created_at и updated_at.

Идентификаторы создаются PostgreSQL с использованием Identity(always=True).

Поля title, description, status и priority соответствуют текстовым полям PostgreSQL.

Поле due_date соответствует типу DATE и допускает NULL.

Временные метки используют DateTime(timezone=True), соответствующий TIMESTAMPTZ.

Поле owner_id связано с users.id внешним ключом tasks_owner_fk с правилом ON DELETE RESTRICT.

ORM модели содержат ограничения CHECK, соответствующие схеме занятия 14.

Уникальность email обеспечивается ограничением UNIQUE.

TaskInput используется для проверки входных данных. Клиент может передавать title, description, status, priority и due_date.

Task является ORM моделью для работы с записью PostgreSQL.

TaskOut используется для формирования ответа API и дополнительно содержит id, owner_id, created_at и updated_at.

Настройка from_attributes позволяет Pydantic получать значения из атрибутов ORM объекта.

Настройка extra="forbid" запрещает передачу лишних полей.

## 6. Session и транзакции

Подключение реализовано в app/db/session.py.

SQLAlchemy Engine создаётся с использованием драйвера postgresql+psycopg.

Параметры соединения берутся из переменных окружения.

Используется pool_pre_ping для проверки соединений перед их повторным использованием.

Для каждого запроса создаётся отдельная Session через зависимость get_db.

При создании, изменении и удалении задачи выполняется commit.

При IntegrityError выполняется rollback, после чего API возвращает HTTP 409.

При завершении запроса Session закрывается.

Session представляет рабочий контекст взаимодействия с базой данных. Транзакция объединяет изменения, которые подтверждаются через commit или отменяются через rollback.

## 7. Принятие схемы под управление Alembic

В 10:34:12 UTC проверено подключение SQLAlchemy.

Фактический результат:

Connection: ('cloudtasks', 'cloudtasks')

1 Спроектировать базу CloudTasks new 1 None

2 Проверить связь таблиц in_progress 1 None

В 10:34:19 UTC выполнена предварительная сверка:

    python -m scripts.verify_stage14
    python -m alembic heads
    python -m alembic current

Получен результат:

PASS: users/tasks соответствуют схеме занятия 14; данные не изменены

001_stage14 (head)

До регистрации baseline команда current не показывала зарегистрированной версии.

После успешной сверки в 10:34:53 UTC выполнены команды:

    python -m scripts.verify_stage14
    python -m alembic stamp 001_stage14
    python -m alembic upgrade head
    python -m alembic current
    python -m alembic check
    python -m scripts.db_check

Фактический результат:

PASS: users/tasks соответствуют схеме занятия 14; данные не изменены

001_stage14 (head)

No new upgrade operations detected.

Connection: ('cloudtasks', 'cloudtasks')

1 Спроектировать базу CloudTasks new 1 None

2 Проверить связь таблиц in_progress 1 None

Команда stamp использована потому, что таблицы users и tasks уже существовали и содержали данные.

Stamp регистрирует номер версии в служебной таблице alembic_version, но не выполняет функцию upgrade миграции и не создаёт повторно существующие таблицы users и tasks.

После stamp команда upgrade head не потребовала применения новых миграций.

Команда current показывает зарегистрированную версию схемы.

Команда check проверяет наличие новых операций миграции, обнаруживаемых при сравнении ORM метаданных и базы данных.

Дополнительно verify_stage14 проверяет соответствие существующей схемы эталону занятия 14.

Запрос к alembic_version вернул 001_stage14.

Сравнение исходных записей до и после регистрации baseline завершилось успешно:

PASS: All original records survived baseline

PASS: Stage 14 files are unchanged

Функция downgrade исходной миграции запрещает удаление таблиц с данными.

## 8. Реализация постоянного CRUD

Маршруты находятся в app/api/tasks.py.

Работа с PostgreSQL реализована в app/services/tasks.py.

Словарь Python и счётчик идентификаторов больше не используются.

POST /tasks создаёт запись и возвращает HTTP 201.

GET /tasks возвращает список записей из PostgreSQL.

GET /tasks/{task_id} возвращает отдельную запись.

GET /tasks?status=in_progress выполняет фильтрацию на уровне SQL.

PUT /tasks/{task_id} полностью заменяет редактируемые поля.

DELETE /tasks/{task_id} удаляет запись и возвращает HTTP 204 без тела.

Учебный профиль подготовлен командой python -m scripts.prepare_demo.

Фактический результат:

Учебный профиль подготовлен: id=1; вход пока не реализован

Прежний пользователь использован повторно. Дополнительный пользователь не создавался.

Проверка синтаксиса Python завершилась успешно.

OpenAPI содержит 8 путей и 14 операций.

## 9. Проверка POST и GET

Через Swagger UI выполнен POST /tasks.

Переданное тело:

```json
{
    "title": "  Подключить PostgreSQL  ",
    "description": "Проверка постоянного хранения",
    "priority": "high",
    "due_date": "2026-12-01"
}
```

Получен HTTP 201 Created.

Фактический ответ:

```json
{
    "title": "Подключить PostgreSQL",
    "description": "Проверка постоянного хранения",
    "status": "new",
    "priority": "high",
    "due_date": "2026-12-01",
    "id": 8,
    "owner_id": 1,
    "created_at": "2026-12-24T10:38:29.257028Z",
    "updated_at": "2026-12-24T10:38:29.257028Z"
}
```

Крайние пробелы названия удалены.

Статус new назначен по умолчанию.

PostgreSQL назначил идентификатор 8.

Владелец назначен сервером, owner_id=1.

При создании значения created_at и updated_at совпали.

В 10:39:20 UTC выполнены GET /tasks и GET /tasks/8.

Получены две исходные задачи и новая контрольная задача.

Все поля задачи id=8 совпали с записью PostgreSQL.

Фактическая SQL запись после создания:

```text
id: 8
title: Подключить PostgreSQL
description: Проверка постоянного хранения
status: new
priority: high
due_date: 2026-12-01
owner_id: 1
created_at: 2026-12-24 10:38:29.257028+00
updated_at: 2026-12-24 10:38:29.257028+00
```

Пропуски в последовательности идентификаторов допустимы. PostgreSQL не обязан повторно использовать значения, полученные последовательностью во время отменённых операций.

## 10. Реализация и проверка полного PUT

Для изменения задачи используется поиск ORM объекта по идентификатору.

Если задача отсутствует, возвращается HTTP 404.

Редактируемые поля заменяются значениями модели TaskInput.

Поля id, owner_id и created_at не изменяются.

Поле updated_at получает текущее время UTC.

Изменения подтверждаются через commit, затем объект обновляется через refresh.

Для проверки полного PUT передано тело:

```json
{
    "title": "Подключить PostgreSQL",
    "status": "in_progress"
}
```

Фактический ответ после PUT:

```json
{
    "title": "Подключить PostgreSQL",
    "description": "",
    "status": "in_progress",
    "priority": "normal",
    "due_date": null,
    "id": 8,
    "owner_id": 1,
    "created_at": "2026-12-24T10:38:29.257028Z",
    "updated_at": "2026-12-24T10:40:02.500692Z"
}
```

Результаты автоматического сравнения:

PASS: id unchanged

PASS: owner_id unchanged

PASS: created_at unchanged

PASS: PUT replaced all editable fields

PASS: Omitted fields reset to defaults

PASS: updated_at increased

PASS: Full PUT contract verified

Описание стало пустой строкой, приоритет получил значение normal, срок выполнения стал null.

Это подтверждает полный характер PUT. В отличие от частичного обновления, пропущенные необязательные поля получают значения по умолчанию.

Время создания осталось 2026-12-24T10:38:29.257028Z.

Время обновления стало 2026-12-24T10:40:02.500692Z.

DEFAULT CURRENT_TIMESTAMP в PostgreSQL задаёт значение при вставке. Для обновления updated_at при PUT используется явное присваивание в приложении.

## 11. Проверка фильтрации

В 10:40:10 UTC выполнен запрос GET /tasks?status=in_progress.

Получен HTTP 200.

Фактический ответ:

```json
[
    {
        "title": "Проверить связь таблиц",
        "description": "",
        "status": "in_progress",
        "priority": "high",
        "due_date": null,
        "id": 2,
        "owner_id": 1,
        "created_at": "2026-12-24T10:12:53.705076Z",
        "updated_at": "2026-12-24T10:12:53.705076Z"
    },
    {
        "title": "Подключить PostgreSQL",
        "description": "",
        "status": "in_progress",
        "priority": "normal",
        "due_date": null,
        "id": 8,
        "owner_id": 1,
        "created_at": "2026-12-24T10:38:29.257028Z",
        "updated_at": "2026-12-24T10:40:02.500692Z"
    }
]
```

PASS: Filter returned only tasks 2 and 8

Фильтрация не изменяет записи PostgreSQL.

## 12. Реализация и проверка DELETE

DELETE сначала выполняет поиск задачи, затем вызывает db.delete и подтверждает транзакцию.

Ответ HTTP 204 возвращается только после успешного завершения операции.

Для проверки в 10:40:17 UTC создана отдельная временная задача.

Получен HTTP 201.

Фактический ответ POST:

```json
{
    "title": "Temporary DELETE test",
    "description": "",
    "status": "new",
    "priority": "normal",
    "due_date": null,
    "id": 9,
    "owner_id": 1,
    "created_at": "2026-12-24T10:40:17.401997Z",
    "updated_at": "2026-12-24T10:40:17.401997Z"
}
```

Временная задача получила id=9.

DELETE /tasks/9 вернул HTTP 204.

Размер тела ответа составил 0 байт.

Последующий GET /tasks/9 вернул HTTP 404.

Тело ответа:

```json
{"detail":"Task not found"}
```

После удаления в PostgreSQL остались задачи с id=1, id=2 и id=8.

Количество задач составило 3.

Исходные задачи и контрольная задача не удалялись.

## 13. Проверка валидации

Выполнены семь отдельных отрицательных запросов POST.

Проверены пустое название, неверный статус, неверный приоритет, некорректная дата, передача owner_id, передача id и передача created_at.

Фактические ответы сервера и результаты автоматического сравнения:

```text
Tasks before validation: 3

Empty title: HTTP 422
{"detail": [{"type": "string_too_short", "loc": ["body", "title"], "msg": "String should have at least 1 character", "input": "   ", "ctx": {"min_length": 1}}]}
PASS: Records unchanged

Invalid status: HTTP 422
{"detail": [{"type": "literal_error", "loc": ["body", "status"], "msg": "Input should be 'new', 'in_progress' or 'done'", "input": "closed", "ctx": {"expected": "'new', 'in_progress' or 'done'"}}]}
PASS: Records unchanged

Invalid priority: HTTP 422
{"detail": [{"type": "literal_error", "loc": ["body", "priority"], "msg": "Input should be 'low', 'normal' or 'high'", "input": "urgent", "ctx": {"expected": "'low', 'normal' or 'high'"}}]}
PASS: Records unchanged

Invalid date: HTTP 422
{"detail": [{"type": "date_from_datetime_parsing", "loc": ["body", "due_date"], "msg": "Input should be a valid date or datetime, invalid character in year", "input": "not-a-date", "ctx": {"error": "invalid character in year"}}]}
PASS: Records unchanged

Forbidden owner_id: HTTP 422
{"detail": [{"type": "extra_forbidden", "loc": ["body", "owner_id"], "msg": "Extra inputs are not permitted", "input": 1}]}
PASS: Records unchanged

Forbidden id: HTTP 422
{"detail": [{"type": "extra_forbidden", "loc": ["body", "id"], "msg": "Extra inputs are not permitted", "input": 999}]}
PASS: Records unchanged

Forbidden created_at: HTTP 422
{"detail": [{"type": "extra_forbidden", "loc": ["body", "created_at"], "msg": "Extra inputs are not permitted", "input": "2026-12-24T00:00:00Z"}]}
PASS: Records unchanged

Tasks after validation: 3
PASS: All seven validation tests
PASS: No new records created
```

Каждый запрос вернул HTTP 422.

После каждого отказа выполнялось сравнение полного списка задач с исходным состоянием.

Количество записей до и после проверки составило 3.

Дополнительная проверка SQL подтвердила наличие одного пользователя и трёх задач.

Новые строки в результате недопустимых запросов не появились.

## 14. Самостоятельный опыт

Дополнительно проверена попытка передачи клиентом серверного идентификатора id=999.

Получен HTTP 422 с типом ошибки extra_forbidden.

Также проверена попытка передачи created_at со значением 2026-12-24T00:00:00Z.

Получен HTTP 422 с типом ошибки extra_forbidden.

Обе попытки отклонены до выполнения операции создания записи.

Идентификатор назначается PostgreSQL, владелец определяется сервером, а временные метки формируются базой данных и приложением.

В ходе реализации PUT сохранены id, owner_id и created_at, а updated_at обновляется явно.

DELETE подтверждает транзакцию перед отправкой ответа 204.

## 15. Состояние контрольной задачи перед перезапуском

В 10:41:13 UTC получена контрольная задача id=8.

Фактический ответ API:

```json
{
    "title": "Подключить PostgreSQL",
    "description": "",
    "status": "in_progress",
    "priority": "normal",
    "due_date": null,
    "id": 8,
    "owner_id": 1,
    "created_at": "2026-12-24T10:38:29.257028Z",
    "updated_at": "2026-12-24T10:40:02.500692Z"
}
```

Фактическая SQL запись:

```text
id | title | description | status | priority | due_date | owner_id | created_at | updated_at
8 | Подключить PostgreSQL |  | in_progress | normal |  | 1 | 2026-12-24 10:38:29.257028+00 | 2026-12-24 10:40:02.500692+00
(1 row)
```

PASS: Control task unchanged after PUT

Все девять полей ответа API соответствуют SQL записи.

Обозначение Z в JSON и +00 в PostgreSQL соответствуют времени UTC.

Значение null в JSON соответствует SQL NULL.

## 16. Перезапуск FastAPI

В 10:42:21 UTC сервер FastAPI остановлен.

Проверка порта 8000 показала отсутствие слушающего процесса.

Запрос GET /health завершился ошибкой подключения.

Curl exit code: 7

После этого сервер повторно запущен командой:

    python -m uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload

В 10:42:35 UTC повторно получена задача id=8.

Фактический ответ API:

```json
{
    "title": "Подключить PostgreSQL",
    "description": "",
    "status": "in_progress",
    "priority": "normal",
    "due_date": null,
    "id": 8,
    "owner_id": 1,
    "created_at": "2026-12-24T10:38:29.257028Z",
    "updated_at": "2026-12-24T10:40:02.500692Z"
}
```

Фактическая SQL запись:

```text
id | title | description | status | priority | due_date | owner_id | created_at | updated_at
8 | Подключить PostgreSQL |  | in_progress | normal |  | 1 | 2026-12-24 10:38:29.257028+00 | 2026-12-24 10:40:02.500692+00
(1 row)
```

PASS: All task fields survived API restart

PASS: SQL record unchanged after API restart

Все поля задачи сохранились без изменений.

В отличие от предыдущей версии приложения, задачи не исчезают при завершении процесса Uvicorn.

## 17. Перезапуск PostgreSQL

В 10:42:49 UTC выполнена команда:

    docker compose -f compose.lab.yml restart db

Контейнер PostgreSQL успешно запущен повторно.

Проверка pg_isready подтвердила готовность принимать соединения.

FastAPI при этом продолжал работать.

В 10:42:56 UTC выполнено повторное чтение задачи id=8 через API и SQL.

Фактический ответ API:

```json
{
    "title": "Подключить PostgreSQL",
    "description": "",
    "status": "in_progress",
    "priority": "normal",
    "due_date": null,
    "id": 8,
    "owner_id": 1,
    "created_at": "2026-12-24T10:38:29.257028Z",
    "updated_at": "2026-12-24T10:40:02.500692Z"
}
```

Фактическая SQL запись:

```text
id | title | description | status | priority | due_date | owner_id | created_at | updated_at
8 | Подключить PostgreSQL |  | in_progress | normal |  | 1 | 2026-12-24 10:38:29.257028+00 | 2026-12-24 10:40:02.500692+00
(1 row)
```

PASS: All task fields survived database restart

PASS: SQL record unchanged after database restart

Постоянный том cloudtasks-course_lab_db сохранён.

Alembic current: 001_stage14 (head).

Alembic check: No new upgrade operations detected.

Сохранность обеспечивается хранением данных PostgreSQL в постоянном томе, а не в памяти процесса приложения.

Проверка перезапуска не является проверкой восстановления из резервной копии.

## 18. Сохранность предыдущих данных и работ

В 10:43:43 UTC выполнено итоговое сравнение исходных записей занятия 14.

Получен результат:

PASS: All stage 14 records preserved

PASS: users/tasks соответствуют схеме занятия 14; данные не изменены

В PostgreSQL остались один пользователь и три задачи.

Фактические исходные записи после завершения экспериментов:

```text
id | name | email | role | created_at
1 | Учебный пользователь | student01@example.invalid | user | 2026-12-24 10:12:53.705076+00
(1 row)
id | title | description | status | priority | due_date | owner_id | created_at | updated_at
1 | Спроектировать базу CloudTasks | Занятие 14 | new | normal |  | 1 | 2026-12-24 10:12:53.705076+00 | 2026-12-24 10:12:53.705076+00
2 | Проверить связь таблиц |  | in_progress | high |  | 1 | 2026-12-24 10:12:53.705076+00 | 2026-12-24 10:12:53.705076+00
(2 rows)
```

Проверка Git подтвердила сохранность предыдущих SQL файлов, документов, настроек лабораторной среды и отчётов.

PASS: Previous practice files preserved

Проверка зависимостей:

No broken requirements found.

Контейнер PostgreSQL находится в состоянии healthy.

Прежние маршруты /, /health, /about, /info и /lab/message возвращают HTTP 200.

Маршрут / возвращает версию 0.3.0.

Маршрут /health возвращает {"status":"ok"}.

Сам по себе ответ /health не доказывает доступность PostgreSQL. Для проверки базы использованы отдельный скрипт db_check, запросы CRUD и SQL.

## 19. Различия HTTP 422, 404 и 409

HTTP 422 означает, что входные данные не соответствуют модели или правилам параметров запроса.

HTTP 404 означает, что запрошенная задача отсутствует.

HTTP 409 предусмотрен для ситуации, когда операция конфликтует с ограничениями базы данных.

При IntegrityError выполняется rollback.

В данной работе фактически подтверждены ответы 422 и 404. Обработка 409 реализована, но намеренное нарушение ограничений через API для получения этого кода не выполнялось.

## 20. Границы текущего этапа

Учебный профиль используется для назначения владельца новой задачи.

Он не подтверждает личность пользователя и не заменяет аутентификацию.

Внешний ключ owner_id проверяет существование пользователя, но не проверяет его право на чтение, изменение или удаление задачи.

Текущая реализация не содержит полноценного разграничения доступа между пользователями.

Аутентификация и ролевая авторизация будут реализованы на следующем этапе.

Пароль PostgreSQL не включается в отчёт, исходный код и скриншоты.

Порт приложения должен оставаться Private.

## 21. Материалы работы

Обновлены app/api/tasks.py, app/schemas/task.py, app/main.py и app/api/routes.py.

Добавлены app/db, app/models и app/services.

Добавлены migrations, scripts, alembic.ini и requirements-db.txt.

Обновлены requirements-lock.txt, docs/api-tasks.md, README.md и .gitignore.

Предыдущие SQL файлы и отчёты сохранены.

Архив преподавателя исключён из публикации через .gitignore.

Подтверждения для сдачи:

db-api-crud.png

db-api-persistence.png

## 22. Вывод

В ходе практической работы приложение CloudTasks подключено к PostgreSQL через SQLAlchemy.

Существующая схема принята под управление Alembic без удаления исходных записей.

Реализованы постоянное создание, чтение, полная замена, фильтрация и удаление задач.

Подтверждены семь отдельных отказов валидации без добавления новых записей.

Контрольная задача id=8 сохранила все поля после перезапуска FastAPI и PostgreSQL.

Исходные записи занятия 14 и материалы предыдущих практических работ сохранены.

Цель практической работы достигнута.
