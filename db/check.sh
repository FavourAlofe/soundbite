#!/usr/bin/env bash
# Builds a throwaway database from the migrations and runs every file in checks/.
# Needs the soundbite-db container (npm run db:start). Never touches your real data.
set -euo pipefail
cd "$(dirname "$0")"

pg() { docker exec -i soundbite-db "$@"; }

pg dropdb -U postgres --if-exists soundbite_check 2>/dev/null
pg createdb -U postgres soundbite_check
for file in migrations/*.sql; do
  pg psql -U postgres -d soundbite_check -q -v ON_ERROR_STOP=1 <"$file"
done
failed=0
for check in checks/*.sql; do
  [ "$check" = checks/helpers.sql ] && continue
  echo "== $check"
  output=$(cat checks/helpers.sql "$check" | pg psql -U postgres -d soundbite_check -q -v ON_ERROR_STOP=1)
  echo "$output"
  if grep -q 'FAIL' <<<"$output"; then failed=1; fi
done
exit "$failed"
