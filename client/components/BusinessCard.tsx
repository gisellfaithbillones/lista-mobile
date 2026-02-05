import React from "react";
import { StyleSheet, View, Pressable, ImageBackground } from "react-native";
import { Image } from "expo-image";
import { Feather } from "@expo/vector-icons";
import Animated, {
  useAnimatedStyle,
  useSharedValue,
  withSpring,
} from "react-native-reanimated";

import { ThemedText } from "@/components/ThemedText";
import { useTheme } from "@/hooks/useTheme";
import { Spacing, BorderRadius, Shadows, Colors } from "@/constants/theme";
import { Business } from "@/data/models";
import { getCategoryName } from "@/data/categories";

interface BusinessCardProps {
  business: Business;
  onPress: () => void;
  variant?: "vertical" | "horizontal";
}

const AnimatedPressable = Animated.createAnimatedComponent(Pressable);

export function BusinessCard({ business, onPress, variant = "vertical" }: BusinessCardProps) {
  const { theme } = useTheme();
  const scale = useSharedValue(1);

  const animatedStyle = useAnimatedStyle(() => ({
    transform: [{ scale: scale.value }],
  }));

  const handlePressIn = () => {
    scale.value = withSpring(0.97, { damping: 15, stiffness: 150 });
  };

  const handlePressOut = () => {
    scale.value = withSpring(1, { damping: 15, stiffness: 150 });
  };

  const placeholderCover = require("../../assets/images/placeholder-cover.png");
  const placeholderLogo = require("../../assets/images/placeholder-logo.png");

  if (variant === "horizontal") {
    return (
      <AnimatedPressable
        onPress={onPress}
        onPressIn={handlePressIn}
        onPressOut={handlePressOut}
        style={[
          styles.horizontalCard,
          { backgroundColor: theme.backgroundDefault },
          Shadows.card,
          animatedStyle,
        ]}
      >
        <Image
          source={business.coverImageUrl ? { uri: business.coverImageUrl } : placeholderCover}
          style={styles.horizontalImage}
          contentFit="cover"
        />
        <View style={styles.horizontalContent}>
          <ThemedText type="h4" numberOfLines={1}>{business.name}</ThemedText>
          <ThemedText type="caption" style={{ color: theme.textSecondary }} numberOfLines={1}>
            {getCategoryName(business.categoryId)}
          </ThemedText>
          <View style={styles.locationRow}>
            <Feather name="map-pin" size={12} color={theme.textSecondary} />
            <ThemedText type="caption" style={[styles.locationText, { color: theme.textSecondary }]} numberOfLines={1}>
              {business.location.city}, {business.location.region}
            </ThemedText>
          </View>
          <View style={styles.ratingRow}>
            <Feather name="star" size={14} color={Colors.light.accent} />
            <ThemedText type="small" style={styles.ratingText}>
              {business.ratingAvg.toFixed(1)}
            </ThemedText>
            <ThemedText type="caption" style={{ color: theme.textSecondary }}>
              ({business.ratingCount})
            </ThemedText>
            {business.catersOutsideArea ? (
              <View style={[styles.badge, { backgroundColor: theme.primary }]}>
                <ThemedText type="caption" style={{ color: "#FFF" }}>Travels</ThemedText>
              </View>
            ) : null}
          </View>
        </View>
      </AnimatedPressable>
    );
  }

  return (
    <AnimatedPressable
      onPress={onPress}
      onPressIn={handlePressIn}
      onPressOut={handlePressOut}
      style={[
        styles.verticalCard,
        { backgroundColor: theme.backgroundDefault },
        Shadows.card,
        animatedStyle,
      ]}
    >
      <ImageBackground
        source={business.coverImageUrl ? { uri: business.coverImageUrl } : placeholderCover}
        style={styles.coverImage}
        imageStyle={styles.coverImageStyle}
      >
        <View style={styles.logoContainer}>
          <Image
            source={business.logoUrl ? { uri: business.logoUrl } : placeholderLogo}
            style={styles.logo}
            contentFit="cover"
          />
        </View>
      </ImageBackground>
      <View style={styles.cardContent}>
        <ThemedText type="h4" numberOfLines={1}>{business.name}</ThemedText>
        <ThemedText type="caption" style={{ color: theme.textSecondary }} numberOfLines={1}>
          {getCategoryName(business.categoryId)}
        </ThemedText>
        <View style={styles.ratingRow}>
          <Feather name="star" size={14} color={Colors.light.accent} />
          <ThemedText type="small" style={styles.ratingText}>
            {business.ratingAvg.toFixed(1)}
          </ThemedText>
          <ThemedText type="caption" style={{ color: theme.textSecondary }}>
            ({business.ratingCount})
          </ThemedText>
        </View>
        <View style={styles.locationRow}>
          <Feather name="map-pin" size={12} color={theme.textSecondary} />
          <ThemedText type="caption" style={[styles.locationText, { color: theme.textSecondary }]} numberOfLines={1}>
            {business.location.city}
          </ThemedText>
        </View>
      </View>
    </AnimatedPressable>
  );
}

const styles = StyleSheet.create({
  verticalCard: {
    width: 180,
    borderRadius: BorderRadius.lg,
    overflow: "hidden",
  },
  coverImage: {
    height: 100,
    justifyContent: "flex-end",
    alignItems: "flex-start",
    padding: Spacing.sm,
  },
  coverImageStyle: {
    borderTopLeftRadius: BorderRadius.lg,
    borderTopRightRadius: BorderRadius.lg,
  },
  logoContainer: {
    width: 44,
    height: 44,
    borderRadius: BorderRadius.full,
    backgroundColor: "#FFF",
    justifyContent: "center",
    alignItems: "center",
    ...Shadows.card,
  },
  logo: {
    width: 40,
    height: 40,
    borderRadius: BorderRadius.full,
  },
  cardContent: {
    padding: Spacing.md,
    gap: Spacing.xs,
  },
  ratingRow: {
    flexDirection: "row",
    alignItems: "center",
    gap: Spacing.xs,
    marginTop: Spacing.xs,
  },
  ratingText: {
    fontWeight: "600",
  },
  locationRow: {
    flexDirection: "row",
    alignItems: "center",
    gap: Spacing.xs,
  },
  locationText: {
    flex: 1,
  },
  horizontalCard: {
    flexDirection: "row",
    borderRadius: BorderRadius.lg,
    overflow: "hidden",
    marginBottom: Spacing.md,
  },
  horizontalImage: {
    width: 100,
    height: 100,
  },
  horizontalContent: {
    flex: 1,
    padding: Spacing.md,
    gap: Spacing.xs,
  },
  badge: {
    paddingHorizontal: Spacing.sm,
    paddingVertical: 2,
    borderRadius: BorderRadius.xs,
    marginLeft: "auto",
  },
});
