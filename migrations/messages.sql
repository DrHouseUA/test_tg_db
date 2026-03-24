-- 006_messages.sql 

-- ============================
--  MESSAGES
-- ============================

CREATE TABLE messages (
    id                   BIGSERIAL PRIMARY KEY,
    chat_id              BIGINT NOT NULL REFERENCES chats(id) ON DELETE CASCADE,
    sender_id            BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    reply_to_message_id  BIGINT REFERENCES messages(id),
    type                 message_type NOT NULL DEFAULT 'text',
    content              TEXT,
    created_at           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    edited_at            TIMESTAMPTZ,
    deleted_at           TIMESTAMPTZ
);

-- Reply можна робити тільки на повідомлення з того самого чату
-- (це перевіримо тригером у наступному файлі)

-- Для text message content обов'язковий
ALTER TABLE messages
  ADD CONSTRAINT messages_text_content_required_chk
  CHECK (
    (type = 'text' AND content IS NOT NULL)
    OR
    (type = 'system')
  );