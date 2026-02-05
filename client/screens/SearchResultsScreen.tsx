import React, { useState, useEffect, useCallback } from "react";
import { StyleSheet, View, FlatList, RefreshControl } from "react-native";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import { useHeaderHeight } from "@react-navigation/elements";
import { useNavigation, useRoute, RouteProp } from "@react-navigation/native";
import { NativeStackNavigationProp } from "@react-navigation/native-stack";

import { BusinessCard } from "@/components/BusinessCard";
import { SearchBar } from "@/components/SearchBar";
import { EmptyState } from "@/components/EmptyState";
import { FilterBottomSheet } from "@/components/FilterBottomSheet";
import { BusinessCardSkeleton } from "@/components/LoadingSkeleton";
import { useTheme } from "@/hooks/useTheme";
import { Spacing } from "@/constants/theme";
import { Business } from "@/data/models";
import { searchBusinesses, getAllBusinesses } from "@/data/repository";
import { RootStackParamList } from "@/navigation/RootStackNavigator";

type NavigationProp = NativeStackNavigationProp<RootStackParamList>;
type RouteProps = RouteProp<RootStackParamList, "SearchResults">;

interface FilterOptions {
  categoryId: string;
  region: string;
  city: string;
  barangay: string;
  catersOutsideArea: boolean;
  minRating: number;
}

export default function SearchResultsScreen() {
  const insets = useSafeAreaInsets();
  const headerHeight = useHeaderHeight();
  const { theme } = useTheme();
  const navigation = useNavigation<NavigationProp>();
  const route = useRoute<RouteProps>();

  const initialQuery = route.params?.query || "";
  const initialCategoryId = route.params?.categoryId || "";

  const [loading, setLoading] = useState(true);
  const [refreshing, setRefreshing] = useState(false);
  const [searchQuery, setSearchQuery] = useState(initialQuery);
  const [showFilters, setShowFilters] = useState(false);
  const [businesses, setBusinesses] = useState<Business[]>([]);
  const [filters, setFilters] = useState<FilterOptions>({
    categoryId: initialCategoryId,
    region: "",
    city: "",
    barangay: "",
    catersOutsideArea: false,
    minRating: 0,
  });

  const loadData = useCallback(async () => {
    setLoading(true);
    let results: Business[];
    
    if (searchQuery.trim()) {
      results = await searchBusinesses(searchQuery);
    } else {
      results = await getAllBusinesses();
    }

    results = results.filter((b) => {
      if (filters.categoryId && b.categoryId !== filters.categoryId) return false;
      if (filters.region && b.location.region !== filters.region) return false;
      if (filters.city && b.location.city !== filters.city) return false;
      if (filters.barangay && b.location.barangay !== filters.barangay) return false;
      if (filters.catersOutsideArea && !b.catersOutsideArea) return false;
      if (filters.minRating && b.ratingAvg < filters.minRating) return false;
      return true;
    });

    setBusinesses(results);
    setLoading(false);
  }, [searchQuery, filters]);

  useEffect(() => {
    loadData();
  }, [loadData]);

  const onRefresh = async () => {
    setRefreshing(true);
    await loadData();
    setRefreshing(false);
  };

  const handleBusinessPress = (business: Business) => {
    navigation.navigate("BusinessProfile", { businessId: business.id });
  };

  const handleSearch = () => {
    loadData();
  };

  const handleApplyFilters = (newFilters: FilterOptions) => {
    setFilters(newFilters);
  };

  const renderItem = ({ item }: { item: Business }) => (
    <View style={styles.cardContainer}>
      <BusinessCard
        business={item}
        onPress={() => handleBusinessPress(item)}
        variant="horizontal"
      />
    </View>
  );

  const renderEmpty = () => {
    if (loading) {
      return (
        <View style={styles.loadingContainer}>
          {[1, 2, 3, 4].map((i) => (
            <View key={i} style={styles.skeletonCard}>
              <BusinessCardSkeleton />
            </View>
          ))}
        </View>
      );
    }

    return (
      <EmptyState
        image={require("../../assets/images/empty-search.png")}
        title="No results found"
        description="Try adjusting your search or filters"
        actionLabel="Clear Filters"
        onAction={() => {
          setSearchQuery("");
          setFilters({
            categoryId: "",
            region: "",
            city: "",
            barangay: "",
            catersOutsideArea: false,
            minRating: 0,
          });
        }}
      />
    );
  };

  return (
    <View style={[styles.container, { backgroundColor: theme.backgroundRoot }]}>
      <View style={[styles.searchHeader, { paddingTop: headerHeight + Spacing.md }]}>
        <SearchBar
          value={searchQuery}
          onChangeText={setSearchQuery}
          placeholder="Search event services..."
          onSubmit={handleSearch}
          showFilter
          onFilterPress={() => setShowFilters(true)}
        />
      </View>

      <FlatList
        data={businesses}
        keyExtractor={(item) => item.id}
        renderItem={renderItem}
        contentContainerStyle={[
          styles.listContent,
          { paddingBottom: insets.bottom + Spacing.xl },
        ]}
        ListEmptyComponent={renderEmpty}
        refreshControl={
          <RefreshControl refreshing={refreshing} onRefresh={onRefresh} />
        }
      />

      <FilterBottomSheet
        visible={showFilters}
        onClose={() => setShowFilters(false)}
        filters={filters}
        onApply={handleApplyFilters}
      />
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
  },
  searchHeader: {
    paddingHorizontal: Spacing.lg,
    paddingBottom: Spacing.md,
  },
  listContent: {
    paddingHorizontal: Spacing.lg,
    paddingTop: Spacing.md,
    flexGrow: 1,
  },
  cardContainer: {
    marginBottom: Spacing.md,
  },
  loadingContainer: {
    gap: Spacing.md,
  },
  skeletonCard: {
    marginBottom: Spacing.md,
  },
});
