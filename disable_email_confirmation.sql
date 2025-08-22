-- Disable email confirmation for development
-- Run this in your Supabase SQL Editor

-- This allows users to login immediately without confirming email
-- Perfect for development and testing

-- If you have any existing users that need confirmation, this will help:
UPDATE auth.users SET email_confirmed_at = NOW() WHERE email_confirmed_at IS NULL;

-- Note: You can re-enable email confirmation later in production
-- Go to Authentication → Settings → Email Confirmation
