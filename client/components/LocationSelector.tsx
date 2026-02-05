import React, { useState } from "react";
import { StyleSheet, View, Pressable, Modal, FlatList, Platform } from "react-native";
import { Feather } from "@expo/vector-icons";
import { useSafeAreaInsets } from "react-native-safe-area-context";

import { ThemedText } from "@/components/ThemedText";
import { useTheme } from "@/hooks/useTheme";
import { Spacing, BorderRadius, Shadows } from "@/constants/theme";
import { getRegions, getCitiesByRegion, getBarangaysByCity } from "@/data/locations";

interface LocationSelectorProps {
  selectedRegion: string;
  selectedCity: string;
  selectedBarangay: string;
  onRegionChange: (region: string) => void;
  onCityChange: (city: string) => void;
  onBarangayChange: (barangay: string) => void;
  compact?: boolean;
}

type ModalType = "region" | "city" | "barangay" | null;

export function LocationSelector({
  selectedRegion,
  selectedCity,
  selectedBarangay,
  onRegionChange,
  onCityChange,
  onBarangayChange,
  compact = false,
}: LocationSelectorProps) {
  const { theme } = useTheme();
  const insets = useSafeAreaInsets();
  const [modalType, setModalType] = useState<ModalType>(null);

  const regions = getRegions();
  const cities = selectedRegion ? getCitiesByRegion(selectedRegion) : [];
  const barangays = selectedRegion && selectedCity ? getBarangaysByCity(selectedRegion, selectedCity) : [];

  const handleRegionSelect = (region: string) => {
    onRegionChange(region);
    onCityChange("");
    onBarangayChange("");
    setModalType(null);
  };

  const handleCitySelect = (city: string) => {
    onCityChange(city);
    onBarangayChange("");
    setModalType(null);
  };

  const handleBarangaySelect = (barangay: string) => {
    onBarangayChange(barangay);
    setModalType(null);
  };

  const getModalData = () => {
    switch (modalType) {
      case "region":
        return { data: regions, onSelect: handleRegionSelect, title: "Select Region" };
      case "city":
        return { data: cities, onSelect: handleCitySelect, title: "Select City" };
      case "barangay":
        return { data: barangays, onSelect: handleBarangaySelect, title: "Select Barangay" };
      default:
        return { data: [], onSelect: () => {}, title: "" };
    }
  };

  const modalConfig = getModalData();

  const renderDropdown = (
    label: string,
    value: string,
    placeholder: string,
    type: ModalType,
    disabled: boolean = false
  ) => (
    <Pressable
      onPress={() => !disabled && setModalType(type)}
      style={[
        styles.dropdown,
        { 
          backgroundColor: theme.backgroundDefault,
          borderColor: theme.border,
          opacity: disabled ? 0.5 : 1,
        },
        compact && styles.dropdownCompact,
      ]}
      disabled={disabled}
    >
      <View style={styles.dropdownContent}>
        {!compact ? (
          <ThemedText type="caption" style={{ color: theme.textSecondary }}>
            {label}
          </ThemedText>
        ) : null}
        <ThemedText type="small" numberOfLines={1}>
          {value || placeholder}
        </ThemedText>
      </View>
      <Feather name="chevron-down" size={16} color={theme.textSecondary} />
    </Pressable>
  );

  if (compact) {
    return (
      <View style={styles.compactContainer}>
        <Feather name="map-pin" size={16} color={theme.primary} />
        <Pressable 
          onPress={() => setModalType("region")} 
          style={styles.compactButton}
        >
          <ThemedText type="small" numberOfLines={1}>
            {selectedCity || selectedRegion || "Select Location"}
          </ThemedText>
          <Feather name="chevron-down" size={14} color={theme.textSecondary} />
        </Pressable>

        <Modal
          visible={modalType !== null}
          animationType="slide"
          presentationStyle="pageSheet"
          onRequestClose={() => setModalType(null)}
        >
          <View style={[styles.modalContainer, { backgroundColor: theme.backgroundRoot }]}>
            <View style={[styles.modalHeader, { paddingTop: Platform.OS === "ios" ? Spacing.lg : insets.top + Spacing.lg }]}>
              <ThemedText type="h2">{modalConfig.title}</ThemedText>
              <Pressable onPress={() => setModalType(null)}>
                <Feather name="x" size={24} color={theme.text} />
              </Pressable>
            </View>
            <FlatList
              data={modalConfig.data}
              keyExtractor={(item) => item}
              renderItem={({ item }) => (
                <Pressable
                  onPress={() => modalConfig.onSelect(item)}
                  style={[styles.modalItem, { borderBottomColor: theme.border }]}
                >
                  <ThemedText type="body">{item}</ThemedText>
                  <Feather name="chevron-right" size={20} color={theme.textSecondary} />
                </Pressable>
              )}
              contentContainerStyle={{ paddingBottom: insets.bottom + Spacing.xl }}
            />
          </View>
        </Modal>
      </View>
    );
  }

  return (
    <View style={styles.container}>
      {renderDropdown("Region", selectedRegion, "All Regions", "region")}
      {renderDropdown("City", selectedCity, "All Cities", "city", !selectedRegion)}
      {renderDropdown("Barangay", selectedBarangay, "All Barangays", "barangay", !selectedCity)}

      <Modal
        visible={modalType !== null}
        animationType="slide"
        presentationStyle="pageSheet"
        onRequestClose={() => setModalType(null)}
      >
        <View style={[styles.modalContainer, { backgroundColor: theme.backgroundRoot }]}>
          <View style={[styles.modalHeader, { paddingTop: Platform.OS === "ios" ? Spacing.lg : insets.top + Spacing.lg }]}>
            <ThemedText type="h2">{modalConfig.title}</ThemedText>
            <Pressable onPress={() => setModalType(null)}>
              <Feather name="x" size={24} color={theme.text} />
            </Pressable>
          </View>
          <FlatList
            data={modalConfig.data}
            keyExtractor={(item) => item}
            renderItem={({ item }) => (
              <Pressable
                onPress={() => modalConfig.onSelect(item)}
                style={[styles.modalItem, { borderBottomColor: theme.border }]}
              >
                <ThemedText type="body">{item}</ThemedText>
                <Feather name="chevron-right" size={20} color={theme.textSecondary} />
              </Pressable>
            )}
            contentContainerStyle={{ paddingBottom: insets.bottom + Spacing.xl }}
          />
        </View>
      </Modal>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    gap: Spacing.md,
  },
  dropdown: {
    flexDirection: "row",
    alignItems: "center",
    justifyContent: "space-between",
    paddingHorizontal: Spacing.lg,
    paddingVertical: Spacing.md,
    borderRadius: BorderRadius.md,
    borderWidth: 1,
  },
  dropdownCompact: {
    paddingVertical: Spacing.sm,
  },
  dropdownContent: {
    flex: 1,
    marginRight: Spacing.sm,
  },
  compactContainer: {
    flexDirection: "row",
    alignItems: "center",
    gap: Spacing.sm,
  },
  compactButton: {
    flexDirection: "row",
    alignItems: "center",
    gap: Spacing.xs,
  },
  modalContainer: {
    flex: 1,
  },
  modalHeader: {
    flexDirection: "row",
    justifyContent: "space-between",
    alignItems: "center",
    paddingHorizontal: Spacing.lg,
    paddingBottom: Spacing.lg,
    borderBottomWidth: 1,
    borderBottomColor: "rgba(0,0,0,0.1)",
  },
  modalItem: {
    flexDirection: "row",
    justifyContent: "space-between",
    alignItems: "center",
    paddingHorizontal: Spacing.lg,
    paddingVertical: Spacing.lg,
    borderBottomWidth: 1,
  },
});
