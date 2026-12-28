-- 001: users and albums (PostgreSQL)

CREATE TABLE users (
  id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  -- Letters, numbers and underscores only. With no "@" allowed,
  -- a username can never be mistaken for an email at login.
  username          TEXT NOT NULL CHECK (username ~ '^[A-Za-z0-9_]{3,30}$'),
  email             TEXT NOT NULL,
  password_hash     TEXT NOT NULL,        -- never the password itself
  email_verified_at TIMESTAMPTZ,          -- NULL means not verified yet
  created_at        TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Unique ignoring case, so "Favour" and "favour" can't both sign up.
CREATE UNIQUE INDEX users_username_unique ON users (LOWER(username));
CREATE UNIQUE INDEX users_email_unique    ON users (LOWER(email));

CREATE TABLE albums (
  id           UUID PRIMARY KEY,          -- MusicBrainz release group ID
  title        TEXT NOT NULL,
  artist       TEXT NOT NULL,
  release_year INTEGER,                   -- can be unknown
  cover_url    TEXT,                      -- can be missing
  created_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);
