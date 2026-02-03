import React, { useEffect } from 'react';
import { View, Text, TouchableOpacity } from 'react-native';
import { Droplets } from 'lucide-react-native';
import Animated, { useSharedValue, useAnimatedStyle, withSpring, withRepeat, withSequence } from 'react-native-reanimated';

interface Props {
  onAddWater: () => void;
  currentAmount: number;
  targetAmount: number;
}

export const HydrationControl = ({ onAddWater, currentAmount, targetAmount }: Props) => {
  const scale = useSharedValue(1);

  useEffect(() => {
    scale.value = withRepeat(
      withSequence(
        withSpring(1.05, { damping: 100, stiffness: 10 }),
        withSpring(1, { damping: 100, stiffness: 10 })
      ),
      -1,
      true
    );
  }, []);

  const animatedStyle = useAnimatedStyle(() => ({
    transform: [{ scale: scale.value }],
  }));

  const percentage = Math.min(100, Math.round((currentAmount / targetAmount) * 100));

  return (
    <View className="items-center justify-center py-10">
      <Animated.View style={animatedStyle} className="relative items-center justify-center">
        <TouchableOpacity
          activeOpacity={0.7}
          onPress={onAddWater}
          className="w-48 h-48 bg-cyan-500/10 rounded-full border-4 border-cyan-400 items-center justify-center shadow-lg shadow-cyan-500/50"
        >
          <Droplets size={48} color="#22d3ee" strokeWidth={2.5} />
          <Text className="text-cyan-100 text-3xl font-bold mt-2">+200ml</Text>
          <Text className="text-cyan-500/60 text-xs uppercase tracking-widest mt-1">Tap to Drink</Text>
        </TouchableOpacity>
        <View className="absolute -z-10 w-56 h-56 bg-cyan-500/20 rounded-full blur-2xl" />
      </Animated.View>

      <View className="mt-8 items-center">
        <Text className="text-zinc-400 text-lg font-medium">Daily Hydration</Text>
        <Text className="text-4xl font-black text-white mt-1">
          {currentAmount} <Text className="text-zinc-500 text-xl">/ {targetAmount}ml</Text>
        </Text>
        <Text className="text-cyan-400 font-bold text-lg mt-2">{percentage}% Completed</Text>
      </View>
    </View>
  );
};
