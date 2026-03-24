-- 002_enums.sql — enum для chat_type, message_type, verification_type, member_role.

-- Chat types
CREATE TYPE chat_type AS ENUM ('direct', 'group');

-- Message types
CREATE TYPE message_type AS ENUM ('text', 'system');

-- Verification code types
CREATE TYPE verification_type AS ENUM ('signup', 'login');

-- Chat member roles
CREATE TYPE chat_member_role AS ENUM ('owner', 'admin', 'member');