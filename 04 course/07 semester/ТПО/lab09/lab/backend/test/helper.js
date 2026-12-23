import assert from 'node:assert/strict';
import { createApp } from '../src/app.js';

export async function setupTestServer(context) {
  const { app, db } = createApp();
  db.reset();

  const server = await new Promise((resolve, reject) => {
    const listener = app.listen(0, '127.0.0.1', () => resolve(listener));
    listener.once('error', reject);
  });

  const port = server.address().port;
  const baseUrl = `http://127.0.0.1:${port}/api`;

  if (context?.after) {
    context.after(async () => {
      await new Promise((resolve) => server.close(resolve));
    });
  }

  const close = async () => {
    await new Promise((resolve) => server.close(resolve));
  };

  const request = async (path, { method = 'GET', token, json, body, headers = {} } = {}) => {
    const reqHeaders = { ...headers };
    if (json !== undefined && !reqHeaders['Content-Type'] && !reqHeaders['content-type']) {
      reqHeaders['Content-Type'] = 'application/json';
    }
    if (token) {
      reqHeaders['Authorization'] = `Bearer ${token}`;
    }

    const response = await fetch(`${baseUrl}${path}`, {
      method,
      headers: reqHeaders,
      body: json !== undefined ? JSON.stringify(json) : body,
      signal: AbortSignal.timeout(5000),
    });

    const text = await response.text();
    let parsedBody = null;
    const isJson = response.headers.get('content-type')?.includes('application/json');
    if (isJson && text) {
      try {
        parsedBody = JSON.parse(text);
      } catch {
        parsedBody = text;
      }
    } else {
      parsedBody = text || null;
    }

    return { status: response.status, headers: response.headers, text, body: parsedBody };
  };

  const resetDb = () => db.reset();

  return { server, port, baseUrl, db, request, resetDb, close };
}

export function expectError(result, status, code, field) {
  assert.equal(
    result.status,
    status,
    `Expected HTTP ${status}, got ${result.status}: ${JSON.stringify(result.body)}`,
  );
  assert(result.body?.error, 'Response body must contain "error" object');
  if (code) {
    assert.equal(
      result.body.error.code,
      code,
      `Expected code ${code}, got ${result.body.error.code}`,
    );
  }
  assert(
    typeof result.body.error.message === 'string' && result.body.error.message.length > 0,
    'Error message must be non-empty string',
  );
  assert(Array.isArray(result.body.error.details), 'Error details must be an array');
  if (field) {
    const found = result.body.error.details.some((item) => item.field === field);
    assert(
      found,
      `Expected error detail for field "${field}", details: ${JSON.stringify(result.body.error.details)}`,
    );
  }
}
