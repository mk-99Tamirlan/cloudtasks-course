# Практическая работа № 7. База данных CloudTasks

Учебный псевдоним: mk-99Tamirlan

Дата выполнения: 24.12.2026

Репозиторий: https://github.com/mk-99Tamirlan/cloudtasks-course

Рабочая ветвь: feature/module03-schema

## 1. Цель работы

Спроектировать и создать структуру PostgreSQL для CloudTasks, определить таблицы пользователей и задач, установить ключи и ограничения целостности, проверить связь таблиц и сохранность записей после перезапуска приложения и базы данных.

## 2. Исходное состояние и лабораторная среда

Работа выполнена в прежнем репозитории CloudTasks после завершения второго модуля.

Исходная ветвь main, коммит e7ee6d3. Рабочая копия перед началом практики не содержала незавершённых изменений.

Рабочий каталог: /workspaces/cloudtasks-course.

Среда разработки: GitHub Codespaces.

Python: 3.12.11.

Docker Client и Server: 29.10.2-3.

Docker Compose: 2.40.3.

PostgreSQL: 16.16.

Образ контейнера: postgres:16-bookworm.

База данных: cloudtasks.

Служебный пользователь PostgreSQL: cloudtasks.

Контейнер: cloudtasks-course-db-1.

Постоянный том: cloudtasks-course_lab_db.

Версия REST API: 0.2.0.

Проверка python -m pip check вернула No broken requirements found.

Создана отдельная ветвь feature/module03-schema. Прежний код приложения сохранён.

В .gitignore добавлены исключения для четырёх обязательных SQL-файлов. Общие правила исключения резервных SQL-файлов и файлов окружения сохранены.

## 3. Модель данных

Модель описана в docs/data-model.md.

Таблица users хранит профили пользователей.

| Поле | Тип | Ограничения |
|---|---|---|
| id | INTEGER | GENERATED ALWAYS AS IDENTITY, PRIMARY KEY |
| name | TEXT | NOT NULL, CHECK длины от 1 до 120 после удаления крайних пробельных символов |
| email | TEXT | NOT NULL, UNIQUE, CHECK нормализованного адреса |
| role | TEXT | NOT NULL, DEFAULT 'user', CHECK user или admin |
| created_at | TIMESTAMPTZ | NOT NULL, DEFAULT CURRENT_TIMESTAMP |

Таблица tasks хранит задачи пользователей.

| Поле | Тип | Ограничения |
|---|---|---|
| id | INTEGER | GENERATED ALWAYS AS IDENTITY, PRIMARY KEY |
| title | TEXT | NOT NULL, CHECK длины от 1 до 120, без крайних пробельных символов |
| description | TEXT | NOT NULL, DEFAULT '', CHECK длины до 2000 |
| status | TEXT | NOT NULL, DEFAULT 'new', CHECK new, in_progress, done |
| priority | TEXT | NOT NULL, DEFAULT 'normal', CHECK low, normal, high |
| due_date | DATE | Допускает NULL |
| owner_id | INTEGER | NOT NULL, FOREIGN KEY |
| created_at | TIMESTAMPTZ | NOT NULL, DEFAULT CURRENT_TIMESTAMP |
| updated_at | TIMESTAMPTZ | NOT NULL, DEFAULT CURRENT_TIMESTAMP |

Первичные ключи id однозначно определяют строки таблиц. Идентификаторы создаются PostgreSQL автоматически.

Внешний ключ tasks.owner_id ссылается на users.id.

Между таблицами установлена связь один ко многим. Один пользователь может иметь несколько задач или не иметь ни одной. Каждая задача имеет одного существующего владельца.

Правило ON DELETE RESTRICT запрещает удаление пользователя, если у него имеются связанные задачи.

Email уникален, поскольку два профиля не должны иметь одинаковый нормализованный адрес. Название задачи не является уникальным, поскольку разные задачи могут иметь одинаковые названия.

Имя и email владельца не копируются в таблицу tasks. Для получения этих сведений используется JOIN.

