# Telegram-like Database (PostgreSQL)

This project implements a simplified Telegram-like database schema using PostgreSQL.  
It includes user registration, private and group chats, messages, replies, read receipts, and trigger-based business logic.

The repository contains:

- SQL migrations for creating all tables, enums, triggers, and seed data
- SQL test scripts validating core functionality
- Bash scripts for running migrations and tests
- Docker Compose configuration for PostgreSQL

---

## 🚀 Getting Started

### 1. Clone the repository

```bash
git clone https://github.com/<your-username>/<your-repo>.git
cd <your-repo>
```

## 🐳 Start PostgreSQL with Docker

```bash
docker compose up -d

```

PostgreSQL will be available at:

- Host: localhost
- Port: 5432
- User: postgres
- Password: postgres
- Database: telegram_like

## 🛠 Run Database Migrations

```bash
./run_migrations.sh

```

Note: Running migrations multiple times may show
relation already exists warnings — this is expected.

## 🧪 Run Automated Tests

```bash
./run_tests.sh

```

The test suite includes:

- test_registration.sql
- test_private_chat.sql
- test_group_chat.sql
- test_replies_and_reads.sql
  If all tests pass, you will see:
  ALL TESTS PASSED SUCCESSFULLY 🎉

## 📂 Project Structure

migrations/
_.sql
queries/
_.sql
docker-compose.yml
run_migrations.sh
run_tests.sh
run_queries.sh
README.md

## 📜 Requirements

- Docker + Docker Compose
- Bash shell
- PostgreSQL client (optional, for manual queries)

## 📄 License

This project was created as a technical assignment.
Use freely for learning or demonstration purposes.
