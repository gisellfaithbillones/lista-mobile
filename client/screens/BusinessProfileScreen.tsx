import React, { useState, useEffect, useCallback } from "react";
import {
  StyleSheet,
  View,
  ScrollView,
  ImageBackground,
  Pressable,
  Linking,
  FlatList,
  Dimensions,
} from "react-native";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import { useNavigation, useRoute, RouteProp } from "@react-navigation/native";
import { NativeStackNavigationProp } from "@react-navigation/native-stack";
import { Image } from "expo-image";
import { Feather } from "@expo/vector-icons";
import * as Haptics from "expo-haptics";

import { ThemedText } from "@/components/ThemedText";
import { RatingStars } from "@/components/RatingStars";
import { EmptyState } from "@/components/EmptyState";
import { useTheme } from "@/hooks/useTheme";
import { Spacing, BorderRadius, Shadows, Colors } from "@/constants/theme";
import { Business, ServiceItem, PortfolioItem, Post, Review } from "@/data/models";
import { getCategoryName } from "@/data/categories";
import {
  getBusinessById,
  getServicesByBusinessId,
  getPortfolioByBusinessId,
  getPostsByBusinessId,
  getReviewsByBusinessId,
  toggleFavorite,
  getFavorites,
} from "@/data/repository";
import { RootStackParamList } from "@/navigation/RootStackNavigator";

type NavigationProp = NativeStackNavigationProp<RootStackParamList>;
type RouteProps = RouteProp<RootStackParamList, "BusinessProfile">;

const { width: SCREEN_WIDTH } = Dimensions.get("window");
const PORTFOLIO_ITEM_SIZE = (SCREEN_WIDTH - Spacing.lg * 2 - Spacing.sm) / 2;

type TabType = "feed" | "services" | "portfolio" | "about";

