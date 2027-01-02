import { settings } from './musicbrainz.ts';

// Vitest runs this before each test file.

// No waiting between fake requests.
settings.gapMs = 0;

// Fail instead of reaching the real MusicBrainz when a test forgets the fake.
globalThis.fetch = () =>
  Promise.reject(new Error('Tests must not use the network'));
