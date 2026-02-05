import React from "react";
import { StyleSheet, View } from "react-native";
import { Feather } from "@expo/vector-icons";

import { ThemedText } from "@/components/ThemedText";
import { Colors, Spacing } from "@/constants/theme";

interface RatingStarsProps {
  rating: number;
  count?: number;
  size?: number;
  showCount?: boolean;
}

export function RatingStars({
  rating,
  count,
  size = 16,
  showCount = true,
}: RatingStarsProps) {
  const fullStars = Math.floor(rating);
  const hasHalfStar = rating - fullStars >= 0.5;
  const emptyStars = 5 - fullStars - (hasHalfStar ? 1 : 0);

  return (
    <View style={styles.container}>
      {[...Array(fullStars)].map((_, i) => (
        <Feather key={`full-${i}`} name="star" size={size} color={Colors.light.accent} />
      ))}
      {hasHalfStar ? (
        <View style={styles.halfStarContainer}>
          <Feather name="star" size={size} color={Colors.light.accent} style={{ opacity: 0.3 }} />
        </View>
      ) : null}
      {[...Array(emptyStars)].map((_, i) => (
        <Feather key={`empty-${i}`} name="star" size={size} color={Colors.light.accent} style={{ opacity: 0.3 }} />
      ))}
      {showCount && count !== undefined ? (
        <ThemedText type="small" style={styles.count}>
          ({count})
        </ThemedText>
      ) : null}
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flexDirection: "row",
    alignItems: "center",
    gap: 2,
  },
  halfStarContainer: {
    position: "relative",
  },
  count: {
    marginLeft: Spacing.xs,
  },
});
