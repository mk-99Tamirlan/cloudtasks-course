# Практическая работа № 9. Вход и ролевой доступ CloudTasks

Учебный псевдоним: mk-99Tamirlan

Дата выполнения: 24.12.2026

Занятие: 18

Репозиторий: https://github.com/mk-99Tamirlan/cloudtasks-course

Ветвь: feature/module03-auth

## 1. Цель работы

Реализовать регистрацию, вход, безопасное хранение паролей, токены и серверную проверку прав пользователей без потери данных предыдущих занятий.

## 2. Исходное состояние

Работа продолжена из ветви feature/module03-db-api, коммит 8161a94.

Исходная версия CloudTasks 0.3.0.
Итоговая версия CloudTasks 0.3.1.

Среда разработки GitHub Codespaces.
Python 3.12.11.
PostgreSQL 16.
Для доступа к базе используются SQLAlchemy и psycopg.
Миграции управляются Alembic.

До начала работы в базе находился пользователь id 1 с ролью user и три задачи с идентификаторами 1, 2, 8. Владельцем всех трёх задач являлся пользователь id 1.

Исходное состояние зафиксировано в 11:24:06 UTC.

## 3. Миграция базы данных

Создана отдельная ветвь feature/module03-auth.

Импортирован каркас преподавателя без замены существующего README и предыдущих миграций.

Добавлены зависимости pwdlib, Argon2 и PyJWT через requirements-auth.txt.

До обновления текущей миграцией была 001_stage14.

В 11:26:07 UTC проверены текущая версия и новая вершина миграций.

Выполнены команды:

    python -m alembic upgrade head
    python -m alembic current
    python -m alembic check
    python -m scripts.db_check

Получен результат:

    002_auth (head)
    No new upgrade operations detected.

Миграция добавила в таблицу users столбец password_hash типа TEXT с допустимым значением NULL.

Сравнение исходных записей до и после миграции показало полное совпадение.

    PASS: All original users and tasks preserved

Идентификаторы задач, владельцы, даты создания и остальные поля сохранены.

Значение NULL у старого профиля означает отсутствие установленного пароля. Такой профиль существует в базе, но не может пройти аутентификацию до локальной активации.

## 4. Регистрация пользователей

Через POST /auth/register зарегистрированы два вымышленных пользователя.

| ID | Имя | Email | Роль |
| --- | --- | --- | --- |
| 4 | Student A | student.a@example.invalid | user |
| 5 | Student B | student.b@example.invalid | user |

Обе регистрации вернули HTTP 201.

Роль user назначается сервером. Клиент не может назначить себе роль admin.

Повторная регистрация с существующим email возвращает HTTP 409.

Передача полей role, id и password_hash возвращает HTTP 422.

Слишком короткий пароль и пустое имя также отклоняются с кодом 422.

Ответы регистрации не содержат пароль, хеш или токен.

## 5. Хеширование паролей

Пароли обрабатываются алгоритмом Argon2id.

Хеширование является односторонним преобразованием. При входе введённый пароль проверяется относительно сохранённого хеша.

Случайная соль позволяет получать разные хеши даже для одинаковых паролей. Это затрудняет применение заранее рассчитанных таблиц хешей.

Выполнена отдельная проверка алгоритма с временным случайным паролем.

Подтверждено различие двух хешей одного пароля, принятие правильного пароля и отклонение неправильного.

В PostgreSQL проверялись только логические признаки has_password и is_argon2id.

До активации старого профиля результаты были следующими:

| ID | has_password | is_argon2id |
| --- | --- | --- |
| 1 | false | false |
| 4 | true | true |
| 5 | true | true |

Пароли и значения хешей в отчёте не приводятся.

## 6. Вход и JWT

POST /auth/login проверяет email и пароль.

Неверный пароль, неизвестный email и неактивный профиль возвращают HTTP 401.

Для неизвестного email и неверного пароля получены одинаковые ответы.

При правильном входе возвращается HTTP 200 и Bearer токен.

JWT подписывается алгоритмом HS256.
Срок действия составляет 30 минут, или 1800 секунд.

Issuer: CloudTasks.
Audience: CloudTasks API.

Токен содержит идентификатор пользователя и служебные данные, необходимые для проверки подписи и срока действия.

Роль пользователя не берётся из токена. Она загружается из актуальной записи PostgreSQL.

Секрет подписи хранится в переменной окружения AUTH_SECRET и не включается в репозиторий.

