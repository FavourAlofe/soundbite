import { defineConfig } from 'vitest/config';
import { testDatabaseUrl } from './src/test-database.ts';

export default defineConfig({
  test: {
    globalSetup: './src/test-database.ts',
    env: { DATABASE_URL: testDatabaseUrl },
  },
});
