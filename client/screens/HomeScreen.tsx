import React, { useState, useEffect, useCallback } from "react";
import { StyleSheet, View, FlatList, ScrollView, Pressable, RefreshControl } from "react-native";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import { useHeaderHeight } from "@react-navigation/elements";
import { useBottomTabBarHeight } from "@react-navigation/bottom-tabs";
import { useNavigation, CompositeNavigationProp } from "@react-navigation/native";
import { NativeStackNavigationProp } from "@react-navigation/native-stack";
import { BottomTabNavigationProp } from "@react-navigation/bottom-tabs";
import * as Haptics from "expo-haptics";

import { ThemedText } from "@/components/ThemedText";
import { BusinessCard } from "@/components/BusinessCard";
import { CategoryChip } from "@/components/CategoryChip";
import { SearchBar } from "@/components/SearchBar";
import { LocationSelector } from "@/components/LocationSelector";
import { SectionHeader } from "@/components/SectionHeader";
import { EmptyState } from "@/components/EmptyState";
import { BusinessCardSkeleton } from "@/components/LoadingSkeleton";
import { useTheme } from "@/hooks/useTheme";
import { Spacing, Shadows, BorderRadius } from "@/constants/theme";
import { Business } from "@/data/models";
import { categories } from "@/data/categories";
import { getAllBusinesses, getFeaturedBusinesses, initializeData } from "@/data/repository";
import { RootStackParamList } from "@/navigation/RootStackNavigator";
import { MainTabParamList } from "@/navigation/MainTabNavigator";

type NavigationProp = CompositeNavigationProp<
  BottomTabNavigationProp<MainTabParamList>,
  NativeStackNavigationProp<RootStackParamList>
>;

