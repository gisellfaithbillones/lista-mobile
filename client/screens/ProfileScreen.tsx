import React, { useState, useCallback } from "react";
import { StyleSheet, View, Pressable } from "react-native";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import { useHeaderHeight } from "@react-navigation/elements";
import { useBottomTabBarHeight } from "@react-navigation/bottom-tabs";
import { useNavigation, useFocusEffect, CompositeNavigationProp } from "@react-navigation/native";
import { NativeStackNavigationProp } from "@react-navigation/native-stack";
import { BottomTabNavigationProp } from "@react-navigation/bottom-tabs";
import { Feather } from "@expo/vector-icons";
import { Image } from "expo-image";

import { KeyboardAwareScrollViewCompat } from "@/components/KeyboardAwareScrollViewCompat";
import { ThemedText } from "@/components/ThemedText";
import { Button } from "@/components/Button";
import { useTheme } from "@/hooks/useTheme";
import { Spacing, BorderRadius, Shadows } from "@/constants/theme";
import { Business } from "@/data/models";
import { getMyBusiness, getBusinessById } from "@/data/repository";
import { RootStackParamList } from "@/navigation/RootStackNavigator";
import { MainTabParamList } from "@/navigation/MainTabNavigator";

type NavigationProp = CompositeNavigationProp<
  BottomTabNavigationProp<MainTabParamList>,
  NativeStackNavigationProp<RootStackParamList>
>;

export default function ProfileScreen() {
  const insets = useSafeAreaInsets();
  const headerHeight = useHeaderHeight();
  const tabBarHeight = useBottomTabBarHeight();
  const { theme } = useTheme();
  const navigation = useNavigation<NavigationProp>();

  const [myBusiness, setMyBusiness] = useState<Business | null>(null);

  const loadData = useCallback(async () => {
    const myBusinessId = await getMyBusiness();
    if (myBusinessId) {
      const biz = await getBusinessById(myBusinessId as string);
      setMyBusiness(biz || null);
    }
  }, []);

  useFocusEffect(
    useCallback(() => {
      loadData();
    }, [loadData])
  );

  const handleCreateBusiness = () => {
    navigation.navigate("CreateBusiness");
  };

  const handleProviderDashboard = () => {
    if (myBusiness) {
      navigation.navigate("ProviderDashboard", { businessId: myBusiness.id });
    }
  };

  const placeholderLogo = require("../../assets/images/placeholder-logo.png");

  return (
    <KeyboardAwareScrollViewCompat
      style={[styles.container, { backgroundColor: theme.backgroundRoot }]}
      contentContainerStyle={{
        paddingTop: headerHeight + Spacing.xl,
        paddingBottom: tabBarHeight + Spacing.xl,
        paddingHorizontal: Spacing.lg,
      }}
      scrollIndicatorInsets={{ bottom: insets.bottom }}
    >
      <View style={styles.profileHeader}>
        <View style={[styles.avatarContainer, { backgroundColor: theme.backgroundDefault }]}>
          <Feather name="user" size={40} color={theme.textSecondary} />
        </View>
        <ThemedText type="h2">My Account</ThemedText>
        <ThemedText type="small" style={{ color: theme.textSecondary }}>
          Manage your profile and business
        </ThemedText>
      </View>

      <View style={styles.section}>
        <ThemedText type="h3" style={styles.sectionTitle}>
          Business
        </ThemedText>

        {myBusiness ? (
          <Pressable
            onPress={handleProviderDashboard}
            style={[styles.businessCard, { backgroundColor: theme.backgroundDefault }, Shadows.card]}
          >
            <Image
              source={myBusiness.logoUrl ? { uri: myBusiness.logoUrl } : placeholderLogo}
              style={styles.businessLogo}
              contentFit="cover"
            />
            <View style={styles.businessInfo}>
              <ThemedText type="h4">{myBusiness.name}</ThemedText>
              <ThemedText type="caption" style={{ color: theme.textSecondary }}>
                {myBusiness.location.city}, {myBusiness.location.region}
              </ThemedText>
            </View>
            <Feather name="chevron-right" size={24} color={theme.textSecondary} />
          </Pressable>
        ) : (
          <View style={[styles.noBusiness, { backgroundColor: theme.backgroundDefault }, Shadows.card]}>
            <Feather name="briefcase" size={40} color={theme.textSecondary} />
            <ThemedText type="h4" style={styles.noBusinessTitle}>
              No business yet
            </ThemedText>
            <ThemedText type="small" style={{ color: theme.textSecondary, textAlign: "center" }}>
              Create your business listing to reach more customers
            </ThemedText>
            <Button onPress={handleCreateBusiness} style={styles.createButton}>
              Create Business
            </Button>
          </View>
        )}
      </View>

      <View style={styles.section}>
        <ThemedText type="h3" style={styles.sectionTitle}>
          Settings
        </ThemedText>

        <View style={[styles.settingsList, { backgroundColor: theme.backgroundDefault }, Shadows.card]}>
          <Pressable style={styles.settingsItem}>
            <Feather name="bell" size={20} color={theme.text} />
            <ThemedText type="body" style={styles.settingsText}>
              Notifications
            </ThemedText>
            <Feather name="chevron-right" size={20} color={theme.textSecondary} />
          </Pressable>
          <View style={[styles.divider, { backgroundColor: theme.border }]} />
          <Pressable style={styles.settingsItem}>
            <Feather name="help-circle" size={20} color={theme.text} />
            <ThemedText type="body" style={styles.settingsText}>
              Help & Support
            </ThemedText>
            <Feather name="chevron-right" size={20} color={theme.textSecondary} />
          </Pressable>
          <View style={[styles.divider, { backgroundColor: theme.border }]} />
          <Pressable style={styles.settingsItem}>
            <Feather name="info" size={20} color={theme.text} />
            <ThemedText type="body" style={styles.settingsText}>
              About
            </ThemedText>
            <Feather name="chevron-right" size={20} color={theme.textSecondary} />
          </Pressable>
        </View>
      </View>
    </KeyboardAwareScrollViewCompat>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
  },
  profileHeader: {
    alignItems: "center",
    marginBottom: Spacing["2xl"],
  },
  avatarContainer: {
    width: 80,
    height: 80,
    borderRadius: BorderRadius.full,
    justifyContent: "center",
    alignItems: "center",
    marginBottom: Spacing.lg,
  },
  section: {
    marginBottom: Spacing.xl,
  },
  sectionTitle: {
    marginBottom: Spacing.md,
  },
  businessCard: {
    flexDirection: "row",
    alignItems: "center",
    padding: Spacing.lg,
    borderRadius: BorderRadius.lg,
    gap: Spacing.md,
  },
  businessLogo: {
    width: 50,
    height: 50,
    borderRadius: BorderRadius.full,
  },
  businessInfo: {
    flex: 1,
  },
  noBusiness: {
    alignItems: "center",
    padding: Spacing.xl,
    borderRadius: BorderRadius.lg,
    gap: Spacing.md,
  },
  noBusinessTitle: {
    marginTop: Spacing.sm,
  },
  createButton: {
    marginTop: Spacing.md,
    paddingHorizontal: Spacing["2xl"],
  },
  settingsList: {
    borderRadius: BorderRadius.lg,
    overflow: "hidden",
  },
  settingsItem: {
    flexDirection: "row",
    alignItems: "center",
    padding: Spacing.lg,
    gap: Spacing.md,
  },
  settingsText: {
    flex: 1,
  },
  divider: {
    height: 1,
    marginLeft: Spacing.lg + 20 + Spacing.md,
  },
});
