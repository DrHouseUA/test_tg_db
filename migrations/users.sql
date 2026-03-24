-- 003_users.sql — таблиця users з полями: id BIGSERIAL PK, phone TEXT UNIQUE CHECK (format), username TEXT UNIQUE NULLABLE, display_name, bio, is_active BOOLEAN, last_seen_at TIMESTAMPTZ, created_at, updated_at, deleted_at.

CREATE TABLE users (
    id           BIGSERIAL PRIMARY KEY,
    phone        TEXT NOT NULL UNIQUE,
    username     TEXT UNIQUE,
    display_name TEXT NOT NULL,
    bio          TEXT,
    is_active    BOOLEAN NOT NULL DEFAULT TRUE,
    last_seen_at TIMESTAMPTZ,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at   TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at   TIMESTAMPTZ
);

-- Перевірка формату phone: + і 9–15 цифр
ALTER TABLE users
  ADD CONSTRAINT users_phone_format_chk
  CHECK (phone ~ '^\+\d{9,15}$');