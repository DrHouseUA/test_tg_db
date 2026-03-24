-- Remove old triggers

DROP TRIGGER IF EXISTS trg_check_sender_is_member ON messages;
DROP TRIGGER IF EXISTS trg_check_reply_same_chat ON messages;

DROP TRIGGER IF EXISTS trg_check_direct_chat_limit ON chat_members;
DROP TRIGGER IF EXISTS trg_prevent_duplicate_direct_chats ON chat_members;

DROP TRIGGER IF EXISTS trg_check_read_user_is_member ON message_reads;