-- Checks follows and top_albums against the rules in 004_follows_and_top_albums.sql.
-- Run by check.sh. Prints PASS or FAIL, then undoes its test data.
BEGIN;

INSERT INTO users (id, username, email, password_hash) VALUES
  ('00000000-0000-0000-0000-000000000001', 'ada', 'ada@example.com', 'x'),
  ('00000000-0000-0000-0000-000000000002', 'ben', 'ben@example.com', 'x'),
  ('00000000-0000-0000-0000-000000000003', 'cat', 'cat@example.com', 'x');
INSERT INTO albums (id, title, artist) VALUES
  ('00000000-0000-0000-0000-0000000000a1', 'Album One', 'Test Artist'),
  ('00000000-0000-0000-0000-0000000000a2', 'Album Two', 'Test Artist'),
  ('00000000-0000-0000-0000-0000000000a3', 'Album Three', 'Test Artist'),
  ('00000000-0000-0000-0000-0000000000a4', 'Album Four', 'Test Artist');

CREATE FUNCTION pg_temp.follow(follower TEXT, followed TEXT) RETURNS TEXT AS $$
  SELECT format('INSERT INTO follows (follower_id, followed_id) VALUES (%L, %L);',
    pg_temp.full_id(follower), pg_temp.full_id(followed))
$$ LANGUAGE sql;

CREATE FUNCTION pg_temp.top(place TEXT, album TEXT DEFAULT 'a1', person TEXT DEFAULT '1')
RETURNS TEXT AS $$
  SELECT format('INSERT INTO top_albums (user_id, album_id, position) VALUES (%L, %L, %s);',
    pg_temp.full_id(person), pg_temp.full_id(album), place)
$$ LANGUAGE sql;

SELECT pg_temp.try('follow is saved',                   'ok',        pg_temp.follow('1', '2'));
SELECT pg_temp.try('two users can follow each other',   'ok',        pg_temp.follow('1', '2') || pg_temp.follow('2', '1'));
SELECT pg_temp.try('a user can follow several people',  'ok',        pg_temp.follow('1', '2') || pg_temp.follow('1', '3'));
SELECT pg_temp.try('a user can have several followers', 'ok',        pg_temp.follow('1', '3') || pg_temp.follow('2', '3'));
SELECT pg_temp.try('following twice is rejected',       'unique',    pg_temp.follow('1', '2') || pg_temp.follow('1', '2'));
SELECT pg_temp.try('following yourself is rejected',    'check',     pg_temp.follow('1', '1'));
SELECT pg_temp.try('follow by unknown user is rejected', 'reference', pg_temp.follow('9', '1'));
SELECT pg_temp.try('follow of unknown user is rejected', 'reference', pg_temp.follow('1', '9'));
SELECT pg_temp.try('follow with no follower is rejected', 'missing follower_id', pg_temp.follow(NULL, '1'));
SELECT pg_temp.try('follow of nobody is rejected',      'missing followed_id', pg_temp.follow('1', NULL));
SELECT pg_temp.try('follow created_at fills itself in', 'ok', pg_temp.follow('1', '2') ||
  pg_temp.fail_if('EXISTS (SELECT 1 FROM follows WHERE created_at IS NULL)', 'created_at is empty'));
SELECT pg_temp.try('follow created_at cannot be empty', 'missing created_at', pg_temp.follow('1', '2') ||
  'UPDATE follows SET created_at = NULL');
SELECT pg_temp.try('deleting the follower deletes the follow', 'ok', pg_temp.follow('1', '2') ||
  'DELETE FROM users WHERE username = ''ada'';' ||
  pg_temp.fail_if('EXISTS (SELECT 1 FROM follows)', 'follow still there'));
SELECT pg_temp.try('deleting the followed user deletes the follow', 'ok', pg_temp.follow('1', '2') ||
  'DELETE FROM users WHERE username = ''ben'';' ||
  pg_temp.fail_if('EXISTS (SELECT 1 FROM follows)', 'follow still there'));

SELECT pg_temp.try('full top 4 is saved',               'ok',        pg_temp.top('1', 'a1') ||
  pg_temp.top('2', 'a2') || pg_temp.top('3', 'a3') || pg_temp.top('4', 'a4'));
SELECT pg_temp.try('gaps are allowed',                  'ok',        pg_temp.top('1', 'a1') || pg_temp.top('3', 'a2'));
SELECT pg_temp.try('position 0 is rejected',            'check',     pg_temp.top('0'));
SELECT pg_temp.try('position 5 is rejected',            'check',     pg_temp.top('5'));
SELECT pg_temp.try('two albums in one position is rejected', 'unique', pg_temp.top('1', 'a1') || pg_temp.top('1', 'a2'));
SELECT pg_temp.try('one album in two positions is rejected', 'unique', pg_temp.top('1', 'a1') || pg_temp.top('2', 'a1'));
SELECT pg_temp.try('two users can pick the same album and position', 'ok',
  pg_temp.top('1', 'a1', '1') || pg_temp.top('1', 'a1', '2'));
SELECT pg_temp.try('top album of unknown user is rejected', 'reference', pg_temp.top('1', 'a1', '9'));
SELECT pg_temp.try('unknown top album is rejected',     'reference', pg_temp.top('1', 'a9'));
SELECT pg_temp.try('top album with no user is rejected', 'missing user_id', pg_temp.top('1', 'a1', NULL));
SELECT pg_temp.try('top 4 entry with no album is rejected', 'missing album_id', pg_temp.top('1', NULL));
SELECT pg_temp.try('top album with no position is rejected', 'missing position', pg_temp.top('NULL'));
SELECT pg_temp.try('deleting the user deletes their top 4', 'ok', pg_temp.top('1') ||
  'DELETE FROM users WHERE username = ''ada'';' ||
  pg_temp.fail_if('EXISTS (SELECT 1 FROM top_albums)', 'top album still there'));
SELECT pg_temp.try('deleting an album in a top 4 is rejected', 'reference', pg_temp.top('1') ||
  'DELETE FROM albums');

ROLLBACK;
