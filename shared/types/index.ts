/**
 * VITALITY OS - CORE TYPES
 * Shared TypeScript types across the application
 */

// ============================================================
// USER & PROFILE
// ============================================================
export type Gender = 'MALE' | 'FEMALE' | 'OTHER' | 'PREFER_NOT_TO_SAY';

export type SubscriptionTier = 'FREE' | 'STUDENT' | 'STANDARD' | 'LIFETIME' | 'ELITE';

export type Language = 'tr' | 'en' | 'de' | 'ja' | 'es';

export interface Profile {
  id: string;
  email: string;
  full_name?: string;
  avatar_url?: string;
  
  // School Wars
  university_id?: string;
  is_student: boolean;
  student_email?: string;
  
  // Bio-Intelligence (encrypted in DB)
  weight?: number; // kg
  height?: number; // cm
  gender?: Gender;
  
  // Daily Targets
  daily_water_target_ml: number;
  
  // Gamification
  virtual_drops: number;
  total_charity_contribution_ml: number;
  
  // Vitality Tree
  tree_health: number;
  tree_species: string;
  
  // Streaks
  current_streak: number;
  longest_streak: number;
  last_activity_date?: string;
  
  // Preferences
  preferred_language: Language;
  timezone: string;
  circadian_wake_time: string; // HH:MM
  circadian_sleep_time: string; // HH:MM
  
  // Metadata
  onboarding_completed: boolean;
  subscription_tier: SubscriptionTier;
  created_at: string;
  updated_at: string;
}

// ============================================================
// HABITS & TRACKING
// ============================================================
export type HabitType = 'WATER' | 'COFFEE' | 'ALCOHOL' | 'FOCUS' | 'MOTION';

export interface Habit {
  id: string;
  user_id: string;
  type: HabitType;
  
  // Beverage tracking
  amount_ml?: number;
  
  // Focus tracking
  duration_minutes?: number;
  
  // Diuretic penalty (for COFFEE/ALCOHOL)
  triggers_penalty: boolean;
  penalty_amount_ml: number;
  
  // Gamification
  virtual_drops_earned: number;
  points_earned: number;
  
  // Metadata
  logged_at: string;
  notes?: string;
  created_at: string;
}

// ============================================================
// FOCUS SESSIONS (MIND MODULE)
// ============================================================
export type FocusTheme = 
  | 'TURKISH_TEAHOUSE' 
  | 'JAPANESE_ZEN' 
  | 'NYC_LOFT' 
  | 'GERMAN_CLOCKWORK';

export type FocusStatus = 'ACTIVE' | 'COMPLETED' | 'FAILED' | 'RECOVERED';

export interface FocusSession {
  id: string;
  user_id: string;
  theme: FocusTheme;
  planned_duration_minutes: number;
  
  // Strict Mode
  strict_mode_enabled: boolean;
  
  // Status
  status: FocusStatus;
  actual_duration_minutes?: number;
  
  // Tree Impact
  tree_damage: number;
  recovery_ad_watched: boolean;
  
  // Timestamps
  started_at: string;
  ended_at?: string;
  created_at: string;
}

// ============================================================
// SCHOOL WARS
// ============================================================
export interface University {
  id: string;
  name: string;
  short_name?: string;
  country: string;
  city?: string;
  logo_url?: string;
  
  // Metrics
  active_warriors: number;
  total_points: number;
  weighted_score: number; // Fairness algorithm result
  
  // League
  league_id?: string;
  league_position?: number;
  
  verified: boolean;
  created_at: string;
  updated_at: string;
}

export interface League {
  id: string;
  name: string;
  tier: 1 | 2; // 1=Champions, 2=Europa
  season: string;
  
  max_teams: number;
  promotion_slots: number;
  relegation_slots: number;
  
  season_start_date: string;
  season_end_date: string;
  created_at: string;
}

// ============================================================
// ROBIN HOOD ENGINE (SOUL MODULE)
// ============================================================
export type CharityProjectStage = 
  | 'PLANNING' 
  | 'BUYING_CEMENT' 
  | 'DRILLING' 
  | 'WATER_FLOWING' 
  | 'COMPLETED';

export interface CharityProject {
  id: string;
  name: string;
  location: string;
  coordinates?: { x: number; y: number }; // lat/lng
  
  // Funding
  target_amount_usd: number;
  current_amount_usd: number;
  
  // Progress
  stage: CharityProjectStage;
  
  // Visuals
  cover_image_url?: string;
  completion_photo_url?: string;
  
  started_at?: string;
  completed_at?: string;
  created_at: string;
}

export interface UserContribution {
  id: string;
  user_id: string;
  project_id: string;
  virtual_drops_contributed: number;
  usd_equivalent: number;
  created_at: string;
}

// ============================================================
// TRANSACTIONS & MONETIZATION
// ============================================================
export type TransactionType = 
  | 'LTD_PURCHASE' 
  | 'SUBSCRIPTION' 
  | 'DONATION_ALLOCATION' 
  | 'AD_REVENUE' 
  | 'SHOP_PURCHASE' 
  | 'GIFT';

export interface Transaction {
  id: string;
  user_id?: string;
  type: TransactionType;
  
  amount_usd: number;
  currency: string;
  
  // Robin Hood 20% allocation
  charity_pool_amount?: number;
  
  description?: string;
  payment_provider?: string;
  payment_id?: string;
  
  created_at: string;
}

// ============================================================
// UI & NAVIGATION
// ============================================================
export type RootStackParamList = {
  '(tabs)': undefined;
  '(auth)/login': undefined;
  '(auth)/register': undefined;
  '(auth)/onboarding': undefined;
  '(modals)/beverage-log': { type: HabitType };
  '(modals)/focus-session': undefined;
};
