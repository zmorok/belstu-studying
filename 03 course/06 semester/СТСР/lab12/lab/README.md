# Лабораторная работа 12 — Node.js FS

## Состав

- `server.js` — серверное приложение без сторонних библиотек.
- `client.js` — клиент для получения уведомлений от сервера.
- `StudentList.json` — файл со списком студентов.
- `backups/` — каталог копий файла `StudentList.json`.
- `Теория_12.md` — ответы на теоретические вопросы задания 02.

## Запуск

```bash
npm start
```

В отдельном терминале для проверки уведомлений:

```bash
npm run client
```

Сервер запускается на `http://localhost:5000`.

## HTTP-запросы для Postman

### Получить всех студентов

`GET http://localhost:5000/`

### Получить студента по id

`GET http://localhost:5000/1`

### Добавить студента

`POST http://localhost:5000/`

Headers: `Content-Type: application/json`

```json
{
  "id": 4,
  "name": "Кузнецов Алексей Олегович",
  "faculty": "ФИТ",
  "course": 3,
  "group": "ПОИТ-3"
}
```

### Изменить студента

`PUT http://localhost:5000/`

Headers: `Content-Type: application/json`

```json
{
  "id": 4,
  "name": "Кузнецов Алексей Олегович",
  "faculty": "ФИТ",
  "course": 4,
  "group": "ПОИТ-4"
}
```

### Удалить студента

`DELETE http://localhost:5000/4`

### Создать копию StudentList.json с задержкой 2 секунды

`POST http://localhost:5000/backup`

Файл появится в папке `backups` с именем вида `YYYYMMDDHHMMSS_StudentList.json`.

### Получить список копий

`GET http://localhost:5000/backup`

### Удалить копии старше заданной даты

`DELETE http://localhost:5000/backup/20260429`

Формат даты: `YYYYMMDD`.

### Подписка на уведомления

`GET http://localhost:5000/subscribe`

В Postman можно использовать обычный GET-запрос, но удобнее демонстрировать через `npm run client`. При создании, изменении или удалении backup-файла клиент получает SSE-сообщение.
