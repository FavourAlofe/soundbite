-- Shared by every check file. check.sh loads this first.
\set QUIET on
\pset tuples_only on
\pset format unaligned
SET client_min_messages = warning;

-- Runs one statement, compares the outcome with what we wanted, and undoes it.
-- wanted: 'ok', or the kind of rule that should reject it: 'check', 'unique',
-- 'reference', 'too long', or 'missing <column>'.
CREATE FUNCTION pg_temp.try(label TEXT, wanted TEXT, statement TEXT) RETURNS TEXT AS $$
DECLARE got TEXT; detail TEXT := ''; empty_column TEXT;
BEGIN
  BEGIN
    EXECUTE statement;
    RAISE EXCEPTION USING ERRCODE = 'ZZ001';   -- worked: undo it
  EXCEPTION
    WHEN SQLSTATE 'ZZ001'       THEN got := 'ok';
    WHEN check_violation        THEN got := 'check';
    WHEN unique_violation       THEN got := 'unique';
    WHEN foreign_key_violation  THEN got := 'reference';
    WHEN string_data_right_truncation THEN got := 'too long';
    WHEN not_null_violation     THEN
      GET STACKED DIAGNOSTICS empty_column = COLUMN_NAME;
      got := 'missing ' || empty_column;
    WHEN OTHERS                 THEN got := 'error'; detail := ': ' || SQLERRM;
  END;
  IF got = wanted THEN RETURN 'PASS  ' || label; END IF;
  RETURN 'FAIL  ' || label || ' (wanted ' || wanted || ', got ' || got || detail || ')';
END $$ LANGUAGE plpgsql;
