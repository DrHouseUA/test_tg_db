-- 008_constraints_and_triggers.sql — тригери/функції для:
-- перевірки, що sender є активним учасником чату перед вставкою повідомлення;
-- перевірки, що reply_to_message належить тому ж чату;
-- обмеження для direct chat: не більше 2 активних учасників і унікальна пара користувачів для direct;
-- перевірка, що read receipt може створюватись тільки якщо user є учасником чату.

-- ============================================
-- 1. Sender must be an active chat member
-- ============================================

CREATE OR REPLACE FUNCTION check_sender_is_member()
RETURNS trigger AS $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM chat_members
        WHERE chat_id = NEW.chat_id
          AND user_id = NEW.sender_id
          AND left_at IS NULL
    ) THEN
        RAISE EXCEPTION 'Sender is not an active member of this chat';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_sender_is_member
BEFORE INSERT ON messages
FOR EACH ROW
EXECUTE FUNCTION check_sender_is_member();


-- ============================================
-- 2. Reply must belong to the same chat
-- ============================================

CREATE OR REPLACE FUNCTION check_reply_same_chat()
RETURNS trigger AS $$
DECLARE
    reply_chat_id BIGINT;
BEGIN
    IF NEW.reply_to_message_id IS NOT NULL THEN
        SELECT chat_id INTO reply_chat_id
        FROM messages
        WHERE id = NEW.reply_to_message_id;

        IF reply_chat_id IS NULL THEN
            RAISE EXCEPTION 'Reply message does not exist';
        END IF;

        IF reply_chat_id <> NEW.chat_id THEN
            RAISE EXCEPTION 'Reply must be to a message from the same chat';
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_reply_same_chat
BEFORE INSERT ON messages
FOR EACH ROW
EXECUTE FUNCTION check_reply_same_chat();


-- ============================================
-- 3. Direct chat cannot have more than 2 active members
-- ============================================

CREATE OR REPLACE FUNCTION check_direct_chat_limit()
RETURNS trigger AS $$
DECLARE
    chat_type chat_type;
    active_count INT;
BEGIN
    SELECT type INTO chat_type FROM chats WHERE id = NEW.chat_id;

    IF chat_type = 'direct' THEN
        SELECT COUNT(*) INTO active_count
        FROM chat_members
        WHERE chat_id = NEW.chat_id AND left_at IS NULL;

        IF active_count >= 2 THEN
            RAISE EXCEPTION 'Direct chat cannot have more than 2 active members';
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_direct_chat_limit
BEFORE INSERT ON chat_members
FOR EACH ROW
EXECUTE FUNCTION check_direct_chat_limit();


-- ============================================
-- 4. Prevent duplicate direct chats between same users
-- ============================================

CREATE OR REPLACE FUNCTION prevent_duplicate_direct_chats()
RETURNS trigger AS $$
DECLARE
    other_user BIGINT;
    existing_chat BIGINT;
BEGIN
    -- Only for direct chats
    IF (SELECT type FROM chats WHERE id = NEW.chat_id) <> 'direct' THEN
        RETURN NEW;
    END IF;

    -- Find the other user in this chat
    SELECT user_id INTO other_user
    FROM chat_members
    WHERE chat_id = NEW.chat_id AND user_id <> NEW.user_id
    LIMIT 1;

    IF other_user IS NULL THEN
        RETURN NEW;
    END IF;

    -- Check if a direct chat already exists between these two users
    SELECT cm.chat_id INTO existing_chat
    FROM chat_members cm
    JOIN chats c ON c.id = cm.chat_id
    WHERE c.type = 'direct'
      AND cm.user_id IN (NEW.user_id, other_user)
    GROUP BY cm.chat_id
    HAVING COUNT(*) = 2
    LIMIT 1;

    IF existing_chat IS NOT NULL THEN
        RAISE EXCEPTION 'Direct chat between these two users already exists';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_prevent_duplicate_direct_chats
BEFORE INSERT ON chat_members
FOR EACH ROW
EXECUTE FUNCTION prevent_duplicate_direct_chats();


-- ============================================
-- 5. User can read message only if they are chat member
-- ============================================

CREATE OR REPLACE FUNCTION check_read_user_is_member()
RETURNS trigger AS $$
DECLARE
    msg_chat_id BIGINT;
BEGIN
    SELECT chat_id INTO msg_chat_id
    FROM messages
    WHERE id = NEW.message_id;

    IF NOT EXISTS (
        SELECT 1 FROM chat_members
        WHERE chat_id = msg_chat_id
          AND user_id = NEW.user_id
          AND left_at IS NULL
    ) THEN
        RAISE EXCEPTION 'User is not an active member of this chat';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_read_user_is_member
BEFORE INSERT ON message_reads
FOR EACH ROW
EXECUTE FUNCTION check_read_user_is_member();