export default function HomeScreen() {
  const insets = useSafeAreaInsets();
  const headerHeight = useHeaderHeight();
  const tabBarHeight = useBottomTabBarHeight();
  const { theme } = useTheme();
  const navigation = useNavigation<NavigationProp>();

  const [loading, setLoading] = useState(true);
  const [refreshing, setRefreshing] = useState(false);
  const [searchQuery, setSearchQuery] = useState("");
  const [selectedCategory, setSelectedCategory] = useState("");
  const [selectedRegion, setSelectedRegion] = useState("");
  const [selectedCity, setSelectedCity] = useState("");
  const [selectedBarangay, setSelectedBarangay] = useState("");
  const [featuredBusinesses, setFeaturedBusinesses] = useState<Business[]>([]);
  const [allBusinesses, setAllBusinesses] = useState<Business[]>([]);

  const loadData = useCallback(async () => {
    await initializeData();
    const featured = await getFeaturedBusinesses();
    const all = await getAllBusinesses();
    setFeaturedBusinesses(featured);
    setAllBusinesses(all);
    setLoading(false);
  }, []);

  useEffect(() => {
    loadData();
  }, [loadData]);

  const onRefresh = async () => {
    setRefreshing(true);
    await loadData();
    setRefreshing(false);
  };

  const handleCategoryPress = (categoryId: string) => {
    Haptics.impactAsync(Haptics.ImpactFeedbackStyle.Light);
    setSelectedCategory(selectedCategory === categoryId ? "" : categoryId);
  };

  const handleBusinessPress = (business: Business) => {
    navigation.navigate("BusinessProfile", { businessId: business.id });
  };

  const handleSearch = () => {
    if (searchQuery.trim()) {
      navigation.navigate("SearchResults", { query: searchQuery });
    }
  };

  const handleSeeAll = (type: string) => {
    navigation.navigate("SearchResults", { 
      query: "", 
      categoryId: type === "category" ? selectedCategory : undefined 
    });
  };

  const filteredBusinesses = allBusinesses.filter((b) => {
    if (selectedCategory && b.categoryId !== selectedCategory) return false;
    if (selectedRegion && b.location.region !== selectedRegion) return false;
    if (selectedCity && b.location.city !== selectedCity) return false;
    return true;
  });

  const nearbyBusinesses = filteredBusinesses.slice(0, 6);

  const renderBusinessSection = (title: string, businesses: Business[], type: string) => {
    if (loading) {
      return (
        <View style={styles.section}>
          <SectionHeader title={title} />
          <ScrollView horizontal showsHorizontalScrollIndicator={false}>
            <View style={styles.horizontalList}>
              {[1, 2, 3].map((i) => (
                <BusinessCardSkeleton key={i} />
              ))}
            </View>
          </ScrollView>
        </View>
      );
    }

    if (businesses.length === 0) {
      return null;
    }

    return (
      <View style={styles.section}>
        <SectionHeader
          title={title}
          actionLabel="See all"
          onAction={() => handleSeeAll(type)}
        />
        <FlatList
          horizontal
          showsHorizontalScrollIndicator={false}
          data={businesses}
          keyExtractor={(item) => item.id}
          renderItem={({ item }) => (
            <View style={styles.cardWrapper}>
              <BusinessCard
                business={item}
                onPress={() => handleBusinessPress(item)}
              />
            </View>
          )}
          contentContainerStyle={styles.horizontalList}
        />
      </View>
    );
  };

  return (
    <ScrollView
      style={[styles.container, { backgroundColor: theme.backgroundRoot }]}
      contentContainerStyle={{
        paddingTop: headerHeight + Spacing.lg,
        paddingBottom: tabBarHeight + Spacing.xl,
      }}
      scrollIndicatorInsets={{ bottom: insets.bottom }}
      refreshControl={
        <RefreshControl refreshing={refreshing} onRefresh={onRefresh} />
      }
    >
      <View style={styles.header}>
        <LocationSelector
          selectedRegion={selectedRegion}
          selectedCity={selectedCity}
          selectedBarangay={selectedBarangay}
          onRegionChange={setSelectedRegion}
          onCityChange={setSelectedCity}
          onBarangayChange={setSelectedBarangay}
          compact
        />
      </View>

      <View style={styles.searchContainer}>
        <SearchBar
          value={searchQuery}
          onChangeText={setSearchQuery}
          placeholder="Search event services..."
          onSubmit={handleSearch}
        />
      </View>

      <ScrollView
        horizontal
        showsHorizontalScrollIndicator={false}
        style={styles.categoriesContainer}
        contentContainerStyle={styles.categoriesContent}
      >
        {categories.map((category) => (
          <CategoryChip
            key={category.id}
            category={category}
            isSelected={selectedCategory === category.id}
            onPress={() => handleCategoryPress(category.id)}
          />
        ))}
      </ScrollView>

      {renderBusinessSection("Featured", featuredBusinesses, "featured")}
      {renderBusinessSection("Nearby Services", nearbyBusinesses, "nearby")}
      {renderBusinessSection("Recently Added", allBusinesses.slice(-4).reverse(), "recent")}

      {!loading && filteredBusinesses.length === 0 && (
        <EmptyState
          image={require("../../assets/images/empty-location.png")}
          title="No businesses found"
          description="Try changing your location or category filters"
        />
      )}
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
  },
  header: {
    paddingHorizontal: Spacing.lg,
    marginBottom: Spacing.md,
  },
  searchContainer: {
    paddingHorizontal: Spacing.lg,
    marginBottom: Spacing.lg,
  },
  categoriesContainer: {
    marginBottom: Spacing.xl,
  },
  categoriesContent: {
    paddingHorizontal: Spacing.lg,
    gap: Spacing.sm,
  },
  section: {
    marginBottom: Spacing.xl,
  },
  horizontalList: {
    paddingHorizontal: Spacing.lg,
    gap: Spacing.md,
    flexDirection: "row",
  },
  cardWrapper: {
    marginRight: Spacing.md,
  },
});
