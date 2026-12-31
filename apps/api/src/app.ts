import express from 'express';

export const app = express();

// Don't tell visitors which framework we use.
app.disable('x-powered-by');

app.get('/health', (req, res) => {
  res.status(200).json({ status: 'ok' });
});