## 4. Запуск PostgreSQL

Использован существующий лабораторный файл compose.lab.yml.

Пароль задан скрытым вводом через переменную LAB_DB_PASSWORD. Значение пароля в файлы проекта и отчёт не записывалось.

Выполнены команды:

    docker compose -f compose.lab.yml up -d db
    docker compose -f compose.lab.yml ps
    docker compose -f compose.lab.yml exec -T db pg_isready -U cloudtasks -d cloudtasks

При первоначальном запуске создан контейнер, сеть и постоянный том. Первая проверка готовности вернула no response, поскольку PostgreSQL ещё инициализировался.

В 10:10:16 UTC выполнено успешное подключение к базе cloudtasks от имени пользователя cloudtasks.

Команда SELECT current_database(), current_user, version() подтвердила PostgreSQL 16.16.

Команда \dt показала отсутствие таблиц в новой базе.

Последующая проверка показала healthy и accepting connections.

Порт PostgreSQL привязан к локальному адресу 127.0.0.1 согласно лабораторной конфигурации.

Служебный пользователь PostgreSQL cloudtasks предназначен для подключения к СУБД и выполнения SQL. Профили таблицы users относятся к предметной области приложения и пока не используются для входа.

## 5. Создание структуры базы данных

Подготовлен файл db/01-schema.sql.

Схема создана в одной транзакции с использованием BEGIN и COMMIT.

Выполнена команда:

    docker compose -f compose.lab.yml exec -T db psql -U cloudtasks -d cloudtasks -v ON_ERROR_STOP=1 < db/01-schema.sql

Фактический результат:

    BEGIN
    CREATE TABLE
    CREATE TABLE
    COMMIT

В 10:10:54 UTC выполнена проверка структуры командами \dt, \d users и \d tasks.

Подтверждены две таблицы в схеме public.

Первичные ключи:

users_pkey, поле users.id.

tasks_pkey, поле tasks.id.

Ограничение уникальности:

users_email_key, поле users.email.

Ограничения CHECK таблицы users:

users_name_check, допустимая длина имени.

users_email_check, нормализованный email.

users_role_check, допустимые роли.

Ограничения CHECK таблицы tasks:

tasks_title_check, допустимая длина и отсутствие крайних пробельных символов.

tasks_description_check, длина описания не более 2000.

tasks_status_check, допустимые статусы.

tasks_priority_check, допустимые приоритеты.

Внешний ключ tasks_owner_fk связывает tasks.owner_id с users.id и использует ON DELETE RESTRICT.

Подтверждены обязательность полей, значения DEFAULT и возможность отсутствия срока due_date.

## 6. Создание учебных данных

Подготовлен файл db/02-demo.sql.

Выполнена команда:

    docker compose -f compose.lab.yml exec -T db psql -U cloudtasks -d cloudtasks -v ON_ERROR_STOP=1 < db/02-demo.sql

Фактический результат:

    BEGIN
    INSERT 0 1
    INSERT 0 1
    INSERT 0 1
    COMMIT

Создан один вымышленный пользователь и две задачи.

Идентификатор владельца получен через SELECT по учебному email, а не задан вручную.

В 10:12:57 UTC получены следующие сведения о пользователе:

| id | name | email | role |
|---|---|---|---|
| 1 | Учебный пользователь | student01@example.invalid | user |

Выполнен запрос:

    SELECT t.id, t.title, t.status, t.priority, t.due_date, u.email AS owner
    FROM tasks AS t
    JOIN users AS u ON u.id = t.owner_id
    ORDER BY t.id;

Фактический результат JOIN:

| id | title | status | priority | due_date | owner |
|---|---|---|---|---|---|
| 1 | Спроектировать базу CloudTasks | new | normal | NULL | student01@example.invalid |
| 2 | Проверить связь таблиц | in_progress | high | NULL | student01@example.invalid |

Получены две строки с одним владельцем.

Для первой задачи значения new и normal установлены ограничениями DEFAULT. Вторая задача получила явно указанные значения in_progress и high.

