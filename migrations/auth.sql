-- 004_auth.sql — verification_codes (id, phone, code, type, attempts_count, max_attempts, created_at, expires_at, used_at), sessions (id, user_id FK, session_token UUID, device_info, ip_address, created_at, expires_at, revoked_at).

-- ============================
--  VERIFICATION CODES
-- ============================

CREATE TABLE verification_codes (
    id             BIGSERIAL PRIMARY KEY,
    phone          TEXT NOT NULL,
    code           TEXT NOT NULL,
    type           verification_type NOT NULL,
    attempts_count INT NOT NULL DEFAULT 0,
    max_attempts   INT NOT NULL DEFAULT 3,
    created_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    expires_at     TIMESTAMPTZ NOT NULL,
    used_at        TIMESTAMPTZ,

    -- Код не можна використати двічі
    CONSTRAINT verification_code_used_once_chk
        CHECK (used_at IS NULL OR used_at <= expires_at)
);

-- Телефон повинен бути валідним
ALTER TABLE verification_codes
  ADD CONSTRAINT verification_codes_phone_format_chk
  CHECK (phone ~ '^\+\d{9,15}$');


-- ============================
--  USER SESSIONS
-- ============================

CREATE TABLE sessions (
    id            BIGSERIAL PRIMARY KEY,
    user_id       BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    session_token UUID NOT NULL DEFAULT uuid_generate_v4(),
    device_info   TEXT,
    ip_address    TEXT,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    expires_at    TIMESTAMPTZ NOT NULL,
    revoked_at    TIMESTAMPTZ
);

-- Один користувач може мати багато сесій — це ок
-- Але session_token має бути унікальним
ALTER TABLE sessions
  ADD CONSTRAINT sessions_token_unique UNIQUE (session_token);