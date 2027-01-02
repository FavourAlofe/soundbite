import { vi } from 'vitest';
import type { ReleaseGroup } from './musicbrainz.ts';

// Shaped like real results, cut down to the fields we use. The made-up ones cover
// the awkward cases: two artists, a date that's only a year, and no date at all.
export const sampleReleaseGroups: ReleaseGroup[] = [
  {
    id: 'b1392450-e666-3926-a536-22c65f834433',
    title: 'OK Computer',
    'artist-credit': [{ name: 'Radiohead' }],
    'first-release-date': '1997-05-21',
  },
  {
    id: '00000000-0000-4000-8000-000000000002',
    title: 'Two Artists',
    'artist-credit': [
      { name: 'First Artist', joinphrase: ' & ' },
      { name: 'Second Artist' },
    ],
    'first-release-date': '2011',
  },
  {
    id: '00000000-0000-4000-8000-000000000003',
    title: 'No Date',
    'artist-credit': [{ name: 'Some Artist' }],
  },
];

type Reply = { status?: number; body?: unknown } | Error;

// Answers our MusicBrainz requests without using the network. Give it one reply
// per expected request. An Error means the connection failed.
export function fakeMusicBrainz(...replies: Reply[]) {
  const fetchSpy = vi.spyOn(globalThis, 'fetch');
  for (const reply of replies) {
    if (reply instanceof Error) {
      fetchSpy.mockRejectedValueOnce(reply);
    } else {
      const { status = 200, body = {} } = reply;
      fetchSpy.mockResolvedValueOnce(Response.json(body, { status }));
    }
  }
  return fetchSpy;
}
