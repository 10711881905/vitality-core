-- ============================================================
-- VITALITY OS - SUPABASE DATABASE SCHEMA (MVP PHASE 1)
-- ============================================================
-- Tech Stack: PostgreSQL (Supabase), Row Level Security (RLS)
-- Encryption: Field-level encryption for PII (weight, height)
-- FIXED: Correct dependency order to avoid FK errors
-- ============================================================

-- ============================================================
-- STEP 0: CLEAN UP (Drop existing tables in reverse order)
-- ============================================================
DROP TABLE IF EXISTS user_contributions CASCADE;
DROP TABLE IF EXISTS transactions CASCADE;
DROP TABLE IF EXISTS focus_sessions CASCADE;
DROP TABLE IF EXISTS habits CASCADE;
DROP TABLE IF EXISTS charity_projects CASCADE;
DROP TABLE IF EXISTS profiles CASCADE;
DROP TABLE IF EXISTS universities CASCADE;
DROP TABLE IF EXISTS leagues CASCADE;

-- Drop views
DROP VIEW IF EXISTS leaderboard_global CASCADE;

-- Drop functions
DROP FUNCTION IF EXISTS calculate_weighted_score() CASCADE;
DROP FUNCTION IF EXISTS update_updated_at_column() CASCADE;
DROP FUNCTION IF EXISTS award_virtual_drops() CASCADE;
DROP FUNCTION IF EXISTS update_university_points() CASCADE;

-- ============================================================
-- STEP 1: ENABLE EXTENSIONS
-- ============================================================
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto"; -- For field-level encryption

-- ============================================================
-- STEP 2: CREATE INDEPENDENT TABLES (No dependencies)
-- ============================================================

