import React, { useState, useEffect, useCallback } from "react";
import { StyleSheet, View, ScrollView, Pressable } from "react-native";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import { useHeaderHeight } from "@react-navigation/elements";
import { useNavigation, useRoute, RouteProp } from "@react-navigation/native";
import { NativeStackNavigationProp } from "@react-navigation/native-stack";
import { Image } from "expo-image";
import { Feather } from "@expo/vector-icons";
import * as Haptics from "expo-haptics";

import { ThemedText } from "@/components/ThemedText";
import { RatingStars } from "@/components/RatingStars";
import { useTheme } from "@/hooks/useTheme";
import { Spacing, BorderRadius, Shadows } from "@/constants/theme";
import { Business } from "@/data/models";
import { getCategoryName } from "@/data/categories";
import { getBusinessById } from "@/data/repository";
import { RootStackParamList } from "@/navigation/RootStackNavigator";

type NavigationProp = NativeStackNavigationProp<RootStackParamList>;
type RouteProps = RouteProp<RootStackParamList, "ProviderDashboard">;

interface QuickAction {
  icon: keyof typeof Feather.glyphMap;
  label: string;
  color: string;
  onPress: () => void;
}

export default function ProviderDashboardScreen() {
  const insets = useSafeAreaInsets();
  const headerHeight = useHeaderHeight();
  const { theme } = useTheme();
  const navigation = useNavigation<NavigationProp>();
  const route = useRoute<RouteProps>();
  const { businessId } = route.params;

  const [business, setBusiness] = useState<Business | null>(null);

  const loadData = useCallback(async () => {
    const biz = await getBusinessById(businessId);
    setBusiness(biz || null);
  }, [businessId]);

  useEffect(() => {
    loadData();
  }, [loadData]);

  const handleViewBusiness = () => {
    navigation.navigate("BusinessProfile", { businessId });
  };

  const handleEditBusiness = () => {
    navigation.navigate("CreateBusiness", { businessId });
  };

  const handleAddService = () => {
    Haptics.notificationAsync(Haptics.NotificationFeedbackType.Warning);
  };

  const handleAddPortfolio = () => {
    Haptics.notificationAsync(Haptics.NotificationFeedbackType.Warning);
  };

  const handleCreatePost = () => {
    Haptics.notificationAsync(Haptics.NotificationFeedbackType.Warning);
  };

  const quickActions: QuickAction[] = [
    { icon: "edit-2", label: "Edit Business", color: theme.primary, onPress: handleEditBusiness },
    { icon: "plus-circle", label: "Add Service", color: "#48BB78", onPress: handleAddService },
    { icon: "image", label: "Add Portfolio", color: "#9F7AEA", onPress: handleAddPortfolio },
    { icon: "edit-3", label: "Create Post", color: "#ED8936", onPress: handleCreatePost },
  ];

  const placeholderLogo = require("../../assets/images/placeholder-logo.png");
  const placeholderCover = require("../../assets/images/placeholder-cover.png");

  if (!business) {
    return (
      <View style={[styles.container, { backgroundColor: theme.backgroundRoot }]} />
    );
  }

  return (
    <ScrollView
      style={[styles.container, { backgroundColor: theme.backgroundRoot }]}
      contentContainerStyle={{
        paddingTop: headerHeight + Spacing.lg,
        paddingBottom: insets.bottom + Spacing.xl,
        paddingHorizontal: Spacing.lg,
      }}
    >
      <Pressable
        onPress={handleViewBusiness}
        style={[styles.businessCard, { backgroundColor: theme.backgroundDefault }, Shadows.card]}
      >
        <Image
          source={business.coverImageUrl ? { uri: business.coverImageUrl } : placeholderCover}
          style={styles.coverImage}
          contentFit="cover"
        />
        <View style={styles.businessCardContent}>
          <View style={styles.logoRow}>
            <Image
              source={business.logoUrl ? { uri: business.logoUrl } : placeholderLogo}
              style={styles.logo}
              contentFit="cover"
            />
            <View style={styles.businessInfo}>
              <ThemedText type="h3">{business.name}</ThemedText>
              <ThemedText type="caption" style={{ color: theme.textSecondary }}>
                {getCategoryName(business.categoryId)}
              </ThemedText>
            </View>
          </View>
          <View style={styles.statsRow}>
            <RatingStars rating={business.ratingAvg} count={business.ratingCount} size={14} />
            <View style={styles.locationBadge}>
              <Feather name="map-pin" size={12} color={theme.textSecondary} />
              <ThemedText type="caption" style={{ color: theme.textSecondary }}>
                {business.location.city}
              </ThemedText>
            </View>
          </View>
        </View>
        <View style={styles.viewButton}>
          <ThemedText type="small" style={{ color: theme.primary }}>
            View Profile
          </ThemedText>
          <Feather name="chevron-right" size={16} color={theme.primary} />
        </View>
      </Pressable>

      <ThemedText type="h2" style={styles.sectionTitle}>
        Quick Actions
      </ThemedText>

      <View style={styles.actionsGrid}>
        {quickActions.map((action, index) => (
          <Pressable
            key={index}
            onPress={action.onPress}
            style={[styles.actionCard, { backgroundColor: theme.backgroundDefault }, Shadows.card]}
          >
            <View style={[styles.actionIcon, { backgroundColor: `${action.color}15` }]}>
              <Feather name={action.icon} size={24} color={action.color} />
            </View>
            <ThemedText type="small" style={styles.actionLabel}>
              {action.label}
            </ThemedText>
          </Pressable>
        ))}
      </View>

      <ThemedText type="h2" style={styles.sectionTitle}>
        Statistics
      </ThemedText>

      <View style={[styles.statsCard, { backgroundColor: theme.backgroundDefault }, Shadows.card]}>
        <View style={styles.statItem}>
          <Feather name="eye" size={24} color={theme.primary} />
          <ThemedText type="h2">1,234</ThemedText>
          <ThemedText type="caption" style={{ color: theme.textSecondary }}>
            Profile Views
          </ThemedText>
        </View>
        <View style={[styles.statDivider, { backgroundColor: theme.border }]} />
        <View style={styles.statItem}>
          <Feather name="heart" size={24} color="#E53E3E" />
          <ThemedText type="h2">89</ThemedText>
          <ThemedText type="caption" style={{ color: theme.textSecondary }}>
            Favorites
          </ThemedText>
        </View>
        <View style={[styles.statDivider, { backgroundColor: theme.border }]} />
        <View style={styles.statItem}>
          <Feather name="message-circle" size={24} color="#48BB78" />
          <ThemedText type="h2">45</ThemedText>
          <ThemedText type="caption" style={{ color: theme.textSecondary }}>
            Inquiries
          </ThemedText>
        </View>
      </View>

      <ThemedText type="h2" style={styles.sectionTitle}>
        Recent Reviews
      </ThemedText>

      <View style={[styles.reviewsPlaceholder, { backgroundColor: theme.backgroundDefault }, Shadows.card]}>
        <Feather name="star" size={32} color={theme.textSecondary} />
        <ThemedText type="body" style={{ color: theme.textSecondary }}>
          {business.ratingCount} reviews
        </ThemedText>
        <Pressable
          onPress={() => navigation.navigate("Reviews", { businessId })}
          style={styles.viewAllButton}
        >
          <ThemedText type="small" style={{ color: theme.primary }}>
            View All Reviews
          </ThemedText>
        </Pressable>
      </View>
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
  },
  businessCard: {
    borderRadius: BorderRadius.lg,
    overflow: "hidden",
    marginBottom: Spacing.xl,
  },
  coverImage: {
    height: 100,
  },
  businessCardContent: {
    padding: Spacing.lg,
  },
  logoRow: {
    flexDirection: "row",
    alignItems: "center",
    gap: Spacing.md,
    marginTop: -40,
  },
  logo: {
    width: 60,
    height: 60,
    borderRadius: BorderRadius.full,
    borderWidth: 3,
    borderColor: "#FFF",
  },
  businessInfo: {
    flex: 1,
    marginTop: 20,
  },
  statsRow: {
    flexDirection: "row",
    alignItems: "center",
    justifyContent: "space-between",
    marginTop: Spacing.md,
  },
  locationBadge: {
    flexDirection: "row",
    alignItems: "center",
    gap: Spacing.xs,
  },
  viewButton: {
    flexDirection: "row",
    alignItems: "center",
    justifyContent: "center",
    gap: Spacing.xs,
    paddingVertical: Spacing.md,
    borderTopWidth: 1,
    borderTopColor: "rgba(0,0,0,0.1)",
  },
  sectionTitle: {
    marginBottom: Spacing.md,
    marginTop: Spacing.md,
  },
  actionsGrid: {
    flexDirection: "row",
    flexWrap: "wrap",
    gap: Spacing.md,
  },
  actionCard: {
    width: "47%",
    alignItems: "center",
    padding: Spacing.lg,
    borderRadius: BorderRadius.lg,
    gap: Spacing.md,
  },
  actionIcon: {
    width: 56,
    height: 56,
    borderRadius: BorderRadius.full,
    justifyContent: "center",
    alignItems: "center",
  },
  actionLabel: {
    textAlign: "center",
  },
  statsCard: {
    flexDirection: "row",
    padding: Spacing.lg,
    borderRadius: BorderRadius.lg,
  },
  statItem: {
    flex: 1,
    alignItems: "center",
    gap: Spacing.xs,
  },
  statDivider: {
    width: 1,
  },
  reviewsPlaceholder: {
    alignItems: "center",
    padding: Spacing.xl,
    borderRadius: BorderRadius.lg,
    gap: Spacing.md,
  },
  viewAllButton: {
    marginTop: Spacing.sm,
  },
});
