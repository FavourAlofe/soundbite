-- Checks the reviews table against the rules in 002_reviews.sql.
-- Run after 001 and 002. Prints PASS or FAIL, then undoes its test data.
\set QUIET on
\pset tuples_only on
\pset format unaligned
SET client_min_messages = warning;
BEGIN;

INSERT INTO users (id, username, email, password_hash) VALUES
  ('00000000-0000-0000-0000-000000000001', 'test_user', 'test@example.com', 'x');
INSERT INTO albums (id, title, artist) VALUES
  ('00000000-0000-0000-0000-0000000000a1', 'Test Album', 'Test Artist');

-- Runs one insert, compares the outcome with what we wanted, and undoes it.
-- wanted: 'ok', or the kind of rule that should reject it.
CREATE FUNCTION pg_temp.try(label TEXT, wanted TEXT, statement TEXT) RETURNS TEXT AS $$
DECLARE got TEXT; detail TEXT := '';
BEGIN
  BEGIN
    EXECUTE statement;
    RAISE EXCEPTION USING ERRCODE = 'ZZ001';   -- worked: undo it
  EXCEPTION
    WHEN SQLSTATE 'ZZ001'       THEN got := 'ok';
    WHEN check_violation        THEN got := 'check';
    WHEN unique_violation       THEN got := 'unique';
    WHEN foreign_key_violation  THEN got := 'reference';
    WHEN OTHERS                 THEN got := 'error'; detail := ': ' || SQLERRM;
  END;
  IF got = wanted THEN RETURN 'PASS  ' || label; END IF;
  RETURN 'FAIL  ' || label || ' (wanted ' || wanted || ', got ' || got || detail || ')';
END $$ LANGUAGE plpgsql;

CREATE FUNCTION pg_temp.review(rating TEXT, body TEXT, person TEXT DEFAULT '1', album TEXT DEFAULT 'a1')
RETURNS TEXT AS $$
  SELECT format(
    'INSERT INTO reviews (user_id, album_id, rating, body) VALUES (%L, %L, %s, %L);',
    '00000000-0000-0000-0000-' || lpad(person, 12, '0'),
    '00000000-0000-0000-0000-' || lpad(album, 12, '0'), rating, body)
$$ LANGUAGE sql;

SELECT pg_temp.try('rating and text',            'ok',        pg_temp.review('4', 'Great'));
SELECT pg_temp.try('rating without text',        'ok',        pg_temp.review('4', NULL));
SELECT pg_temp.try('text without rating',        'ok',        pg_temp.review('NULL', 'Great'));
SELECT pg_temp.try('neither is rejected',        'check',     pg_temp.review('NULL', NULL));
SELECT pg_temp.try('empty text is rejected',     'check',     pg_temp.review('NULL', ''));
SELECT pg_temp.try('only spaces is rejected',    'check',     pg_temp.review('NULL', '   '));
SELECT pg_temp.try('only a new line is rejected', 'check',    pg_temp.review('NULL', E'\n'));
SELECT pg_temp.try('blank text with a rating is rejected', 'check', pg_temp.review('4', ''));
SELECT pg_temp.try('lowest rating, 0.5',         'ok',        pg_temp.review('0.5', NULL));
SELECT pg_temp.try('highest rating, 5',          'ok',        pg_temp.review('5', NULL));
SELECT pg_temp.try('0 is rejected',              'check',     pg_temp.review('0', NULL));
SELECT pg_temp.try('5.5 is rejected',            'check',     pg_temp.review('5.5', NULL));
SELECT pg_temp.try('4.3 is rejected',            'check',     pg_temp.review('4.3', NULL));
SELECT pg_temp.try('second review is rejected',  'unique',    pg_temp.review('4', NULL) || pg_temp.review('3', NULL));
SELECT pg_temp.try('unknown user is rejected',   'reference', pg_temp.review('4', NULL, '9'));
SELECT pg_temp.try('unknown album is rejected',  'reference', pg_temp.review('4', NULL, '1', 'a9'));
SELECT pg_temp.try('4.5 is stored exactly',      'ok',        pg_temp.review('4.5', NULL) ||
  'DO $x$ BEGIN IF (SELECT rating FROM reviews LIMIT 1) <> 4.5 THEN RAISE EXCEPTION ''4.5 was changed when saved''; END IF; END $x$');
SELECT pg_temp.try('created_at fills itself in', 'ok',        pg_temp.review('4', NULL) ||
  'DO $x$ BEGIN IF (SELECT created_at FROM reviews LIMIT 1) IS NULL THEN RAISE EXCEPTION ''created_at is empty''; END IF; END $x$');
SELECT pg_temp.try('deleting the user deletes their reviews', 'ok', pg_temp.review('4', NULL) ||
  'DELETE FROM users WHERE username = ''test_user''; DO $x$ BEGIN IF EXISTS (SELECT 1 FROM reviews) THEN RAISE EXCEPTION ''review still there''; END IF; END $x$');

ROLLBACK;
