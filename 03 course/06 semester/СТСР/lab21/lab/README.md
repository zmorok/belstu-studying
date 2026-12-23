# Лабораторная работа 21 — Node.js / Express Authentication

В проекте находятся три отдельных приложения, каждое запускается на порту `3000`.

## Установка

```bash
npm install
```

## Тестовые пользователи

Данные лежат в `common/users.json` и подключаются через `require`, как требуется в задании.

| Логин | Пароль |
|---|---|
| `dima` | `12345` |
| `admin` | `admin` |
| `student` | `qwerty` |

## Задание 01 — BASIC-аутентификация

Запуск:

```bash
npm run start:21-01
```

Проверка в браузере:

- `http://localhost:3000/login` — ввод имени и пароля через стандартное окно браузера;
- `http://localhost:3000/resource` — защищённый ресурс, возвращает `RESOURCE`;
- `http://localhost:3000/logout` — повторный `401`-challenge для сброса доступа;
- остальные URI возвращают `404 Not Found`.

## Задание 02 — DIGEST-аутентификация

Запуск:

```bash
npm run start:21-02
```

Проверка в браузере:

- `http://localhost:3000/login` — ввод имени и пароля через стандартное окно браузера;
- `http://localhost:3000/resource` — защищённый ресурс, возвращает `RESOURCE`;
- `http://localhost:3000/logout` — повторный `401`-challenge;
- остальные URI возвращают `404 Not Found`.

## Задание 03 — FORMS-аутентификация

Запуск:

```bash
npm run start:21-03
```

Проверка в браузере:

- `http://localhost:3000/login` — HTML-форма входа;
- `POST /login` — проверка логина и пароля;
- `http://localhost:3000/resource` — защищённый ресурс, возвращает `RESOURCE`;
- `http://localhost:3000/logout` — удаление сессии и очистка cookie;
- остальные URI возвращают `404 Not Found`.

## Проверка синтаксиса

```bash
npm run check
```

## Ответы на вопросы

Ответы после лабораторной работы находятся в файле:

```text
Теория_21.md
```
