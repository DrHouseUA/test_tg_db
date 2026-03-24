-- ============================================
-- TEST: GROUP CHAT FLOW
-- ============================================

-- 1. Create a group chat
INSERT INTO chats (type, title, created_by)
VALUES ('group', 'Developers', 1)
RETURNING id;

-- 2. Add Roman as owner
INSERT INTO chat_members (chat_id, user_id, role)
VALUES ((SELECT id FROM chats ORDER BY id DESC LIMIT 1), 1, 'owner');

-- 3. Add Olena as admin
INSERT INTO chat_members (chat_id, user_id, role)
VALUES ((SELECT id FROM chats ORDER BY id DESC LIMIT 1), 2, 'admin');

-- 4. Add Max as member
INSERT INTO chat_members (chat_id, user_id, role)
VALUES ((SELECT id FROM chats ORDER BY id DESC LIMIT 1), 3, 'member');

-- 5. Send a system message
INSERT INTO messages (chat_id, sender_id, type, content)
VALUES ((SELECT id FROM chats ORDER BY id DESC LIMIT 1), 1, 'system', 'Group created');

-- 6. Max leaves the group
UPDATE chat_members
SET left_at = NOW()
WHERE chat_id = (SELECT id FROM chats ORDER BY id DESC LIMIT 1)
  AND user_id = 3;

-- 7. Max tries to send a message (should fail)
INSERT INTO messages (chat_id, sender_id, type, content)
VALUES ((SELECT id FROM chats ORDER BY id DESC LIMIT 1), 3, 'text', 'Am I still here?');

-- 8. Max rejoins
INSERT INTO chat_members (chat_id, user_id, role)
VALUES ((SELECT id FROM chats ORDER BY id DESC LIMIT 1), 3, 'member');

-- 9. Max mutes the chat
UPDATE chat_members
SET is_muted = TRUE
WHERE chat_id = (SELECT id FROM chats ORDER BY id DESC LIMIT 1)
  AND user_id = 3;