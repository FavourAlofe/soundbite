#!/usr/bin/env bash
# Builds a throwaway database from the migrations and checks the reviews table.
# Needs the soundbite-db container (see HANDOFF.md). Never touches your real data.
set -euo pipefail
cd "$(dirname "$0")"

pg() { docker exec -i soundbite-db "$@"; }

pg dropdb -U postgres --if-exists soundbite_check 2>/dev/null
pg createdb -U postgres soundbite_check
for file in migrations/*.sql; do
  pg psql -U postgres -d soundbite_check -q -v ON_ERROR_STOP=1 <"$file"
done
output=$(pg psql -U postgres -d soundbite_check -q -v ON_ERROR_STOP=1 <checks/reviews.sql)
echo "$output"
if grep -q 'FAIL' <<<"$output"; then
  exit 1
fi
