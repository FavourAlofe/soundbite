-- 002: reviews (PostgreSQL)
--
-- Your turn. Write CREATE TABLE reviews with these columns:
--
--   id, user_id, album_id, rating, body, created_at
--
-- Rules the database should enforce:
--   1. Every review belongs to a real user and a real album.
--   2. rating is the star value itself: 0.5 to 5, in half-star steps.
--   3. rating and body are each optional, but at least one must be there.
--   4. A user can review the same album only once.
--   5. Deleting a user deletes their reviews.
--   6. created_at fills itself in.
--
-- Look up: REFERENCES, ON DELETE, CHECK, UNIQUE, DEFAULT, and NUMERIC.
-- Think about: what happens to 4.5 if rating is an INTEGER?

CREATE TABLE reviews (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL,
  album_id UUID NOT NULL,
  rating DECIMAL(2,1) CHECK (rating BETWEEN 0.5 AND 10) CHECK ((rating / 0.5) % 1 = 0),
  body VARCHAR(5000) CHECK (LENGTH(TRIM(BOTH E' \t\n\r' FROM body)) > 0),
  created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,

  CONSTRAINT user_id_fk FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT album_id_fk FOREIGN KEY(album_id) REFERENCES albums(id),
  CONSTRAINT valid_review CHECK (NOT (rating IS NULL AND body IS NULL)),
  CONSTRAINT no_duplicate UNIQUE(user_id, album_id)
);
