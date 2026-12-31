import request from 'supertest';
import { expect, test } from 'vitest';
import { app } from './app.ts';

test('GET /health should return yes', async () => {
  const response = await request(app).get('/health');

  expect(response.status).toBe(200);
  expect(response.body).toEqual({
    status: 'ok',
  });
});