GET /auth/me возвращает текущий профиль без пароля и хеша.

Неверный токен возвращает HTTP 401.

## 7. Самостоятельные изменения приложения

На основе каркаса преподавателя изменены app/services/tasks.py и app/api/tasks.py.

В сервисе задач реализована функция ensure_task_access. Она разрешает доступ владельцу задачи или пользователю с ролью admin.

Функция find_task проверяет существование записи и права текущего пользователя.

Функция list_tasks ограничивает SQL запрос идентификатором владельца для обычного пользователя. Администратор получает все задачи.

Функция create_task назначает owner_id на основании текущего пользователя, а не входных данных клиента.

Функция replace_task проверяет права до изменения записи. Обновляются только разрешённые поля TaskInput и updated_at.

Функция delete_task проверяет права до удаления.

Сохранены транзакции SQLAlchemy, обработка конфликтов базы и откат при IntegrityError.

Во всех пяти маршрутах задач подключена зависимость CurrentUser.

В app/main.py подключены маршруты регистрации, входа и администратора, а также обработчик ошибок валидации, исключающий раскрытие входных секретных данных.

Прежние маршруты приложения сохранены.

OpenAPI содержит 12 путей и 18 операций. Все пять операций задач требуют аутентификации.

## 8. Таблица доступа

| Операция | Аноним | User | Admin |
| --- | --- | --- | --- |
| GET /tasks | 401 | 200, только свои | 200, все |
| POST /tasks | 401 | 201, своя задача | 201, своя задача |
| GET своей задачи | 401 | 200 | 200 |
| GET чужой задачи | 401 | 403 | 200 |
| PUT своей задачи | 401 | 200 | 200 |
| PUT чужой задачи | 401 | 403 | 200 |
| DELETE своей задачи | 401 | 204 | 204 |
| DELETE чужой задачи | 401 | 403 | 204 |
| GET /auth/me | 401 | 200 | 200 |
| GET /admin/users | 401 | 403 | 200 |

Анонимный доступ проверен для всех пяти операций задач, профиля и административного маршрута.

Все семь запросов вернули 401 с заголовком WWW-Authenticate: Bearer.

## 9. Проверка собственных задач

Пользователь A создал задачу id 10 с owner_id 4.

Пользователь B создал задачу id 11 с owner_id 5.

Оба пользователя получали только собственные задачи.

Фильтр status=in_progress также учитывал владельца.

Попытка передать owner_id при создании задачи вернула 422.

Пользователь A успешно изменил собственную задачу id 10.

При PUT сохранены id, owner_id и created_at. Значение updated_at увеличилось.

Для проверки разрешённого удаления создана отдельная задача id 12.

DELETE вернул 204 без тела ответа, последующий GET вернул 404.

Контрольная задача и прежние записи не изменены.

## 10. Проверка чужих задач

До назначения администратора пользователь B попытался прочитать, изменить и удалить задачу id 10 пользователя A.

Все три операции вернули HTTP 403.

После каждой запрещённой операции проверялась доступность задачи для владельца и неизменность записи PostgreSQL.

Для самостоятельного опыта выполнено сравнение полного SQL результата до и после запрещённого DELETE.

Запись сохранилась без изменений, включая owner_id и updated_at.

Фактические результаты сравнения приведены в приложении к отчёту.

## 11. Активация прежнего профиля

Старый пользователь id 1 был активирован локальной командой:

    python -m scripts.activate_demo

Повторная регистрация не выполнялась.

Скрипт установил хеш пароля существующей записи.

После активации вход вернул HTTP 200.

GET /auth/me подтвердил прежний id 1 и роль user.

GET /tasks вернул задачи 1, 2 и 8.

Попытка получить чужую задачу id 10 и административный список пользователей вернула 403.

Таким образом, активация не изменила идентификатор пользователя и связи с прежними задачами.

## 12. Административный доступ

Пользователю B с id 5 локально назначена роль admin командой:

    python -m scripts.promote_admin

После назначения GET /auth/me подтвердил роль admin.

GET /admin/users вернул HTTP 200 и три профиля без паролей и хешей.

Обычный пользователь A по прежнему получал HTTP 403.

Администратор получил список задач всех владельцев.

Для проверки административных полномочий пользователь A создал отдельную задачу id 13.

Администратор прочитал её с кодом 200, изменил с кодом 200 и удалил с кодом 204.

При административном PUT владелец остался прежним, owner_id 4.

