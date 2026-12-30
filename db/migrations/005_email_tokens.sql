-- 005: email_tokens (PostgreSQL)
--
-- Your turn. Write one table:
--
--   email_tokens:  user_id, purpose, token_hash, expires_at, created_at
--
-- Rules the database should enforce:
--   1. Every token belongs to a real user. Deleting the user deletes their tokens.
--   2. purpose is 'verify_email' or 'reset_password', never anything else.
--   3. A user has at most one token per purpose, but can have one of each.
--   4. No two rows share a token_hash.
--   5. expires_at is always later than created_at.
--   6. created_at fills itself in. expires_at doesn't: the API sets it.
--   7. No column can be empty.
--
-- Think about: rules 3 and 4 both say "no duplicates", but a table has only one
-- primary key. Which rule will it cover, and what covers the other one?
--

CREATE TABLE email_tokens (
  user_id UUID,
  purpose VARCHAR(15) CHECK (purpose IN ('verify_email', 'reset_password')),
  token_hash TEXT NOT NULL UNIQUE,
  expires_at TIMESTAMPTZ NOT NULL, 
  created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
  
  CONSTRAINT email_tokens_pk PRIMARY KEY(user_id, purpose),
  CONSTRAINT user_id_fk FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT expires_at_after_created_at CHECK (expires_at > created_at)
);
