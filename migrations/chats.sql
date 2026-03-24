-- 005_chats.sql 
-- ============================
--  CHATS
-- ============================

CREATE TABLE chats (
    id           BIGSERIAL PRIMARY KEY,
    type         chat_type NOT NULL, -- 'direct' або 'group'
    title        TEXT,
    description  TEXT,
    avatar_url   TEXT,
    created_by   BIGINT NOT NULL REFERENCES users(id),
    created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at   TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Для group chat назва обов'язкова
ALTER TABLE chats
  ADD CONSTRAINT chats_group_title_required_chk
  CHECK (
    (type = 'group' AND title IS NOT NULL)
    OR
    (type = 'direct')
  );

-- Для direct chat назва може бути NULL — це вже покрито умовою вище


-- ============================
--  CHAT MEMBERS
-- ============================

CREATE TABLE chat_members (
    id         BIGSERIAL PRIMARY KEY,
    chat_id    BIGINT NOT NULL REFERENCES chats(id) ON DELETE CASCADE,
    user_id    BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    role       chat_member_role NOT NULL DEFAULT 'member',
    joined_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    left_at    TIMESTAMPTZ,
    is_muted   BOOLEAN NOT NULL DEFAULT FALSE
);

-- Один користувач не може бути двічі активним учасником одного й того ж чату
-- (активний = left_at IS NULL)
CREATE UNIQUE INDEX ux_chat_members_active_unique
ON chat_members (chat_id, user_id)
WHERE left_at IS NULL;