Последующие запросы удалённой задачи вернули 404.

Все пять постоянных задач сохранены.

## 13. Сохранность после перезапуска

Для проверки использована контрольная задача id 10 пользователя A.

До перезапуска проверены вход, профиль, полный ответ API и соответствующая запись SQL.

Время исходной проверки: 11:36:57 UTC.

После перезапуска FastAPI повторная проверка выполнена в 11:37:40 UTC.

После перезапуска PostgreSQL повторная проверка выполнена в 11:37:59 UTC.

Во всех трёх случаях вход и получение задачи вернули HTTP 200.

Полные ответы API совпали с записью PostgreSQL и исходным снимком.

При перезапуске использовался прежний секрет JWT. Новый ключ не создавался.

Проверялся повторный вход, а не повторное использование ранее выданного токена.

Контрольная задача сохранила все поля:

    title: Control task A updated
    description: Ownership verification
    status: done
    priority: high
    due_date: null
    id: 10
    owner_id: 4
    created_at: 2026-12-24T11:32:22.317700Z
    updated_at: 2026-12-24T11:32:29.805742Z

После перезапуска PostgreSQL контейнер имел состояние healthy.

Миграция 002_auth осталась актуальной.

Alembic check не обнаружил новых операций.

## 14. Итоговое состояние базы

| ID пользователя | Роль | Наличие хеша |
| --- | --- | --- |
| 1 | user | true |
| 4 | user | true |
| 5 | admin | true |

У всех трёх пользователей подтверждён алгоритм Argon2id.

| ID задачи | Название | Статус | owner_id |
| --- | --- | --- | --- |
| 1 | Спроектировать базу CloudTasks | new | 1 |
| 2 | Проверить связь таблиц | in_progress | 1 |
| 8 | Подключить PostgreSQL | in_progress | 1 |
| 10 | Control task A updated | done | 4 |
| 11 | Control task B | in_progress | 5 |

Повторное сравнение исходных записей после всех испытаний показало полное совпадение.

    PASS: All original records preserved

Проверка зависимостей:

    No broken requirements found.

## 15. Аутентификация и авторизация

Аутентификация определяет, кто выполняет запрос. В CloudTasks она основана на проверке пароля и подписанного JWT.

Авторизация определяет, какие действия разрешены этому пользователю.

Проверка прав выполняется сервером для каждого защищённого запроса.

Обычный пользователь имеет доступ только к своим задачам. Администратор имеет расширенный доступ.

Владелец определяется по owner_id, роль загружается из PostgreSQL.

JWT подписывается, но не является способом шифрования содержимого. Поэтому в него не помещаются пароли и хеши.

Срок действия токена ограничивает период его использования.

## 16. Значения HTTP кодов

200 означает успешное выполнение запроса.

201 означает создание новой записи.

204 означает успешное удаление без тела ответа.

401 означает отсутствие действительных учётных данных.

403 означает, что пользователь определён, но не имеет необходимых прав.

404 означает отсутствие запрошенной записи.

409 означает конфликт данных, например повторный email.

422 означает несоответствие входных данных установленной схеме.

## 17. Границы реализации

Реализована базовая учебная система аутентификации и ролевого доступа.

Не реализованы обновление и отзыв токенов, восстановление пароля, многофакторная аутентификация и ограничение частоты попыток входа.

Отдельный механизм передачи владельца задачи не предусмотрен.

Используются только вымышленные учебные профили.

Секретные значения не включаются в отчёт и изображения.

Порт приложения должен оставаться Private.

Проверка сохранности при перезапуске не заменяет резервное копирование и восстановление базы.

## 18. Материалы работы

Исходный код находится в app.

Миграции 001_stage14 и 002_auth находятся в migrations/versions.

Локальные сценарии находятся в scripts.

Зависимости безопасности описаны в requirements-auth.txt.

Обновлён requirements-lock.txt.

Документация находится в docs/api-tasks.md, docs/data-model.md и README.md.

Предыдущие отчёты и SQL файлы сохранены.

Для сдачи предусмотрены изображения auth-roles.png и task-access.png.

## 19. Фактические журналы испытаний


### Исходные записи

