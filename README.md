# CloudTasks начальный проект

Это готовый проверочный сервер занятия №2. Создание собственного сервера предусмотрено занятием №4. Запускать команды из корня проекта.

```bash
python -m pip install -r requirements-lock.txt
python -m uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```

В другом терминале: `curl http://127.0.0.1:8000/health`. Ожидается `{"status":"ok"}`. В Codespaces открыть порт 8000 через панель Ports; проверить `/`, `/health`, `/docs`. URL Codespaces не является постоянным production-развёртыванием.

Преподаватель: опубликовать этот каталог как шаблонный репозиторий, выполнить облачную приёмку из спецификации. Файл compose.lab.yml предназначен только для пробы PostgreSQL; переменная LAB_DB_PASSWORD должна быть задана до запуска. Не хранить пароль в репозитории.

## Текущая структура CloudTasks

app/main.py создаёт объект FastAPI и подключает группу маршрутов.

app/api/__init__.py обозначает пакет Python.

app/api/routes.py содержит APIRouter и обработчики маршрутов /, /health, /about и /info.

docs/architecture.md содержит описание архитектуры, обязанности компонентов и план развития.

docs/architecture.png содержит схему компонентов приложения.

Приложение представляет собой одну серверную систему с разделением обязанностей между модулями.

Команда запуска из корня проекта:

python -m uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload

Версия приложения 0.2.0. Все четыре маршрута сохранены без изменения ответов.

## Практическая работа № 4. Исследование HTTP запросов

Модуль app/api/http_lab.py предназначен для изучения методов GET, POST, PUT и DELETE, параметров запросов, заголовков HTTP, формата JSON и ошибок валидации.

Модуль подключён через APIRouter. Прежние маршруты сохранены. Хранение данных в базе данных не реализовано.

Запуск приложения:

    python -m uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload

Пример GET запроса:

    curl -i 'http://127.0.0.1:8000/lab/message?text=hello'

Пример POST запроса:

    curl -i -X POST http://127.0.0.1:8000/lab/message -H 'Content-Type: application/json' --data '{"text":"CloudTasks practice 04"}'

Интерактивная документация доступна по адресу /docs.
Результаты исследования представлены в report-p04.md.

## Практическая работа № 5. REST API задач CloudTasks

Реализован API задач с операциями создания, чтения, полной замены, фильтрации и удаления.

Модели TaskInput и TaskOut находятся в app/schemas/task.py.

Маршруты задач находятся в app/api/tasks.py и подключаются в app/main.py.

Команда запуска:

    python -m uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload

Пример получения списка:

    curl -i http://127.0.0.1:8000/tasks

Пример создания задачи:

    curl -i -X POST http://127.0.0.1:8000/tasks -H 'Content-Type: application/json' --data '{"title":"Study REST API"}'

Пример фильтрации:

    curl -i 'http://127.0.0.1:8000/tasks?status=done'

Интерактивная документация доступна по /docs.

Контракт API описан в [docs/api-tasks.md](docs/api-tasks.md).

Отчёт о выполнении находится в report-p05.md.

Задачи хранятся в памяти процесса и исчезают после перезапуска. База данных на текущем этапе не используется.

Предыдущие маршруты приложения и учебная группа /lab сохранены.

## Завершение второго модуля

Второй модуль CloudTasks завершён.

Версия приложения 0.2.0.

Работают прежние маршруты, HTTP лаборатория и пять операций REST API задач.

Контракт API описан в docs/api-tasks.md и docs/api-review.md.

План разработки и условия готовности находятся в docs/module02-plan.md.

Независимые изменения базовой и тематической ветвей объединены коммитом слияния с двумя родителями.

После слияния проверены прежние маршруты, OpenAPI, создание, чтение, полная замена, фильтрация и удаление задач.

Данные задач находятся в памяти процесса и теряются после перезапуска.

Следующий этап предусматривает подключение PostgreSQL и постоянное хранение данных.

Отчёт по шестой практической работе: [report-p06.md](report-p06.md).

## База данных CloudTasks

Практическая работа 7, занятие 14.

В лабораторной среде создана структура PostgreSQL 16 для хранения пользователей и задач.

Таблицы users и tasks связаны через внешний ключ owner_id. Используются первичные ключи, UNIQUE, NOT NULL, CHECK и DEFAULT. Удаление владельца при наличии задач запрещено правилом ON DELETE RESTRICT.

Созданы учебные записи и выполнен JOIN. Подтверждены пять обязательных отказов, отказ при недопустимом приоритете urgent и выборка задач in_progress.

Записи PostgreSQL сохранились после перезапуска FastAPI и PostgreSQL с использованием постоянного тома lab_db.

