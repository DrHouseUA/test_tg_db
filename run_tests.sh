#!/bin/bash

DB="postgresql://postgres:postgres@localhost:5432/telegram_like"
CONTAINER="telegram_like_db"

echo "========================================"
echo " RUNNING ALL DATABASE TESTS"
echo "========================================"

run_test() {
  local file=$1
  echo ""
  echo "----------------------------------------"
  echo " Running test: $file"
  echo "----------------------------------------"

  docker exec -i $CONTAINER psql "$DB" < "$file"

  if [ $? -ne 0 ]; then
    echo ""
    echo "❌ TEST FAILED: $file"
    echo "Stopping test suite."
    exit 1
  else
    echo "✅ PASSED: $file"
  fi
}

# Run tests in order
run_test "queries/test_registration.sql"
run_test "queries/test_private_chat.sql"
run_test "queries/test_group_chat.sql"
run_test "queries/test_replies_and_reads.sql"

echo ""
echo "========================================"
echo " ALL TESTS PASSED SUCCESSFULLY 🎉"
echo "========================================"