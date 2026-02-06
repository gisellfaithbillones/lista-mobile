import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/themed_text.dart';
import '../widgets/app_button.dart';
import '../services/user_service.dart';
import 'create_business_flow.dart';
import '../models/business_draft.dart';
import 'my_business_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({
    super.key,
    this.onLogout,
  });

  final VoidCallback? onLogout;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  BusinessDraft? _business;
  final _userService = UserService();
  Map<String, dynamic>? _userProfile;
  bool _isLoadingProfile = true;
  String? _profileError;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    setState(() {
      _isLoadingProfile = true;
      _profileError = null;
    });

    try {
      final profile = await _userService.getProfile();
      if (mounted) {
        setState(() {
          _userProfile = profile;
          _isLoadingProfile = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _profileError = e.toString();
          _isLoadingProfile = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;

    return Scaffold(
      backgroundColor: colors.backgroundRoot,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(Spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: Spacing.lg),
            const ThemedText('Profile', type: ThemedTextType.h3),
            const SizedBox(height: Spacing.xl),
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: colors.backgroundDefault,
                shape: BoxShape.circle,
                boxShadow: AppShadows.card,
              ),
              child: Icon(
                Icons.person_outline,
                size: 32,
                color: colors.primaryNavy,
              ),
            ),
            const SizedBox(height: Spacing.md),
            if (_isLoadingProfile)
              const CircularProgressIndicator()
            else if (_profileError != null)
              ThemedText(
                'Error loading profile',
                type: ThemedTextType.h3,
              )
            else
              ThemedText(
                _userProfile?['fullName'] as String? ?? 'My Account',
                type: ThemedTextType.h3,
              ),
            const SizedBox(height: Spacing.xs),
            ThemedText(
              'Manage your profile and business',
              type: ThemedTextType.small,
              lightColor: colors.textSecondary,
              darkColor: colors.textSecondary,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: Spacing.xl),
            Align(
              alignment: Alignment.centerLeft,
              child: ThemedText(
                'Business',
                type: ThemedTextType.h4,
              ),
            ),
            const SizedBox(height: Spacing.sm),
            if (_business == null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(Spacing.lg),
                decoration: BoxDecoration(
                  color: colors.backgroundDefault,
                  borderRadius: BorderRadius.circular(BorderRadiusValues.lg),
                  boxShadow: AppShadows.card,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.shopping_bag_outlined,
                      size: 32,
                      color: colors.primary,
                    ),
                    const SizedBox(height: Spacing.md),
                    const ThemedText(
                      'No business yet',
                      type: ThemedTextType.h4,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: Spacing.xs),
                    ThemedText(
                      'Create your business listing to reach more customers',
                      type: ThemedTextType.small,
                      lightColor: colors.textSecondary,
                      darkColor: colors.textSecondary,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: Spacing.lg),
                    SizedBox(
                      width: double.infinity,
                      child: AppButton(
                        label: 'Create Business',
                        onPress: () async {
                          final result = await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const CreateBusinessFlow(),
                            ),
                          );
                          if (result is BusinessDraft) {
                            setState(() {
                              _business = result;
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
              )
            else
              InkWell(
                onTap: () {
                  if (_business == null) return;
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => MyBusinessPage(business: _business!),
                    ),
                  );
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(Spacing.lg),
                  decoration: BoxDecoration(
                    color: colors.backgroundDefault,
                    borderRadius: BorderRadius.circular(BorderRadiusValues.lg),
                    boxShadow: AppShadows.card,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: colors.backgroundSecondary,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.wifi_tethering,
                          size: 20,
                          color: colors.primary,
                        ),
                      ),
                      const SizedBox(width: Spacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ThemedText(
                              _business!.businessName,
                              type: ThemedTextType.h4,
                            ),
                            const SizedBox(height: Spacing.xs),
                            ThemedText(
                              _formatLocation(_business!),
                              type: ThemedTextType.small,
                              lightColor: colors.textSecondary,
                              darkColor: colors.textSecondary,
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        color: colors.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: Spacing.xl),
            Align(
              alignment: Alignment.centerLeft,
              child: ThemedText(
                'Settings',
                type: ThemedTextType.h4,
              ),
            ),
            const SizedBox(height: Spacing.sm),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                vertical: Spacing.sm,
              ),
              decoration: BoxDecoration(
                color: colors.backgroundDefault,
                borderRadius: BorderRadius.circular(BorderRadiusValues.lg),
                boxShadow: AppShadows.card,
              ),
              child: Column(
                children: [
                  _SettingsRow(
                    icon: Icons.notifications_none,
                    label: 'Notifications',
                  ),
                  _SettingsRow(
                    icon: Icons.help_outline,
                    label: 'Help & Support',
                  ),
                  _SettingsRow(
                    icon: Icons.info_outline,
                    label: 'About',
                  ),
                  _SettingsRow(
                    icon: Icons.logout,
                    label: 'Log out',
                    onTap: widget.onLogout,
                  ),
                ],
              ),
            ),
            const SizedBox(height: Spacing.xl),
          ],
        ),
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _SettingsRow({
    required this.icon,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.lg,
          vertical: Spacing.md,
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: colors.primaryNavy),
            const SizedBox(width: Spacing.md),
            Expanded(
              child: ThemedText(
                label,
                type: ThemedTextType.body,
              ),
            ),
            Icon(Icons.chevron_right, size: 20, color: colors.textSecondary),
          ],
        ),
      ),
    );
  }
}

String _formatLocation(BusinessDraft draft) {
  final parts = [
    if (draft.city.isNotEmpty) draft.city,
    if (draft.region.isNotEmpty) draft.region,
  ];
  return parts.isEmpty ? '-' : parts.join(', ');
}