Сроки выполнения не назначены.

Все используемые адреса являются вымышленными учебными адресами домена example.invalid.

## 7. Проверка ограничений целостности

Подготовлен файл db/03-checks.sql.

Проверки реализованы в транзакции с отдельным перехватом ожидаемых SQL-исключений. Скрипт проверяет имя нарушенного ограничения. Если недопустимая операция неожиданно выполняется, проверка завершается ошибкой.

Выполнена команда:

    docker compose -f compose.lab.yml exec -T db psql -U cloudtasks -d cloudtasks -v ON_ERROR_STOP=1 < db/03-checks.sql

Фактические результаты от 10:13:42 UTC:

| Проверка | Недопустимые данные или операция | Ограничение | Результат |
|---|---|---|---|
| Повтор email | student01@example.invalid | users_email_key | PASS |
| Неизвестный владелец | Несуществующий owner_id | tasks_owner_fk | PASS |
| Неверный статус | closed | tasks_status_check | PASS |
| Пустое название | Пустая строка | tasks_title_check | PASS |
| Удаление владельца | Удаление пользователя с задачами | tasks_owner_fk | PASS |

Фактические сообщения:

    PASS 1: duplicate email rejected (users_email_key)
    PASS 2: unknown owner rejected (tasks_owner_fk)
    PASS 3: invalid status rejected (tasks_status_check)
    PASS 4: empty title rejected (tasks_title_check)
    PASS 5: owner deletion rejected (tasks_owner_fk)

После ROLLBACK получен users_count = 1 и tasks_count = 2.

Исходные задачи с идентификаторами 1 и 2 сохранились.

Все пять обязательных отказов подтверждены.

SQL-исключения не являются HTTP-кодами. Проверки выполнялись непосредственно в PostgreSQL без участия FastAPI.

## 8. Самостоятельная проверка

Подготовлен файл db/04-own-check.sql.

Получен идентификатор учебного владельца и выполнена попытка вставки задачи с приоритетом urgent.

Фактический результат от 10:14:42 UTC:

    PASS 6: urgent priority rejected (tasks_priority_check)

PostgreSQL отклонил запись, поскольку CHECK разрешает только low, normal и high.

Транзакция завершена откатом.

Выполнен запрос:

    SELECT t.id, t.title, t.status, t.priority, u.email AS owner
    FROM tasks AS t
    JOIN users AS u ON u.id = t.owner_id
    WHERE t.status = 'in_progress'
    ORDER BY t.id;

Фактический результат:

| id | title | status | priority | owner |
|---|---|---|---|---|
| 2 | Проверить связь таблиц | in_progress | high | student01@example.invalid |

Получена одна строка из двух исходных задач.

Общее количество задач осталось равным двум.

Самостоятельная проверка выполнена успешно.

## 9. Проверка сохранности при перезапуске FastAPI

В 10:15:08 UTC сохранено полное содержимое таблиц users и tasks.

Исходные записи:

Пользователь id=1, Учебный пользователь, student01@example.invalid, role=user.

Задача id=1, Спроектировать базу CloudTasks, description=Занятие 14, status=new, priority=normal, owner_id=1.

Задача id=2, Проверить связь таблиц, description является пустой строкой, status=in_progress, priority=high, owner_id=1.

Значения due_date обеих задач равны NULL.

Время created_at пользователя и значения created_at и updated_at обеих задач:

2026-12-24 10:12:53.705076+00.

При первоначальной попытке эксперимента FastAPI был остановлен, поэтому curl вернул ошибку подключения. В другом терминале отсутствовала переменная LAB_DB_PASSWORD, из-за чего Compose не смог выполнить запрос.

После повторного скрытого ввода переменной подтверждена готовность PostgreSQL. Сравнение с исходным содержимым показало:

    PASS: PostgreSQL records are unchanged

FastAPI запущен командой:

    python -m uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload

В 10:17:02 UTC выполнены запросы:

GET /health вернул 200 OK и {"status":"ok"}.

