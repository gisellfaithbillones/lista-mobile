import 'package:flutter/material.dart';

import '../models/business_draft.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/themed_text.dart';

class CreateBusinessFlow extends StatefulWidget {
  const CreateBusinessFlow({super.key});

  @override
  State<CreateBusinessFlow> createState() => _CreateBusinessFlowState();
}

class _CreateBusinessFlowState extends State<CreateBusinessFlow> {
  int _currentStep = 0;
  final BusinessDraft _draft = BusinessDraft();

  final _pageController = PageController();

  bool get _isLastStep => _currentStep == 4;

  bool get _canContinue {
    // Simple per-step validation for now.
    switch (_currentStep) {
      case 0:
        return _draft.businessName.trim().isNotEmpty;
      default:
        return true;
    }
  }

  void _goBack() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep -= 1;
      });
      _pageController.previousPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  void _goNext() {
    if (!_canContinue) return;
    if (_isLastStep) {
      _submit();
      return;
    }
    setState(() {
      _currentStep += 1;
    });
    _pageController.nextPage(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  void _submit() {
    // For now, just pop back. Later this can call an API.
    Navigator.of(context).pop(_draft);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;

    return Scaffold(
      backgroundColor: colors.backgroundRoot,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Spacing.lg,
                vertical: Spacing.md,
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    color: colors.primaryNavy,
                    onPressed: _goBack,
                  ),
                  const SizedBox(width: Spacing.sm),
                  const ThemedText(
                    'Create Business',
                    type: ThemedTextType.h3,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(
                left: Spacing.lg,
                right: Spacing.lg,
                bottom: Spacing.md,
              ),
              child: _StepIndicator(currentStep: _currentStep),
            ),
            const SizedBox(height: Spacing.sm),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _BasicInfoStep(
                      draft: _draft,
                      onChanged: (updated) => setState(() {
                        _draft.businessName = updated.businessName;
                        _draft.category = updated.category;
                        _draft.description = updated.description;
                      }),
                    ),
                    _ContactInfoStep(
                      draft: _draft,
                      onChanged: (updated) => setState(() {
                        _draft.phoneNumber = updated.phoneNumber;
                        _draft.emailAddress = updated.emailAddress;
                        _draft.facebookPage = updated.facebookPage;
                        _draft.website = updated.website;
                      }),
                    ),
                    _LocationStep(
                      draft: _draft,
                      onChanged: (updated) => setState(() {
                        _draft.region = updated.region;
                        _draft.city = updated.city;
                        _draft.barangay = updated.barangay;
                        _draft.caterOutsideArea = updated.caterOutsideArea;
                        _draft.serviceAreas = List<String>.from(updated.serviceAreas);
                      }),
                    ),
                    _AdditionalDetailsStep(
                      draft: _draft,
                      onChanged: (updated) => setState(() {
                        _draft.priceRange = updated.priceRange;
                      }),
                    ),
                    _ReviewSubmitStep(draft: _draft),
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  Spacing.lg,
                  Spacing.md,
                  Spacing.lg,
                  Spacing.lg,
                ),
                child: Row(
                  children: [
                    if (_currentStep > 0)
                      IconButton(
                        icon: const Icon(Icons.arrow_back),
                        color: colors.primaryNavy,
                        onPressed: _goBack,
                      )
                    else
                      const SizedBox(width: 48),
                    const SizedBox(width: Spacing.md),
                    Expanded(
                      child: AppButton(
                        label: _isLastStep ? 'Create Business' : 'Next',
                        onPress: _canContinue ? _goNext : null,
                        disabled: !_canContinue,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  final int currentStep;

  const _StepIndicator({required this.currentStep});

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        final isActive = index == currentStep;
        final isCompleted = index < currentStep;
        final color = isActive || isCompleted
            ? colors.primary
            : colors.border;

        return Container(
          width: 10,
          height: 10,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        );
      }),
    );
  }
}

/// --- Step 1: Basic Information ------------------------------------------------

class _BasicInfoStep extends StatelessWidget {
  final BusinessDraft draft;
  final ValueChanged<BusinessDraft> onChanged;

  const _BasicInfoStep({
    required this.draft,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: Spacing.lg),
          const ThemedText('Basic Information', type: ThemedTextType.h3),
          const SizedBox(height: Spacing.xs),
          ThemedText(
            'Tell us about your business',
            type: ThemedTextType.small,
            lightColor: colors.textSecondary,
            darkColor: colors.textSecondary,
          ),
          const SizedBox(height: Spacing.xl),
          const ThemedText('Business Name', type: ThemedTextType.small),
          const SizedBox(height: Spacing.xs),
          _TextFieldCard(
            initialValue: draft.businessName,
            hintText: 'Enter business name',
            onChanged: (value) =>
                onChanged(draft.copyWith(businessName: value)),
          ),
          const SizedBox(height: Spacing.lg),
          const ThemedText('Category', type: ThemedTextType.small),
          const SizedBox(height: Spacing.xs),
          _DropdownCard(
            value: draft.category.isEmpty ? null : draft.category,
            hintText: 'Select a category',
            items: const [
              'Venue',
              'Catering',
              'Photography',
              'Entertainment',
            ],
            onChanged: (value) =>
                onChanged(draft.copyWith(category: value ?? '')),
          ),
          const SizedBox(height: Spacing.lg),
          const ThemedText('Description', type: ThemedTextType.small),
          const SizedBox(height: Spacing.xs),
          _TextFieldCard(
            initialValue: draft.description,
            hintText:
                'Describe your services, experience, and what makes you unique',
            maxLines: 4,
            onChanged: (value) =>
                onChanged(draft.copyWith(description: value)),
          ),
        ],
      ),
    );
  }
}

