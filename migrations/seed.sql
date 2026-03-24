-- 009_seed.sql — вставки тестових користувачів, кодів, сесій, приватного чату, групи, учасників, повідомлень, reply, reads.

-- ============================
-- USERS
-- ============================

INSERT INTO users (phone, username, display_name, bio)
VALUES
  ('+380111111111', 'roman', 'Roman', 'Hello, I am Roman'),
  ('+380222222222', 'olena', 'Olena', 'Just Olena'),
  ('+380333333333', 'max', 'Max', 'Max here')
ON CONFLICT (phone) DO NOTHING;


-- ============================
-- VERIFICATION CODES
-- ============================

INSERT INTO verification_codes (phone, code, type, expires_at)
VALUES
  ('+380111111111', '1234', 'signup', NOW() + INTERVAL '10 minutes'),
  ('+380222222222', '5678', 'login', NOW() + INTERVAL '10 minutes');


-- ============================
-- SESSIONS
-- ============================

INSERT INTO sessions (user_id, expires_at)
VALUES
  (1, NOW() + INTERVAL '7 days'),
  (2, NOW() + INTERVAL '7 days');


-- ============================
-- DIRECT CHAT
-- ============================

-- Створюємо direct chat, якщо його ще немає
INSERT INTO chats (type, created_by)
SELECT 'direct', 1
WHERE NOT EXISTS (
    SELECT 1 FROM chats WHERE type='direct' AND created_by=1
);

-- Отримуємо id direct chat
WITH dc AS (
    SELECT id FROM chats WHERE type='direct' AND created_by=1 LIMIT 1
)
INSERT INTO chat_members (chat_id, user_id, role)
SELECT id, 1, 'member' FROM dc
ON CONFLICT DO NOTHING;

WITH dc AS (
    SELECT id FROM chats WHERE type='direct' AND created_by=1 LIMIT 1
)
INSERT INTO chat_members (chat_id, user_id, role)
SELECT id, 2, 'member' FROM dc
ON CONFLICT DO NOTHING;


-- ============================
-- GROUP CHAT
-- ============================

INSERT INTO chats (type, title, created_by)
SELECT 'group', 'Test Group', 1
WHERE NOT EXISTS (
    SELECT 1 FROM chats WHERE type='group' AND title='Test Group'
);

WITH gc AS (
    SELECT id FROM chats WHERE type='group' AND title='Test Group' LIMIT 1
)
INSERT INTO chat_members (chat_id, user_id, role)
SELECT id, 1, 'owner' FROM gc
ON CONFLICT DO NOTHING;

WITH gc AS (
    SELECT id FROM chats WHERE type='group' AND title='Test Group' LIMIT 1
)
INSERT INTO chat_members (chat_id, user_id, role)
SELECT id, 2, 'admin' FROM gc
ON CONFLICT DO NOTHING;

WITH gc AS (
    SELECT id FROM chats WHERE type='group' AND title='Test Group' LIMIT 1
)
INSERT INTO chat_members (chat_id, user_id, role)
SELECT id, 3, 'member' FROM gc
ON CONFLICT DO NOTHING;


-- ============================
-- MESSAGES
-- ============================

-- Direct chat messages
WITH dc AS (SELECT id FROM chats WHERE type='direct' LIMIT 1)
INSERT INTO messages (chat_id, sender_id, type, content)
SELECT id, 1, 'text', 'Hello Olena!' FROM dc;

WITH dc AS (SELECT id FROM chats WHERE type='direct' LIMIT 1)
INSERT INTO messages (chat_id, sender_id, type, content)
SELECT id, 2, 'text', 'Hi Roman!' FROM dc;

-- Group chat messages
WITH gc AS (SELECT id FROM chats WHERE type='group' LIMIT 1)
INSERT INTO messages (chat_id, sender_id, type, content)
SELECT id, 1, 'system', 'Roman created the group' FROM gc;

WITH gc AS (SELECT id FROM chats WHERE type='group' LIMIT 1)
INSERT INTO messages (chat_id, sender_id, type, content)
SELECT id, 2, 'text', 'Welcome everyone!' FROM gc;

-- Reply example
WITH gc AS (SELECT id FROM chats WHERE type='group' LIMIT 1)
INSERT INTO messages (chat_id, sender_id, type, content, reply_to_message_id)
SELECT id, 3, 'text', 'Thanks!', (SELECT id FROM messages ORDER BY id DESC LIMIT 1)
FROM gc;


-- ============================
-- MESSAGE READS
-- ============================

-- ВАЖЛИВО: read receipts тільки для тих, хто є учасником чату
INSERT INTO message_reads (message_id, user_id)
VALUES
  (1, 2),  -- Olena прочитала повідомлення Roman
  (2, 1),  -- Roman прочитав відповідь Olena
  (4, 3)   -- Max прочитав групове повідомлення
ON CONFLICT DO NOTHING;