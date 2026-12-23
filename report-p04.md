# Исследование HTTP запросов CloudTasks

Учебный псевдоним: mk-99Tamirlan

Дата проверки: 23.12.2026

Ссылка на свою копию репозитория:
https://github.com/mk-99Tamirlan/cloudtasks-course

## Цель работы

Изучить методы HTTP, способы передачи параметров, заголовки запросов и ответов, формат JSON, ошибки валидации и поведение клиента при остановке сервера.

## Подготовка приложения

Я создал модуль app/api/http_lab.py и подключил его к основному приложению в app/main.py через APIRouter с префиксом /lab.

Прежние маршруты приложения сохранены. Версия CloudTasks осталась 0.2.0. Новые зависимости не устанавливались, база данных не подключалась.

Команда запуска из корня проекта:

    python -m uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload

Порт приложения 8000, видимость Private.

## Результаты исследования HTTP запросов

Запросы выполнялись с помощью curl и интерактивной документации Swagger по адресу /docs.

| № | Метод | Адрес | Расположение данных | Заголовки | Результат | Тело ответа или сообщение клиента | Объяснение |
|---|---|---|---|---|---|---|---|
| 1 | GET | /lab/message | Параметры отсутствуют | Ответ Content-Type: application/json | 200 OK | {"method":"GET","text":"hello"} | Использовано значение по умолчанию |
| 2 | GET | /lab/message?text=mk-99Tamirlan | Query | Ответ Content-Type: application/json | 200 OK | {"method":"GET","text":"mk-99Tamirlan"} | Значение получено из строки запроса |
| 3 | GET | /lab/messages/7 | Path | Ответ Content-Type: application/json | 200 OK | {"method":"GET","message_id":7} | Параметр пути преобразован в целое число |
| 4 | POST | /lab/message | Body, {"text":"CloudTasks practice 04"} | Запрос Content-Type: application/json, Accept: application/json. Ответ Content-Type: application/json | 200 OK | {"method":"POST","text":"CloudTasks practice 04","saved":false} | Сервер принял JSON, данные не сохранены |
| 5 | PUT | /lab/message | Body, {"text":"updated"} | Запрос и ответ Content-Type: application/json | 200 OK | {"method":"PUT","text":"updated","saved":false} | Сервер принял новое значение без сохранения |
| 6 | DELETE | /lab/message | Тело отсутствует | Ответ Content-Type: application/json | 200 OK | {"method":"DELETE","deleted":false} | Метод обработан, фактического удаления нет |
| 7 | GET | /missing | Данные отсутствуют | Ответ Content-Type: application/json | 404 Not Found | {"detail":"Not Found"} | Запрошенный маршрут отсутствует |
| 8 | POST | /health | Данные отсутствуют | Ответ Allow: GET, Content-Type: application/json | 405 Method Not Allowed | {"detail":"Method Not Allowed"} | Маршрут существует, но поддерживает GET |
| 9 | POST | /lab/message | Body, {} | Запрос и ответ Content-Type: application/json | 422 Unprocessable Entity | detail: type=missing, loc=["body","text"], msg="Field required", input={} | В теле запроса отсутствует обязательное поле text |
| 10 | GET | /health при остановленном сервере | Данные отсутствуют | HTTP заголовки ответа отсутствуют | HTTP код отсутствует, curl exit code 7 | Failed to connect to 127.0.0.1 port 8000, Couldn't connect to server | Сервер остановлен, соединение не установлено |

## Дополнительные проверки параметров

GET /lab/message с параметром text, содержащим пробел, выполнен с помощью curl --get --data-urlencode.

Переданное значение: hello world.

Получен код 200 OK и ответ:

    {"method":"GET","text":"hello world"}

Также выполнен GET /lab/messages/42.

Получен код 200 OK и ответ:

    {"method":"GET","message_id":42}

При запросе GET /lab/messages/abc получен код 422 Unprocessable Entity.

    {"detail":[{"type":"int_parsing","loc":["path","message_id"],"msg":"Input should be a valid integer, unable to parse string as an integer","input":"abc"}]}

Ошибка относится к параметру message_id, расположенному в пути запроса. Строка abc не может быть преобразована в целое число.

## Проверка отсутствия хранения данных

После PUT /lab/message я повторно выполнил GET /lab/message и получил:

    {"method":"GET","text":"hello"}

После DELETE /lab/message повторный GET вернул такой же ответ:

    {"method":"GET","text":"hello"}

