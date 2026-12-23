import test, { before, after, beforeEach } from 'node:test';
import assert from 'node:assert/strict';
import { setupTestServer, expectError } from './helper.js';
import { userCases } from './cases.js';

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

for (const item of userCases) {
  test(`${item.id} POST /api/users – ${item.name}`, async () => {
    const initialTotal = api.db.users.length;

    const result = await api.request('/users', {
      method: 'POST',
      json: item.json,
      body: item.raw,
      headers: item.contentType ? { 'Content-Type': item.contentType } : {},
    });

    assert.equal(
      result.status,
      item.status,
      `Case ${item.id} failed: Expected HTTP ${item.status}, got ${result.status}. Response: ${JSON.stringify(result.body)}`,
    );

    if (item.status === 201) {
      assert.equal(api.db.users.length, initialTotal + 1, 'User count must increase by 1');
      const u = result.body.user || result.body;
      assert(u.id, 'Created user must have an id');
      assert.equal(u.name, item.json.name.trim());
      assert.equal(u.email, item.json.email.trim().toLowerCase());
      assert.equal(u.age, item.json.age);
      assert.equal(u.role, item.json.role || 'user');

      // Verify that user is retrievable via GET /api/users/:id
      const check = await api.request(`/users/${u.id}`);
      assert.equal(check.status, 200);
      assert.equal(check.body.email, u.email);
    } else {
      assert.equal(api.db.users.length, initialTotal, 'User count must not change on error');
      expectError(result, item.status, item.code, item.field);
    }
  });
}
