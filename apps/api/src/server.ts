import { app } from './app.ts';

// Hosts like Render choose the port for us through PORT.
const port = Number(process.env.PORT ?? 3000);

app.listen(port, (error) => {
  if (error) throw error;
  console.log(`API listening on http://localhost:${port}`);
});
