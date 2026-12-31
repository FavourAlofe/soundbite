import { mkdtemp, rm, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import path from 'node:path';
import type { PoolClient } from 'pg';
import { afterAll, afterEach, beforeEach, expect, test } from 'vitest';
import { pool } from './db.ts';
import { migrate } from './migrate.ts';

let client: PoolClient;
let folder: string;

// Each test gets its own folder of migrations and an empty schema to run them in.
beforeEach(async () => {
  folder = await mkdtemp(path.join(tmpdir(), 'migrations-'));
  client = await pool.connect();
  await client.query('CREATE SCHEMA migrate_test');
  await client.query('SET search_path TO migrate_test');
});

afterEach(async () => {
  await client.query('DROP SCHEMA migrate_test CASCADE');
  // true closes the connection, so its search_path isn't reused.
  client.release(true);
  await rm(folder, { recursive: true });
});

afterAll(() => pool.end());

function addMigration(name: string, sql: string) {
  return writeFile(path.join(folder, name), sql);
}

test('applies migrations in order', async () => {
  // 002 only works if 001 has already run.
  await addMigration('002_b.sql', 'ALTER TABLE songs ADD COLUMN title TEXT');
  await addMigration('001_a.sql', 'CREATE TABLE songs (id INTEGER)');

  expect(await migrate(client, folder)).toEqual(['001_a.sql', '002_b.sql']);
});

test('applies only new migrations on the next run', async () => {
  await addMigration('001_a.sql', 'CREATE TABLE songs (id INTEGER)');
  await migrate(client, folder);
  expect(await migrate(client, folder)).toEqual([]);

  await addMigration('002_b.sql', 'ALTER TABLE songs ADD COLUMN title TEXT');
  expect(await migrate(client, folder)).toEqual(['002_b.sql']);
});

test('undoes a migration that fails partway and keeps earlier ones', async () => {
  await addMigration('001_a.sql', 'CREATE TABLE songs (id INTEGER)');
  await addMigration(
    '002_b.sql',
    'CREATE TABLE artists (id INTEGER); SELECT * FROM missing_table;',
  );

  await expect(migrate(client, folder)).rejects.toThrow(
    'Migration 002_b.sql failed',
  );

  const tables = await client.query<{ name: string }>(
    `SELECT table_name AS name FROM information_schema.tables
     WHERE table_schema = 'migrate_test' ORDER BY table_name`,
  );
  expect(tables.rows.map((row) => row.name)).toEqual([
    'schema_migrations',
    'songs',
  ]);

  const applied = await client.query('SELECT name FROM schema_migrations');
  expect(applied.rows).toEqual([{ name: '001_a.sql' }]);
});
