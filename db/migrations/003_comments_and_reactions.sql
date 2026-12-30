-- 003: comments and review_reactions (PostgreSQL)
--
-- Your turn. Write two tables:
--
--   comments:          id, user_id, review_id, body, created_at
--   review_reactions:  user_id, review_id, created_at, and a column of your
--                      choice that says whether it is a like or a dislike
--
-- Rules the database should enforce:
--   1. Every comment and reaction belongs to a real user and a real review.
--   2. A comment always has text: at most 1,000 characters, and not blank.
--   3. A user can comment on the same review many times.
--   4. A user has at most one reaction per review.
--   5. A reaction is always a like or a dislike, never anything else.
--   6. Deleting a user or a review deletes its comments and reactions.
--   7. created_at fills itself in.
--
-- Look up: composite primary key.
-- Think about: what does a CHECK do when the value is NULL?
--
--


CREATE TABLE comments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL,
  review_id UUID NOT NULL,
  body VARCHAR(1000) NOT NULL CHECK (LENGTH(TRIM(BOTH E' \t\n\r' FROM body)) > 0),
  created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
  
  CONSTRAINT user_id_fk FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT review_id_fk FOREIGN KEY(review_id) REFERENCES reviews(id) ON DELETE CASCADE
);

CREATE TABLE review_reactions (
  user_id UUID,
  review_id UUID,
  created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
  reaction BOOLEAN NOT NULL, /* True for a like, False for dislike */ 
  
  CONSTRAINT composite_pk PRIMARY KEY(user_id, review_id),
  CONSTRAINT user_id_fk FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT review_id_fk FOREIGN KEY(review_id) REFERENCES reviews(id) ON DELETE CASCADE 
);
