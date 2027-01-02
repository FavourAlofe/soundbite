import express from 'express';
import { searchReleaseGroups, type ReleaseGroup } from './musicbrainz.ts';
import { HttpError } from './errors.ts';

export const albumRoutes = express.Router();

function toAlbum(group: ReleaseGroup) {
  let artistNames: string = '';
  for (const credit of group['artist-credit']) {
    artistNames += credit.name + (credit.joinphrase ?? '');
  }

  let year;
  if (group['first-release-date']) {
    year = Number(group['first-release-date'].slice(0, 4));
  } else {
    year = null;
  }

  return {
    id: group.id,
    title: group.title,
    artist: artistNames,
    releaseYear: year,
    coverUrl: `https://coverartarchive.org/release-group/${group.id}/front-500`,
  };
}

albumRoutes.get('/search', async (req, res) => {
  const q = req.query.q;

  if (typeof q !== 'string' || !q.trim() || q.length > 200) {
    throw new HttpError(400, 'Enter a search of 1 to 200 characters.');
  }

  const groups = await searchReleaseGroups(q);
  res.json({ albums: groups.map((releaseGroup) => toAlbum(releaseGroup)) });
});