-- 2.1 LEAGUES TABLE (Tier System)
CREATE TABLE leagues (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    name TEXT NOT NULL,
    tier INTEGER NOT NULL CHECK (tier IN (1, 2)), -- 1=Champions, 2=Europa
    season TEXT NOT NULL, -- e.g., "2026-Q1"
    
    -- Configuration
    max_teams INTEGER DEFAULT 36, -- Champions League limit
    promotion_slots INTEGER DEFAULT 4,
    relegation_slots INTEGER DEFAULT 4,
    
    -- Dates
    season_start_date DATE NOT NULL,
    season_end_date DATE NOT NULL,
    
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2.2 CHARITY_PROJECTS TABLE (Soul Module - Wells)
CREATE TABLE charity_projects (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    
    -- Project Details
    name TEXT NOT NULL,
    location TEXT NOT NULL, -- e.g., "Senegal, West Africa"
    coordinates POINT, -- Geographic coordinates for map
    
    -- Funding
    target_amount_usd NUMERIC(12, 2) NOT NULL,
    current_amount_usd NUMERIC(12, 2) DEFAULT 0.00,
    
    -- Progress Stages (Gamified Supply Chain)
    stage TEXT DEFAULT 'PLANNING' CHECK (stage IN (
        'PLANNING', 'BUYING_CEMENT', 'DRILLING', 'WATER_FLOWING', 'COMPLETED'
    )),
    
    -- Visual Assets
    cover_image_url TEXT,
    completion_photo_url TEXT,
    
    -- Dates
    started_at DATE,
    completed_at DATE,
    
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- STEP 3: UNIVERSITIES TABLE (Depends on leagues)
-- ============================================================
CREATE TABLE universities (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    name TEXT UNIQUE NOT NULL,
    short_name TEXT, -- e.g., "YTÜ", "İTÜ"
    country TEXT NOT NULL,
    city TEXT,
    logo_url TEXT,
    
    -- School Wars Metrics (CRITICAL!)
    active_warriors INTEGER DEFAULT 0, -- Number of active users this season
    total_points INTEGER DEFAULT 0, -- Raw points earned by all members
    weighted_score NUMERIC(10, 2) DEFAULT 0.00, -- Fairness Algorithm Result
    
    -- League System
    league_id UUID REFERENCES leagues(id),
    league_position INTEGER, -- Current position in their league
    
    -- Metadata
    verified BOOLEAN DEFAULT FALSE, -- Official university verification
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Index for leaderboards
CREATE INDEX idx_universities_league ON universities(league_id, weighted_score DESC);
CREATE INDEX idx_universities_weighted_score ON universities(weighted_score DESC);

-- ============================================================
-- STEP 4: PROFILES TABLE (Depends on universities and auth.users)
-- ============================================================
CREATE TABLE profiles (
    id UUID REFERENCES auth.users(id) PRIMARY KEY,
    email TEXT UNIQUE NOT NULL,
    full_name TEXT,
    avatar_url TEXT,
    
    -- School Wars Identity
    university_id UUID REFERENCES universities(id),
    is_student BOOLEAN DEFAULT FALSE,
    student_email TEXT, -- .edu email for verification
    
    -- Bio-Intelligence (ENCRYPTED FIELDS - CRITICAL!)
    weight_encrypted BYTEA, -- Encrypted weight in kg (use pgcrypto)
    height_encrypted BYTEA, -- Encrypted height in cm (use pgcrypto)
    gender TEXT CHECK (gender IN ('MALE', 'FEMALE', 'OTHER', 'PREFER_NOT_TO_SAY')),
    
    -- Daily Targets
    daily_water_target_ml INTEGER DEFAULT 2000, -- Calculated by algorithm
    
    -- Gamification & Soul
    virtual_drops INTEGER DEFAULT 0, -- Robin Hood Engine currency
    total_charity_contribution_ml INTEGER DEFAULT 0, -- Lifetime contribution
    
    -- Vitality Tree (Strict Mode)
    tree_health INTEGER DEFAULT 100 CHECK (tree_health >= 0 AND tree_health <= 100),
    tree_species TEXT DEFAULT 'OAK', -- Unlockable skins
    
    -- Streaks
    current_streak INTEGER DEFAULT 0,
    longest_streak INTEGER DEFAULT 0,
    last_activity_date DATE,
    
    -- Preferences
    preferred_language TEXT DEFAULT 'tr' CHECK (preferred_language IN ('tr', 'en', 'de', 'ja', 'es')),
    timezone TEXT DEFAULT 'Europe/Istanbul',
    circadian_wake_time TIME DEFAULT '07:00',
    circadian_sleep_time TIME DEFAULT '23:00',
    
    -- Metadata
    onboarding_completed BOOLEAN DEFAULT FALSE,
    subscription_tier TEXT DEFAULT 'FREE' CHECK (subscription_tier IN ('FREE', 'STUDENT', 'STANDARD', 'LIFETIME', 'ELITE')),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Index for fast lookups
CREATE INDEX idx_profiles_university ON profiles(university_id);
CREATE INDEX idx_profiles_email ON profiles(email);

-- RLS Policies
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own profile"
    ON profiles FOR SELECT
    USING (auth.uid() = id);

CREATE POLICY "Users can update own profile"
    ON profiles FOR UPDATE
    USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile"
    ON profiles FOR INSERT
    WITH CHECK (auth.uid() = id);

-- ============================================================
-- STEP 5: TABLES THAT DEPEND ON PROFILES
-- ============================================================

-- 5.1 HABITS TABLE (Beverage & Water Tracking)
-- CRITICAL: Must handle 'COFFEE' type for penalty logic!
CREATE TABLE habits (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES profiles(id) ON DELETE CASCADE NOT NULL,
    
    -- Habit Type
    type TEXT NOT NULL CHECK (type IN ('WATER', 'COFFEE', 'ALCOHOL', 'FOCUS', 'MOTION')),
    
    -- Tracking Data
    amount_ml INTEGER, -- For WATER/COFFEE/ALCOHOL (null for FOCUS/MOTION)
    duration_minutes INTEGER, -- For FOCUS (null for beverages)
    
    -- Diuretic Penalty Flag (for COFFEE/ALCOHOL)
    triggers_penalty BOOLEAN DEFAULT FALSE,
    penalty_amount_ml INTEGER DEFAULT 0, -- e.g., +200ml added to daily target
    
    -- Gamification
    virtual_drops_earned INTEGER DEFAULT 0,
    points_earned INTEGER DEFAULT 0, -- For School Wars
    
    -- Context
    logged_at TIMESTAMPTZ DEFAULT NOW(),
    notes TEXT,
    
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for analytics
CREATE INDEX idx_habits_user_date ON habits(user_id, logged_at DESC);
CREATE INDEX idx_habits_type ON habits(type);

-- RLS
ALTER TABLE habits ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own habits"
    ON habits FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own habits"
    ON habits FOR INSERT
    WITH CHECK (auth.uid() = user_id);

-- 5.2 FOCUS_SESSIONS TABLE (Mind Module - Strict Mode)
CREATE TABLE focus_sessions (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES profiles(id) ON DELETE CASCADE NOT NULL,
    
    -- Session Config
    theme TEXT DEFAULT 'TURKISH_TEAHOUSE' CHECK (theme IN (
        'TURKISH_TEAHOUSE', 'JAPANESE_ZEN', 'NYC_LOFT', 'GERMAN_CLOCKWORK'
    )),
    planned_duration_minutes INTEGER NOT NULL,
    
    -- Strict Mode
    strict_mode_enabled BOOLEAN DEFAULT FALSE,
    
    -- Session Status
    status TEXT DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'COMPLETED', 'FAILED', 'RECOVERED')),
    actual_duration_minutes INTEGER,
    
    -- Tree Impact (if strict mode broken)
    tree_damage INTEGER DEFAULT 0, -- Health points lost
    recovery_ad_watched BOOLEAN DEFAULT FALSE,
    
    -- Timestamps
    started_at TIMESTAMPTZ DEFAULT NOW(),
    ended_at TIMESTAMPTZ,
    
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_focus_user_date ON focus_sessions(user_id, started_at DESC);

-- RLS
ALTER TABLE focus_sessions ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can manage own focus sessions"
    ON focus_sessions FOR ALL
    USING (auth.uid() = user_id);

-- 5.3 TRANSACTIONS TABLE (Monetization & Robin Hood)
CREATE TABLE transactions (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
    
    -- Transaction Type
    type TEXT NOT NULL CHECK (type IN (
        'LTD_PURCHASE', 'SUBSCRIPTION', 'DONATION_ALLOCATION', 
        'AD_REVENUE', 'SHOP_PURCHASE', 'GIFT'
    )),
    
    -- Financial Data
    amount_usd NUMERIC(10, 2) NOT NULL,
    currency TEXT DEFAULT 'USD',
    
    -- Robin Hood Allocation (20% rule)
    charity_pool_amount NUMERIC(10, 2), -- Calculated: amount * 0.20
    
    -- Metadata
    description TEXT,
    payment_provider TEXT, -- e.g., 'STRIPE', 'APPLE_IAP'
    payment_id TEXT UNIQUE,
    
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_transactions_user ON transactions(user_id);
CREATE INDEX idx_transactions_type ON transactions(type);

-- 5.4 USER_CONTRIBUTIONS TABLE (Link Users to Wells)
CREATE TABLE user_contributions (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES profiles(id) ON DELETE CASCADE NOT NULL,
    project_id UUID REFERENCES charity_projects(id) ON DELETE CASCADE NOT NULL,
    
    virtual_drops_contributed INTEGER NOT NULL,
    usd_equivalent NUMERIC(10, 2) NOT NULL,
    
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_contributions_user ON user_contributions(user_id);
CREATE INDEX idx_contributions_project ON user_contributions(project_id);

-- ============================================================
-- STEP 6: VIEWS
-- ============================================================

-- Leaderboard View (Cached for Performance)
CREATE OR REPLACE VIEW leaderboard_global AS
SELECT 
    u.id,
    u.name,
    u.short_name,
    u.logo_url,
    u.active_warriors,
    u.total_points,
    u.weighted_score,
    u.league_position,
    l.name as league_name,
    l.tier as league_tier,
    ROW_NUMBER() OVER (PARTITION BY u.league_id ORDER BY u.weighted_score DESC) as rank_in_league
FROM universities u
LEFT JOIN leagues l ON u.league_id = l.id
ORDER BY u.weighted_score DESC;

-- ============================================================
-- STEP 7: FUNCTIONS & TRIGGERS
-- ============================================================

-- Function: Update weighted_score after points change
-- Implements: Score = (Total_Points / Active_Users) * log10(Active_Users + 10)
CREATE OR REPLACE FUNCTION calculate_weighted_score()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.active_warriors > 0 THEN
        NEW.weighted_score := (NEW.total_points::NUMERIC / NEW.active_warriors) 
                             * LOG(10, NEW.active_warriors + 10);
    ELSE
        NEW.weighted_score := 0.00;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_calculate_weighted_score
    BEFORE INSERT OR UPDATE OF total_points, active_warriors
    ON universities
    FOR EACH ROW
    EXECUTE FUNCTION calculate_weighted_score();

-- Function: Update profile updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_profiles_updated_at
    BEFORE UPDATE ON profiles
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER trigger_universities_updated_at
    BEFORE UPDATE ON universities
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- Function: Auto-increment virtual_drops when habit is logged
CREATE OR REPLACE FUNCTION award_virtual_drops()
RETURNS TRIGGER AS $$
BEGIN
    -- Update user's virtual_drops
    UPDATE profiles
    SET virtual_drops = virtual_drops + NEW.virtual_drops_earned
    WHERE id = NEW.user_id;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_award_drops
    AFTER INSERT ON habits
    FOR EACH ROW
    WHEN (NEW.virtual_drops_earned > 0)
    EXECUTE FUNCTION award_virtual_drops();

-- Function: Update university points when user logs habit
CREATE OR REPLACE FUNCTION update_university_points()
RETURNS TRIGGER AS $$
DECLARE
    user_university_id UUID;
BEGIN
    -- Get user's university
    SELECT university_id INTO user_university_id
    FROM profiles
    WHERE id = NEW.user_id;
    
    -- If user belongs to a university, add points
    IF user_university_id IS NOT NULL AND NEW.points_earned > 0 THEN
        UPDATE universities
        SET total_points = total_points + NEW.points_earned
        WHERE id = user_university_id;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_university_points
    AFTER INSERT ON habits
    FOR EACH ROW
    WHEN (NEW.points_earned > 0)
    EXECUTE FUNCTION update_university_points();

-- ============================================================
-- STEP 8: SEED DATA (Pre-Season - Turkish Universities)
-- ============================================================

-- Create Pre-Season Leagues
INSERT INTO leagues (name, tier, season, season_start_date, season_end_date, max_teams)
VALUES 
    ('VCL Champions League 2026-Q1', 1, '2026-Q1', '2026-03-01', '2026-05-31', 36),
    ('VEL Europa League 2026-Q1', 2, '2026-Q1', '2026-03-01', '2026-05-31', 64);

-- Seed Turkish Universities
INSERT INTO universities (name, short_name, country, city, verified) VALUES
    ('Yıldız Teknik Üniversitesi', 'YTÜ', 'Turkey', 'Istanbul', TRUE),
    ('İstanbul Teknik Üniversitesi', 'İTÜ', 'Turkey', 'Istanbul', TRUE),
    ('Orta Doğu Teknik Üniversitesi', 'ODTÜ', 'Turkey', 'Ankara', TRUE),
    ('Boğaziçi Üniversitesi', 'BOĞAZ', 'Turkey', 'Istanbul', TRUE),
    ('Bilkent Üniversitesi', 'BİLKENT', 'Turkey', 'Ankara', TRUE),
    ('Koç Üniversitesi', 'KOÇ', 'Turkey', 'Istanbul', TRUE),
    ('Sabancı Üniversitesi', 'SABANCI', 'Turkey', 'Istanbul', TRUE),
    ('Hacettepe Üniversitesi', 'HACETTEPE', 'Turkey', 'Ankara', TRUE);

-- ============================================================
-- HELPER NOTES FOR ENCRYPTION (GDPR/KVKK Compliance)
-- ============================================================
-- NOTE: In production, store encryption key in environment variables!
-- Example usage:
-- 
-- INSERT INTO profiles (id, weight_encrypted, height_encrypted)
-- VALUES (
--     'uuid-here',
--     pgp_sym_encrypt('75', 'your-secret-key'),
--     pgp_sym_encrypt('180', 'your-secret-key')
-- );
--
-- SELECT 
--     pgp_sym_decrypt(weight_encrypted, 'your-secret-key')::INTEGER as weight,
--     pgp_sym_decrypt(height_encrypted, 'your-secret-key')::INTEGER as height
-- FROM profiles WHERE id = 'uuid-here';

-- ============================================================
-- END OF SCHEMA
-- ============================================================
-- STATUS: ✅ FIXED - Correct dependency order
-- 
-- Execution Order:
-- 1. DROP all tables (CASCADE)
-- 2. Create extensions
-- 3. Create leagues (independent)
-- 4. Create charity_projects (independent)
-- 5. Create universities (depends on leagues)
-- 6. Create profiles (depends on universities + auth.users)
-- 7. Create habits, focus_sessions, transactions (depend on profiles)
-- 8. Create user_contributions (depends on profiles + charity_projects)
-- 9. Create views
-- 10. Create functions and triggers
-- 11. Insert seed data
--
-- Next Steps:
-- 1. Run this in Supabase SQL Editor
-- 2. Verify all tables created successfully
-- 3. Configure Supabase Auth (email + .edu verification)
-- 4. Set up Edge Functions for weighted_score recalculation (cron job)
-- ============================================================
