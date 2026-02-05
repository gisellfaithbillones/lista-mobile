import React, { useState } from "react";
import { StyleSheet, View, Modal, Pressable, Switch, ScrollView, Platform } from "react-native";
import { Feather } from "@expo/vector-icons";
import { useSafeAreaInsets } from "react-native-safe-area-context";

import { ThemedText } from "@/components/ThemedText";
import { Button } from "@/components/Button";
import { CategoryChip } from "@/components/CategoryChip";
import { LocationSelector } from "@/components/LocationSelector";
import { useTheme } from "@/hooks/useTheme";
import { Spacing, BorderRadius } from "@/constants/theme";
import { categories } from "@/data/categories";

interface FilterOptions {
  categoryId: string;
  region: string;
  city: string;
  barangay: string;
  catersOutsideArea: boolean;
  minRating: number;
}

interface FilterBottomSheetProps {
  visible: boolean;
  onClose: () => void;
  filters: FilterOptions;
  onApply: (filters: FilterOptions) => void;
}

export function FilterBottomSheet({
  visible,
  onClose,
  filters,
  onApply,
}: FilterBottomSheetProps) {
  const { theme } = useTheme();
  const insets = useSafeAreaInsets();
  const [localFilters, setLocalFilters] = useState(filters);

  const handleApply = () => {
    onApply(localFilters);
    onClose();
  };

  const handleClear = () => {
    const clearedFilters: FilterOptions = {
      categoryId: "",
      region: "",
      city: "",
      barangay: "",
      catersOutsideArea: false,
      minRating: 0,
    };
    setLocalFilters(clearedFilters);
  };

  return (
    <Modal
      visible={visible}
      animationType="slide"
      presentationStyle="pageSheet"
      onRequestClose={onClose}
    >
      <View style={[styles.container, { backgroundColor: theme.backgroundRoot }]}>
        <View style={[styles.header, { paddingTop: Platform.OS === "ios" ? Spacing.lg : insets.top + Spacing.lg }]}>
          <Pressable onPress={handleClear}>
            <ThemedText type="body" style={{ color: theme.primary }}>
              Clear
            </ThemedText>
          </Pressable>
          <ThemedText type="h3">Filters</ThemedText>
          <Pressable onPress={onClose}>
            <Feather name="x" size={24} color={theme.text} />
          </Pressable>
        </View>

        <ScrollView
          style={styles.content}
          contentContainerStyle={{ paddingBottom: insets.bottom + 100 }}
        >
          <View style={styles.section}>
            <ThemedText type="h4" style={styles.sectionTitle}>
              Category
            </ThemedText>
            <View style={styles.chipContainer}>
              {categories.map((cat) => (
                <CategoryChip
                  key={cat.id}
                  category={cat}
                  isSelected={localFilters.categoryId === cat.id}
                  onPress={() =>
                    setLocalFilters((prev) => ({
                      ...prev,
                      categoryId: prev.categoryId === cat.id ? "" : cat.id,
                    }))
                  }
                />
              ))}
            </View>
          </View>

          <View style={styles.section}>
            <ThemedText type="h4" style={styles.sectionTitle}>
              Location
            </ThemedText>
            <LocationSelector
              selectedRegion={localFilters.region}
              selectedCity={localFilters.city}
              selectedBarangay={localFilters.barangay}
              onRegionChange={(region) =>
                setLocalFilters((prev) => ({ ...prev, region }))
              }
              onCityChange={(city) =>
                setLocalFilters((prev) => ({ ...prev, city }))
              }
              onBarangayChange={(barangay) =>
                setLocalFilters((prev) => ({ ...prev, barangay }))
              }
            />
          </View>

          <View style={styles.section}>
            <View style={styles.toggleRow}>
              <View>
                <ThemedText type="h4">Caters Outside Area</ThemedText>
                <ThemedText type="small" style={{ color: theme.textSecondary }}>
                  Show businesses that travel to other locations
                </ThemedText>
              </View>
              <Switch
                value={localFilters.catersOutsideArea}
                onValueChange={(value) =>
                  setLocalFilters((prev) => ({ ...prev, catersOutsideArea: value }))
                }
                trackColor={{ false: theme.border, true: theme.primary }}
              />
            </View>
          </View>

          <View style={styles.section}>
            <ThemedText type="h4" style={styles.sectionTitle}>
              Minimum Rating
            </ThemedText>
            <View style={styles.ratingButtons}>
              {[0, 3, 3.5, 4, 4.5].map((rating) => (
                <Pressable
                  key={rating}
                  onPress={() => setLocalFilters((prev) => ({ ...prev, minRating: rating }))}
                  style={[
                    styles.ratingButton,
                    {
                      backgroundColor:
                        localFilters.minRating === rating
                          ? theme.primary
                          : theme.backgroundDefault,
                      borderColor: theme.border,
                    },
                  ]}
                >
                  <ThemedText
                    type="small"
                    style={{
                      color: localFilters.minRating === rating ? "#FFF" : theme.text,
                    }}
                  >
                    {rating === 0 ? "Any" : `${rating}+`}
                  </ThemedText>
                </Pressable>
              ))}
            </View>
          </View>
        </ScrollView>

        <View
          style={[
            styles.footer,
            {
              backgroundColor: theme.backgroundDefault,
              paddingBottom: insets.bottom + Spacing.lg,
            },
          ]}
        >
          <Button onPress={handleApply} style={styles.applyButton}>
            Apply Filters
          </Button>
        </View>
      </View>
    </Modal>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
  },
  header: {
    flexDirection: "row",
    justifyContent: "space-between",
    alignItems: "center",
    paddingHorizontal: Spacing.lg,
    paddingBottom: Spacing.lg,
    borderBottomWidth: 1,
    borderBottomColor: "rgba(0,0,0,0.1)",
  },
  content: {
    flex: 1,
    padding: Spacing.lg,
  },
  section: {
    marginBottom: Spacing.xl,
  },
  sectionTitle: {
    marginBottom: Spacing.md,
  },
  chipContainer: {
    flexDirection: "row",
    flexWrap: "wrap",
    gap: Spacing.sm,
  },
  toggleRow: {
    flexDirection: "row",
    justifyContent: "space-between",
    alignItems: "center",
  },
  ratingButtons: {
    flexDirection: "row",
    gap: Spacing.sm,
  },
  ratingButton: {
    paddingHorizontal: Spacing.lg,
    paddingVertical: Spacing.sm,
    borderRadius: BorderRadius.full,
    borderWidth: 1,
  },
  footer: {
    position: "absolute",
    bottom: 0,
    left: 0,
    right: 0,
    padding: Spacing.lg,
    borderTopWidth: 1,
    borderTopColor: "rgba(0,0,0,0.1)",
  },
  applyButton: {
    width: "100%",
  },
});
