# 🧬 BODY MODULE (Bio-Intelligence)

**"Your Body, Your Data, Your Control."**

## PURPOSE
Kullanıcının hidrasyon hedeflerini kişiselleştirip takip eder. Diüretik içecekleri (kahve, alkol) algılayarak akıllı telafi önerir.

---

## KEY FEATURES (MVP Phase 1)

### 1. Smart Hydration Target
- **Algorithm:** `target_ml = (weight_kg * 35) + weather_adjustment`
- Kilo/boy/hava durumu ile dinamik hedef belirleme
- Circadian Sync: Gece bildirimleri kapatma

### 2. Beverage Logic (Penalty System)
- **COFFEE/ALCOHOL tüketimi → +200ml telafi**
- Ekranda uyarı: "Kahve içtin, vücuttan su atıldı! +200ml telafi et."
- Database: `habits` table'da `triggers_penalty = TRUE`

### 3. Daily Tracking UI
- Günlük su tüketimi progress bar
- Hızlı giriş: 250ml, 500ml, Custom amount
- Animasyonlu su bardağı filling effect

---

## FOLDER STRUCTURE

```
features/body/
├── screens/
│   ├── HydrationHomeScreen.tsx      # Ana ekran (progress bar, quick log)
│   ├── BeverageLogModal.tsx         # Kahve/alkol girişi modal
│   └── WeeklyStatsScreen.tsx        # Haftalık istatistikler
├── components/
│   ├── WaterGlassAnimation.tsx      # Animated water cup
│   ├── PenaltyAlert.tsx             # Diuretic penalty warning
│   └── DailyTargetCard.tsx          # Target display card
├── hooks/
│   ├── useHydrationTarget.ts        # Calculate daily target
│   └── useWaterLog.ts               # Log water intake to Supabase
└── utils/
    ├── hydrationAlgorithm.ts        # Smart target calculation
    └── penaltyCalculator.ts         # Diuretic penalty logic
```

---

## DATABASE INTERACTION

### Habits Table (Water/Coffee/Alcohol)
```typescript
// Log water intake
await supabase.from('habits').insert({
  user_id: userId,
  type: 'WATER',
  amount_ml: 250,
  virtual_drops_earned: 10,
  points_earned: 5,
});

// Log coffee (with penalty)
await supabase.from('habits').insert({
  user_id: userId,
  type: 'COFFEE',
  amount_ml: 200,
  triggers_penalty: true,
  penalty_amount_ml: 200, // Added to daily target
});
```

### Update Daily Target
```typescript
// After coffee intake
const newTarget = currentTarget + 200;
await supabase.from('profiles')
  .update({ daily_water_target_ml: newTarget })
  .eq('id', userId);
```

---

## GAMIFICATION RULES

- **Water Intake → Virtual Drops:**
  - 100ml = 1 Virtual Drop
  - Günlük hedefi tamamla = +50 bonus drops

- **School Wars Points:**
  - Günlük hedefi tamamla = +10 points (university'e ekle)

---

## UI/UX GUIDELINES

- **Colors:**
  - Water: Cyan-500 (#06b6d4)
  - Coffee: Amber-500 (#f59e0b)
  - Alcohol: Red-500 (#ef4444)

- **Animations:**
  - Water log → Ripple effect
  - Penalty alert → Shake animation

- **Mobile-First:**
  - Large tap targets (min 44x44 dp)
  - One-handed reachability (bottom navigation)

---

## TODO (MVP Phase 1)
- [ ] HydrationHomeScreen.tsx (Main UI)
- [ ] WaterGlassAnimation.tsx (Visual feedback)
- [ ] BeverageLogModal.tsx (Coffee/Alcohol entry)
- [ ] useHydrationTarget.ts (Smart algorithm)
- [ ] Supabase integration (log habits)
- [ ] Daily target update after penalty

---

## NEXT STEPS (Phase 2)
- Weather API integration (adjust target by temperature)
- Wearable sync (Apple Watch, Samsung Health)
- Hydration reminders (push notifications)
