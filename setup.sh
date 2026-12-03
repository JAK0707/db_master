#!/usr/bin/env bash
# Loads all SQL files in order. Usage: ./setup.sh [mysql-user] [host]
set -euo pipefail
USER_NAME="${1:-root}"
HOST="${2:-127.0.0.1}"
cd "$(dirname "$0")"
for f in sql/0*.sql; do
  echo ">> loading $f"
  mysql -u "$USER_NAME" -h "$HOST" -p < "$f"
done
echo "Done. Try: mysql -u $USER_NAME -p library_db < queries/analytics.sql"
