import test, { before, after, beforeEach } from 'node:test';
import assert from 'node:assert/strict';
import { setupTestServer, expectError } from './helper.js';

let api;

before(async () => {
  api = await setupTestServer();
});

after(async () => {
  await api.close();
});

beforeEach(() => {
  api.resetDb();
});

// 1. ИНТЕГРАЦИОННОЕ ТЕСТИРОВАНИЕ CRUD
test('I01 Полный цикл пользовательского CRUD: Create -> Read -> Update -> Delete -> 404', async () => {
  // 1. Создание нового пользователя
  const createRes = await api.request('/users', {
    method: 'POST',
    json: { name: 'Николай Сидоров', email: 'nikolay@test.local', age: 27, role: 'user' },
  });
  assert.equal(createRes.status, 201, 'Create должен вернуть 201 Created');
  const created = createRes.body.user || createRes.body;
  assert(created.id, 'Созданный пользователь должен иметь ID');
  assert.equal(created.name, 'Николай Сидоров');
  assert.equal(created.email, 'nikolay@test.local');
  assert.equal(created.age, 27);

  // 2. Чтение созданного пользователя
  const readRes = await api.request(`/users/${created.id}`);
  assert.equal(readRes.status, 200, 'Read должен вернуть 200 OK');
  const readData = readRes.body.user || readRes.body;
  assert.equal(readData.id, created.id);
  assert.equal(readData.name, 'Николай Сидоров');
  assert.equal(readData.email, 'nikolay@test.local');

  // 3. Обновление данных (email и age)
  const updateRes = await api.request(`/users/${created.id}`, {
    method: 'PUT',
    json: { email: 'nikolay_new@test.local', age: 28 },
  });
  assert.equal(updateRes.status, 200, 'Update должен вернуть 200 OK');
  const updated = updateRes.body.user || updateRes.body;
  assert.equal(updated.email, 'nikolay_new@test.local');
  assert.equal(updated.age, 28);
  assert.equal(updated.name, 'Николай Сидоров', 'Имя не должно было измениться');
  const verifyRes = await api.request(`/users/${created.id}`);
  assert.equal(verifyRes.status, 200);
  assert.equal((verifyRes.body.user || verifyRes.body).email, 'nikolay_new@test.local');

  // 4. Удаление пользователя
  const deleteRes = await api.request(`/users/${created.id}`, { method: 'DELETE' });
  assert.equal(deleteRes.status, 204, 'Delete должен вернуть 204 No Content');
  assert.equal(deleteRes.text, '', 'Тело ответа 204 должно быть пустым');

  // Проверка недоступности после удаления
  const afterDeleteRes = await api.request(`/users/${created.id}`);
  expectError(afterDeleteRes, 404, 'NOT_FOUND', 'params.id');
});

// 2. ТЕСТИРОВАНИЕ ОБРАБОТКИ ОШИБОК
test('E01 Запрос к несуществующей конечной точке возвращает 404 и информативное сообщение', async () => {
  const res = await api.request('/unknown-endpoint-xyz');
  expectError(res, 404, 'NOT_FOUND');
  assert(res.body.error.message.includes('/unknown-endpoint-xyz'));
});

test('E02 Запрос с пустым телом возвращает 400 Bad Request', async () => {
  const res = await api.request('/users', { method: 'POST', json: {} });
  expectError(res, 400, 'EMPTY_BODY', 'body');
});

test('E03 Некорректный формат данных (строка вместо числа в age) возвращает 400 Bad Request', async () => {
  const res = await api.request('/users/1', { method: 'PUT', json: { age: 'not-a-number' } });
  expectError(res, 400, 'VALIDATION_ERROR', 'age');
});

test('E04 Запрос несуществующего ID пользователя возвращает 404 Not Found', async () => {
  const res = await api.request('/users/99999');
  expectError(res, 404, 'NOT_FOUND', 'params.id');
});

// 3. ТЕСТИРОВАНИЕ ПРАВ ДОСТУПА И ИЗОЛЯЦИИ
test('A01 Доступ к защищенной конечной точке без токена запрещен (401 Unauthorized)', async () => {
  const res = await api.request('/users/1/private');
  expectError(res, 401, 'UNAUTHORIZED');
});

test('A02 Доступ к административной функции обычным пользователем запрещен (403 Forbidden)', async () => {
  const res = await api.request('/admin/users', { token: 'user1-token' });
  expectError(res, 403, 'FORBIDDEN');
});

test('A03 Доступ к административной функции с токеном администратора разрешен (200 OK)', async () => {
  const res = await api.request('/admin/users', { token: 'admin-token' });
  assert.equal(res.status, 200);
  assert(Array.isArray(res.body.users));
  assert(res.body.totalUsers >= 6);
});