POST /tasks с телом:

    {"title":"Check API memory persistence","description":"Practice 14","status":"new","priority":"normal"}

Ответ 201 Created:

    {"title":"Check API memory persistence","description":"Practice 14","status":"new","priority":"normal","id":1}

GET /tasks вернул 200 OK и массив с созданной задачей.

Повторное чтение PostgreSQL и сравнение полного содержимого таблиц показали:

    PASS: API creation did not change PostgreSQL records

После этого FastAPI остановлен и повторно запущен.

Фактические результаты от 10:18:23 UTC:

GET /tasks вернул 200 OK и [].

GET /tasks/1 вернул 404 Not Found и {"detail":"Task not found"}.

В PostgreSQL сохранились один пользователь и две задачи с прежними идентификаторами, названиями, владельцем и временными отметками.

Полное сравнение SQL-записей показало:

    PASS: PostgreSQL records survived API restart

Эксперимент подтвердил, что словарь Python существует только в памяти процесса FastAPI. PostgreSQL хранит данные независимо от него.

## 10. Проверка сохранности при перезапуске PostgreSQL

В 10:18:53 UTC выполнен запрос:

    SELECT t.id, t.title, u.email AS owner
    FROM tasks t
    JOIN users u ON u.id = t.owner_id
    ORDER BY t.id;

До перезапуска:

| id | title | owner |
|---|---|---|
| 1 | Спроектировать базу CloudTasks | student01@example.invalid |
| 2 | Проверить связь таблиц | student01@example.invalid |

Выполнена команда:

    docker compose -f compose.lab.yml restart db

Контейнер cloudtasks-course-db-1 успешно перезапущен.

Проверка pg_isready вернула accepting connections.

В 10:19:03 UTC повторно выполнен запрос JOIN.

После перезапуска:

| id | title | owner |
|---|---|---|
| 1 | Спроектировать базу CloudTasks | student01@example.invalid |
| 2 | Проверить связь таблиц | student01@example.invalid |

Полное содержимое таблиц users и tasks сравнено командой diff с исходным снимком.

Фактический результат:

    PASS: All PostgreSQL records survived database restart

Идентификаторы, названия, описания, статусы, приоритеты, сроки, владельцы и временные отметки не изменились.

Постоянный том cloudtasks-course_lab_db сохранился.

Команды удаления тома не использовались.

Сохранность подтверждена в пределах существующей лабораторной среды при использовании того же хранилища. Перенос данных в другой Codespace и восстановление из резервной копии не проверялись.

## 11. Дополнительное задание

В 10:19:47 UTC внутри отдельной транзакции создан второй вымышленный пользователь student02@example.invalid и задача Проверить второго владельца.

Фактический результат JOIN:

| id задачи | title | owner_id | owner |
|---|---|---|---|
| 1 | Спроектировать базу CloudTasks | 1 | student01@example.invalid |
| 2 | Проверить связь таблиц | 1 | student01@example.invalid |
| 7 | Проверить второго владельца | 3 | student02@example.invalid |

Подтверждена возможность связывать задачи с разными владельцами без копирования email в таблицу tasks.

После ROLLBACK количество пользователей составило 1, количество задач составило 2.

Дополнительные записи не сохранены намеренно, чтобы оставить исходные учебные данные.

Пропуски идентификаторов объясняются тем, что значения генераторов идентификаторов могут расходоваться при неудачных вставках и откате транзакций. Идентификатор не является счётчиком строк.

## 12. Проверка прежнего API

В 10:20:00 UTC проверена работоспособность прежних маршрутов.

| Маршрут | HTTP-код | Результат |
|---|---|---|
| GET / | 200 | CloudTasks, версия 0.2.0 |
| GET /health | 200 | status=ok |
| GET /about | 200 | Учебный сервис управления задачами |
| GET /info | 200 | Прежняя информация о проекте |
| GET /lab/message | 200 | method=GET, text=hello |
| GET /tasks | 200 | [] |
| GET /docs | 200 | Документация доступна |

Контейнер PostgreSQL находился в состоянии healthy.

