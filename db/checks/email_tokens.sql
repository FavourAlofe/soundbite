-- Checks email_tokens against the rules in 005_email_tokens.sql.
-- Run by check.sh. Prints PASS or FAIL, then undoes its test data.
BEGIN;

INSERT INTO users (id, username, email, password_hash) VALUES
  ('00000000-0000-0000-0000-000000000001', 'ada', 'ada@example.com', 'x'),
  ('00000000-0000-0000-0000-000000000002', 'ben', 'ben@example.com', 'x');

-- lasts is how long after now the token expires. A negative value is in the past.
CREATE FUNCTION pg_temp.token(hash TEXT, purpose TEXT DEFAULT 'verify_email',
  person TEXT DEFAULT '1', lasts TEXT DEFAULT '1 hour')
RETURNS TEXT AS $$
  SELECT format('INSERT INTO email_tokens (user_id, purpose, token_hash, expires_at)
    VALUES (%L, %L, %L, now() + %L::interval);',
    pg_temp.full_id(person), purpose, hash, lasts)
$$ LANGUAGE sql;

SELECT pg_temp.try('verification token is saved',      'ok',        pg_temp.token('h1', 'verify_email'));
SELECT pg_temp.try('reset token is saved',             'ok',        pg_temp.token('h1', 'reset_password'));
SELECT pg_temp.try('unknown purpose is rejected',      'check',     pg_temp.token('h1', 'login'));
SELECT pg_temp.try('a user can have one token of each kind', 'ok',
  pg_temp.token('h1', 'verify_email') || pg_temp.token('h2', 'reset_password'));
SELECT pg_temp.try('second token of the same kind is rejected', 'unique',
  pg_temp.token('h1') || pg_temp.token('h2'));
SELECT pg_temp.try('two users can have the same kind of token', 'ok',
  pg_temp.token('h1', 'verify_email', '1') || pg_temp.token('h2', 'verify_email', '2'));
SELECT pg_temp.try('two users sharing a hash is rejected', 'unique',
  pg_temp.token('h1', 'verify_email', '1') || pg_temp.token('h1', 'verify_email', '2'));
SELECT pg_temp.try('one hash for two purposes is rejected', 'unique',
  pg_temp.token('h1', 'verify_email') || pg_temp.token('h1', 'reset_password'));
SELECT pg_temp.try('expiry before creation is rejected', 'check',
  pg_temp.token('h1', 'verify_email', '1', '-1 hour'));
SELECT pg_temp.try('expiry equal to creation is rejected', 'check',
  pg_temp.token('h1', 'verify_email', '1', '0 hours'));
SELECT pg_temp.try('token for unknown user is rejected', 'reference', pg_temp.token('h1', 'verify_email', '9'));
SELECT pg_temp.try('token with no user is rejected',   'missing user_id',    pg_temp.token('h1', 'verify_email', NULL));
SELECT pg_temp.try('token with no purpose is rejected', 'missing purpose',   pg_temp.token('h1', NULL));
SELECT pg_temp.try('token with no hash is rejected',   'missing token_hash', pg_temp.token(NULL));
SELECT pg_temp.try('token with no expiry is rejected', 'missing expires_at', pg_temp.token('h1', 'verify_email', '1', NULL));
SELECT pg_temp.try('token created_at fills itself in', 'ok', pg_temp.token('h1') ||
  pg_temp.fail_if('EXISTS (SELECT 1 FROM email_tokens WHERE created_at IS NULL)', 'created_at is empty'));
SELECT pg_temp.try('token created_at cannot be empty', 'missing created_at', pg_temp.token('h1') ||
  'UPDATE email_tokens SET created_at = NULL');
SELECT pg_temp.try('deleting the user deletes their tokens', 'ok', pg_temp.token('h1') ||
  'DELETE FROM users WHERE username = ''ada'';' ||
  pg_temp.fail_if('EXISTS (SELECT 1 FROM email_tokens)', 'token still there'));

ROLLBACK;