```text
id | name | email | role | created_at
1 | Учебный пользователь | student01@example.invalid | user | 2026-12-24 10:12:53.705076+00
(1 row)
id | title | description | status | priority | due_date | owner_id | created_at | updated_at
1 | Спроектировать базу CloudTasks | Занятие 14 | new | normal |  | 1 | 2026-12-24 10:12:53.705076+00 | 2026-12-24 10:12:53.705076+00
2 | Проверить связь таблиц |  | in_progress | high |  | 1 | 2026-12-24 10:12:53.705076+00 | 2026-12-24 10:12:53.705076+00
8 | Подключить PostgreSQL |  | in_progress | normal |  | 1 | 2026-12-24 10:38:29.257028+00 | 2026-12-24 10:40:02.500692+00
(3 rows)
```

### Записи после миграции

```text
id | name | email | role | created_at
1 | Учебный пользователь | student01@example.invalid | user | 2026-12-24 10:12:53.705076+00
(1 row)
id | title | description | status | priority | due_date | owner_id | created_at | updated_at
1 | Спроектировать базу CloudTasks | Занятие 14 | new | normal |  | 1 | 2026-12-24 10:12:53.705076+00 | 2026-12-24 10:12:53.705076+00
2 | Проверить связь таблиц |  | in_progress | high |  | 1 | 2026-12-24 10:12:53.705076+00 | 2026-12-24 10:12:53.705076+00
8 | Подключить PostgreSQL |  | in_progress | normal |  | 1 | 2026-12-24 10:38:29.257028+00 | 2026-12-24 10:40:02.500692+00
(3 rows)
```

### Анонимный доступ

```text
GET /tasks: HTTP 401; Bearer=True
POST /tasks: HTTP 401; Bearer=True
GET /tasks/1: HTTP 401; Bearer=True
PUT /tasks/1: HTTP 401; Bearer=True
DELETE /tasks/1: HTTP 401; Bearer=True
GET /auth/me: HTTP 401; Bearer=True
GET /admin/users: HTTP 401; Bearer=True
PASS: All seven protected operations reject anonymous access
```

### Argon2id и JWT

```text
Password algorithm: Argon2id
PASS: Identical passwords produce different hashes
PASS: Correct password accepted
PASS: Incorrect password rejected
PASS: Inactive profile rejected
JWT algorithm: HS256
JWT lifetime: 30 minutes
JWT issuer: CloudTasks
JWT audience: CloudTasks API
PASS: Signed token verified
PASS: Role and password absent from JWT
PASS: No secret values displayed
```

### Регистрация

```text
POST /auth/register: HTTP 201
{"id": 4, "name": "Student A", "email": "student.a@example.invalid", "role": "user", "created_at": "2026-12-24T11:30:40.210576Z"}
POST /auth/register: HTTP 201
{"id": 5, "name": "Student B", "email": "student.b@example.invalid", "role": "user", "created_at": "2026-12-24T11:30:40.393711Z"}
PASS: Both accounts registered with user role
POST /auth/register: HTTP 409
PASS: Duplicate email rejected
POST /auth/register: HTTP 422
PASS: Forbidden field role rejected
POST /auth/register: HTTP 422
PASS: Forbidden field id rejected
POST /auth/register: HTTP 422
PASS: Forbidden field password_hash rejected
POST /auth/register: HTTP 422
PASS: Short password rejected without disclosure
POST /auth/register: HTTP 422
PASS: Empty name rejected without password disclosure
```

### Вход

```text
POST /auth/login: HTTP 401
POST /auth/login: HTTP 401
PASS: Identical errors for unknown email and wrong password
POST /auth/login: HTTP 401
PASS: Old inactive profile cannot log in
POST /auth/login: HTTP 200
PASS: User A received Bearer token
GET /auth/me: HTTP 200
{"id": 4, "name": "Student A", "email": "student.a@example.invalid", "role": "user", "created_at": "2026-12-24T11:30:40.210576Z"}
GET /admin/users: HTTP 403
PASS: User A has no admin access
POST /auth/login: HTTP 200
PASS: User B received Bearer token
GET /auth/me: HTTP 200
{"id": 5, "name": "Student B", "email": "student.b@example.invalid", "role": "user", "created_at": "2026-12-24T11:30:40.393711Z"}
GET /admin/users: HTTP 403
PASS: User B has no admin access
GET /tasks: HTTP 401
PASS: Invalid token rejected
PASS: No secret values displayed
```

### Создание собственных задач

