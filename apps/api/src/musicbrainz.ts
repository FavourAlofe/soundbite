import { setTimeout as sleep } from 'node:timers/promises';
import { HttpError } from './errors.ts';

// All our MusicBrainz code lives here, so the source can be replaced later.

const baseUrl = 'https://musicbrainz.org/ws/2';
const userAgent = 'SoundBite/0.1.0 (https://github.com/FavourAlofe/soundbite)';

export const settings = {
  // MusicBrainz allows about 1 request per second, so leave a little extra.
  gapMs: 1100,
  timeoutMs: 5000,
  // Often busy for a few seconds at a time, so keep trying for a while (D56).
  retries: 5,
};

// The parts of a MusicBrainz result that we use. They send many more.
export type ReleaseGroup = {
  id: string;
  title: string;
  'artist-credit': { name: string; joinphrase?: string }[];
  // '1997-05-21', '1997-05' or '1997'. Missing or empty when unknown.
  'first-release-date'?: string;
};

// Finds up to 20 albums and EPs, best match first.
export async function searchReleaseGroups(
  words: string,
): Promise<ReleaseGroup[]> {
  const params = new URLSearchParams({
    query: `(${escapeQuery(words)}) AND (primarytype:album OR primarytype:ep)`,
    limit: '20',
    fmt: 'json',
  });
  const body = await getJson(`/release-group?${params}`);
  return (body as { 'release-groups': ReleaseGroup[] })['release-groups'];
}

// MusicBrainz searches have their own syntax. Treat what people type as plain
// words: put \ before special characters, and lowercase AND, OR and NOT.
function escapeQuery(words: string): string {
  return words.toLowerCase().replace(/[+\-&|!(){}[\]^"~*?:\\/]/g, '\\$&');
}

async function getJson(path: string): Promise<unknown> {
  let lastError: unknown;

  for (let attempt = 0; attempt <= settings.retries; attempt++) {
    await waitForTurn();

    let response: Response;
    let text: string;
    try {
      response = await fetch(baseUrl + path, {
        headers: { 'User-Agent': userAgent },
        signal: AbortSignal.timeout(settings.timeoutMs),
      });
      text = await response.text();
    } catch (error) {
      // We couldn't connect, or it took too long. Try again.
      lastError = error;
      continue;
    }

    if (response.ok) return JSON.parse(text);

    lastError = new Error(`MusicBrainz replied ${response.status}: ${text}`);
    // Below 500 means our request was wrong, so sending it again won't help.
    if (response.status < 500) throw lastError;
  }

  console.error(lastError);
  throw new HttpError(503, 'Album search is busy. Please try again.', {
    cause: lastError,
  });
}

let nextTurn = 0;

// Every request books the next free slot, so requests start gapMs apart even
// when several people search at once.
async function waitForTurn(): Promise<void> {
  const now = Date.now();
  const turn = Math.max(now, nextTurn);
  nextTurn = turn + settings.gapMs;
  await sleep(turn - now);
}
