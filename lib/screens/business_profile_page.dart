import 'package:flutter/material.dart';

import '../models/business_draft.dart';
import '../theme/app_theme.dart';
import '../widgets/rating_stars.dart';
import '../widgets/themed_text.dart';

class BusinessProfilePage extends StatefulWidget {
  final BusinessDraft business;

  const BusinessProfilePage({
    super.key,
    required this.business,
  });

  @override
  State<BusinessProfilePage> createState() => _BusinessProfilePageState();
}

class _BusinessProfilePageState extends State<BusinessProfilePage> {
  int _tabIndex = 0; // 0: Feed, 1: Services, 2: Portfolio, 3: About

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
            // Top header with banner + card
            _HeaderSection(business: widget.business),
            // Buttons row
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Spacing.lg,
                vertical: Spacing.md,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _PrimaryActionButton(
                      label: 'Call',
                      icon: Icons.call,
                      isPrimary: true,
                      onTap: () {},
                    ),
                  ),
                  const SizedBox(width: Spacing.sm),
                  Expanded(
                    child: _PrimaryActionButton(
                      label: 'Message',
                      icon: Icons.message_outlined,
                      isPrimary: false,
                      onTap: () {},
                    ),
                  ),
                  const SizedBox(width: Spacing.sm),
                  _IconCircleButton(
                    icon: Icons.favorite_border,
                    onTap: () {},
                  ),
                ],
              ),
            ),
            const SizedBox(height: Spacing.sm),
            // Tabs
            _TabsRow(
              currentIndex: _tabIndex,
              onChanged: (index) {
                setState(() => _tabIndex = index);
              },
            ),
            const SizedBox(height: Spacing.sm),
            // Content
            Expanded(
              child: _TabContent(
                index: _tabIndex,
                business: widget.business,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderSection extends StatelessWidget {
  final BusinessDraft business;

  const _HeaderSection({required this.business});

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;

    return SizedBox(
      height: 260,
      child: Stack(
        children: [
          // Blue banner background
          Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  colors.primary.withOpacity(0.9),
                  colors.primaryNavy,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          // Back button
          Positioned(
            top: Spacing.lg,
            left: Spacing.lg,
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: IconButton(
                icon: Icon(Icons.arrow_back, color: colors.primaryNavy),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ),
          // White card
          Positioned(
            left: Spacing.lg,
            right: Spacing.lg,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(
                Spacing.lg,
                Spacing.xl,
                Spacing.lg,
                Spacing.lg,
              ),
              decoration: BoxDecoration(
                color: colors.backgroundDefault,
                borderRadius: BorderRadius.circular(BorderRadiusValues.lg),
                boxShadow: AppShadows.cardLarge,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Circular avatar overlapping banner
                  PositionedCircleAvatar(colors: colors),
                  const SizedBox(height: Spacing.sm),
                  ThemedText(
                    business.businessName,
                    type: ThemedTextType.h3,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: Spacing.xs),
                  ThemedText(
                    business.category.isEmpty ? 'Venue' : business.category,
                    type: ThemedTextType.small,
                    lightColor: colors.textSecondary,
                    darkColor: colors.textSecondary,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: Spacing.sm),
                  // Rating row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const RatingStars(
                        rating: 0,
                        count: 0,
                        showCount: false,
                      ),
                      const SizedBox(width: Spacing.xs),
                      ThemedText(
                        '(0)',
                        type: ThemedTextType.small,
                        lightColor: colors.textSecondary,
                        darkColor: colors.textSecondary,
                      ),
                    ],
                  ),
                  const SizedBox(height: Spacing.sm),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: colors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      ThemedText(
                        _formatLocation(business),
                        type: ThemedTextType.small,
                        lightColor: colors.textSecondary,
                        darkColor: colors.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Spacing.sm,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colors.primary,
                          borderRadius:
                              BorderRadius.circular(BorderRadiusValues.full),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.directions_car_filled_outlined,
                              size: 14,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 4),
                            const ThemedText(
                              'Travels',
                              type: ThemedTextType.caption,
                              lightColor: Colors.white,
                              darkColor: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatLocation(BusinessDraft draft) {
    final parts = [
      if (draft.city.isNotEmpty) draft.city,
      if (draft.region.isNotEmpty) draft.region,
    ];
    return parts.isEmpty ? '-' : parts.join(', ');
  }
}

class PositionedCircleAvatar extends StatelessWidget {
  final AppTheme colors;

  const PositionedCircleAvatar({required this.colors});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: AppShadows.card,
        ),
        child: Container(
          margin: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: colors.backgroundSecondary,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.wifi_tethering,
            color: colors.primary,
          ),
        ),
      ),
    );
  }
}

class _PrimaryActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isPrimary;
  final VoidCallback onTap;

  const _PrimaryActionButton({
    required this.label,
    required this.icon,
    required this.isPrimary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;

    final bgColor = isPrimary ? colors.primary : colors.backgroundDefault;
    final textColor = isPrimary ? colors.buttonText : colors.text;

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(BorderRadiusValues.full),
      child: InkWell(
        borderRadius: BorderRadius.circular(BorderRadiusValues.full),
        onTap: onTap,
        child: Container(
          height: Spacing.buttonHeight,
          padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: textColor,
              ),
              const SizedBox(width: Spacing.xs),
              ThemedText(
                label,
                type: ThemedTextType.button,
                lightColor: textColor,
                darkColor: textColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _IconCircleButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;

    return Material(
      color: colors.backgroundDefault,
      borderRadius: BorderRadius.circular(BorderRadiusValues.full),
      child: InkWell(
        borderRadius: BorderRadius.circular(BorderRadiusValues.full),
        onTap: onTap,
        child: SizedBox(
          width: Spacing.buttonHeight,
          height: Spacing.buttonHeight,
          child: Icon(
            icon,
            color: colors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _TabsRow extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onChanged;

  const _TabsRow({
    required this.currentIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;

    final labels = ['Feed', 'Services', 'Portfolio', 'About'];

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(labels.length, (index) {
            final selected = index == currentIndex;
            return GestureDetector(
              onTap: () => onChanged(index),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Spacing.sm),
                child: ThemedText(
                  labels[index],
                  type: ThemedTextType.body,
                  color: selected ? colors.text : colors.textSecondary,
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final tabWidth = constraints.maxWidth / labels.length;
              return Stack(
                children: [
                  Container(
                    height: 2,
                    color: Colors.transparent,
                  ),
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 200),
                    left: tabWidth * currentIndex + tabWidth * 0.1,
                    child: Container(
                      width: tabWidth * 0.8,
                      height: 2,
                      color: colors.primary,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _TabContent extends StatelessWidget {
  final int index;
  final BusinessDraft business;

  const _TabContent({
    required this.index,
    required this.business,
  });

  @override
  Widget build(BuildContext context) {
    switch (index) {
      case 0:
        return const _FeedEmptyState();
      case 1:
        return const _PlaceholderCenter(text: 'No services added yet');
      case 2:
        return const _PlaceholderCenter(text: 'No portfolio items yet');
      case 3:
        return _AboutTab(business: business);
      default:
        return const SizedBox.shrink();
    }
  }
}

class _FeedEmptyState extends StatelessWidget {
  const _FeedEmptyState();

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;

    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: Spacing.xl),
            Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                color: colors.backgroundDefault,
                borderRadius: BorderRadius.circular(BorderRadiusValues.lg),
                boxShadow: AppShadows.card,
              ),
              child: Icon(
                Icons.menu_book_outlined,
                size: 56,
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: Spacing.lg),
            const ThemedText(
              'No posts yet',
              type: ThemedTextType.h3,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: Spacing.xs),
            ThemedText(
              'This business hasn\'t shared any updates',
              type: ThemedTextType.small,
              lightColor: colors.textSecondary,
              darkColor: colors.textSecondary,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaceholderCenter extends StatelessWidget {
  final String text;

  const _PlaceholderCenter({required this.text});

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;

    return Center(
      child: ThemedText(
        text,
        type: ThemedTextType.small,
        lightColor: colors.textSecondary,
        darkColor: colors.textSecondary,
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _AboutTab extends StatelessWidget {
  final BusinessDraft business;

  const _AboutTab({required this.business});

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(Spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (business.description.isNotEmpty) ...[
            _cardWrapper(
              colors,
              title: 'Description',
              child: ThemedText(
                business.description,
                type: ThemedTextType.body,
                lightColor: colors.text,
                darkColor: colors.text,
              ),
            ),
            const SizedBox(height: Spacing.md),
          ],
          _cardWrapper(
            colors,
            title: 'Contact',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _iconRow(
                  icon: Icons.phone_outlined,
                  text: business.phoneNumber,
                  colors: colors,
                ),
                const SizedBox(height: Spacing.xs),
                _iconRow(
                  icon: Icons.email_outlined,
                  text: business.emailAddress,
                  colors: colors,
                ),
              ],
            ),
          ),
          const SizedBox(height: Spacing.md),
          _cardWrapper(
            colors,
            title: 'Location',
            child: ThemedText(
              _aboutLocationText(business),
              type: ThemedTextType.body,
            ),
          ),
          const SizedBox(height: Spacing.md),
          _cardWrapper(
            colors,
            title: 'Service Areas',
            child: ThemedText(
              business.caterOutsideArea
                  ? (business.serviceAreas.isNotEmpty
                      ? business.serviceAreas.join(', ')
                      : 'Caters outside area')
                  : 'Within location only',
              type: ThemedTextType.body,
            ),
          ),
          const SizedBox(height: Spacing.md),
          _cardWrapper(
            colors,
            title: 'Price Range',
            child: ThemedText(
              business.priceRange.isEmpty ? '-' : business.priceRange,
              type: ThemedTextType.body,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: ThemedText(
              label,
              type: ThemedTextType.small,
            ),
          ),
          const SizedBox(width: Spacing.sm),
          Expanded(
            child: ThemedText(
              value.isEmpty ? '-' : value,
              type: ThemedTextType.body,
            ),
          ),
        ],
      ),
    );
  }

  Widget _cardWrapper(
    AppTheme colors, {
    required String title,
    required Widget child,
  }) {
    return Container(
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
          ThemedText(
            title,
            type: ThemedTextType.small,
          ),
          const SizedBox(height: Spacing.sm),
          child,
        ],
      ),
    );
  }

  Widget _iconRow({
    required IconData icon,
    required String text,
    required AppTheme colors,
  }) {
    if (text.isEmpty) {
      return const SizedBox.shrink();
    }
    return Row(
      children: [
        Icon(icon, size: 16, color: colors.textSecondary),
        const SizedBox(width: Spacing.sm),
        ThemedText(
          text,
          type: ThemedTextType.body,
        ),
      ],
    );
  }

  String _aboutLocationText(BusinessDraft draft) {
    final parts = [
      if (draft.barangay.isNotEmpty) draft.barangay,
      if (draft.city.isNotEmpty) draft.city,
      if (draft.region.isNotEmpty) draft.region,
    ];
    return parts.isEmpty ? '-' : parts.join(', ');
  }
}


