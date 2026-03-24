-- ============================================
-- TEST: PRIVATE CHAT FLOW
-- ============================================

-- 1. Create a direct chat between Roman (1) and Max (3)
INSERT INTO chats (type, created_by)
VALUES ('direct', 1)
RETURNING id;

-- 2. Add Roman
INSERT INTO chat_members (chat_id, user_id)
VALUES ((SELECT id FROM chats ORDER BY id DESC LIMIT 1), 1);

-- 3. Add Max
INSERT INTO chat_members (chat_id, user_id)
VALUES ((SELECT id FROM chats ORDER BY id DESC LIMIT 1), 3);

-- 4. Try to add a third user (should fail)
INSERT INTO chat_members (chat_id, user_id)
VALUES ((SELECT id FROM chats ORDER BY id DESC LIMIT 1), 2);

-- 5. Try to create another direct chat between the same two users (should fail)
INSERT INTO chats (type, created_by)
VALUES ('direct', 1);

-- 6. Send a message from Roman
INSERT INTO messages (chat_id, sender_id, type, content)
VALUES ((SELECT id FROM chats ORDER BY id DESC LIMIT 1), 1, 'text', 'Hello Max!');

-- 7. Send a reply from Max
INSERT INTO messages (chat_id, sender_id, type, content, reply_to_message_id)
VALUES (
    (SELECT id FROM chats ORDER BY id DESC LIMIT 1),
    3,
    'text',
    'Hi Roman!',
    (SELECT id FROM messages ORDER BY id DESC LIMIT 1)
);