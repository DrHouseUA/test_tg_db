-- 007_reads.sql — message_reads (id, message_id FK, user_id FK, read_at) + unique constraint (message_id, user_id).
-- ============================
--  MESSAGE READS
-- ============================

CREATE TABLE message_reads (
    id          BIGSERIAL PRIMARY KEY,
    message_id  BIGINT NOT NULL REFERENCES messages(id) ON DELETE CASCADE,
    user_id     BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    read_at     TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Один user не може двічі прочитати те саме повідомлення
CREATE UNIQUE INDEX ux_message_reads_unique
ON message_reads (message_id, user_id);