/// --- Step 2: Contact Information ----------------------------------------------

class _ContactInfoStep extends StatelessWidget {
  final BusinessDraft draft;
  final ValueChanged<BusinessDraft> onChanged;

  const _ContactInfoStep({
    required this.draft,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: Spacing.lg),
          const ThemedText('Contact Information', type: ThemedTextType.h3),
          const SizedBox(height: Spacing.xs),
          ThemedText(
            'How can customers reach you?',
            type: ThemedTextType.small,
            lightColor: colors.textSecondary,
            darkColor: colors.textSecondary,
          ),
          const SizedBox(height: Spacing.xl),
          const ThemedText('Phone Number', type: ThemedTextType.small),
          const SizedBox(height: Spacing.xs),
          _TextFieldCard(
            initialValue: draft.phoneNumber,
            hintText: 'Enter phone number',
            keyboardType: TextInputType.phone,
            onChanged: (value) =>
                onChanged(draft.copyWith(phoneNumber: value)),
          ),
          const SizedBox(height: Spacing.lg),
          const ThemedText('Email Address', type: ThemedTextType.small),
          const SizedBox(height: Spacing.xs),
          _TextFieldCard(
            initialValue: draft.emailAddress,
            hintText: 'Enter email address',
            keyboardType: TextInputType.emailAddress,
            onChanged: (value) =>
                onChanged(draft.copyWith(emailAddress: value)),
          ),
          const SizedBox(height: Spacing.lg),
          const ThemedText('Facebook Page (optional)',
              type: ThemedTextType.small),
          const SizedBox(height: Spacing.xs),
          _TextFieldCard(
            initialValue: draft.facebookPage,
            hintText: 'Enter facebook page (optional)',
            onChanged: (value) =>
                onChanged(draft.copyWith(facebookPage: value)),
          ),
          const SizedBox(height: Spacing.lg),
          const ThemedText('Website (optional)', type: ThemedTextType.small),
          const SizedBox(height: Spacing.xs),
          _TextFieldCard(
            initialValue: draft.website,
            hintText: 'Enter website (optional)',
            onChanged: (value) => onChanged(draft.copyWith(website: value)),
          ),
        ],
      ),
    );
  }
}

/// --- Step 3: Location & Service Areas -----------------------------------------

class _LocationStep extends StatefulWidget {
  final BusinessDraft draft;
  final ValueChanged<BusinessDraft> onChanged;

  const _LocationStep({
    required this.draft,
    required this.onChanged,
  });