test('A04 Изоляция данных: попытка получить данные другого пользователя запрещена (403 Forbidden)', async () => {
  const res = await api.request('/users/1/private', { token: 'user2-token' });
  expectError(res, 403, 'FORBIDDEN');
});

test('A05 Изоляция данных: пользователь может читать свои приватные данные (200 OK)', async () => {
  const res = await api.request('/users/1/private', { token: 'user1-token' });
  assert.equal(res.status, 200);
  assert.equal(res.body.id, 1);
  assert.equal(res.body.secretNotes, 'Личные заметки Ивана');
});

test('A06 Администратор имеет доступ к приватным данным любого пользователя (200 OK)', async () => {
  const res = await api.request('/users/1/private', { token: 'admin-token' });
  assert.equal(res.status, 200);
  assert.equal(res.body.id, 1);
  assert.equal(res.body.secretNotes, 'Личные заметки Ивана');
});

// 4. ТЕСТИРОВАНИЕ ВАЛИДАЦИИ ДАННЫХ
test('V01 Слишком длинная строка в поле name отклоняется с кодом 400 и указанием поля', async () => {
  const res = await api.request('/users', {
    method: 'POST',
    json: { name: 'С'.repeat(51), email: 'longstr@test.local', age: 25 },
  });
  expectError(res, 400, 'VALIDATION_ERROR', 'name');
});

test('V02 Число вне диапазона (age = 150) отклоняется с кодом 400 и указанием поля', async () => {
  const res = await api.request('/users', {
    method: 'POST',
    json: { name: 'Тест', email: 'test_age_high@test.local', age: 150 },
  });
  expectError(res, 400, 'VALIDATION_ERROR', 'age');
});

test('V03 Отсутствие обязательных полей возвращает перечень всех некорректных полей', async () => {
  const res = await api.request('/users', { method: 'POST', json: { role: 'user' } });
  expectError(res, 400, 'VALIDATION_ERROR');
  const fields = res.body.error.details.map((d) => d.field);
  assert(fields.includes('name'), 'В details должно быть указано поле name');
  assert(fields.includes('email'), 'В details должно быть указано поле email');
  assert(fields.includes('age'), 'В details должно быть указано поле age');
});

// 5. ТЕСТИРОВАНИЕ ПАГИНАЦИИ
test('P01 Пагинация возвращает корректное количество объектов и разделяет страницы', async () => {
  const page1 = await api.request('/users?page=1&limit=2');
  assert.equal(page1.status, 200);
  assert.equal(page1.body.items.length, 2);
  assert.equal(page1.body.page, 1);
  assert.equal(page1.body.limit, 2);
  assert.equal(page1.body.total, 6);

  const page2 = await api.request('/users?page=2&limit=2');
  assert.equal(page2.status, 200);
  assert.equal(page2.body.items.length, 2);
  assert.equal(page2.body.page, 2);

  // Проверка отсутствия пересечений между страницами 1 и 2
  const ids1 = page1.body.items.map((u) => u.id);
  const ids2 = page2.body.items.map((u) => u.id);
  const intersection = ids1.filter((id) => ids2.includes(id));
  assert.equal(intersection.length, 0, 'Страницы не должны иметь общих пользователей');
});

test('P02 Страница за пределами существующего диапазона возвращает пустой массив items', async () => {
  const res = await api.request('/users?page=999&limit=2');
  assert.equal(res.status, 200);
  assert.deepEqual(res.body.items, [], 'При выходе за диапазон должен возвращаться пустой массив');
  assert.equal(res.body.total, 6, 'Total должен оставаться корректным');
});

test('P03 Некорректные параметры page и limit отклоняются с кодом 400', async () => {
  const resZeroPage = await api.request('/users?page=0&limit=5');
  expectError(resZeroPage, 400, 'VALIDATION_ERROR', 'query.page');

  const resStrPage = await api.request('/users?page=abc&limit=5');
  expectError(resStrPage, 400, 'VALIDATION_ERROR', 'query.page');

  const resZeroLimit = await api.request('/users?page=1&limit=0');
  expectError(resZeroLimit, 400, 'VALIDATION_ERROR', 'query.limit');

  const resTooHighLimit = await api.request('/users?page=1&limit=999');
  expectError(resTooHighLimit, 400, 'VALIDATION_ERROR', 'query.limit');
});

// 6. HEALTH И АУТЕНТИФИКАЦИЯ
test('H01 Конечная точка GET /api/health возвращает статус ok', async () => {
  const res = await api.request('/health');
  assert.equal(res.status, 200);
  assert.equal(res.body.status, 'ok');
});

test('H02 Вход POST /api/auth/login возвращает токен и данные пользователя', async () => {
  const res = await api.request('/auth/login', {
    method: 'POST',
    json: { email: 'user1@example.com', password: 'password123' },
  });
  assert.equal(res.status, 200);
  assert.equal(res.body.token, 'user1-token');
  assert.equal(res.body.user.email, 'user1@example.com');
});
