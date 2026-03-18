-- HabitForge Database Schema

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Users
CREATE TABLE IF NOT EXISTS profiles (
    id UUID PRIMARY KEY,
    email TEXT UNIQUE,
    username TEXT,
    avatar_url TEXT,
    premium_until TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Habits
CREATE TABLE IF NOT EXISTS habits (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    description TEXT,
    category TEXT DEFAULT 'Productivity',
    frequency TEXT DEFAULT 'daily',
    tiny_step TEXT,
    anchor TEXT,
    streak_count INT DEFAULT 0,
    total_completions INT DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Habit Logs
CREATE TABLE IF NOT EXISTS habit_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    habit_id UUID NOT NULL REFERENCES habits(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    completed BOOLEAN DEFAULT true,
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Achievements
CREATE TABLE IF NOT EXISTS achievements (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    badge_type TEXT NOT NULL,
    name TEXT,
    icon TEXT,
    description TEXT,
    earned_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(user_id, badge_type)
);

-- Indexes
CREATE INDEX idx_habits_user_id ON habits(user_id);
CREATE INDEX idx_habit_logs_user_id ON habit_logs(user_id);
CREATE INDEX idx_habit_logs_created_at ON habit_logs(created_at DESC);
CREATE INDEX idx_achievements_user_id ON achievements(user_id);

-- Function to increment streak
CREATE OR REPLACE FUNCTION increment_habit_streak(habit_id UUID)
RETURNS VOID AS $$
BEGIN
    UPDATE habits 
    SET streak_count = streak_count + 1,
        total_completions = total_completions + 1
    WHERE id = habit_id;
END;
$$ LANGUAGE plpgsql;

-- View for user stats
CREATE OR REPLACE VIEW user_habit_stats AS
SELECT 
    h.user_id,
    COUNT(h.id) as total_habits,
    SUM(h.streak_count) as total_streaks,
    SUM(h.total_completions) as total_completions,
    MAX(h.created_at) as latest_habit
FROM habits h
GROUP BY h.user_id;