REST API версии 0.2.0 пока использует словарь Python. Подключение к PostgreSQL предусмотрено на занятии 16. Аутентификация и проверка прав доступа ещё не реализованы.

Материалы практики:

- [Модель данных](docs/data-model.md)
- [SQL-схема](db/01-schema.sql)
- [Учебные данные](db/02-demo.sql)
- [Проверки ограничений](db/03-checks.sql)
- [Самостоятельная проверка](db/04-own-check.sql)
- [Отчёт](report-p07.md)

Рабочая ветвь: feature/module03-schema.

## Постоянное хранение задач CloudTasks

Практическая работа 8, занятие 16.

Текущая версия приложения 0.3.0.

FastAPI подключён к PostgreSQL через SQLAlchemy и psycopg. Задачи больше не хранятся в словаре Python.

ORM модели User и Task соответствуют существующим таблицам users и tasks.

Для каждого запроса используется отдельная Session.

Установка зависимостей:

    python -m pip install -r requirements-lock.txt
    python -m pip check

Параметры подключения задаются через переменные окружения DB_HOST, DB_PORT, DB_USER, DB_NAME и LAB_DB_PASSWORD.

Пароль вводится в терминале скрытым способом:

    read -r -s -p 'Пароль учебной БД: ' LAB_DB_PASSWORD
    echo
    export LAB_DB_PASSWORD

Параметры учебной среды:

    export DB_HOST=127.0.0.1
    export DB_PORT=5432
    export DB_USER=cloudtasks
    export DB_NAME=cloudtasks

Запуск PostgreSQL:

    docker compose -f compose.lab.yml up -d db

Для существующей схемы занятия 14 сначала выполняется проверка:

    python -m scripts.verify_stage14

Только после успешной сверки существующая схема принимается под управление Alembic:

    python -m alembic stamp 001_stage14
    python -m alembic upgrade head

Для новой пустой базы используется alembic upgrade head без предварительного stamp.

Проверка состояния миграций:

    python -m alembic current
    python -m alembic check

Подготовка учебного профиля и проверка соединения:

    python -m scripts.prepare_demo
    python -m scripts.db_check

Запуск приложения:

    python -m uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload

Пример чтения задач:

    curl -i http://127.0.0.1:8000/tasks

Пример создания задачи:

    curl -i -X POST http://127.0.0.1:8000/tasks -H 'Content-Type: application/json' --data '{"title":"Study PostgreSQL","priority":"high"}'

Пример фильтрации:

    curl -i 'http://127.0.0.1:8000/tasks?status=in_progress'

Интерактивная документация доступна по /docs.

Реализованы постоянный CRUD, фильтрация, валидация входных данных и обработка ошибок.

PUT сохраняет идентификатор, владельца и created_at, обновляет updated_at и полностью заменяет редактируемые поля.

DELETE возвращает 204 без тела. Повторное чтение удалённой задачи возвращает 404.

Подтверждена сохранность исходных записей занятия 14 и контрольной задачи id=8 после перезапуска FastAPI и PostgreSQL.

Учебный профиль не заменяет аутентификацию. Проверка прав доступа будет реализована на следующем этапе.

Предыдущие SQL файлы, отчёты и учебные маршруты сохранены.

Материалы практики:

- [Контракт API](docs/api-tasks.md)
- [Модель данных](docs/data-model.md)
- [Baseline Alembic](migrations/versions/001_stage14.py)
- [Отчёт](report-p08.md)

Рабочая ветвь: feature/module03-db-api.

## Практика 09. Вход и ролевой доступ CloudTasks

Занятие 18, версия 0.3.1.

Реализованы регистрация, вход, Argon2id, JWT,
проверка текущего пользователя, роли и владельца задачи.

Рабочая ветвь: feature/module03-auth.

### Подготовка среды

В существующем Codespace:

```bash
python -m pip install -r requirements-lock.txt

read -r -s -p 'Database password: ' LAB_DB_PASSWORD
echo
export LAB_DB_PASSWORD

read -r -s -p 'JWT secret: ' AUTH_SECRET
echo
export AUTH_SECRET

export DB_HOST=127.0.0.1
export DB_PORT=5432
export DB_USER=cloudtasks
export DB_NAME=cloudtasks

docker compose -f compose.lab.yml up -d db
python -m alembic upgrade head
python -m alembic current
python -m alembic check
python -m scripts.db_check

python -m uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```

Для существующего стенда используются прежний пароль БД
и сохранённый секрет JWT длиной не менее 32 байт.

Порт 8000 необходимо оставить Private.

### Локальное управление профилями

