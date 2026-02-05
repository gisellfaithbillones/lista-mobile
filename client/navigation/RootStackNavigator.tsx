import React from "react";
import { createNativeStackNavigator } from "@react-navigation/native-stack";
import MainTabNavigator from "@/navigation/MainTabNavigator";
import SearchResultsScreen from "@/screens/SearchResultsScreen";
import BusinessProfileScreen from "@/screens/BusinessProfileScreen";
import ReviewsScreen from "@/screens/ReviewsScreen";
import ProviderDashboardScreen from "@/screens/ProviderDashboardScreen";
import CreateBusinessScreen from "@/screens/CreateBusinessScreen";
import { useScreenOptions } from "@/hooks/useScreenOptions";

export type RootStackParamList = {
  Main: undefined;
  SearchResults: { query?: string; categoryId?: string };
  BusinessProfile: { businessId: string };
  Reviews: { businessId: string };
  ProviderDashboard: { businessId: string };
  CreateBusiness: { businessId?: string } | undefined;
};

const Stack = createNativeStackNavigator<RootStackParamList>();

export default function RootStackNavigator() {
  const screenOptions = useScreenOptions();

  return (
    <Stack.Navigator screenOptions={screenOptions}>
      <Stack.Screen
        name="Main"
        component={MainTabNavigator}
        options={{ headerShown: false }}
      />
      <Stack.Screen
        name="SearchResults"
        component={SearchResultsScreen}
        options={{
          headerShown: false,
        }}
      />
      <Stack.Screen
        name="BusinessProfile"
        component={BusinessProfileScreen}
        options={{
          headerShown: false,
        }}
      />
      <Stack.Screen
        name="Reviews"
        component={ReviewsScreen}
        options={{
          headerTitle: "Reviews",
        }}
      />
      <Stack.Screen
        name="ProviderDashboard"
        component={ProviderDashboardScreen}
        options={{
          headerTitle: "My Business",
        }}
      />
      <Stack.Screen
        name="CreateBusiness"
        component={CreateBusinessScreen}
        options={{
          headerTitle: "Create Business",
        }}
      />
    </Stack.Navigator>
  );
}
