import request from 'supertest';
import { expect, test, vi } from 'vitest';
import { app } from './app.ts';
import { pool } from './db.ts';

test('GET /health/db returns status ok', async () => {
  const response = await request(app).get('/health/db');

  expect(response.status).toBe(200);
  expect(response.body).toEqual({ status: 'ok' });
});

test('GET /health/db returns 503 when the database is down', async () => {
  vi.spyOn(pool, 'query').mockRejectedValueOnce(new Error('offline'));

  const response = await request(app).get('/health/db');

  expect(response.status).toBe(503);
  expect(response.body).toEqual({ status: 'error' });
});
