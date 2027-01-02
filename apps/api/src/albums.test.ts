import request from 'supertest';
import { expect, test } from 'vitest';
import { app } from './app.ts';
import { fakeMusicBrainz, sampleReleaseGroups } from './fake-musicbrainz.ts';

test('Successful Search returns status ok', async () => {
  const reply = { body: { 'release-groups': sampleReleaseGroups } };
  fakeMusicBrainz(reply);

  const response = await request(app).get('/albums/search?q=radiohead');

  const mockAlbumId = 'b1392450-e666-3926-a536-22c65f834433';
  const mockAlbum = {
    id: 'b1392450-e666-3926-a536-22c65f834433',
    title: 'OK Computer',
    artist: 'Radiohead',
    releaseYear: 1997,
    coverUrl: `https://coverartarchive.org/release-group/${mockAlbumId}/front-500`,
  };

  expect(response.status).toBe(200);
  expect(response.body.albums[0]).toEqual(mockAlbum);
  expect(response.body.albums[1].artist).toEqual(
    'First Artist & Second Artist',
  );
  expect(response.body.albums[2].releaseYear).toBe(null);
});

test.each(['', '%20%20', 'a'.repeat(201)])(
  'Bad input when query is "%s"',
  async (value) => {
    const response = await request(app).get(`/albums/search?q=${value}`);

    expect(response.status).toBe(400);
    expect(response.body).toEqual({
      error: 'Enter a search of 1 to 200 characters.',
    });
  },
);

test('returns 503 when MusicBrainz is busy', async () => {
  const busy = { status: 503 };
  fakeMusicBrainz(busy, busy, busy, busy, busy, busy);

  const response = await request(app).get('/albums/search?q=radiohead');

  expect(response.status).toBe(503);
  expect(response.body).toEqual({
    error: 'Album search is busy. Please try again.',
  });
});