export default function BusinessProfileScreen() {
  const insets = useSafeAreaInsets();
  const { theme } = useTheme();
  const navigation = useNavigation<NavigationProp>();
  const route = useRoute<RouteProps>();
  const { businessId } = route.params;

  const [business, setBusiness] = useState<Business | null>(null);
  const [services, setServices] = useState<ServiceItem[]>([]);
  const [portfolio, setPortfolio] = useState<PortfolioItem[]>([]);
  const [posts, setPosts] = useState<Post[]>([]);
  const [reviews, setReviews] = useState<Review[]>([]);
  const [activeTab, setActiveTab] = useState<TabType>("feed");
  const [isFavorite, setIsFavorite] = useState(false);
  const [loading, setLoading] = useState(true);

  const loadData = useCallback(async () => {
    const [biz, servs, port, psts, revs, favs] = await Promise.all([
      getBusinessById(businessId),
      getServicesByBusinessId(businessId),
      getPortfolioByBusinessId(businessId),
      getPostsByBusinessId(businessId),
      getReviewsByBusinessId(businessId),
      getFavorites(),
    ]);
    setBusiness(biz || null);
    setServices(servs);
    setPortfolio(port);
    setPosts(psts);
    setReviews(revs);
    setIsFavorite(favs.includes(businessId));
    setLoading(false);
  }, [businessId]);

  useEffect(() => {
    loadData();
  }, [loadData]);

  const handleCall = () => {
    if (business?.phone) {
      Linking.openURL(`tel:${business.phone}`);
    }
  };

  const handleMessage = () => {
    Haptics.notificationAsync(Haptics.NotificationFeedbackType.Warning);
  };

  const handleFavorite = async () => {
    const newState = await toggleFavorite(businessId);
    setIsFavorite(newState);
    Haptics.impactAsync(Haptics.ImpactFeedbackStyle.Medium);
  };

  const handleSeeAllReviews = () => {
    navigation.navigate("Reviews", { businessId });
  };

  const placeholderCover = require("../../assets/images/placeholder-cover.png");
  const placeholderLogo = require("../../assets/images/placeholder-logo.png");

  if (!business || loading) {
    return (
      <View style={[styles.container, { backgroundColor: theme.backgroundRoot }]}>
        <View style={styles.loadingPlaceholder} />
      </View>
    );
  }

  const tabs: { key: TabType; label: string }[] = [
    { key: "feed", label: "Feed" },
    { key: "services", label: "Services" },
    { key: "portfolio", label: "Portfolio" },
    { key: "about", label: "About" },
  ];

  const renderFeedTab = () => {
    if (posts.length === 0) {
      return (
        <EmptyState
          image={require("../../assets/images/empty-feed.png")}
          title="No posts yet"
          description="This business hasn't shared any updates"
        />
      );
    }

    return (
      <View style={styles.tabContent}>
        {posts.map((post) => (
          <View
            key={post.id}
            style={[styles.postCard, { backgroundColor: theme.backgroundDefault }, Shadows.card]}
          >
            <ThemedText type="body">{post.content}</ThemedText>
            {post.images.length > 0 ? (
              <Image
                source={{ uri: post.images[0] }}
                style={styles.postImage}
                contentFit="cover"
              />
            ) : null}
            <ThemedText type="caption" style={{ color: theme.textSecondary }}>
              {post.createdAt}
            </ThemedText>
          </View>
        ))}
      </View>
    );
  };

  const renderServicesTab = () => {
    if (services.length === 0) {
      return (
        <EmptyState
          image={require("../../assets/images/empty-services.png")}
          title="No services listed"
          description="This business hasn't added their services yet"
        />
      );
    }

    return (
      <View style={styles.tabContent}>
        {services.map((service) => (
          <View
            key={service.id}
            style={[styles.serviceCard, { backgroundColor: theme.backgroundDefault }, Shadows.card]}
          >
            <View style={styles.serviceHeader}>
              <ThemedText type="h4">{service.title}</ThemedText>
              <View style={styles.priceTag}>
                <ThemedText type="h4" style={{ color: theme.primary }}>
                  P{service.startingPrice.toLocaleString()}
                </ThemedText>
                <ThemedText type="caption" style={{ color: theme.textSecondary }}>
                  {service.unitLabel}
                </ThemedText>
              </View>
            </View>
            <ThemedText type="small" style={{ color: theme.textSecondary }}>
              {service.description}
            </ThemedText>
          </View>
        ))}
      </View>
    );
  };

  const renderPortfolioTab = () => {
    if (portfolio.length === 0) {
      return (
        <EmptyState
          image={require("../../assets/images/empty-portfolio.png")}
          title="No portfolio items"
          description="This business hasn't uploaded their work yet"
        />
      );
    }

    return (
      <View style={styles.portfolioGrid}>
        {portfolio.map((item) => (
          <Image
            key={item.id}
            source={{ uri: item.imageUrl }}
            style={styles.portfolioItem}
            contentFit="cover"
          />
        ))}
      </View>
    );
  };

  const renderAboutTab = () => (
    <View style={styles.tabContent}>
      <View style={[styles.aboutSection, { backgroundColor: theme.backgroundDefault }, Shadows.card]}>
        <ThemedText type="h4" style={styles.aboutTitle}>Description</ThemedText>
        <ThemedText type="body" style={{ color: theme.textSecondary }}>
          {business.description}
        </ThemedText>
      </View>

      <View style={[styles.aboutSection, { backgroundColor: theme.backgroundDefault }, Shadows.card]}>
        <ThemedText type="h4" style={styles.aboutTitle}>Contact</ThemedText>
        {business.phone ? (
          <View style={styles.contactRow}>
            <Feather name="phone" size={16} color={theme.textSecondary} />
            <ThemedText type="body">{business.phone}</ThemedText>
          </View>
        ) : null}
        {business.email ? (
          <View style={styles.contactRow}>
            <Feather name="mail" size={16} color={theme.textSecondary} />
            <ThemedText type="body">{business.email}</ThemedText>
          </View>
        ) : null}
        {business.facebookLink ? (
          <View style={styles.contactRow}>
            <Feather name="facebook" size={16} color={theme.textSecondary} />
            <ThemedText type="body" numberOfLines={1}>Facebook</ThemedText>
          </View>
        ) : null}
        {business.websiteLink ? (
          <View style={styles.contactRow}>
            <Feather name="globe" size={16} color={theme.textSecondary} />
            <ThemedText type="body" numberOfLines={1}>Website</ThemedText>
          </View>
        ) : null}
      </View>

      <View style={[styles.aboutSection, { backgroundColor: theme.backgroundDefault }, Shadows.card]}>
        <ThemedText type="h4" style={styles.aboutTitle}>Location</ThemedText>
        <View style={styles.contactRow}>
          <Feather name="map-pin" size={16} color={theme.textSecondary} />
          <ThemedText type="body">
            {business.location.barangay}, {business.location.city}, {business.location.region}
          </ThemedText>
        </View>
        {business.catersOutsideArea && business.serviceAreas ? (
          <View style={styles.serviceAreasContainer}>
            <ThemedText type="small" style={{ color: theme.textSecondary }}>
              Also serves: {business.serviceAreas.join(", ")}
            </ThemedText>
          </View>
        ) : null}
      </View>

      {business.priceRange ? (
        <View style={[styles.aboutSection, { backgroundColor: theme.backgroundDefault }, Shadows.card]}>
          <ThemedText type="h4" style={styles.aboutTitle}>Price Range</ThemedText>
          <ThemedText type="body">{business.priceRange}</ThemedText>
        </View>
      ) : null}
    </View>
  );

  const renderTabContent = () => {
    switch (activeTab) {
      case "feed":
        return renderFeedTab();
      case "services":
        return renderServicesTab();
      case "portfolio":
        return renderPortfolioTab();
      case "about":
        return renderAboutTab();
    }
  };

  return (
    <ScrollView
      style={[styles.container, { backgroundColor: theme.backgroundRoot }]}
      contentContainerStyle={{ paddingBottom: insets.bottom + Spacing.xl }}
    >
      <ImageBackground
        source={business.coverImageUrl ? { uri: business.coverImageUrl } : placeholderCover}
        style={styles.coverImage}
      >
        <Pressable
          onPress={() => navigation.goBack()}
          style={[styles.backButton, { backgroundColor: theme.backgroundDefault }]}
        >
          <Feather name="arrow-left" size={24} color={theme.text} />
        </Pressable>
      </ImageBackground>

      <View style={[styles.summaryCard, { backgroundColor: theme.backgroundDefault }, Shadows.cardLarge]}>
        <View style={styles.logoContainer}>
          <Image
            source={business.logoUrl ? { uri: business.logoUrl } : placeholderLogo}
            style={styles.logo}
            contentFit="cover"
          />
        </View>
        <ThemedText type="h1" style={styles.businessName}>
          {business.name}
        </ThemedText>
        <ThemedText type="small" style={{ color: theme.textSecondary }}>
          {getCategoryName(business.categoryId)}
        </ThemedText>
        <View style={styles.ratingRow}>
          <RatingStars rating={business.ratingAvg} count={business.ratingCount} />
        </View>
        <View style={styles.badgesRow}>
          <View style={styles.locationBadge}>
            <Feather name="map-pin" size={12} color={theme.textSecondary} />
            <ThemedText type="caption" style={{ color: theme.textSecondary }}>
              {business.location.city}
            </ThemedText>
          </View>
          {business.catersOutsideArea ? (
            <View style={[styles.travelsBadge, { backgroundColor: theme.primary }]}>
              <Feather name="truck" size={12} color="#FFF" />
              <ThemedText type="caption" style={{ color: "#FFF" }}>
                Travels
              </ThemedText>
            </View>
          ) : null}
        </View>
      </View>

      <View style={styles.ctaRow}>
        <Pressable
          onPress={handleCall}
          style={[styles.ctaButton, { backgroundColor: theme.primary }]}
        >
          <Feather name="phone" size={20} color="#FFF" />
          <ThemedText type="button" style={{ color: "#FFF" }}>
            Call
          </ThemedText>
        </Pressable>
        <Pressable
          onPress={handleMessage}
          style={[styles.ctaButton, { backgroundColor: theme.backgroundDefault, borderColor: theme.border, borderWidth: 1 }]}
        >
          <Feather name="message-circle" size={20} color={theme.text} />
          <ThemedText type="button">Message</ThemedText>
        </Pressable>
        <Pressable
          onPress={handleFavorite}
          style={[styles.ctaButtonSmall, { backgroundColor: theme.backgroundDefault, borderColor: theme.border, borderWidth: 1 }]}
        >
          <Feather
            name={isFavorite ? "heart" : "heart"}
            size={20}
            color={isFavorite ? Colors.light.error : theme.text}
            style={{ opacity: isFavorite ? 1 : 0.6 }}
          />
        </Pressable>
      </View>

      <View style={styles.tabBar}>
        {tabs.map((tab) => (
          <Pressable
            key={tab.key}
            onPress={() => setActiveTab(tab.key)}
            style={[
              styles.tab,
              activeTab === tab.key && { borderBottomColor: theme.primary, borderBottomWidth: 3 },
            ]}
          >
            <ThemedText
              type="button"
              style={{ color: activeTab === tab.key ? theme.primary : theme.textSecondary }}
            >
              {tab.label}
            </ThemedText>
          </Pressable>
        ))}
      </View>

      {renderTabContent()}

      {reviews.length > 0 ? (
        <View style={styles.reviewsSection}>
          <View style={styles.reviewsHeader}>
            <ThemedText type="h2">Reviews</ThemedText>
            <Pressable onPress={handleSeeAllReviews}>
              <ThemedText type="small" style={{ color: theme.primary }}>
                See all ({reviews.length})
              </ThemedText>
            </Pressable>
          </View>
          <View style={[styles.reviewCard, { backgroundColor: theme.backgroundDefault }, Shadows.card]}>
            <View style={styles.reviewHeader}>
              <ThemedText type="h4">{reviews[0].userName}</ThemedText>
              <RatingStars rating={reviews[0].rating} showCount={false} size={14} />
            </View>
            <ThemedText type="body" style={{ color: theme.textSecondary }} numberOfLines={3}>
              {reviews[0].comment}
            </ThemedText>
            <ThemedText type="caption" style={{ color: theme.textDisabled }}>
              {reviews[0].createdAt}
            </ThemedText>
          </View>
        </View>
      ) : null}
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
  },
  loadingPlaceholder: {
    flex: 1,
  },
  coverImage: {
    height: 200,
    justifyContent: "flex-start",
    padding: Spacing.lg,
  },
  backButton: {
    width: 44,
    height: 44,
    borderRadius: BorderRadius.full,
    justifyContent: "center",
    alignItems: "center",
    marginTop: 40,
    ...Shadows.card,
  },
  summaryCard: {
    marginHorizontal: Spacing.lg,
    marginTop: -60,
    borderRadius: BorderRadius.xl,
    padding: Spacing.xl,
    alignItems: "center",
  },
  logoContainer: {
    width: 80,
    height: 80,
    borderRadius: BorderRadius.full,
    backgroundColor: "#FFF",
    justifyContent: "center",
    alignItems: "center",
    marginTop: -60,
    marginBottom: Spacing.md,
    ...Shadows.card,
  },
  logo: {
    width: 72,
    height: 72,
    borderRadius: BorderRadius.full,
  },
  businessName: {
    textAlign: "center",
    marginBottom: Spacing.xs,
  },
  ratingRow: {
    marginTop: Spacing.sm,
    marginBottom: Spacing.md,
  },
  badgesRow: {
    flexDirection: "row",
    gap: Spacing.sm,
  },
  locationBadge: {
    flexDirection: "row",
    alignItems: "center",
    gap: Spacing.xs,
  },
  travelsBadge: {
    flexDirection: "row",
    alignItems: "center",
    gap: Spacing.xs,
    paddingHorizontal: Spacing.sm,
    paddingVertical: Spacing.xs,
    borderRadius: BorderRadius.sm,
  },
  ctaRow: {
    flexDirection: "row",
    paddingHorizontal: Spacing.lg,
    paddingVertical: Spacing.lg,
    gap: Spacing.md,
  },
  ctaButton: {
    flex: 1,
    flexDirection: "row",
    alignItems: "center",
    justifyContent: "center",
    gap: Spacing.sm,
    paddingVertical: Spacing.md,
    borderRadius: BorderRadius.md,
  },
  ctaButtonSmall: {
    width: 48,
    height: 48,
    justifyContent: "center",
    alignItems: "center",
    borderRadius: BorderRadius.md,
  },
  tabBar: {
    flexDirection: "row",
    borderBottomWidth: 1,
    borderBottomColor: "rgba(0,0,0,0.1)",
    marginHorizontal: Spacing.lg,
  },
  tab: {
    flex: 1,
    alignItems: "center",
    paddingVertical: Spacing.md,
  },
  tabContent: {
    padding: Spacing.lg,
    gap: Spacing.md,
  },
  postCard: {
    padding: Spacing.lg,
    borderRadius: BorderRadius.lg,
    gap: Spacing.md,
  },
  postImage: {
    height: 200,
    borderRadius: BorderRadius.md,
  },
  serviceCard: {
    padding: Spacing.lg,
    borderRadius: BorderRadius.lg,
    gap: Spacing.sm,
  },
  serviceHeader: {
    flexDirection: "row",
    justifyContent: "space-between",
    alignItems: "flex-start",
  },
  priceTag: {
    alignItems: "flex-end",
  },
  portfolioGrid: {
    flexDirection: "row",
    flexWrap: "wrap",
    padding: Spacing.lg,
    gap: Spacing.sm,
  },
  portfolioItem: {
    width: PORTFOLIO_ITEM_SIZE,
    height: PORTFOLIO_ITEM_SIZE,
    borderRadius: BorderRadius.md,
  },
  aboutSection: {
    padding: Spacing.lg,
    borderRadius: BorderRadius.lg,
    gap: Spacing.sm,
  },
  aboutTitle: {
    marginBottom: Spacing.xs,
  },
  contactRow: {
    flexDirection: "row",
    alignItems: "center",
    gap: Spacing.md,
  },
  serviceAreasContainer: {
    marginTop: Spacing.sm,
    paddingTop: Spacing.sm,
    borderTopWidth: 1,
    borderTopColor: "rgba(0,0,0,0.1)",
  },
  reviewsSection: {
    padding: Spacing.lg,
    gap: Spacing.md,
  },
  reviewsHeader: {
    flexDirection: "row",
    justifyContent: "space-between",
    alignItems: "center",
  },
  reviewCard: {
    padding: Spacing.lg,
    borderRadius: BorderRadius.lg,
    gap: Spacing.sm,
  },
  reviewHeader: {
    flexDirection: "row",
    justifyContent: "space-between",
    alignItems: "center",
  },
});