Проверка зависимостей Python:

    No broken requirements found.

Сравнение с исходным коммитом e7ee6d3 подтвердило сохранность Python-кода, зависимостей, лабораторной конфигурации и отчётов предыдущих практических работ.

Фактическое сообщение:

    PASS: Previous code and reports are unchanged

## 13. Границы реализации

PostgreSQL уже хранит связанные записи, но REST API ещё не подключён к базе данных.

Подключение предусмотрено на занятии 16.

Служебный пользователь PostgreSQL не является профилем пользователя веб-приложения.

Поле password_hash пока отсутствует. Аутентификация и проверка прав доступа ещё не реализованы.

Внешний ключ проверяет существование владельца, но не проверяет право конкретного пользователя читать или изменять чужую задачу.

DEFAULT применяется при вставке, если значение не указано. Он не исправляет явно переданные недопустимые значения и не заменяет NOT NULL.

DEFAULT CURRENT_TIMESTAMP устанавливает начальное значение updated_at. При обычном UPDATE время автоматически не изменяется. Для этого необходимо отдельное обновление поля приложением или специальный механизм базы данных.

Проверка email является минимальной структурной проверкой и не подтверждает существование адреса.

Git сохраняет исходный код, SQL-файлы и документацию, но не содержимое работающей базы данных и не словарь Python.

Постоянный том обеспечивает сохранность записей при перезапуске службы, но не заменяет резервное копирование.

## 14. Ответы на вопросы самопроверки

Почему Git не решает проблему исчезновения задач после перезапуска FastAPI?

Git хранит версии файлов проекта, а задачи словаря находятся в оперативной памяти процесса. При завершении процесса словарь исчезает.

Почему owner_id лучше копирования имени владельца?

Идентификатор однозначно связывает задачу с профилем. Имя может изменяться и повторяться. Хранение ссылки исключает ненужное дублирование данных.

Чем FOREIGN KEY отличается от проверки прав доступа?

FOREIGN KEY проверяет существование связанной строки. Авторизация определяет, имеет ли конкретный пользователь право выполнять действие над ресурсом.

Почему DEFAULT new не исправляет статус closed?

DEFAULT применяется при отсутствии значения. Явно переданное значение closed проверяется ограничением CHECK и отклоняется.

Какие перезапуски сохраняют SQL-данные?

Перезапуск FastAPI не затрагивает отдельное хранилище PostgreSQL. Перезапуск PostgreSQL сохраняет подтверждённые записи при использовании прежнего тома. Удаление хранилища может привести к потере данных.

## 15. Материалы практической работы

docs/data-model.md, описание модели данных.

db/01-schema.sql, создание структуры PostgreSQL.

db/02-demo.sql, добавление учебных записей.

db/03-checks.sql, пять обязательных проверок ограничений.

db/04-own-check.sql, проверка приоритета urgent и выборка in_progress.

README.md, описание текущего состояния проекта.

report-p07.md, отчёт о выполнении практической работы.

Подтверждения для TutorLMS:

db-schema.png, структура таблиц, первичные ключи, UNIQUE email, внешний ключ и RESTRICT.

db-checks.png, результаты JOIN, проверки ограничений и сохранность данных после перезапуска API и PostgreSQL.

## 16. Вывод

В ходе практической работы я создал структуру PostgreSQL для CloudTasks, определил таблицы users и tasks, установил первичные и внешние ключи и ограничения целостности.

Добавлены учебные данные и подтверждена связь между пользователями и задачами.

Все пять обязательных отрицательных проверок и самостоятельная проверка приоритета urgent выполнены успешно.

Подтверждена сохранность SQL-записей после перезапуска FastAPI и PostgreSQL. Задача, созданная через API, исчезла после перезапуска процесса, поскольку API продолжает использовать оперативную память.

Дополнительная проверка подтвердила возможность связывать задачи с разными владельцами.

Прежний код приложения и предыдущие отчёты сохранены. Подготовленная структура базы данных может использоваться на следующем этапе подключения FastAPI к PostgreSQL.
