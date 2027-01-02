import { defineConfig } from 'vitest/config';
import { testDatabaseUrl } from './src/test-database.ts';

export default defineConfig({
  test: {
    globalSetup: './src/test-database.ts',
    setupFiles: './src/test-setup.ts',
    env: { DATABASE_URL: testDatabaseUrl, ALBUM_ROUTES: 'on' },
    // Undo every fake after each test, so tests can't affect each other.
    restoreMocks: true,
    unstubEnvs: true,
  },
});
