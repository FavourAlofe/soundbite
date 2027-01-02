import eslint from '@eslint/js';
import { defineConfig, globalIgnores } from 'eslint/config';
import tseslint from 'typescript-eslint';

export default defineConfig(
  globalIgnores(['**/dist/', '**/coverage/']),
  eslint.configs.recommended,
  {
    // These rules read the types too, so they can spot things like a missing `await`.
    files: ['**/*.ts'],
    extends: [tseslint.configs.recommendedTypeChecked],
    languageOptions: {
      parserOptions: { projectService: true },
    },
  },
  {
    // Supertest can't know the shape of a reply, so tests may read any part of it.
    files: ['**/*.test.ts'],
    rules: { '@typescript-eslint/no-unsafe-member-access': 'off' },
  },
);
