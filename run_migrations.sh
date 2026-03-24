#!/bin/bash

DB="postgresql://postgres:postgres@localhost:5432/telegram_like"

echo "Running migrations..."

for file in migrations/*.sql; do
  echo "Applying migration: $file"
  docker exec -i telegram_like_db psql "$DB" < "$file"
done

echo "All migrations applied successfully."