  @override
  State<_LocationStep> createState() => _LocationStepState();
}

class _LocationStepState extends State<_LocationStep> {
  final TextEditingController _serviceAreaController = TextEditingController();

  @override
  void dispose() {
    _serviceAreaController.dispose();
    super.dispose();
  }

  void _toggleCaterOutside(bool value) {
    final updated = widget.draft.copyWith(caterOutsideArea: value);
    widget.onChanged(updated);
  }

  void _addServiceArea() {
    final text = _serviceAreaController.text.trim();
    if (text.isEmpty) return;

    final updatedAreas = List<String>.from(widget.draft.serviceAreas)
      ..add(text);
    final updated = widget.draft.copyWith(serviceAreas: updatedAreas);

    _serviceAreaController.clear();
    widget.onChanged(updated);
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: Spacing.lg),
          const ThemedText('Location', type: ThemedTextType.h3),
          const SizedBox(height: Spacing.xs),
          ThemedText(
            'Where is your business located?',
            type: ThemedTextType.small,
            lightColor: colors.textSecondary,
            darkColor: colors.textSecondary,
          ),
          const SizedBox(height: Spacing.xl),
          const ThemedText('Region', type: ThemedTextType.small),
          const SizedBox(height: Spacing.xs),
          _DropdownCard(
            value: widget.draft.region.isEmpty ? null : widget.draft.region,
            hintText: 'All Regions',
            items: const [
              'Davao Region',
              'NCR',
              'CALABARZON',
            ],
            onChanged: (value) =>
                widget.onChanged(widget.draft.copyWith(region: value ?? '')),
          ),
          const SizedBox(height: Spacing.lg),
          const ThemedText('City', type: ThemedTextType.small),
          const SizedBox(height: Spacing.xs),
          _DropdownCard(
            value: widget.draft.city.isEmpty ? null : widget.draft.city,
            hintText: 'All Cities',
            items: const [
              'Tagum',
              'Davao City',
            ],
            onChanged: (value) =>
                widget.onChanged(widget.draft.copyWith(city: value ?? '')),
          ),
          const SizedBox(height: Spacing.lg),
          const ThemedText('Barangay', type: ThemedTextType.small),
          const SizedBox(height: Spacing.xs),
          _DropdownCard(
            value: widget.draft.barangay.isEmpty ? null : widget.draft.barangay,
            hintText: 'All Barangays',
            items: const [
              'Apokon',
              'Bucana',
            ],
            onChanged: (value) =>
                widget.onChanged(widget.draft.copyWith(barangay: value ?? '')),
          ),
          const SizedBox(height: Spacing.xl),
          ThemedText(
            'Cater Outside Area',
            type: ThemedTextType.small,
          ),
          const SizedBox(height: Spacing.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: ThemedText(
                  'Do you serve customers outside your location?',
                  type: ThemedTextType.small,
                  lightColor: colors.textSecondary,
                  darkColor: colors.textSecondary,
                ),
              ),
              Switch(
                value: widget.draft.caterOutsideArea,
                onChanged: _toggleCaterOutside,
              ),
            ],
          ),
          if (widget.draft.caterOutsideArea) ...[
            const SizedBox(height: Spacing.xl),
            const ThemedText('Service Areas', type: ThemedTextType.small),
            const SizedBox(height: Spacing.xs),
            Row(
              children: [
                Expanded(
                  child: _TextFieldCard(
                    controller: _serviceAreaController,
                    hintText: 'Outside Philippines',
                    onChanged: (_) {},
                  ),
                ),
                const SizedBox(width: Spacing.md),
                SizedBox(
                  height: Spacing.buttonHeight,
                  width: Spacing.buttonHeight,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      backgroundColor: colors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(BorderRadiusValues.md),
                      ),
                    ),
                    onPressed: _addServiceArea,
                    child: const Icon(Icons.add, color: Colors.white),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Spacing.sm),
            Column(
              children: widget.draft.serviceAreas
                  .map(
                    (area) => Container(
                      width: double.infinity,
                      margin:
                          const EdgeInsets.only(bottom: Spacing.xs),
                      padding: const EdgeInsets.all(Spacing.md),
                      decoration: BoxDecoration(
                        color: colors.backgroundDefault,
                        borderRadius: BorderRadius.circular(
                            BorderRadiusValues.md),
                        border: Border.all(color: colors.border),
                      ),
                      child: ThemedText(
                        area,
                        type: ThemedTextType.body,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }
}

/// --- Step 4: Additional Details -----------------------------------------------

class _AdditionalDetailsStep extends StatelessWidget {
  final BusinessDraft draft;
  final ValueChanged<BusinessDraft> onChanged;

  const _AdditionalDetailsStep({
    required this.draft,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: Spacing.lg),
          const ThemedText('Additional Details', type: ThemedTextType.h3),
          const SizedBox(height: Spacing.xs),
          ThemedText(
            'Optional information to help customers',
            type: ThemedTextType.small,
            lightColor: colors.textSecondary,
            darkColor: colors.textSecondary,
          ),
          const SizedBox(height: Spacing.xl),
          const ThemedText('Price Range (optional)',
              type: ThemedTextType.small),
          const SizedBox(height: Spacing.xs),
          _TextFieldCard(
            initialValue: draft.priceRange,
            hintText: 'e.g., ₱25,000 - ₱100,000',
            onChanged: (value) =>
                onChanged(draft.copyWith(priceRange: value)),
          ),
          const SizedBox(height: Spacing.xl),
          Container(
            width: double.infinity,
            height: 160,
            decoration: BoxDecoration(
              color: colors.backgroundSecondary,
              borderRadius: BorderRadius.circular(BorderRadiusValues.lg),
              border: Border.all(
                color: colors.border,
                style: BorderStyle.solid,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.image_outlined,
                  size: 40,
                  color: colors.textSecondary,
                ),
                const SizedBox(height: Spacing.sm),
                const ThemedText(
                  'Logo & Cover Image',
                  type: ThemedTextType.body,
                ),
                const SizedBox(height: Spacing.xs),
                ThemedText(
                  'Coming soon',
                  type: ThemedTextType.small,
                  lightColor: colors.textSecondary,
                  darkColor: colors.textSecondary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// --- Step 5: Review & Submit --------------------------------------------------

class _ReviewSubmitStep extends StatelessWidget {
  final BusinessDraft draft;

  const _ReviewSubmitStep({required this.draft});

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: Spacing.lg),
          const ThemedText('Review & Submit', type: ThemedTextType.h3),
          const SizedBox(height: Spacing.xs),
          ThemedText(
            'Review your business information',
            type: ThemedTextType.small,
            lightColor: colors.textSecondary,
            darkColor: colors.textSecondary,
          ),
          const SizedBox(height: Spacing.xl),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(Spacing.lg),
            decoration: BoxDecoration(
              color: colors.backgroundDefault,
              borderRadius: BorderRadius.circular(BorderRadiusValues.lg),
              boxShadow: AppShadows.card,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ThemedText(
                  'Business Name',
                  type: ThemedTextType.small,
                ),
                const SizedBox(height: Spacing.xs),
                ThemedText(
                  draft.businessName.isEmpty
                      ? '-'
                      : draft.businessName,
                  type: ThemedTextType.body,
                ),
                const SizedBox(height: Spacing.md),
                const ThemedText(
                  'Category',
                  type: ThemedTextType.small,
                ),
                const SizedBox(height: Spacing.xs),
                ThemedText(
                  draft.category.isEmpty ? '-' : draft.category,
                  type: ThemedTextType.body,
                ),
                const SizedBox(height: Spacing.md),
                const ThemedText(
                  'Price Range',
                  type: ThemedTextType.small,
                ),
                const SizedBox(height: Spacing.xs),
                ThemedText(
                  draft.priceRange.isEmpty ? '-' : draft.priceRange,
                  type: ThemedTextType.body,
                ),
                const SizedBox(height: Spacing.md),
                const ThemedText(
                  'Location',
                  type: ThemedTextType.small,
                ),
                const SizedBox(height: Spacing.xs),
                ThemedText(
                  _formatLocation(draft),
                  type: ThemedTextType.body,
                ),
                const SizedBox(height: Spacing.md),
                const ThemedText(
                  'Contact',
                  type: ThemedTextType.small,
                ),
                const SizedBox(height: Spacing.xs),
                ThemedText(
                  _formatContact(draft),
                  type: ThemedTextType.body,
                ),
                const SizedBox(height: Spacing.md),
                const ThemedText(
                  'Service Areas',
                  type: ThemedTextType.small,
                ),
                const SizedBox(height: Spacing.xs),
                ThemedText(
                  draft.caterOutsideArea &&
                          draft.serviceAreas.isNotEmpty
                      ? draft.serviceAreas.join(', ')
                      : draft.caterOutsideArea
                          ? 'Caters outside area'
                          : 'Within location only',
                  type: ThemedTextType.body,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _formatLocation(BusinessDraft draft) {
    final parts = [
      if (draft.barangay.isNotEmpty) draft.barangay,
      if (draft.city.isNotEmpty) draft.city,
      if (draft.region.isNotEmpty) draft.region,
    ];
    return parts.isEmpty ? '-' : parts.join(', ');
  }

  static String _formatContact(BusinessDraft draft) {
    final lines = <String>[];
    if (draft.phoneNumber.isNotEmpty) {
      lines.add(draft.phoneNumber);
    }
    if (draft.emailAddress.isNotEmpty) {
      lines.add(draft.emailAddress);
    }
    if (draft.facebookPage.isNotEmpty) {
      lines.add(draft.facebookPage);
    }
    if (draft.website.isNotEmpty) {
      lines.add(draft.website);
    }
    return lines.isEmpty ? '-' : lines.join('\n');
  }
}

/// --- Shared input widgets -----------------------------------------------------

class _TextFieldCard extends StatelessWidget {
  final String? initialValue;
  final TextEditingController? controller;
  final String hintText;
  final int maxLines;
  final TextInputType? keyboardType;
  final ValueChanged<String> onChanged;

  const _TextFieldCard({
    this.initialValue,
    this.controller,
    required this.hintText,
    this.maxLines = 1,
    this.keyboardType,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;

    return Container(
      decoration: BoxDecoration(
        color: colors.backgroundDefault,
        borderRadius: BorderRadius.circular(BorderRadiusValues.md),
        boxShadow: AppShadows.card,
      ),
      child: TextFormField(
        controller: controller,
        initialValue: controller == null ? (initialValue ?? '') : null,
        maxLines: maxLines,
        keyboardType: keyboardType,
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(
            color: colors.textSecondary,
          ),
          border: OutlineInputBorder(
            borderSide: BorderSide(color: colors.border),
            borderRadius: BorderRadius.circular(BorderRadiusValues.md),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: colors.border),
            borderRadius: BorderRadius.circular(BorderRadiusValues.md),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: colors.primary),
            borderRadius: BorderRadius.circular(BorderRadiusValues.md),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: Spacing.lg,
            vertical: 12,
          ),
        ),
        style: TextStyle(color: colors.text),
      ),
    );
  }
}

class _DropdownCard extends StatelessWidget {
  final String? value;
  final String hintText;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  const _DropdownCard({
    required this.value,
    required this.hintText,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;

    return Container(
      decoration: BoxDecoration(
        color: colors.backgroundDefault,
        borderRadius: BorderRadius.circular(BorderRadiusValues.md),
        boxShadow: AppShadows.card,
      ),
      child: DropdownButtonFormField<String>(
        value: value,
        items: items
            .map(
              (item) => DropdownMenuItem<String>(
                value: item,
                child: Text(item),
              ),
            )
            .toList(),
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: hintText,
          border: OutlineInputBorder(
            borderSide: BorderSide(color: colors.border),
            borderRadius: BorderRadius.circular(BorderRadiusValues.md),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: colors.border),
            borderRadius: BorderRadius.circular(BorderRadiusValues.md),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: colors.primary),
            borderRadius: BorderRadius.circular(BorderRadiusValues.md),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: Spacing.lg,
            vertical: 12,
          ),
        ),
        icon: Icon(Icons.arrow_drop_down, color: colors.textSecondary),
      ),
    );
  }
}

