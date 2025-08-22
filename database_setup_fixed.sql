-- Fixed Sample data for PopUp Social Media App
-- This version avoids geometry fields that cause issues

-- First, let's insert some sample users
INSERT INTO users (
  email, 
  username, 
  display_name, 
  first_name, 
  last_name, 
  university_domain, 
  university_name, 
  major, 
  year_in_school, 
  campus_verified, 
  buzz_score, 
  streak_count,
  avatar_url
) VALUES 
  (
    'john.doe@university.edu', 
    'johndoe', 
    'John Doe', 
    'John', 
    'Doe', 
    'university.edu', 
    'Sample University', 
    'Computer Science', 
    'junior', 
    true, 
    850, 
    12,
    'https://i.pravatar.cc/150?img=1'
  ),
  (
    'jane.smith@university.edu', 
    'janesmith', 
    'Jane Smith', 
    'Jane', 
    'Smith', 
    'university.edu', 
    'Sample University', 
    'Business Administration', 
    'senior', 
    true, 
    1200, 
    25,
    'https://i.pravatar.cc/150?img=2'
  ),
  (
    'mike.wilson@university.edu', 
    'mikew', 
    'Mike Wilson', 
    'Mike', 
    'Wilson', 
    'university.edu', 
    'Sample University', 
    'Engineering', 
    'sophomore', 
    true, 
    650, 
    8,
    'https://i.pravatar.cc/150?img=3'
  ),
  (
    'sarah.johnson@university.edu', 
    'sarahj', 
    'Sarah Johnson', 
    'Sarah', 
    'Johnson', 
    'university.edu', 
    'Sample University', 
    'Psychology', 
    'freshman', 
    true, 
    420, 
    3,
    'https://i.pravatar.cc/150?img=4'
  );

-- Now insert some sample events (without coordinates field)
INSERT INTO events (
  host_id,
  title,
  description,
  category,
  location_name,
  campus_zone,
  starts_at,
  ends_at,
  max_capacity,
  current_rsvps,
  view_count,
  heat_score,
  cover_image_url,
  reactions,
  is_active,
  is_featured
) VALUES 
  (
    (SELECT id FROM users WHERE email = 'john.doe@university.edu' LIMIT 1),
    'Glow Paint Party 🎨',
    'Epic glow paint party with DJ sets, neon drinks, and free face painting! Come dressed in white for maximum glow effect. This is going to be the biggest party of the semester!',
    'party',
    'Student Union - Main Hall',
    'Central Campus',
    NOW() + INTERVAL '2 hours',
    NOW() + INTERVAL '6 hours',
    300,
    247,
    1250,
    95.0,
    'https://images.unsplash.com/photo-1514525253161-7a46d19cd819?w=500',
    '{"fire": 45, "electric": 32, "legendary": 18}',
    true,
    true
  ),
  (
    (SELECT id FROM users WHERE email = 'jane.smith@university.edu' LIMIT 1),
    'Free Tacos & Study Session 🌮',
    'Free tacos while studying! Bring your textbooks and appetite. We have vegetarian and vegan options available. First come, first served!',
    'food',
    'Library - Study Commons',
    'Academic Zone',
    NOW() + INTERVAL '4 hours',
    NOW() + INTERVAL '8 hours',
    150,
    89,
    567,
    78.0,
    'https://images.unsplash.com/photo-1565299624946-b28f40a0ca4b?w=500',
    '{"fire": 23, "electric": 15, "legendary": 8}',
    true,
    false
  ),
  (
    (SELECT id FROM users WHERE email = 'mike.wilson@university.edu' LIMIT 1),
    'Pickup Basketball 🏀',
    'Casual pickup basketball game. All skill levels welcome! Bring water bottle and comfortable shoes.',
    'sports',
    'Rec Center - Court 2',
    'Recreation Area',
    NOW() + INTERVAL '1 hour',
    NOW() + INTERVAL '3 hours',
    NULL,
    12,
    234,
    45.0,
    'https://images.unsplash.com/photo-1546519638-68e109498ffc?w=500',
    '{"fire": 8, "electric": 12, "legendary": 3}',
    true,
    false
  ),
  (
    (SELECT id FROM users WHERE email = 'sarah.johnson@university.edu' LIMIT 1),
    'Coffee & Code Meetup ☕',
    'Weekly coding meetup with free coffee and snacks. Working on various projects together. Great for networking and learning new skills!',
    'study',
    'Engineering Building - Room 201',
    'Engineering Quad',
    NOW() + INTERVAL '3 hours',
    NOW() + INTERVAL '6 hours',
    50,
    34,
    456,
    65.0,
    'https://images.unsplash.com/photo-1541339907198-e08756dedf3f?w=500',
    '{"fire": 12, "electric": 25, "legendary": 7}',
    true,
    false
  ),
  (
    (SELECT id FROM users WHERE email = 'john.doe@university.edu' LIMIT 1),
    'Open Mic Night 🎤',
    'Showcase your talent! Poetry, music, comedy - all welcome. Sign up starts at 7 PM. Great opportunity to perform in front of a supportive crowd.',
    'music',
    'Campus Coffee Shop',
    'Student Life Area',
    NOW() + INTERVAL '5 hours',
    NOW() + INTERVAL '8 hours',
    80,
    67,
    890,
    72.0,
    'https://images.unsplash.com/photo-1493225457124-a3eb161ffa5f?w=500',
    '{"fire": 18, "electric": 22, "legendary": 12}',
    true,
    true
  ),
  (
    (SELECT id FROM users WHERE email = 'jane.smith@university.edu' LIMIT 1),
    'Group Study - Calculus 📚',
    'Calculus II study group. Bring your homework and questions! We have whiteboards and calculators available.',
    'academic',
    'Mathematics Building - Room 105',
    'Academic Zone',
    NOW() + INTERVAL '6 hours',
    NOW() + INTERVAL '9 hours',
    25,
    23,
    156,
    38.0,
    'https://images.unsplash.com/photo-1434030216411-0b793f4b4173?w=500',
    '{"fire": 5, "electric": 8, "legendary": 2}',
    true,
    false
  );

