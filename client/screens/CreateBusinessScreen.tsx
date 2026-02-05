import React, { useState, useEffect } from "react";
import {
  StyleSheet,
  View,
  ScrollView,
  TextInput,
  Pressable,
  Switch,
  Modal,
  FlatList,
  Platform,
} from "react-native";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import { useHeaderHeight } from "@react-navigation/elements";
import { useNavigation, useRoute, RouteProp } from "@react-navigation/native";
import { NativeStackNavigationProp } from "@react-navigation/native-stack";
import { Feather } from "@expo/vector-icons";
import * as Haptics from "expo-haptics";

import { ThemedText } from "@/components/ThemedText";
import { Button } from "@/components/Button";
import { LocationSelector } from "@/components/LocationSelector";
import { useTheme } from "@/hooks/useTheme";
import { Spacing, BorderRadius, Shadows, Typography } from "@/constants/theme";
import { Business } from "@/data/models";
import { categories, getCategoryById } from "@/data/categories";
import { addBusiness, updateBusiness, getBusinessById, setMyBusiness } from "@/data/repository";
import { RootStackParamList } from "@/navigation/RootStackNavigator";

type NavigationProp = NativeStackNavigationProp<RootStackParamList>;
type RouteProps = RouteProp<RootStackParamList, "CreateBusiness">;

type Step = 1 | 2 | 3 | 4 | 5;

interface FormData {
  name: string;
  categoryId: string;
  description: string;
  phone: string;
  email: string;
  facebookLink: string;
  websiteLink: string;
  region: string;
  city: string;
  barangay: string;
  catersOutsideArea: boolean;
  serviceAreas: string[];
  priceRange: string;
  tags: string[];
}

const initialFormData: FormData = {
  name: "",
  categoryId: "",
  description: "",
  phone: "",
  email: "",
  facebookLink: "",
  websiteLink: "",
  region: "",
  city: "",
  barangay: "",
  catersOutsideArea: false,
  serviceAreas: [],
  priceRange: "",
  tags: [],
};

