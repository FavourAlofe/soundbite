import request from 'supertest';
import { expect, test, vi } from 'vitest';

// app.ts reads the setting when it loads, so load a fresh copy for each value.
test.each([undefined, '', 'off', 'true'])(
  'album routes are missing when ALBUM_ROUTES is %j',
  async (value) => {
    vi.stubEnv('ALBUM_ROUTES', value);
    vi.resetModules();
    const { app } = await import('./app.ts');

    const response = await request(app).get('/albums/search');

    expect(response.status).toBe(404);
    expect(response.body).toEqual({ error: 'Not found' });
  },
);
