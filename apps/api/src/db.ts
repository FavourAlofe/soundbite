import pg from 'pg';

const connectionString = process.env.DATABASE_URL;

if (!connectionString) {
  throw new Error('DATABASE_URL is not set. Copy .env.example to .env.');
}

export const pool = new pg.Pool({
  connectionString,
  // Give up after 5 seconds, so a request can't hang when the database is down.
  connectionTimeoutMillis: 5000,
});

// If the database goes away, unused connections in the pool report an error.
// Without this listener, that error would crash the API.
pool.on('error', (error) => {
  console.error('Lost a database connection:', error.message);
});
