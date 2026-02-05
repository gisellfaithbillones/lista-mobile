import React, { useState, useEffect, useCallback } from "react";
import { StyleSheet, View, FlatList } from "react-native";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import { useHeaderHeight } from "@react-navigation/elements";
import { useRoute, RouteProp } from "@react-navigation/native";
import { Feather } from "@expo/vector-icons";

import { ThemedText } from "@/components/ThemedText";
import { RatingStars } from "@/components/RatingStars";
import { EmptyState } from "@/components/EmptyState";
import { useTheme } from "@/hooks/useTheme";
import { Spacing, BorderRadius, Shadows, Colors } from "@/constants/theme";
import { Review, Business } from "@/data/models";
import { getReviewsByBusinessId, getBusinessById } from "@/data/repository";
import { RootStackParamList } from "@/navigation/RootStackNavigator";

type RouteProps = RouteProp<RootStackParamList, "Reviews">;

export default function ReviewsScreen() {
  const insets = useSafeAreaInsets();
  const headerHeight = useHeaderHeight();
  const { theme } = useTheme();
  const route = useRoute<RouteProps>();
  const { businessId } = route.params;

  const [reviews, setReviews] = useState<Review[]>([]);
  const [business, setBusiness] = useState<Business | null>(null);
  const [loading, setLoading] = useState(true);

  const loadData = useCallback(async () => {
    const [revs, biz] = await Promise.all([
      getReviewsByBusinessId(businessId),
      getBusinessById(businessId),
    ]);
    setReviews(revs);
    setBusiness(biz || null);
    setLoading(false);
  }, [businessId]);

  useEffect(() => {
    loadData();
  }, [loadData]);

  const getRatingBreakdown = () => {
    const breakdown = [0, 0, 0, 0, 0];
    reviews.forEach((r) => {
      const index = Math.floor(r.rating) - 1;
      if (index >= 0 && index < 5) {
        breakdown[index]++;
      }
    });
    return breakdown.reverse();
  };

  const ratingBreakdown = getRatingBreakdown();
  const maxCount = Math.max(...ratingBreakdown, 1);

  const renderRatingSummary = () => (
    <View style={[styles.summaryCard, { backgroundColor: theme.backgroundDefault }, Shadows.card]}>
      <View style={styles.summaryLeft}>
        <ThemedText type="hero" style={styles.avgRating}>
          {business?.ratingAvg.toFixed(1) || "0.0"}
        </ThemedText>
        <RatingStars rating={business?.ratingAvg || 0} showCount={false} size={18} />
        <ThemedText type="caption" style={{ color: theme.textSecondary }}>
          {reviews.length} reviews
        </ThemedText>
      </View>
      <View style={styles.summaryRight}>
        {ratingBreakdown.map((count, index) => (
          <View key={index} style={styles.breakdownRow}>
            <ThemedText type="caption">{5 - index}</ThemedText>
            <View style={[styles.barContainer, { backgroundColor: theme.border }]}>
              <View
                style={[
                  styles.bar,
                  { 
                    backgroundColor: Colors.light.accent,
                    width: `${(count / maxCount) * 100}%`,
                  },
                ]}
              />
            </View>
            <ThemedText type="caption" style={styles.countText}>
              {count}
            </ThemedText>
          </View>
        ))}
      </View>
    </View>
  );

  const renderReview = ({ item }: { item: Review }) => (
    <View style={[styles.reviewCard, { backgroundColor: theme.backgroundDefault }, Shadows.card]}>
      <View style={styles.reviewHeader}>
        <View style={styles.avatarPlaceholder}>
          <Feather name="user" size={20} color={theme.textSecondary} />
        </View>
        <View style={styles.reviewerInfo}>
          <ThemedText type="h4">{item.userName}</ThemedText>
          <ThemedText type="caption" style={{ color: theme.textSecondary }}>
            {item.createdAt}
          </ThemedText>
        </View>
        <RatingStars rating={item.rating} showCount={false} size={14} />
      </View>
      <ThemedText type="body" style={{ color: theme.textSecondary }}>
        {item.comment}
      </ThemedText>
    </View>
  );

  const renderEmpty = () => (
    <EmptyState
      image={require("../../assets/images/empty-reviews.png")}
      title="No reviews yet"
      description="Be the first to leave a review"
    />
  );

  return (
    <View style={[styles.container, { backgroundColor: theme.backgroundRoot }]}>
      <FlatList
        data={reviews}
        keyExtractor={(item) => item.id}
        renderItem={renderReview}
        contentContainerStyle={[
          styles.listContent,
          { 
            paddingTop: headerHeight + Spacing.lg,
            paddingBottom: insets.bottom + Spacing.xl,
          },
        ]}
        ListHeaderComponent={reviews.length > 0 ? renderRatingSummary : null}
        ListEmptyComponent={renderEmpty}
      />
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
  },
  listContent: {
    padding: Spacing.lg,
    gap: Spacing.md,
    flexGrow: 1,
  },
  summaryCard: {
    flexDirection: "row",
    padding: Spacing.xl,
    borderRadius: BorderRadius.lg,
    marginBottom: Spacing.md,
  },
  summaryLeft: {
    alignItems: "center",
    justifyContent: "center",
    paddingRight: Spacing.xl,
    borderRightWidth: 1,
    borderRightColor: "rgba(0,0,0,0.1)",
  },
  avgRating: {
    marginBottom: Spacing.xs,
  },
  summaryRight: {
    flex: 1,
    paddingLeft: Spacing.xl,
    justifyContent: "center",
    gap: Spacing.xs,
  },
  breakdownRow: {
    flexDirection: "row",
    alignItems: "center",
    gap: Spacing.sm,
  },
  barContainer: {
    flex: 1,
    height: 8,
    borderRadius: BorderRadius.xs,
    overflow: "hidden",
  },
  bar: {
    height: "100%",
    borderRadius: BorderRadius.xs,
  },
  countText: {
    width: 24,
    textAlign: "right",
  },
  reviewCard: {
    padding: Spacing.lg,
    borderRadius: BorderRadius.lg,
    gap: Spacing.md,
  },
  reviewHeader: {
    flexDirection: "row",
    alignItems: "center",
    gap: Spacing.md,
  },
  avatarPlaceholder: {
    width: 40,
    height: 40,
    borderRadius: BorderRadius.full,
    backgroundColor: "rgba(0,0,0,0.1)",
    justifyContent: "center",
    alignItems: "center",
  },
  reviewerInfo: {
    flex: 1,
  },
});
