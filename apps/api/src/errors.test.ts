import express from 'express';
import request from 'supertest';
import { expect, test, vi } from 'vitest';
import { app } from './app.ts';
import { handleError, HttpError } from './errors.ts';

// A tiny app whose only route throws the error we give it.
function appThatThrows(error: Error) {
  const testApp = express();
  testApp.get('/', () => {
    throw error;
  });
  testApp.use(handleError);
  return testApp;
}

test('an unknown address returns 404 as JSON', async () => {
  const response = await request(app).get('/nope');

  expect(response.status).toBe(404);
  expect(response.body).toEqual({ error: 'Not found' });
});

test('an HttpError sends its own status and message', async () => {
  const testApp = appThatThrows(new HttpError(400, 'Too short'));

  const response = await request(testApp).get('/');

  expect(response.status).toBe(400);
  expect(response.body).toEqual({ error: 'Too short' });
});

test('an unexpected error is logged, and its details stay private', async () => {
  const log = vi.spyOn(console, 'error').mockImplementation(() => {});
  const bug = new Error('secret details');

  const response = await request(appThatThrows(bug)).get('/');

  expect(response.status).toBe(500);
  expect(response.body).toEqual({ error: 'Something went wrong' });
  expect(log).toHaveBeenCalledWith(bug);
});

test('a badly encoded address returns 400 as JSON', async () => {
  const testApp = express();
  testApp.get('/:id', (req, res) => {
    res.json({});
  });
  testApp.use(handleError);

  const response = await request(testApp).get('/%E0');

  expect(response.status).toBe(400);
  expect(response.body).toEqual({ error: 'Bad request' });
});
