import express from 'express';
import { pool } from './db.ts';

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