Активация старого профиля:

```bash
python -m scripts.activate_demo
```

Назначение администратора:

```bash
python -m scripts.promote_admin
```

Секретные значения не публикуются в репозитории.

### Результаты испытаний

Миграция 002_auth выполнена без потери данных.
Регистрация двух пользователей и вход проверены.
Анонимные запросы получают 401.
Чужие GET, PUT и DELETE получают 403.
Сравнение SQL подтвердило отсутствие изменений.
Административные полномочия проверены.
Вход и контрольная задача сохранены после перезапусков.

Документация находится в docs/api-tasks.md
и docs/data-model.md.

Отчёт находится в report-p09.md.

### Границы реализации

Это учебная система с базовой аутентификацией.
Не реализованы обновление и отзыв токенов, восстановление
пароля, многофакторная аутентификация и ограничение
частоты попыток входа.

## Практика 10. Конфигурация и перенос окружения

CloudTasks 0.4.0 использует единый модуль app/core/config.py.
Настройки PostgreSQL и JWT загружаются через Settings.

Установка зависимостей:

    python -m pip install -r requirements-lock.txt

При отсутствии локального файла конфигурации:

    python -m scripts.prepare_local_env

Необходимо использовать прежние секреты учебной базы данных
и ключ JWT. Рабочий .env не публикуется в Git.

Проверка:

    python -m scripts.config_check
    python -m scripts.db_check
    python -m pip check
    python -m alembic current
    python -m alembic check

Запуск:

    docker compose -f compose.lab.yml up -d db
    python -m uvicorn app.main:app --host 0.0.0.0 --port 8000

Перенос в отдельную Python-среду:

    python -m venv .venv-transfer
    .venv-transfer/bin/python -m pip install -r requirements-lock.txt
    .venv-transfer/bin/python -m pip check
    .venv-transfer/bin/python -m scripts.config_check
    .venv-transfer/bin/python -m scripts.db_check

После остановки прежнего сервера:

    .venv-transfer/bin/python -m uvicorn app.main:app --host 0.0.0.0 --port 8000

Порт 8000 в Codespaces должен оставаться Private.

Проверки подтвердили сохранение прежних пользователей, ролей,
JWT и всех пяти задач PostgreSQL.
Миграция 002_auth не изменялась.

Подробное описание: [docs/configuration.md](docs/configuration.md).
Отчёт: [report-p10.md](report-p10.md).

## Практика 11. Контейнеризация CloudTasks

Занятие 22, версия приложения 0.4.1.

API запускается в собственном Docker образе на основе Python 3.12 slim bookworm. PostgreSQL продолжает использовать прежний постоянный том.

Рабочая ветвь: feature/module04-containers.

Для существующей среды необходимо сохранить прежний файл .env, пароль PostgreSQL и ключ JWT.

Проверка конфигурации:

    docker compose -f compose.lab.yml -f compose.app.yml config --quiet

Сборка образа:

    docker compose -f compose.lab.yml -f compose.app.yml build api

Проверка настроек и соединения:

    docker compose -f compose.lab.yml -f compose.app.yml run --rm api python -m scripts.config_check
    docker compose -f compose.lab.yml -f compose.app.yml run --rm api python -m scripts.db_check

Проверка миграций:

    docker compose -f compose.lab.yml -f compose.app.yml run --rm api python -m alembic current
    docker compose -f compose.lab.yml -f compose.app.yml run --rm api python -m alembic upgrade head
    docker compose -f compose.lab.yml -f compose.app.yml run --rm api python -m alembic check

Запуск:

    docker compose -f compose.lab.yml -f compose.app.yml up -d

Проверка:

    docker compose -f compose.lab.yml -f compose.app.yml ps
    curl http://127.0.0.1:8000/health

Пересоздание только API:

    docker compose -f compose.lab.yml -f compose.app.yml up -d --no-deps --force-recreate api

Порт 8000 в Codespaces должен оставаться Private.

Не удалять постоянный том базы данных командой down -v.

Подтверждены вход пользователей, ролевой доступ, CRUD и сохранность пяти исходных задач после пересоздания API и пересборки образа.

Подробное описание: [docs/containerization.md](docs/containerization.md).

Отчёт: [report-p11.md](report-p11.md).

## Практика 24. Развёртывание и возврат выпуска

CloudTasks 0.4.2 развёрнут с использованием локального образа
и профиля staging. Проверен возврат на 0.4.1 и повторный выпуск
0.4.2 с сохранением базы данных, контрольной задачи и прав доступа.

- [Документация развёртывания](docs/deployment.md)
- [Отчёт по практике](report-p12.md)