```text
POST /auth/login: HTTP 200
POST /tasks: HTTP 201
PASS: User A, task_id=10, owner_id=4
POST /auth/login: HTTP 200
POST /tasks: HTTP 201
PASS: User B, task_id=11, owner_id=5
GET /tasks: HTTP 200
PASS: User A sees only own tasks
GET /tasks?status=in_progress: HTTP 200
PASS: User A status filter respects ownership
GET /tasks: HTTP 200
PASS: User B sees only own tasks
GET /tasks?status=in_progress: HTTP 200
PASS: User B status filter respects ownership
POST /tasks: HTTP 422
PASS: Client cannot assign owner_id
PASS: Task identifiers saved
```

### Чужие операции и сравнение SQL

```text
POST /auth/login: HTTP 200
POST /auth/login: HTTP 200
GET /tasks/10: HTTP 200
PUT /tasks/10: HTTP 200
PASS: Own PUT preserves id, owner_id and created_at
PASS: updated_at increased
SQL BEFORE: {'id': 10, 'title': 'Control task A updated', 'description': 'Ownership verification', 'status': 'done', 'priority': 'high', 'due_date': None, 'owner_id': 4, 'created_at': datetime.datetime(2026, 12, 24, 11, 32, 22, 317700, tzinfo=zoneinfo.ZoneInfo(key='Etc/UTC')), 'updated_at': datetime.datetime(2026, 12, 24, 11, 32, 29, 805742, tzinfo=zoneinfo.ZoneInfo(key='Etc/UTC'))}
GET /tasks/10: HTTP 403
GET /tasks/10: HTTP 200
PASS: Foreign GET forbidden
PUT /tasks/10: HTTP 403
GET /tasks/10: HTTP 200
PASS: Foreign PUT did not change data
DELETE /tasks/10: HTTP 403
SQL AFTER: {'id': 10, 'title': 'Control task A updated', 'description': 'Ownership verification', 'status': 'done', 'priority': 'high', 'due_date': None, 'owner_id': 4, 'created_at': datetime.datetime(2026, 12, 24, 11, 32, 22, 317700, tzinfo=zoneinfo.ZoneInfo(key='Etc/UTC')), 'updated_at': datetime.datetime(2026, 12, 24, 11, 32, 29, 805742, tzinfo=zoneinfo.ZoneInfo(key='Etc/UTC'))}
GET /tasks/10: HTTP 200
PASS: Foreign DELETE did not change data
PASS: SQL before and after are identical
GET /tasks/2147483647: HTTP 404
GET /admin/users: HTTP 403
GET /admin/users: HTTP 403
PASS: Control task preserved
```

### Удаление собственной задачи

```text
POST /auth/login: HTTP 200
POST /tasks: HTTP 201
DELETE /tasks/12: HTTP 204
PASS: Empty response body
GET /tasks/12: HTTP 404
PASS: Own temporary task deleted
PASS: Control and legacy tasks untouched
```

### Активация старого профиля

```text
POST /auth/login: HTTP 200
GET /auth/me: HTTP 200
{"id": 1, "name": "Учебный пользователь", "email": "student01@example.invalid", "role": "user", "created_at": "2026-12-24T10:12:53.705076Z"}
GET /tasks: HTTP 200
{"title": "Спроектировать базу CloudTasks", "description": "Занятие 14", "status": "new", "priority": "normal", "due_date": null, "id": 1, "owner_id": 1, "created_at": "2026-12-24T10:12:53.705076Z", "updated_at": "2026-12-24T10:12:53.705076Z"}
{"title": "Проверить связь таблиц", "description": "", "status": "in_progress", "priority": "high", "due_date": null, "id": 2, "owner_id": 1, "created_at": "2026-12-24T10:12:53.705076Z", "updated_at": "2026-12-24T10:12:53.705076Z"}
{"title": "Подключить PostgreSQL", "description": "", "status": "in_progress", "priority": "normal", "due_date": null, "id": 8, "owner_id": 1, "created_at": "2026-12-24T10:38:29.257028Z", "updated_at": "2026-12-24T10:40:02.500692Z"}
PASS: Original profile activated without registration
PASS: Original user ID preserved
PASS: All three legacy tasks accessible
GET /tasks/10: HTTP 403
GET /admin/users: HTTP 403
PASS: Legacy user has no foreign or admin access
```

### Административные полномочия

