# Развёртывание CloudTasks

Практика 24. Учебный выпуск 0.4.2.

## Артефакты

Предыдущий образ: `cloudtasks:0.4.1`

Image ID: `sha256:b5bf9cdcee81d50516f039fe5023b8df1babcf2839b84814b2ebd4159e66aa57`

Кандидат: `cloudtasks:0.4.2`

Image ID: `sha256:9601b24d67eed25997c164256ae8369ae44b3139970192847551d36aca814306`

Коммит кандидата: `f7e2d4d27516197d0eaa8169b77c81dc4e7e0b36`

Проект Compose: `cloudtasks-course`

Том PostgreSQL: `cloudtasks-course_lab_db`

## Подготовка кандидата

Используется существующая лаборатория с сохранёнными данными.
Исходный образ необходимо сохранить.

```bash
docker build -t cloudtasks:0.4.2 .
export CLOUDTASKS_IMAGE=cloudtasks:0.4.2

dc() {
    docker compose -f compose.lab.yml -f compose.app.yml -f compose.deploy.yml "$@"
}

dc config --quiet
dc run --rm --no-deps api python -m scripts.config_check
dc run --rm --no-deps api python -m scripts.db_check
dc run --rm --no-deps api python -m alembic current
dc run --rm --no-deps api python -m alembic upgrade head
dc run --rm --no-deps api python -m alembic check
```

Перед выпуском необходимо убедиться в доступности PostgreSQL
и совместимости схемы с предыдущим образом.

## Выпуск

```bash
dc up -d --no-build --pull never --no-deps --force-recreate --wait --wait-timeout 60 api

python -m scripts.release_check --base-url http://127.0.0.1:8000 --expected-version 0.4.2
```

Проверяются фактический образ контейнера, состояние healthy,
версия API, документация, авторизация, роли и данные.
Облачный порт 8000 должен оставаться Private.

## Возврат

```bash
export CLOUDTASKS_IMAGE=cloudtasks:0.4.1

dc up -d --no-build --pull never --no-deps --force-recreate --wait --wait-timeout 60 api

python -m scripts.release_check --base-url http://127.0.0.1:8000 --expected-version 0.4.1
```

После возврата проверяются контрольная задача, прежние учётные
данные, права доступа и записи, созданные после выпуска.
Контейнер базы данных не пересоздаётся, том не удаляется.
Миграции назад в данной практике не выполняются.

## Повторный выпуск

```bash
export CLOUDTASKS_IMAGE=cloudtasks:0.4.2

dc up -d --no-build --pull never --no-deps --force-recreate --wait --wait-timeout 60 api

python -m scripts.release_check --base-url http://127.0.0.1:8000 --expected-version 0.4.2
```

## Фактические результаты

Последовательность версий: 0.4.2 → 0.4.1 → 0.4.2.

Все три проверки release_check успешны. Схема 002_auth сохранена.
Все девять полей контрольной задачи №10 совпали.
Временная задача №16 сохранилась при возврате и повторном выпуске,
после чего была удалена владельцем.

Прежние JWT и роли сохранили работоспособность.
Неверная ожидаемая версия дала passed=false и код выхода 1.
Правильная повторная проверка успешна.

Возврат образа не является восстановлением данных.
Политика restart: unless-stopped не заменяет мониторинг,
резервное копирование и управление облачной инфраструктурой.

Профиль staging используется внутри учебной лаборатории,
а не в отдельной production среде.
