-- 004: follows and top_albums (PostgreSQL)
--
-- Your turn. Write two tables:
--
--   follows:     follower_id, followed_id, created_at
--   top_albums:  user_id, album_id, position
--
-- Rules the database should enforce:
--   1. Both people in a follow are real users.
--   2. A user can't follow the same person twice, or follow themselves.
--   3. A follow is one-way: A can follow B, and B can also follow A.
--   4. A top 4 entry belongs to a real user and a real album.
--   5. position is 1, 2, 3 or 4. Gaps are fine.
--   6. A user has at most one album in each position.
--   7. A user can't put the same album in two positions.
--   8. Deleting a user deletes their top 4 and their follows, in both directions.
--   9. An album in someone's top 4 can't be deleted.
--  10. follows.created_at fills itself in. No column can be empty.
--
-- Think about: a table has only one primary key. Which rule in top_albums
-- does it cover, and what covers the other one?
--
CREATE TABLE follows (
  follower_id UUID,
  followed_id UUID,
  created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,

  CONSTRAINT follows_composite_pk PRIMARY KEY(follower_id, followed_id),
  CONSTRAINT follower_id_fk FOREIGN KEY(follower_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT followed_id_fk FOREIGN KEY(followed_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT no_self_follow CHECK (follower_id != followed_id)
);

CREATE TABLE top_albums (
  user_id UUID,
  album_id UUID,
  position int CHECK (position BETWEEN 1 AND 4) NOT NULL,

  CONSTRAINT albums_composite_pk PRIMARY KEY(user_id, album_id),
  CONSTRAINT user_id_fk FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT album_id_fk FOREIGN KEY(album_id) REFERENCES albums(id),
  CONSTRAINT album_pick_unique UNIQUE(user_id, position)
);