```text
POST /auth/login: HTTP 200
POST /auth/login: HTTP 200
GET /auth/me: HTTP 200
{"id": 5, "name": "Student B", "email": "student.b@example.invalid", "role": "admin", "created_at": "2026-12-24T11:30:40.393711Z"}
GET /admin/users: HTTP 200
{"id": 1, "name": "Учебный пользователь", "email": "student01@example.invalid", "role": "user", "created_at": "2026-12-24T10:12:53.705076Z"}
{"id": 4, "name": "Student A", "email": "student.a@example.invalid", "role": "user", "created_at": "2026-12-24T11:30:40.210576Z"}
{"id": 5, "name": "Student B", "email": "student.b@example.invalid", "role": "admin", "created_at": "2026-12-24T11:30:40.393711Z"}
PASS: Admin can list users without secrets
GET /admin/users: HTTP 403
GET /tasks: HTTP 200
PASS: Admin sees tasks of all owners
POST /tasks: HTTP 201
GET /tasks/13: HTTP 200
PASS: Admin can read foreign task
PUT /tasks/13: HTTP 200
PASS: Admin can update foreign task
PASS: Original owner_id preserved
GET /tasks/13: HTTP 200
DELETE /tasks/13: HTTP 204
PASS: Empty response body
GET /tasks/13: HTTP 404
GET /tasks/13: HTTP 404
PASS: Admin can delete foreign temporary task
GET /tasks: HTTP 200
PASS: All five permanent tasks preserved
PASS: No secret values displayed
```

### До перезапуска

```text
POST /auth/login: HTTP 200
GET /auth/me: HTTP 200
GET /tasks/10: HTTP 200
Stage: before
{
  "title": "Control task A updated",
  "description": "Ownership verification",
  "status": "done",
  "priority": "high",
  "due_date": null,
  "id": 10,
  "owner_id": 4,
  "created_at": "2026-12-24T11:32:22.317700Z",
  "updated_at": "2026-12-24T11:32:29.805742Z"
}
PASS: API response matches SQL
PASS: Login and ownership verified
PASS: Original control task unchanged
```

### После перезапуска API

```text
POST /auth/login: HTTP 200
GET /auth/me: HTTP 200
GET /tasks/10: HTTP 200
Stage: after-api
{
  "title": "Control task A updated",
  "description": "Ownership verification",
  "status": "done",
  "priority": "high",
  "due_date": null,
  "id": 10,
  "owner_id": 4,
  "created_at": "2026-12-24T11:32:22.317700Z",
  "updated_at": "2026-12-24T11:32:29.805742Z"
}
PASS: API response matches SQL
PASS: Login and ownership verified
PASS: All task fields survived restart
```

### После перезапуска PostgreSQL

```text
POST /auth/login: HTTP 200
GET /auth/me: HTTP 200
GET /tasks/10: HTTP 200
Stage: after-db
{
  "title": "Control task A updated",
  "description": "Ownership verification",
  "status": "done",
  "priority": "high",
  "due_date": null,
  "id": 10,
  "owner_id": 4,
  "created_at": "2026-12-24T11:32:22.317700Z",
  "updated_at": "2026-12-24T11:32:29.805742Z"
}
PASS: API response matches SQL
PASS: Login and ownership verified
PASS: All task fields survived restart
```

### Итоговые исходные записи

```text
id | name | email | role | created_at
1 | Учебный пользователь | student01@example.invalid | user | 2026-12-24 10:12:53.705076+00
(1 row)
id | title | description | status | priority | due_date | owner_id | created_at | updated_at
1 | Спроектировать базу CloudTasks | Занятие 14 | new | normal |  | 1 | 2026-12-24 10:12:53.705076+00 | 2026-12-24 10:12:53.705076+00
2 | Проверить связь таблиц |  | in_progress | high |  | 1 | 2026-12-24 10:12:53.705076+00 | 2026-12-24 10:12:53.705076+00
8 | Подключить PostgreSQL |  | in_progress | normal |  | 1 | 2026-12-24 10:38:29.257028+00 | 2026-12-24 10:40:02.500692+00
(3 rows)
```

## 20. Вывод

В ходе работы я реализовал регистрацию, вход и серверную проверку доступа к задачам.

Проверил хранение паролей с использованием Argon2id, работу JWT и ограничение действий обычных пользователей.

На практике подтвердил, что чужие GET, PUT и DELETE возвращают 403 и не изменяют данные.

Активировал прежний профиль без повторной регистрации и проверил административные полномочия.

После отдельных перезапусков приложения и PostgreSQL вход продолжил работать, а контрольная задача сохранила все поля.

Все прежние записи и владельцы сохранены. Цель практической работы достигнута.
