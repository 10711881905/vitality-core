# ⚔️ SCHOOL WARS (The Viral Engine)

**"Your University, Your Pride, Your Battle."**

## PURPOSE
Üniversite rekabeti ile viral büyüme sağlar. Fairness algoritması ile büyük/küçük okul adaletini korur.

---

## KEY FEATURES (MVP Phase 1)

### 1. University Selection & Verification
- Kullanıcı üniversite seçer
- `.edu` emaili ile doğrulama (Phase 1'de opsiyonel)
- Profilde university badge gösterilir

### 2. Live Leaderboard
- **Global Leaderboard:** Tüm üniversiteler
- **League Leaderboard:** Champions/Europa League
- Real-time sıralama (weighted_score bazlı)

### 3. Fairness Algorithm (CRITICAL!)
```
weighted_score = (total_points / active_warriors) * log10(active_warriors + 10)
```
- **Neden Gerekli?** Büyük üniversiteler sadece sayıca üstün olmasın.
- **Nasıl Çalışır?**
  - Küçük okul (100 aktif user, 10,000 puan) → Score: 200
  - Büyük okul (10,000 aktif user, 100,000 puan) → Score: 40
  - Kalite (user başına puan) + Miktar dengelenir.

### 4. Point Earning
- Su içme: +5 points
- Focus tamamlama: +15 points
- Daily goal complete: +10 points

---

## FOLDER STRUCTURE

```
features/school-wars/
├── screens/
│   ├── LeaderboardScreen.tsx        # Ana leaderboard (global/league)
│   ├── UniversityProfileScreen.tsx  # Üniversite detay sayfası
│   └── MyContributionScreen.tsx     # Kullanıcının katkısı
├── components/
│   ├── LeaderboardRow.tsx           # Skor tablosu satırı
│   ├── UniversityBadge.tsx          # Üniversite logosu + adı
│   ├── RankMedal.tsx                # 1st/2nd/3rd medal icons
│   └── LiveTicker.tsx               # Kayan yazı (NBA style)
├── hooks/
│   ├── useLeaderboard.ts            # Fetch leaderboard data
│   └── useUniversityStats.ts        # Fetch university details
└── utils/
    ├── weightedScoreCalculator.ts   # Fairness algorithm
    └── rankFormatter.ts             # 1st, 2nd, 3rd formatter
```

---

## DATABASE INTERACTION

### Get Global Leaderboard
```typescript
const { data: leaderboard } = await supabase
  .from('leaderboard_global')
  .select('*')
  .order('weighted_score', { ascending: false })
  .limit(50);
```

### Get User's University
```typescript
const { data: profile } = await supabase
  .from('profiles')
  .select('university_id, universities(*)')
  .eq('id', userId)
  .single();
```

### Update University Points (Automatic)
```typescript
// Triggered automatically when habit is logged (via database trigger)
// See schema.sql: trigger_update_university_points
```

### Select University (Onboarding)
```typescript
await supabase.from('profiles')
  .update({ 
    university_id: selectedUniId,
    is_student: true,
    student_email: eduEmail, // Optional verification
  })
  .eq('id', userId);

// Increment active_warriors count
await supabase.rpc('increment_active_warriors', { uni_id: selectedUniId });
```

---

## FAIRNESS ALGORITHM (Weighted Score)

### Formula Breakdown
```typescript
// Example 1: Small but active university
const smallUni = {
  active_warriors: 100,
  total_points: 10000,
};
const score1 = (10000 / 100) * Math.log10(100 + 10);
// score1 = 100 * 2.04 = 204

// Example 2: Large but average university
const largeUni = {
  active_warriors: 10000,
  total_points: 100000,
};
const score2 = (100000 / 10000) * Math.log10(10000 + 10);
// score2 = 10 * 4 = 40

// Winner: Small but active uni (204 > 40)
```

### Why `log10(active_warriors + 10)`?
- **Problem:** Lineer çarpan büyük okullara çok avantaj verir.
- **Solution:** Logaritma, kullanıcı sayısının etkisini yumuşatır.
- **+10:** 0 kullanıcılı okulda log(0) hatası olmasın.

---

## LEAGUE SYSTEM (Phase 2 - Not MVP)

### Tier Structure
- **VCL (Champions League):** Top 36 universities
- **VEL (Europa League):** Next 64 universities

### Promotion/Relegation
- Her ay sonu:
  - Top 4 from VEL → VCL'ye yükselir
  - Bottom 4 from VCL → VEL'e düşer

---

## GAMIFICATION RULES

### University Pride
- Her kullanıcı üniversitesine puan kazandırır
- Leaderboard'da yükselme → Community heyecanı

### Rewards (Phase 2)
- Winning university → Sponsorlu kahve partisi
- Top 3 → Social media'da featured

### Psychological Hooks
- **Rivalry:** "YTÜ 1. sırada, İTÜ 3. sırada!"
- **FOMO:** "Arkadaşların puan kasıyor, sen neredesin?"
- **Live Updates:** "İTÜ atağa kalktı! Şu an 2. sırada!"

---

## UI/UX GUIDELINES

- **Colors:**
  - 1st Place: Gold (#fbbf24)
  - 2nd Place: Silver (#d1d5db)
  - 3rd Place: Bronze (#f59e0b)

- **Animations:**
  - Rank change → Slide up/down animation
  - New points earned → +5 floating text

- **Mobile-First:**
  - Swipe left/right: Global ↔ League leaderboard
  - Pull-to-refresh for real-time updates

---

## TODO (MVP Phase 1)
- [ ] LeaderboardScreen.tsx (Global leaderboard)
- [ ] LeaderboardRow.tsx (University row with score)
- [ ] UniversityBadge.tsx (Logo + name display)
- [ ] useLeaderboard.ts (Fetch data)
- [ ] University selection flow (onboarding)
- [ ] Seed 8 Turkish universities (YTÜ, İTÜ, ODTÜ, etc.)

---

## NEXT STEPS (Phase 2)
- League system (VCL/VEL with promotion/relegation)
- Live Ticker (NBA-style scrolling updates)
- "Clutch Time" (random x2 point hours)
- University profile pages (stats, history, top warriors)
