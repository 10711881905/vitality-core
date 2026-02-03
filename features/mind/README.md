# 🧠 MIND MODULE (Cultural Focus)

**"Teleport Your Mind, One Session at a Time."**

## PURPOSE
Kültürel temalı Pomodoro seansları ile derin odaklanma sağlar. Strict Mode ile ceza/ödül sistemi entegre eder.

---

## KEY FEATURES (MVP Phase 1)

### 1. Cultural Pomodoro
**4 Tema (Milletlere Özel):**
- **Turkish Tea House:** Yağmur sesi, ince belli bardak tıkırtısı, vapur sesi.
- **Japanese Zen Garden:** Bambu su sesi, sakura yaprakları, sessizlik.
- **NYC Loft:** Lo-Fi beats, mekanik klavye sesi, şehir ambiyansı.
- **German Clockwork:** Mekanik saat, disiplin odaklı minimal ses.

### 2. Strict Mode (The Stake)
- **Aktif:** Seansı yarıda bırakmak yasak.
- **Penalty:** Uygulamadan çıkılırsa:
  - Vitality Tree'nin `tree_health` -20 puan azalır.
  - Seri (streak) bozulur.
- **Recovery:** Reklam izleyerek ağacı kurtarabilir.

### 3. Focus Session Tracking
- Oturum süresi: 15, 25, 45, 60 dakika.
- Ekranda: Kalan süre, tema görseli, "Quit" butonu (Strict Mode'da disabled).

---

## FOLDER STRUCTURE

```
features/mind/
├── screens/
│   ├── FocusHomeScreen.tsx          # Tema seçimi ekranı
│   ├── ActiveSessionScreen.tsx      # Aktif oturum (timer, ambient)
│   └── SessionHistoryScreen.tsx     # Geçmiş oturumlar
├── components/
│   ├── ThemeCard.tsx                # Tema seçim kartı
│   ├── FocusTimer.tsx               # Circular timer animation
│   ├── StrictModeToggle.tsx         # Strict Mode switch
│   └── RecoveryAdModal.tsx          # Ağaç kurtarma reklamı
├── hooks/
│   ├── useFocusSession.ts           # Start/end session logic
│   └── useAmbientSound.ts           # Play theme sounds
└── utils/
    ├── treeHealthCalculator.ts      # Tree damage logic
    └── sessionValidator.ts          # Detect early exit
```

---

## DATABASE INTERACTION

### Focus Sessions Table
```typescript
// Start session
const { data } = await supabase.from('focus_sessions').insert({
  user_id: userId,
  theme: 'TURKISH_TEAHOUSE',
  planned_duration_minutes: 25,
  strict_mode_enabled: true,
  status: 'ACTIVE',
  started_at: new Date().toISOString(),
});

// End session (completed)
await supabase.from('focus_sessions')
  .update({
    status: 'COMPLETED',
    actual_duration_minutes: 25,
    ended_at: new Date().toISOString(),
  })
  .eq('id', sessionId);

// Early exit (failed)
await supabase.from('focus_sessions')
  .update({
    status: 'FAILED',
    tree_damage: 20,
    ended_at: new Date().toISOString(),
  })
  .eq('id', sessionId);

// Update tree health
await supabase.from('profiles')
  .update({ tree_health: profile.tree_health - 20 })
  .eq('id', userId);
```

---

## STRICT MODE LOGIC

### Penalty Trigger
```typescript
// If user exits app during active session
AppState.addEventListener('change', (state) => {
  if (state === 'background' && session.strict_mode_enabled) {
    // Apply penalty
    applyTreeDamage(sessionId, 20);
    showRecoveryModal();
  }
});
```

### Recovery Mechanism
```typescript
// Watch ad to recover
const watchRecoveryAd = async () => {
  // Show ad (e.g., AdMob)
  await showInterstitialAd();
  
  // Restore tree health
  await supabase.from('focus_sessions')
    .update({ 
      status: 'RECOVERED',
      recovery_ad_watched: true,
      tree_damage: 0,
    })
    .eq('id', sessionId);
  
  // Restore tree health
  await supabase.from('profiles')
    .update({ tree_health: profile.tree_health + 20 })
    .eq('id', userId);
};
```

---

## GAMIFICATION RULES

- **Completed Session → Virtual Drops:**
  - 15 min = +25 drops
  - 25 min = +50 drops
  - 60 min = +150 drops

- **School Wars Points:**
  - Completed session = +15 points

- **Streak Bonus:**
  - 7 gün üst üste focus = +100 bonus drops

---

## THEME ASSETS

### Audio Files (assets/sounds/)
- `turkish-teahouse-rain.mp3`
- `japanese-zen-bamboo.mp3`
- `nyc-loft-lofi.mp3`
- `german-clockwork-ticking.mp3`

### Visual Assets (assets/images/)
- `theme-turkish-bg.png` (Çay bardağı, İstanbul manzarası)
- `theme-japanese-bg.png` (Zen bahçesi, sakura)
- `theme-nyc-bg.png` (Loft, pencere, gece)
- `theme-german-bg.png` (Mekanik saat, minimal)

---

## TODO (MVP Phase 1)
- [ ] FocusHomeScreen.tsx (Theme selection)
- [ ] ActiveSessionScreen.tsx (Timer + ambient sound)
- [ ] FocusTimer.tsx (Circular progress animation)
- [ ] StrictModeToggle.tsx (Enable/disable)
- [ ] useFocusSession.ts (Start/end/fail logic)
- [ ] RecoveryAdModal.tsx (Ad integration)
- [ ] Tree health penalty system

---

## NEXT STEPS (Phase 2)
- Advanced themes (Uzay İstasyonu, Orta Çağ Kalesi)
- AI-generated ambient soundscapes
- Team Focus (arkadaşlarla birlikte odaklanma)
