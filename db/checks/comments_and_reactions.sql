-- Checks comments and review_reactions against the rules in 003_comments_and_reactions.sql.
-- Run by check.sh. Prints PASS or FAIL, then undoes its test data.
BEGIN;

-- User 1 wrote the review. User 2 comments and reacts.
INSERT INTO users (id, username, email, password_hash) VALUES
  ('00000000-0000-0000-0000-000000000001', 'author', 'author@example.com', 'x'),
  ('00000000-0000-0000-0000-000000000002', 'reader', 'reader@example.com', 'x');
INSERT INTO albums (id, title, artist) VALUES
  ('00000000-0000-0000-0000-0000000000a1', 'Test Album', 'Test Artist');
INSERT INTO reviews (id, user_id, album_id, rating) VALUES
  ('00000000-0000-0000-0000-0000000000b1', '00000000-0000-0000-0000-000000000001',
   '00000000-0000-0000-0000-0000000000a1', 4);

-- Turns a short ID like '2' or 'b1' into a full UUID. NULL stays NULL.
CREATE FUNCTION pg_temp.full_id(short TEXT) RETURNS TEXT AS $$
  SELECT '00000000-0000-0000-0000-' || lpad(short, 12, '0')
$$ LANGUAGE sql;

CREATE FUNCTION pg_temp.comment(body TEXT, person TEXT DEFAULT '2', review TEXT DEFAULT 'b1')
RETURNS TEXT AS $$
  SELECT format('INSERT INTO comments (user_id, review_id, body) VALUES (%L, %L, %L);',
    pg_temp.full_id(person), pg_temp.full_id(review), body)
$$ LANGUAGE sql;

CREATE FUNCTION pg_temp.react(reaction TEXT, person TEXT DEFAULT '2', review TEXT DEFAULT 'b1')
RETURNS TEXT AS $$
  SELECT format('INSERT INTO review_reactions (user_id, review_id, reaction) VALUES (%L, %L, %s);',
    pg_temp.full_id(person), pg_temp.full_id(review), reaction)
$$ LANGUAGE sql;

-- Raises an error, with the given message, if the condition is true.
CREATE FUNCTION pg_temp.fail_if(condition TEXT, message TEXT) RETURNS TEXT AS $$
  SELECT format('DO $x$ BEGIN IF %s THEN RAISE EXCEPTION %L; END IF; END $x$;', condition, message)
$$ LANGUAGE sql;

SELECT pg_temp.try('comment is saved',                 'ok',        pg_temp.comment('Agreed'));
SELECT pg_temp.try('same user can comment twice',      'ok',        pg_temp.comment('One') || pg_temp.comment('Two'));
SELECT pg_temp.try('1,000 characters is allowed',      'ok',        pg_temp.comment(repeat('a', 1000)));
SELECT pg_temp.try('1,001 characters is rejected',     'too long',  pg_temp.comment(repeat('a', 1001)));
SELECT pg_temp.try('empty comment is rejected',        'check',     pg_temp.comment(''));
SELECT pg_temp.try('whitespace comment is rejected',   'check',     pg_temp.comment(E' \n\t'));
SELECT pg_temp.try('comment with no text is rejected', 'missing body',      pg_temp.comment(NULL));
SELECT pg_temp.try('comment with no user is rejected', 'missing user_id',   pg_temp.comment('Hi', NULL));
SELECT pg_temp.try('comment with no review is rejected', 'missing review_id', pg_temp.comment('Hi', '2', NULL));
SELECT pg_temp.try('comment by unknown user is rejected', 'reference', pg_temp.comment('Hi', '9'));
SELECT pg_temp.try('comment on unknown review is rejected', 'reference', pg_temp.comment('Hi', '2', 'b9'));
SELECT pg_temp.try('comment created_at fills itself in', 'ok', pg_temp.comment('Hi') ||
  pg_temp.fail_if('EXISTS (SELECT 1 FROM comments WHERE created_at IS NULL)', 'created_at is empty'));
SELECT pg_temp.try('comment created_at cannot be empty', 'missing created_at', pg_temp.comment('Hi') ||
  'UPDATE comments SET created_at = NULL');
SELECT pg_temp.try('deleting the commenter deletes the comment', 'ok', pg_temp.comment('Hi') ||
  'DELETE FROM users WHERE username = ''reader'';' ||
  pg_temp.fail_if('EXISTS (SELECT 1 FROM comments)', 'comment still there'));
SELECT pg_temp.try('deleting the review deletes the comment', 'ok', pg_temp.comment('Hi') ||
  'DELETE FROM reviews;' || pg_temp.fail_if('EXISTS (SELECT 1 FROM comments)', 'comment still there'));

SELECT pg_temp.try('like is saved',                    'ok',        pg_temp.react('TRUE'));
SELECT pg_temp.try('dislike is saved',                 'ok',        pg_temp.react('FALSE'));
SELECT pg_temp.try('second reaction is rejected',      'unique',    pg_temp.react('TRUE') || pg_temp.react('FALSE'));
SELECT pg_temp.try('two users can react to one review', 'ok',       pg_temp.react('TRUE', '1') || pg_temp.react('TRUE', '2'));
SELECT pg_temp.try('neither like nor dislike is rejected', 'missing reaction', pg_temp.react('NULL'));
SELECT pg_temp.try('reaction with no user is rejected', 'missing user_id', pg_temp.react('TRUE', NULL));
SELECT pg_temp.try('reaction with no review is rejected', 'missing review_id', pg_temp.react('TRUE', '2', NULL));
SELECT pg_temp.try('reaction by unknown user is rejected', 'reference', pg_temp.react('TRUE', '9'));
SELECT pg_temp.try('reaction to unknown review is rejected', 'reference', pg_temp.react('TRUE', '2', 'b9'));
SELECT pg_temp.try('reaction created_at fills itself in', 'ok', pg_temp.react('TRUE') ||
  pg_temp.fail_if('EXISTS (SELECT 1 FROM review_reactions WHERE created_at IS NULL)', 'created_at is empty'));
SELECT pg_temp.try('reaction created_at cannot be empty', 'missing created_at', pg_temp.react('TRUE') ||
  'UPDATE review_reactions SET created_at = NULL');
SELECT pg_temp.try('deleting the user deletes their reaction', 'ok', pg_temp.react('TRUE') ||
  'DELETE FROM users WHERE username = ''reader'';' ||
  pg_temp.fail_if('EXISTS (SELECT 1 FROM review_reactions)', 'reaction still there'));
SELECT pg_temp.try('deleting the review deletes the reaction', 'ok', pg_temp.react('TRUE') ||
  'DELETE FROM reviews;' || pg_temp.fail_if('EXISTS (SELECT 1 FROM review_reactions)', 'reaction still there'));

ROLLBACK;