export default function CreateBusinessScreen() {
  const insets = useSafeAreaInsets();
  const headerHeight = useHeaderHeight();
  const { theme } = useTheme();
  const navigation = useNavigation<NavigationProp>();
  const route = useRoute<RouteProps>();
  const businessId = route.params?.businessId;
  const isEditing = !!businessId;

  const [step, setStep] = useState<Step>(1);
  const [formData, setFormData] = useState<FormData>(initialFormData);
  const [showCategoryModal, setShowCategoryModal] = useState(false);
  const [serviceAreaInput, setServiceAreaInput] = useState("");
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    if (isEditing && businessId) {
      loadExistingBusiness();
    }
  }, [businessId]);

  const loadExistingBusiness = async () => {
    const business = await getBusinessById(businessId!);
    if (business) {
      setFormData({
        name: business.name,
        categoryId: business.categoryId,
        description: business.description,
        phone: business.phone,
        email: business.email,
        facebookLink: business.facebookLink || "",
        websiteLink: business.websiteLink || "",
        region: business.location.region,
        city: business.location.city,
        barangay: business.location.barangay,
        catersOutsideArea: business.catersOutsideArea,
        serviceAreas: business.serviceAreas || [],
        priceRange: business.priceRange || "",
        tags: business.tags,
      });
    }
  };

  const updateForm = (key: keyof FormData, value: any) => {
    setFormData((prev) => ({ ...prev, [key]: value }));
  };

  const handleNext = () => {
    if (step < 5) {
      setStep((step + 1) as Step);
    }
  };

  const handleBack = () => {
    if (step > 1) {
      setStep((step - 1) as Step);
    } else {
      navigation.goBack();
    }
  };

  const handleAddServiceArea = () => {
    if (serviceAreaInput.trim()) {
      setFormData((prev) => ({
        ...prev,
        serviceAreas: [...prev.serviceAreas, serviceAreaInput.trim()],
      }));
      setServiceAreaInput("");
    }
  };

  const handleRemoveServiceArea = (index: number) => {
    setFormData((prev) => ({
      ...prev,
      serviceAreas: prev.serviceAreas.filter((_, i) => i !== index),
    }));
  };

  const handleSubmit = async () => {
    setLoading(true);
    Haptics.impactAsync(Haptics.ImpactFeedbackStyle.Medium);

    try {
      const businessData = {
        name: formData.name,
        categoryId: formData.categoryId,
        description: formData.description,
        phone: formData.phone,
        email: formData.email,
        facebookLink: formData.facebookLink || undefined,
        websiteLink: formData.websiteLink || undefined,
        location: {
          region: formData.region,
          city: formData.city,
          barangay: formData.barangay,
        },
        catersOutsideArea: formData.catersOutsideArea,
        serviceAreas: formData.serviceAreas.length > 0 ? formData.serviceAreas : undefined,
        priceRange: formData.priceRange || undefined,
        tags: formData.tags,
        isFeatured: false,
      };

      let result: Business | undefined;
      if (isEditing && businessId) {
        result = await updateBusiness(businessId, businessData);
      } else {
        result = await addBusiness(businessData);
        if (result) {
          await setMyBusiness(result.id);
        }
      }

      Haptics.notificationAsync(Haptics.NotificationFeedbackType.Success);
      navigation.goBack();
    } catch (error) {
      Haptics.notificationAsync(Haptics.NotificationFeedbackType.Error);
    } finally {
      setLoading(false);
    }
  };

  const isStepValid = () => {
    switch (step) {
      case 1:
        return formData.name.trim() && formData.categoryId && formData.description.trim();
      case 2:
        return formData.phone.trim() && formData.email.trim();
      case 3:
        return formData.region && formData.city && formData.barangay;
      case 4:
        return true;
      case 5:
        return true;
      default:
        return false;
    }
  };

  const renderStepIndicator = () => (
    <View style={styles.stepIndicator}>
      {[1, 2, 3, 4, 5].map((s) => (
        <View
          key={s}
          style={[
            styles.stepDot,
            {
              backgroundColor: s <= step ? theme.primary : theme.border,
              width: s === step ? 24 : 8,
            },
          ]}
        />
      ))}
    </View>
  );

  const renderInput = (
    label: string,
    value: string,
    key: keyof FormData,
    options?: {
      placeholder?: string;
      multiline?: boolean;
      keyboardType?: "default" | "phone-pad" | "email-address" | "url";
    }
  ) => (
    <View style={styles.inputContainer}>
      <ThemedText type="small" style={[styles.inputLabel, { color: theme.textSecondary }]}>
        {label}
      </ThemedText>
      <TextInput
        style={[
          styles.input,
          {
            backgroundColor: theme.backgroundDefault,
            borderColor: theme.border,
            color: theme.text,
          },
          options?.multiline && styles.multilineInput,
        ]}
        value={value}
        onChangeText={(text) => updateForm(key, text)}
        placeholder={options?.placeholder || `Enter ${label.toLowerCase()}`}
        placeholderTextColor={theme.textDisabled}
        multiline={options?.multiline}
        keyboardType={options?.keyboardType}
        autoCapitalize={options?.keyboardType === "email-address" ? "none" : "sentences"}
      />
    </View>
  );

  const renderStep1 = () => (
    <View style={styles.stepContent}>
      <ThemedText type="h2" style={styles.stepTitle}>
        Basic Information
      </ThemedText>
      <ThemedText type="body" style={{ color: theme.textSecondary, marginBottom: Spacing.xl }}>
        Tell us about your business
      </ThemedText>

      {renderInput("Business Name", formData.name, "name")}

      <View style={styles.inputContainer}>
        <ThemedText type="small" style={[styles.inputLabel, { color: theme.textSecondary }]}>
          Category
        </ThemedText>
        <Pressable
          onPress={() => setShowCategoryModal(true)}
          style={[
            styles.input,
            styles.selectInput,
            { backgroundColor: theme.backgroundDefault, borderColor: theme.border },
          ]}
        >
          <ThemedText type="body" style={{ color: formData.categoryId ? theme.text : theme.textDisabled }}>
            {formData.categoryId ? getCategoryById(formData.categoryId)?.name : "Select a category"}
          </ThemedText>
          <Feather name="chevron-down" size={20} color={theme.textSecondary} />
        </Pressable>
      </View>

      {renderInput("Description", formData.description, "description", {
        multiline: true,
        placeholder: "Describe your services, experience, and what makes you unique",
      })}
    </View>
  );

  const renderStep2 = () => (
    <View style={styles.stepContent}>
      <ThemedText type="h2" style={styles.stepTitle}>
        Contact Information
      </ThemedText>
      <ThemedText type="body" style={{ color: theme.textSecondary, marginBottom: Spacing.xl }}>
        How can customers reach you?
      </ThemedText>

      {renderInput("Phone Number", formData.phone, "phone", { keyboardType: "phone-pad" })}
      {renderInput("Email Address", formData.email, "email", { keyboardType: "email-address" })}
      {renderInput("Facebook Page (optional)", formData.facebookLink, "facebookLink", { keyboardType: "url" })}
      {renderInput("Website (optional)", formData.websiteLink, "websiteLink", { keyboardType: "url" })}
    </View>
  );

  const renderStep3 = () => (
    <View style={styles.stepContent}>
      <ThemedText type="h2" style={styles.stepTitle}>
        Location
      </ThemedText>
      <ThemedText type="body" style={{ color: theme.textSecondary, marginBottom: Spacing.xl }}>
        Where is your business located?
      </ThemedText>

      <LocationSelector
        selectedRegion={formData.region}
        selectedCity={formData.city}
        selectedBarangay={formData.barangay}
        onRegionChange={(region) => updateForm("region", region)}
        onCityChange={(city) => updateForm("city", city)}
        onBarangayChange={(barangay) => updateForm("barangay", barangay)}
      />

      <View style={[styles.toggleRow, { marginTop: Spacing.xl }]}>
        <View style={{ flex: 1 }}>
          <ThemedText type="h4">Cater Outside Area</ThemedText>
          <ThemedText type="small" style={{ color: theme.textSecondary }}>
            Do you serve customers outside your location?
          </ThemedText>
        </View>
        <Switch
          value={formData.catersOutsideArea}
          onValueChange={(value) => updateForm("catersOutsideArea", value)}
          trackColor={{ false: theme.border, true: theme.primary }}
        />
      </View>

      {formData.catersOutsideArea ? (
        <View style={styles.serviceAreasSection}>
          <ThemedText type="h4" style={{ marginBottom: Spacing.sm }}>
            Service Areas
          </ThemedText>
          <View style={styles.serviceAreaInput}>
            <TextInput
              style={[
                styles.input,
                { flex: 1, backgroundColor: theme.backgroundDefault, borderColor: theme.border, color: theme.text },
              ]}
              value={serviceAreaInput}
              onChangeText={setServiceAreaInput}
              placeholder="Add a service area"
              placeholderTextColor={theme.textDisabled}
              onSubmitEditing={handleAddServiceArea}
            />
            <Pressable
              onPress={handleAddServiceArea}
              style={[styles.addButton, { backgroundColor: theme.primary }]}
            >
              <Feather name="plus" size={20} color="#FFF" />
            </Pressable>
          </View>
          <View style={styles.serviceAreaChips}>
            {formData.serviceAreas.map((area, index) => (
              <View key={index} style={[styles.chip, { backgroundColor: theme.backgroundSecondary }]}>
                <ThemedText type="small">{area}</ThemedText>
                <Pressable onPress={() => handleRemoveServiceArea(index)}>
                  <Feather name="x" size={16} color={theme.textSecondary} />
                </Pressable>
              </View>
            ))}
          </View>
        </View>
      ) : null}
    </View>
  );

  const renderStep4 = () => (
    <View style={styles.stepContent}>
      <ThemedText type="h2" style={styles.stepTitle}>
        Additional Details
      </ThemedText>
      <ThemedText type="body" style={{ color: theme.textSecondary, marginBottom: Spacing.xl }}>
        Optional information to help customers
      </ThemedText>

      {renderInput("Price Range (optional)", formData.priceRange, "priceRange", {
        placeholder: "e.g., ₱25,000 - ₱100,000",
      })}

      <View style={[styles.mediaPlaceholder, { borderColor: theme.border }]}>
        <Feather name="image" size={40} color={theme.textSecondary} />
        <ThemedText type="body" style={{ color: theme.textSecondary }}>
          Logo & Cover Image
        </ThemedText>
        <ThemedText type="caption" style={{ color: theme.textDisabled }}>
          Coming soon
        </ThemedText>
      </View>
    </View>
  );

  const renderStep5 = () => (
    <View style={styles.stepContent}>
      <ThemedText type="h2" style={styles.stepTitle}>
        Review & Submit
      </ThemedText>
      <ThemedText type="body" style={{ color: theme.textSecondary, marginBottom: Spacing.xl }}>
        Review your business information
      </ThemedText>

      <View style={[styles.reviewCard, { backgroundColor: theme.backgroundDefault }, Shadows.card]}>
        <View style={styles.reviewSection}>
          <ThemedText type="caption" style={{ color: theme.textSecondary }}>
            Business Name
          </ThemedText>
          <ThemedText type="h4">{formData.name}</ThemedText>
        </View>
        <View style={styles.reviewSection}>
          <ThemedText type="caption" style={{ color: theme.textSecondary }}>
            Category
          </ThemedText>
          <ThemedText type="body">{getCategoryById(formData.categoryId)?.name}</ThemedText>
        </View>
        <View style={styles.reviewSection}>
          <ThemedText type="caption" style={{ color: theme.textSecondary }}>
            Location
          </ThemedText>
          <ThemedText type="body">
            {formData.barangay}, {formData.city}, {formData.region}
          </ThemedText>
        </View>
        <View style={styles.reviewSection}>
          <ThemedText type="caption" style={{ color: theme.textSecondary }}>
            Contact
          </ThemedText>
          <ThemedText type="body">{formData.phone}</ThemedText>
          <ThemedText type="small" style={{ color: theme.textSecondary }}>
            {formData.email}
          </ThemedText>
        </View>
        {formData.catersOutsideArea ? (
          <View style={styles.reviewSection}>
            <ThemedText type="caption" style={{ color: theme.textSecondary }}>
              Service Areas
            </ThemedText>
            <ThemedText type="body">
              {formData.serviceAreas.length > 0 ? formData.serviceAreas.join(", ") : "Caters outside area"}
            </ThemedText>
          </View>
        ) : null}
      </View>
    </View>
  );

  const renderCurrentStep = () => {
    switch (step) {
      case 1:
        return renderStep1();
      case 2:
        return renderStep2();
      case 3:
        return renderStep3();
      case 4:
        return renderStep4();
      case 5:
        return renderStep5();
    }
  };

  return (
    <View style={[styles.container, { backgroundColor: theme.backgroundRoot }]}>
      <ScrollView
        style={styles.scrollView}
        contentContainerStyle={{
          paddingTop: headerHeight + Spacing.lg,
          paddingBottom: 120,
          paddingHorizontal: Spacing.lg,
        }}
        keyboardShouldPersistTaps="handled"
      >
        {renderStepIndicator()}
        {renderCurrentStep()}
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
        <View style={styles.footerButtons}>
          <Pressable onPress={handleBack} style={styles.backButton}>
            <Feather name="arrow-left" size={24} color={theme.text} />
          </Pressable>
          <Button
            onPress={step === 5 ? handleSubmit : handleNext}
            disabled={!isStepValid() || loading}
            style={styles.nextButton}
          >
            {step === 5 ? (isEditing ? "Update Business" : "Create Business") : "Next"}
          </Button>
        </View>
      </View>

      <Modal
        visible={showCategoryModal}
        animationType="slide"
        presentationStyle="pageSheet"
        onRequestClose={() => setShowCategoryModal(false)}
      >
        <View style={[styles.modalContainer, { backgroundColor: theme.backgroundRoot }]}>
          <View style={[styles.modalHeader, { paddingTop: Platform.OS === "ios" ? Spacing.lg : insets.top + Spacing.lg }]}>
            <ThemedText type="h2">Select Category</ThemedText>
            <Pressable onPress={() => setShowCategoryModal(false)}>
              <Feather name="x" size={24} color={theme.text} />
            </Pressable>
          </View>
          <FlatList
            data={categories}
            keyExtractor={(item) => item.id}
            renderItem={({ item }) => (
              <Pressable
                onPress={() => {
                  updateForm("categoryId", item.id);
                  setShowCategoryModal(false);
                }}
                style={[
                  styles.categoryItem,
                  { borderBottomColor: theme.border },
                  formData.categoryId === item.id && { backgroundColor: theme.backgroundSecondary },
                ]}
              >
                <Feather name={item.icon as any} size={24} color={theme.primary} />
                <ThemedText type="body" style={styles.categoryName}>
                  {item.name}
                </ThemedText>
                {formData.categoryId === item.id ? (
                  <Feather name="check" size={20} color={theme.primary} />
                ) : null}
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
    flex: 1,
  },
  scrollView: {
    flex: 1,
  },
  stepIndicator: {
    flexDirection: "row",
    justifyContent: "center",
    alignItems: "center",
    gap: Spacing.sm,
    marginBottom: Spacing.xl,
  },
  stepDot: {
    height: 8,
    borderRadius: BorderRadius.full,
  },
  stepContent: {
    flex: 1,
  },
  stepTitle: {
    marginBottom: Spacing.sm,
  },
  inputContainer: {
    marginBottom: Spacing.lg,
  },
  inputLabel: {
    marginBottom: Spacing.xs,
  },
  input: {
    height: Spacing.inputHeight,
    borderWidth: 1,
    borderRadius: BorderRadius.md,
    paddingHorizontal: Spacing.lg,
    ...Typography.body,
  },
  multilineInput: {
    height: 120,
    paddingTop: Spacing.md,
    textAlignVertical: "top",
  },
  selectInput: {
    flexDirection: "row",
    alignItems: "center",
    justifyContent: "space-between",
  },
  toggleRow: {
    flexDirection: "row",
    alignItems: "center",
    justifyContent: "space-between",
  },
  serviceAreasSection: {
    marginTop: Spacing.xl,
  },
  serviceAreaInput: {
    flexDirection: "row",
    gap: Spacing.sm,
  },
  addButton: {
    width: Spacing.inputHeight,
    height: Spacing.inputHeight,
    borderRadius: BorderRadius.md,
    justifyContent: "center",
    alignItems: "center",
  },
  serviceAreaChips: {
    flexDirection: "row",
    flexWrap: "wrap",
    gap: Spacing.sm,
    marginTop: Spacing.md,
  },
  chip: {
    flexDirection: "row",
    alignItems: "center",
    gap: Spacing.xs,
    paddingHorizontal: Spacing.md,
    paddingVertical: Spacing.sm,
    borderRadius: BorderRadius.full,
  },
  mediaPlaceholder: {
    height: 150,
    borderWidth: 2,
    borderStyle: "dashed",
    borderRadius: BorderRadius.lg,
    justifyContent: "center",
    alignItems: "center",
    gap: Spacing.sm,
    marginTop: Spacing.lg,
  },
  reviewCard: {
    padding: Spacing.lg,
    borderRadius: BorderRadius.lg,
  },
  reviewSection: {
    marginBottom: Spacing.lg,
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
  footerButtons: {
    flexDirection: "row",
    gap: Spacing.md,
  },
  backButton: {
    width: 52,
    height: 52,
    justifyContent: "center",
    alignItems: "center",
    borderRadius: BorderRadius.md,
    borderWidth: 1,
    borderColor: "rgba(0,0,0,0.1)",
  },
  nextButton: {
    flex: 1,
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
  categoryItem: {
    flexDirection: "row",
    alignItems: "center",
    gap: Spacing.lg,
    paddingHorizontal: Spacing.lg,
    paddingVertical: Spacing.lg,
    borderBottomWidth: 1,
  },
  categoryName: {
    flex: 1,
  },
});
