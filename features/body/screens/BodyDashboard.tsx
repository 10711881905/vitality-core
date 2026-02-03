import React, { useState } from 'react';
import { View, Text, ScrollView, SafeAreaView, TouchableOpacity } from 'react-native';
import { Trophy, Shield, Droplets, TrendingUp, Award, Flame } from 'lucide-react-native';
import { HydrationControl } from '../components/HydrationControl';

export const BodyDashboard = () => {
  const [currentWater, setCurrentWater] = useState(800);
  const [dailyTarget] = useState(2400);
  const [currentStreak, setCurrentStreak] = useState(7);
  const [virtualDrops, setVirtualDrops] = useState(3420);
  const [treeHealth, setTreeHealth] = useState(85);

  const handleAddWater = () => {
    const newAmount = currentWater + 200;
    setCurrentWater(newAmount);
    
    // Award virtual drops (100ml = 1 drop)
    const dropsEarned = 2;
    setVirtualDrops(virtualDrops + dropsEarned);

    // Check if daily goal completed
    if (newAmount >= dailyTarget && currentWater < dailyTarget) {
      // Goal completed! Bonus drops
      setVirtualDrops(virtualDrops + dropsEarned + 50);
      setCurrentStreak(currentStreak + 1);
    }
  };

  const progressPercent = Math.min(100, Math.round((currentWater / dailyTarget) * 100));

  return (
    <SafeAreaView className="flex-1 bg-zinc-950">
      <ScrollView className="flex-1" showsVerticalScrollIndicator={false}>
        {/* Header */}
        <View className="px-6 pt-6 pb-4">
          <View className="flex-row items-center justify-between mb-2">
            <View>
              <Text className="text-white text-3xl font-black tracking-tight">Vitality OS</Text>
              <Text className="text-cyan-400 text-sm font-semibold mt-1">Body Module • Day {currentStreak}</Text>
            </View>
            <View className="bg-cyan-500/10 px-4 py-2 rounded-full border border-cyan-500/30">
              <Text className="text-cyan-400 font-bold text-sm">DEMO MODE</Text>
            </View>
          </View>
        </View>

        {/* School Wars Banner */}
        <View className="mx-6 mb-6 bg-gradient-to-br from-amber-500/20 to-orange-500/20 rounded-2xl p-5 border border-amber-500/30">
          <View className="flex-row items-center justify-between">
            <View className="flex-row items-center gap-3">
              <View className="bg-amber-500/20 p-3 rounded-full">
                <Trophy size={24} color="#f59e0b" strokeWidth={2.5} />
              </View>
              <View>
                <Text className="text-amber-400 text-xs font-semibold uppercase tracking-widest">School Wars</Text>
                <Text className="text-white text-xl font-black mt-1">YTÜ vs İTÜ</Text>
                <Text className="text-zinc-400 text-xs mt-0.5">Champions League • Live</Text>
              </View>
            </View>
            <View className="items-end">
              <Text className="text-amber-400 text-2xl font-black">1,247</Text>
              <Text className="text-zinc-500 text-xs">your points</Text>
            </View>
          </View>
        </View>

        {/* Vitality Shield (Tree Health) */}
        <View className="mx-6 mb-6 bg-gradient-to-br from-emerald-500/20 to-cyan-500/20 rounded-2xl p-5 border border-emerald-500/30">
          <View className="flex-row items-center justify-between">
            <View className="flex-row items-center gap-3">
              <View className="bg-emerald-500/20 p-3 rounded-full">
                <Shield size={24} color="#10b981" strokeWidth={2.5} />
              </View>
              <View>
                <Text className="text-emerald-400 text-xs font-semibold uppercase tracking-widest">Vitality Shield</Text>
                <Text className="text-white text-xl font-black mt-1">Tree Health</Text>
                <Text className="text-zinc-400 text-xs mt-0.5">Protect your streak</Text>
              </View>
            </View>
            <View className="items-end">
              <Text className="text-emerald-400 text-2xl font-black">{treeHealth}%</Text>
              <Text className="text-zinc-500 text-xs">healthy</Text>
            </View>
          </View>
          
          {/* Health Bar */}
          <View className="mt-4 h-2 bg-zinc-800 rounded-full overflow-hidden">
            <View 
              className="h-full bg-gradient-to-r from-emerald-500 to-cyan-500 rounded-full"
              style={{ width: `${treeHealth}%` }}
            />
          </View>
        </View>

        {/* Main Hydration Control */}
        <HydrationControl
          onAddWater={handleAddWater}
          currentAmount={currentWater}
          targetAmount={dailyTarget}
        />

        {/* Stats Grid */}
        <View className="px-6 mt-6 gap-4">
          {/* Current Streak */}
          <View className="bg-zinc-900 rounded-2xl p-5 border border-zinc-800">
            <View className="flex-row items-center justify-between">
              <View className="flex-row items-center gap-3">
                <View className="bg-orange-500/20 p-3 rounded-full">
                  <Flame size={24} color="#f97316" strokeWidth={2.5} />
                </View>
                <View>
                  <Text className="text-zinc-400 text-sm font-medium">Current Streak</Text>
                  <Text className="text-white text-3xl font-black mt-1">{currentStreak} days</Text>
                </View>
              </View>
              <View className="bg-zinc-800 px-4 py-2 rounded-full">
                <Text className="text-orange-400 text-xs font-semibold">🔥 ON FIRE</Text>
              </View>
            </View>
          </View>

          {/* Virtual Drops */}
          <View className="bg-zinc-900 rounded-2xl p-5 border border-zinc-800">
            <View className="flex-row items-center justify-between">
              <View className="flex-row items-center gap-3">
                <View className="bg-cyan-500/20 p-3 rounded-full">
                  <Droplets size={24} color="#06b6d4" strokeWidth={2.5} />
                </View>
                <View>
                  <Text className="text-zinc-400 text-sm font-medium">Virtual Drops</Text>
                  <Text className="text-white text-3xl font-black mt-1">{virtualDrops.toLocaleString()}</Text>
                </View>
              </View>
              <View className="bg-cyan-500/10 px-4 py-2 rounded-full border border-cyan-500/30">
                <Text className="text-cyan-400 text-xs font-semibold">Robin Hood ❤️</Text>
              </View>
            </View>
            <Text className="text-zinc-500 text-xs mt-3">
              Your drops are funding water wells in Africa
            </Text>
          </View>

          {/* Weekly Progress */}
          <View className="bg-zinc-900 rounded-2xl p-5 border border-zinc-800">
            <View className="flex-row items-center justify-between mb-4">
              <View className="flex-row items-center gap-2">
                <Award size={20} color="#10b981" strokeWidth={2.5} />
                <Text className="text-white text-lg font-bold">This Week</Text>
              </View>
              <Text className="text-zinc-400 text-sm">6/7 days</Text>
            </View>

            {/* Weekly Bar Chart */}
            <View className="flex-row gap-1.5 items-end h-24">
              {[95, 100, 88, 100, 100, 70, progressPercent].map((percent, i) => (
                <View key={i} className="flex-1 justify-end">
                  <View
                    className={`w-full rounded-t-lg ${
                      percent >= 100 ? 'bg-emerald-500' : percent >= 70 ? 'bg-cyan-500' : 'bg-zinc-700'
                    }`}
                    style={{ height: `${Math.min(percent, 100)}%` }}
                  />
                  <Text className="text-zinc-600 text-xs text-center mt-2">
                    {['M', 'T', 'W', 'T', 'F', 'S', 'S'][i]}
                  </Text>
                </View>
              ))}
            </View>
          </View>

          {/* Bio-Hack Tip */}
          <View className="bg-gradient-to-br from-cyan-500/10 to-emerald-500/10 rounded-2xl p-5 border border-cyan-500/30 mb-6">
            <Text className="text-cyan-400 font-bold text-sm mb-2">💡 Bio-Hack Tip</Text>
            <Text className="text-zinc-300 text-sm leading-relaxed">
              Drink 2 glasses of water immediately after waking up. Your body has been dehydrated for 8 hours—this is the perfect time to rehydrate!
            </Text>
          </View>
        </View>
      </ScrollView>
    </SafeAreaView>
  );
};
