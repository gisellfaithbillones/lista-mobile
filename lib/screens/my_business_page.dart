import 'package:flutter/material.dart';

import '../models/business_draft.dart';
import '../theme/app_theme.dart';
import '../widgets/rating_stars.dart';
import '../widgets/themed_text.dart';
import 'business_profile_page.dart';

class MyBusinessPage extends StatelessWidget {
  final BusinessDraft business;

  const MyBusinessPage({
    super.key,
    required this.business,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;

    return Scaffold(
      backgroundColor: colors.backgroundRoot,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Spacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 48,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back),
                        color: colors.primaryNavy,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                    const ThemedText(
                      'My Business',
                      type: ThemedTextType.h3,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Spacing.lg),
              _BusinessHeaderCard(business: business),
              const SizedBox(height: Spacing.xl),
              const ThemedText(
                'Quick Actions',
                type: ThemedTextType.h4,
              ),
              const SizedBox(height: Spacing.sm),
              _QuickActionsGrid(),
              const SizedBox(height: Spacing.xl),
              const ThemedText(
                'Statistics',
                type: ThemedTextType.h4,
              ),
              const SizedBox(height: Spacing.sm),
              _StatisticsRow(),
              const SizedBox(height: Spacing.xl),
              const ThemedText(
                'Recent Reviews',
                type: ThemedTextType.h4,
              ),
              const SizedBox(height: Spacing.sm),
              _RecentReviewsCard(),
            ],
          ),
        ),
      ),
    );
  }
}

class _BusinessHeaderCard extends StatelessWidget {
  final BusinessDraft business;

  const _BusinessHeaderCard({required this.business});

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: colors.backgroundDefault,
        borderRadius: BorderRadius.circular(BorderRadiusValues.lg),
        boxShadow: AppShadows.cardLarge,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Simple top banner placeholder
          Container(
            height: 80,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(BorderRadiusValues.lg),
                topRight: Radius.circular(BorderRadiusValues.lg),
              ),
              gradient: LinearGradient(
                colors: [
                  colors.primary.withOpacity(0.8),
                  colors.primaryNavy,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(Spacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ThemedText(
                  business.businessName,
                  type: ThemedTextType.h3,
                ),
                const SizedBox(height: Spacing.xs),
                ThemedText(
                  business.category.isEmpty ? 'Category' : business.category,
                  type: ThemedTextType.small,
                  lightColor: colors.textSecondary,
                  darkColor: colors.textSecondary,
                ),
                const SizedBox(height: Spacing.sm),
                Row(
                  children: [
                    const RatingStars(
                      rating: 0,
                      count: 0,
                    ),
                    const SizedBox(width: Spacing.sm),
                    ThemedText(
                      '(0)',
                      type: ThemedTextType.small,
                      lightColor: colors.textSecondary,
                      darkColor: colors.textSecondary,
                    ),
                    const Spacer(),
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
                  ],
                ),
                const SizedBox(height: Spacing.md),
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => BusinessProfilePage(business: business),
                        ),
                      );
                    },
                    child: ThemedText(
                      'View Profile  >',
                      type: ThemedTextType.link,
                      lightColor: colors.link,
                      darkColor: colors.link,
                    ),
                  ),
                ),
              ],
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

class _QuickActionsGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;

    Widget buildAction(IconData icon, String label, Color backgroundTint) {
      return Container(
        padding: const EdgeInsets.all(Spacing.lg),
        decoration: BoxDecoration(
          color: colors.backgroundDefault,
          borderRadius: BorderRadius.circular(BorderRadiusValues.lg),
          boxShadow: AppShadows.card,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: backgroundTint,
                borderRadius: BorderRadius.circular(BorderRadiusValues.full),
              ),
              child: Icon(
                icon,
                size: 18,
                color: colors.primary,
              ),
            ),
            const SizedBox(height: Spacing.sm),
            ThemedText(
              label,
              type: ThemedTextType.small,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: Spacing.md,
      mainAxisSpacing: Spacing.md,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        buildAction(
          Icons.edit_outlined,
          'Edit Business',
          colors.primary.withOpacity(0.08),
        ),
        buildAction(
          Icons.add_circle_outline,
          'Add Service',
          colors.success.withOpacity(0.1),
        ),
        buildAction(
          Icons.photo_outlined,
          'Add Portfolio',
          Colors.purple.withOpacity(0.08),
        ),
        buildAction(
          Icons.create_outlined,
          'Create Post',
          Colors.orange.withOpacity(0.1),
        ),
      ],
    );
  }
}

class _StatisticsRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;

    Widget buildStat(String label, String value, IconData icon) {
      return Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: colors.primary),
            const SizedBox(height: Spacing.xs),
            ThemedText(
              value,
              type: ThemedTextType.h4,
            ),
            const SizedBox(height: Spacing.xs),
            ThemedText(
              label,
              type: ThemedTextType.small,
              lightColor: colors.textSecondary,
              darkColor: colors.textSecondary,
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.lg,
        vertical: Spacing.lg,
      ),
      decoration: BoxDecoration(
        color: colors.backgroundDefault,
        borderRadius: BorderRadius.circular(BorderRadiusValues.lg),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        children: [
          buildStat('Profile Views', '1,234', Icons.remove_red_eye_outlined),
          const SizedBox(width: Spacing.sm),
          buildStat('Favorites', '89', Icons.favorite_border),
          const SizedBox(width: Spacing.sm),
          buildStat('Inquiries', '45', Icons.chat_bubble_outline),
        ],
      ),
    );
  }
}

class _RecentReviewsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Spacing.lg),
      decoration: BoxDecoration(
        color: colors.backgroundDefault,
        borderRadius: BorderRadius.circular(BorderRadiusValues.lg),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            Icons.star_border,
            size: 32,
            color: colors.textSecondary,
          ),
          const SizedBox(height: Spacing.sm),
          const ThemedText(
            '0 reviews',
            type: ThemedTextType.body,
          ),
          const SizedBox(height: Spacing.xs),
          ThemedText(
            'View All  >',
            type: ThemedTextType.link,
            lightColor: colors.link,
            darkColor: colors.link,
          ),
        ],
      ),
    );
  }
}

