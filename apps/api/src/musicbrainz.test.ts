import { afterEach, expect, test, vi } from 'vitest';
import { fakeMusicBrainz, sampleReleaseGroups } from './fake-musicbrainz.ts';
import { searchReleaseGroups, settings } from './musicbrainz.ts';

const found = { body: { 'release-groups': sampleReleaseGroups } };
const busy = { status: 503, body: { error: 'currently busy' } };

const originalSettings = { ...settings };
afterEach(() => {
  Object.assign(settings, originalSettings);
});

test('asks for 20 albums and EPs, and says who we are', async () => {
  const fetchSpy = fakeMusicBrainz(found);

  const results = await searchReleaseGroups('ok computer');

  expect(results).toEqual(sampleReleaseGroups);
  const [address, options] = fetchSpy.mock.calls[0]!;
  const url = new URL(address as string);
  expect(url.origin + url.pathname).toBe(
    'https://musicbrainz.org/ws/2/release-group',
  );
  expect(Object.fromEntries(url.searchParams)).toEqual({
    query: '(ok computer) AND (primarytype:album OR primarytype:ep)',
    limit: '20',
    fmt: 'json',
  });
  expect(new Headers(options?.headers).get('User-Agent')).toContain(
    'https://github.com/FavourAlofe/soundbite',
  );
});

test.each([
  ['AC/DC', 'ac\\/dc'],
  ['x) OR (y', 'x\\) or \\(y'],
  ['"what?" \\ [1:2]', '\\"what\\?\\" \\\\ \\[1\\:2\\]'],
])('treats %s as plain words', async (words, escaped) => {
  const fetchSpy = fakeMusicBrainz(found);

  await searchReleaseGroups(words);

  const url = new URL(fetchSpy.mock.calls[0]![0] as string);
  expect(url.searchParams.get('query')).toBe(
    `(${escaped}) AND (primarytype:album OR primarytype:ep)`,
  );
});

test('tries again when MusicBrainz is busy or unreachable', async () => {
  const fetchSpy = fakeMusicBrainz(busy, new Error('offline'), found);

  await expect(searchReleaseGroups('ok')).resolves.toEqual(sampleReleaseGroups);
  expect(fetchSpy).toHaveBeenCalledTimes(3);
});

test('gives up with a 503 after five retries', async () => {
  vi.spyOn(console, 'error').mockImplementation(() => {});
  const fetchSpy = fakeMusicBrainz(busy, busy, busy, busy, busy, busy);

  await expect(searchReleaseGroups('ok')).rejects.toMatchObject({
    status: 503,
    message: 'Album search is busy. Please try again.',
  });
  expect(fetchSpy).toHaveBeenCalledTimes(6);
});

test("doesn't retry when our request was wrong", async () => {
  const fetchSpy = fakeMusicBrainz({ status: 400 });

  await expect(searchReleaseGroups('ok')).rejects.toThrow('replied 400');
  expect(fetchSpy).toHaveBeenCalledTimes(1);
});

test('gives up on a request that takes too long', async () => {
  vi.spyOn(console, 'error').mockImplementation(() => {});
  settings.timeoutMs = 20;
  settings.retries = 0;
  // Never replies. Like the real fetch, it stops when the time limit is up.
  vi.spyOn(globalThis, 'fetch').mockImplementation(
    (address, options) =>
      new Promise((resolve, reject) => {
        const signal = options!.signal!;
        signal.addEventListener('abort', () => reject(signal.reason as Error));
      }),
  );

  await expect(searchReleaseGroups('ok')).rejects.toMatchObject({
    status: 503,
  });
});

test('spaces out requests that arrive together', async () => {
  settings.gapMs = 50;
  const startedAt: number[] = [];
  vi.spyOn(globalThis, 'fetch').mockImplementation(() => {
    startedAt.push(Date.now());
    return Promise.resolve(Response.json(found.body));
  });

  const begin = Date.now();
  await Promise.all([
    searchReleaseGroups('one'),
    searchReleaseGroups('two'),
    searchReleaseGroups('three'),
  ]);

  // A timer can run late but not early (give or take 1 ms), so check that no
  // request started before its turn.
  expect(startedAt).toHaveLength(3);
  expect(startedAt[1]! - begin).toBeGreaterThanOrEqual(48);
  expect(startedAt[2]! - begin).toBeGreaterThanOrEqual(98);
});
