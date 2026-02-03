# ❤️ SOUL MODULE (Robin Hood Engine)

**"Heal Yourself, Heal the World."**

## PURPOSE
Kullanıcının günlük alışkanlıklarını (su içme, odaklanma) gerçek hayır faaliyetlerine dönüştürür. Sanal Damla → Gerçek Bağış mekanizması.

---

## KEY FEATURES (MVP Phase 1)

### 1. Virtual Drops System
- Her healthy action → Virtual Drops kazanır
- Örnek:
  - 100ml su = 1 drop
  - 25 min focus = 50 drops
- Drops → USD dönüşümü (backend logic)

### 2. Charity Project Display
- **Visual Charity Map:** Hangi su kuyusu projesine destek oluyorsun?
- **Progress Stages:**
  - Planning → Buying Cement → Drilling → Water Flowing → Completed
- Gerçek fotoğraflar ve koordinatlar

### 3. Transparency Dashboard
- "Senin dropların nereye gitti?"
- Lifetime contribution (ml, USD)
- Aktif proje durumu (progress bar)

---

## FOLDER STRUCTURE

```
features/soul/
├── screens/
│   ├── SoulHomeScreen.tsx           # Ana ekran (drops, aktif proje)
│   ├── CharityMapScreen.tsx         # Haritada kuyular
│   └── ContributionHistoryScreen.tsx # Geçmiş bağışlar
├── components/
│   ├── VirtualDropsCounter.tsx      # Animated drops display
│   ├── CharityProjectCard.tsx       # Proje kartı (stage, progress)
│   ├── ProgressStageVisual.tsx      # Gamified supply chain
│   └── ContributionBadge.tsx        # Lifetime badge
├── hooks/
│   ├── useVirtualDrops.ts           # Get user's drops
│   └── useCharityProjects.ts        # Fetch active projects
└── utils/
    ├── dropConversionRate.ts        # Drops → USD formula
    └── contributionCalculator.ts    # User's impact calculation
```

---

## DATABASE INTERACTION

### Award Virtual Drops (Automatic Trigger)
```typescript
// Triggered automatically when habit is logged (via database trigger)
// See schema.sql: trigger_award_drops
```

### Fetch User's Drops
```typescript
const { data: profile } = await supabase
  .from('profiles')
  .select('virtual_drops, total_charity_contribution_ml')
  .eq('id', userId)
  .single();
```

### Get Active Charity Projects
```typescript
const { data: projects } = await supabase
  .from('charity_projects')
  .select('*')
  .neq('stage', 'COMPLETED')
  .order('created_at', { ascending: false });
```

### Log Contribution (Backend Job)
```typescript
// This runs as a cron job (e.g., daily at midnight)
// Converts accumulated Virtual Drops → USD
const conversionRate = 1000; // 1000 drops = $1 USD

const usdAmount = (user.virtual_drops / conversionRate) * 0.20; // 20% allocation

await supabase.from('user_contributions').insert({
  user_id: userId,
  project_id: activeProject.id,
  virtual_drops_contributed: user.virtual_drops,
  usd_equivalent: usdAmount,
});

// Update project funding
await supabase.from('charity_projects')
  .update({ current_amount_usd: project.current_amount_usd + usdAmount })
  .eq('id', activeProject.id);
```

---

## ROBIN HOOD ENGINE FORMULA

### Drop → USD Conversion
```typescript
// Base conversion rate
const BASE_RATE = 1000; // 1000 drops = $1 USD

// User's contribution (20% of revenue)
const userContribution = (virtualDrops / BASE_RATE) * CHARITY_ALLOCATION_PERCENT;

// Example:
// User earned 5000 drops
// 5000 / 1000 = $5 equivalent
// $5 * 0.20 = $1 goes to charity pool
```

### Revenue Allocation (The 20% Rule)
```
Total Revenue (from LTD, Ads, Subscriptions)
↓
20% → Charity Pool (Hard Allocation)
80% → Operations, Growth, Team
```

---

## GAMIFICATION RULES

### Drop Multipliers
- **Daily Streak Bonus:**
  - 7 days = 1.5x multiplier
  - 30 days = 2x multiplier

- **School Wars Bonus:**
  - University in Champions League = 1.2x multiplier

### Badges & Achievements
- **Seedling:** 10,000 drops contributed
- **Sapling:** 50,000 drops contributed
- **Oak Tree:** 100,000 drops contributed
- **Life Giver:** Funded 1 complete well ($5,000)

---

## TRANSPARENCY FEATURES

### Project Stages (Gamified Supply Chain)
```typescript
type Stage = 
  | 'PLANNING'        // "We're surveying the location..."
  | 'BUYING_CEMENT'   // "Materials being purchased..."
  | 'DRILLING'        // "Drilling in progress! 45% done."
  | 'WATER_FLOWING'   // "Water is flowing! Testing quality..."
  | 'COMPLETED'       // "Well completed! 1,000 people served."
```

### Visual Assets
- Each stage → Custom illustration
- Completion photo → Real photo from NGO partner

---

## UI/UX GUIDELINES

- **Colors:**
  - Drops: Cyan-400 (#22d3ee) with glow effect
  - Charity: Emerald-500 (#10b981) for positive impact

- **Animations:**
  - Drop counter → Odometer-style rolling numbers
  - Project progress → Smooth fill animation

- **Emotional Tone:**
  - Warm, empowering, non-preachy
  - "Sen su içtin, Afrika'da bir çocuk su içecek."

---

## TODO (MVP Phase 1)
- [ ] SoulHomeScreen.tsx (Drops display, active project)
- [ ] VirtualDropsCounter.tsx (Animated counter)
- [ ] CharityProjectCard.tsx (Progress visual)
- [ ] useVirtualDrops.ts (Fetch user drops)
- [ ] useCharityProjects.ts (Fetch projects)
- [ ] Seed 1-2 real charity projects in DB

---

## NEXT STEPS (Phase 2)
- Global charity map (interactive)
- "Gift Drops" feature (send drops to friends)
- Corporate matching (B2B sponsors double user drops)
