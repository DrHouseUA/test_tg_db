-- ============================================
-- TEST: REPLIES AND READ RECEIPTS
-- ============================================

-- 1. Roman sends a message in group chat
INSERT INTO messages (chat_id, sender_id, type, content)
VALUES (
    (SELECT id FROM chats WHERE type='group' ORDER BY id DESC LIMIT 1),
    1,
    'text',
    'Hello team!'
);

-- 2. Olena replies
INSERT INTO messages (chat_id, sender_id, type, content, reply_to_message_id)
VALUES (
    (SELECT id FROM chats WHERE type='group' ORDER BY id DESC LIMIT 1),
    2,
    'text',
    'Hi Roman!',
    (SELECT id FROM messages ORDER BY id DESC LIMIT 1)
);

-- 3. Max reads the message
INSERT INTO message_reads (message_id, user_id)
VALUES ((SELECT id FROM messages ORDER BY id DESC LIMIT 1), 3);

-- 4. Try to read a message from a chat where user is NOT a member (should fail)
INSERT INTO message_reads (message_id, user_id)
VALUES (1, 3);