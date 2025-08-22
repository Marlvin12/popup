-- Fix Row Level Security policies for PopUp app
-- Run this in your Supabase SQL Editor

-- Temporarily disable RLS on all tables to allow testing
ALTER TABLE users DISABLE ROW LEVEL SECURITY;
ALTER TABLE events DISABLE ROW LEVEL SECURITY;
ALTER TABLE event_rsvps DISABLE ROW LEVEL SECURITY;
ALTER TABLE event_reactions DISABLE ROW LEVEL SECURITY;
ALTER TABLE campuses DISABLE ROW LEVEL SECURITY;
ALTER TABLE chat_rooms DISABLE ROW LEVEL SECURITY;
ALTER TABLE chat_messages DISABLE ROW LEVEL SECURITY;
ALTER TABLE friendships DISABLE ROW LEVEL SECURITY;
ALTER TABLE user_activities DISABLE ROW LEVEL SECURITY;

-- Note: In production, you'll want to enable RLS with proper policies
-- For now, this allows full access for development and testing
