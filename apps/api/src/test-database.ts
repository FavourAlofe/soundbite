import pg from 'pg';

const server = 'postgres://postgres:dev@localhost:5432';

// Written here, not read from .env, so tests can never touch a real database.
export const testDatabaseUrl = `${server}/soundbite_test`;

// Vitest runs this once before all the tests, to start from an empty database.
export default async function setup() {
  const client = new pg.Client(`${server}/postgres`);
  try {
    await client.connect();
  } catch (error) {
    throw new Error('Tests need the database. Run: npm run db:start', {
      cause: error,
    });
  }
  await client.query('DROP DATABASE IF EXISTS soundbite_test WITH (FORCE)');
  await client.query('CREATE DATABASE soundbite_test');
  await client.end();
}
