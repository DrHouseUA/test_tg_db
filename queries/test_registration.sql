-- ============================================
-- TEST: USER REGISTRATION AND LOGIN FLOW
-- ============================================

-- 1. Create a verification code for a new phone
INSERT INTO verification_codes (phone, code, type, expires_at)
VALUES ('+380444444444', '9999', 'signup', NOW() + INTERVAL '10 minutes');

-- 2. Try to create a user with invalid phone format (should fail)
-- Expected: ERROR (phone format)
INSERT INTO users (phone, username, display_name)
VALUES ('380444444444', 'invalid', 'Invalid User');

-- 3. Create a new user (valid)
INSERT INTO users (phone, username, display_name)
VALUES ('+380444444444', 'newuser', 'New User');

-- 4. Create a session for the new user
INSERT INTO sessions (user_id, expires_at)
VALUES ((SELECT id FROM users WHERE phone = '+380444444444'), NOW() + INTERVAL '7 days');

-- 5. Try to reuse verification code (should fail because used_at must be NULL)
UPDATE verification_codes
SET used_at = NOW()
WHERE phone = '+380444444444';

UPDATE verification_codes
SET used_at = NOW()
WHERE phone = '+380444444444';  -- Expected: no effect or logic check

-- 6. Increase attempts_count until max_attempts is reached
UPDATE verification_codes
SET attempts_count = attempts_count + 1
WHERE phone = '+380444444444';

UPDATE verification_codes
SET attempts_count = attempts_count + 1
WHERE phone = '+380444444444';

UPDATE verification_codes
SET attempts_count = attempts_count + 1
WHERE phone = '+380444444444';  -- Expected: attempts_count = max_attempts