-- Insert some sample RSVPs
INSERT INTO event_rsvps (event_id, user_id, status, checked_in) VALUES
  (
    (SELECT id FROM events WHERE title LIKE 'Glow Paint Party%' LIMIT 1),
    (SELECT id FROM users WHERE email = 'jane.smith@university.edu' LIMIT 1),
    'going',
    false
  ),
  (
    (SELECT id FROM events WHERE title LIKE 'Glow Paint Party%' LIMIT 1),
    (SELECT id FROM users WHERE email = 'mike.wilson@university.edu' LIMIT 1),
    'going',
    false
  ),
  (
    (SELECT id FROM events WHERE title LIKE 'Free Tacos%' LIMIT 1),
    (SELECT id FROM users WHERE email = 'john.doe@university.edu' LIMIT 1),
    'going',
    false
  ),
  (
    (SELECT id FROM events WHERE title LIKE 'Coffee & Code%' LIMIT 1),
    (SELECT id FROM users WHERE email = 'sarah.johnson@university.edu' LIMIT 1),
    'going',
    true
  );

-- Insert some sample reactions
INSERT INTO event_reactions (event_id, user_id, reaction_type) VALUES
  (
    (SELECT id FROM events WHERE title LIKE 'Glow Paint Party%' LIMIT 1),
    (SELECT id FROM users WHERE email = 'jane.smith@university.edu' LIMIT 1),
    'fire'
  ),
  (
    (SELECT id FROM events WHERE title LIKE 'Glow Paint Party%' LIMIT 1),
    (SELECT id FROM users WHERE email = 'mike.wilson@university.edu' LIMIT 1),
    'legendary'
  ),
  (
    (SELECT id FROM events WHERE title LIKE 'Coffee & Code%' LIMIT 1),
    (SELECT id FROM users WHERE email = 'john.doe@university.edu' LIMIT 1),
    'electric'
  );

-- Display summary of inserted data
SELECT 'Users created:' AS info, COUNT(*) AS count FROM users
UNION ALL
SELECT 'Events created:', COUNT(*) FROM events
UNION ALL
SELECT 'RSVPs created:', COUNT(*) FROM event_rsvps
UNION ALL
SELECT 'Reactions created:', COUNT(*) FROM event_reactions;
