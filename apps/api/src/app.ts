import express from 'express';
import { albumRoutes } from './albums.ts';
import { pool } from './db.ts';
import { handleError, notFound } from './errors.ts';

export const app = express();

// Don't tell visitors which framework we use.
app.disable('x-powered-by');

app.get('/health', (req, res) => {
  res.status(200).json({ status: 'ok' });
});

app.get('/health/db', async (req, res) => {
  try {
    await pool.query('SELECT 1');
    res.status(200).json({ status: 'ok' });
  } catch (error) {
    console.error(error);
    res.status(503).json({ status: 'error' });
  }
});

// Off unless turned on, so album routes stay off the live site until login
// exists (D55).
if (process.env.ALBUM_ROUTES === 'on') {
  app.use('/albums', albumRoutes);
}

// These come last, because Express tries everything in order.
app.use(notFound);
app.use(handleError);