Все запросы завершились с кодом 200 OK.

POST и PUT возвращают saved: false, DELETE возвращает deleted: false. Это подтверждает, что учебные обработчики принимают запросы и формируют ответы, но не сохраняют, не изменяют и не удаляют данные в хранилище.

## Проверка через Swagger

Через интерактивную документацию /docs выполнены POST, PUT и DELETE.

POST с текстом CloudTasks practice 04 вернул 200 OK и saved: false.

PUT с текстом updated вернул 200 OK и saved: false.

DELETE вернул 200 OK и deleted: false.

POST с пустым объектом {} вернул 422 Unprocessable Entity. В ответе указано обязательное поле text и его расположение body.

## Остановка и восстановление сервера

При первой попытке проверки остановки сервер продолжал отвечать с кодом 200 OK. Повторный запуск показал ошибку Address already in use.

Я проверил процессы Uvicorn и состояние порта 8000, после полной остановки процессы отсутствовали, порт был свободен.

Повторный запрос curl к /health завершился ошибкой соединения с кодом curl 7. HTTP ответ не был получен.

После этого приложение было успешно запущено повторно.

Итоговая проверка выполнена 23.12.2026 в 12:12:04 UTC.

## Проверка сохранения прежних маршрутов

| Маршрут | До изменений | После изменений и перезапуска | Результат |
|---|---|---|---|
| GET / | 200 OK | 200 OK | JSON совпадает |
| GET /health | 200 OK | 200 OK | JSON совпадает |
| GET /about | 200 OK | 200 OK | JSON совпадает |
| GET /info | 200 OK | 200 OK | JSON совпадает |

Ответ GET /:

    {"service":"CloudTasks","version":"0.2.0"}

Ответ GET /health:

    {"status":"ok"}

Ответ GET /about:

    {"service":"CloudTasks","purpose":"Учебный сервис управления задачами","stage":"Первое серверное приложение"}

Ответ GET /info:

    {"project":"CloudTasks","author":"mk-99Tamirlan","lesson":4,"description":"Учебное облачное приложение CloudTasks"}

Автоматическое сравнение кодов HTTP и JSON до и после изменений показало:

    PASS: All HTTP codes and JSON responses are identical

Новый маршрут GET /lab/message после перезапуска также вернул 200 OK.

Проверка зависимостей python -m pip check показала:

    No broken requirements found.

Проверка git diff --check завершилась без ошибок.

## Объяснение результатов

Content-Type сообщает получателю формат передаваемого содержимого. При отправке JSON используется application/json. Заголовок Accept указывает, какой формат ответа клиент готов принять.

Query параметры передаются после знака вопроса в URL. Path параметры являются частью адреса маршрута. Body содержит данные в теле HTTP запроса.

Код 404 означает отсутствие запрошенного маршрута. Код 405 означает, что маршрут существует, но выбранный HTTP метод не поддерживается. Заголовок Allow сообщает допустимый метод.

Код 422 означает, что сервер не смог обработать переданные данные из-за ошибки их формата или валидации.

Ошибка соединения curl 7 отличается от HTTP ошибок, поскольку соединение с сервером не установлено и HTTP ответ отсутствует.

POST, PUT и DELETE в данной работе являются учебными обработчиками. Они не используют базу данных и не выполняют фактическое сохранение или удаление информации.

## Дополнительное задание

Я отправил POST /lab/message с заголовком Content-Type: application/json и некорректным JSON, в котором отсутствовала закрывающая фигурная скобка.

Получен код 422 Unprocessable Entity.

    {"detail":[{"type":"json_invalid","loc":["body",16],"msg":"JSON decode error","input":{},"ctx":{"error":"Expecting ',' delimiter"}}]}

Сервер обнаружил синтаксическую ошибку JSON до обработки данных моделью MessageIn.

## Подтверждения

docs-post.png содержит результат POST /lab/message через Swagger с кодом 200 и saved: false.

validation-422.png содержит результат POST /lab/message с пустым объектом и кодом 422, указано отсутствующее поле text.

## Вывод

В ходе работы я изучил методы GET, POST, PUT и DELETE, передачу параметров через URL и тело запроса, назначение HTTP заголовков и обработку ошибок.

Я проверил поведение приложения при некорректных запросах, остановке и повторном запуске сервера.

Все прежние маршруты сохранили свои ответы, новый HTTP модуль работает правильно. Фактическое хранение данных в рамках этой работы не реализовано.
