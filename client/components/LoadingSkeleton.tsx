import React, { useEffect } from "react";
import { StyleSheet, View, ViewStyle } from "react-native";
import Animated, {
  useSharedValue,
  useAnimatedStyle,
  withRepeat,
  withTiming,
  interpolate,
} from "react-native-reanimated";

import { useTheme } from "@/hooks/useTheme";
import { BorderRadius, Spacing } from "@/constants/theme";

interface LoadingSkeletonProps {
  width?: number | string;
  height?: number;
  borderRadius?: number;
  style?: ViewStyle;
}

export function LoadingSkeleton({
  width = "100%",
  height = 20,
  borderRadius = BorderRadius.sm,
  style,
}: LoadingSkeletonProps) {
  const { theme } = useTheme();
  const shimmerValue = useSharedValue(0);

  useEffect(() => {
    shimmerValue.value = withRepeat(
      withTiming(1, { duration: 1000 }),
      -1,
      true
    );
  }, []);

  const animatedStyle = useAnimatedStyle(() => ({
    opacity: interpolate(shimmerValue.value, [0, 1], [0.3, 0.7]),
  }));

  return (
    <Animated.View
      style={[
        {
          width: width as any,
          height,
          borderRadius,
          backgroundColor: theme.border,
        },
        animatedStyle,
        style,
      ]}
    />
  );
}

export function BusinessCardSkeleton() {
  return (
    <View style={styles.cardSkeleton}>
      <LoadingSkeleton height={100} borderRadius={BorderRadius.lg} />
      <View style={styles.cardContent}>
        <LoadingSkeleton height={20} width="80%" />
        <LoadingSkeleton height={14} width="50%" />
        <LoadingSkeleton height={14} width="60%" />
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  cardSkeleton: {
    width: 180,
    borderRadius: BorderRadius.lg,
    overflow: "hidden",
  },
  cardContent: {
    padding: Spacing.md,
    gap: Spacing.sm,
  },
});
