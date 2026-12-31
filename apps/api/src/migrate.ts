import { readdir, readFile } from 'node:fs/promises';
import path from 'node:path';
import type { ClientBase } from 'pg';
import { pool } from './db.ts';

const migrationsFolder = path.join(
  import.meta.dirname,
  '../../../db/migrations',
);

// Applies the migrations this database hasn't had yet and returns their names.
export async function migrate(client: ClientBase, folder: string) {
  await client.query(`
    CREATE TABLE IF NOT EXISTS schema_migrations (
      name       TEXT PRIMARY KEY,
      applied_at TIMESTAMPTZ NOT NULL DEFAULT now()
    )
  `);

  const result = await client.query<{ name: string }>(
    'SELECT name FROM schema_migrations',
  );
  const applied = new Set(result.rows.map((row) => row.name));

  // Names start with 001, 002 and so on, so sorting gives the right order.
  const files = (await readdir(folder))
    .filter((file) => file.endsWith('.sql'))
    .sort();
  const pending = files.filter((file) => !applied.has(file));

  for (const file of pending) {
    const sql = await readFile(path.join(folder, file), 'utf8');

    // The file and its record are saved together, or not at all.
    await client.query('BEGIN');
    try {
      await client.query(sql);
      await client.query('INSERT INTO schema_migrations (name) VALUES ($1)', [
        file,
      ]);
      await client.query('COMMIT');
    } catch (error) {
      await client.query('ROLLBACK');
      throw new Error(`Migration ${file} failed`, { cause: error });
    }
  }

  return pending;
}

// Only when run as a command, not when a test imports this file.
if (import.meta.main) {
  const client = await pool.connect();
  try {
    const applied = await migrate(client, migrationsFolder);
    for (const file of applied) console.log(`Applied ${file}`);
    if (applied.length === 0) console.log('Nothing to apply');
  } finally {
    client.release();
    await pool.end();
  }
}
