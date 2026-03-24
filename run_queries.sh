#!/bin/bash

DB="postgresql://postgres:postgres@localhost:5432/telegram_like"

echo "Running test queries..."

for file in queries/*.sql; do
  echo "Executing: $file"
  docker exec -i telegram_like_db psql "$DB" < "$file"
done

echo "All test queries executed."