import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'themed_text.dart';

class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).brightness == Brightness.dark ? AppColors.dark : AppColors.light;
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ThemedText(title, type: ThemedTextType.h2),
          if (actionLabel != null && onAction != null)
            GestureDetector(
              onTap: onAction,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ThemedText(actionLabel!, type: ThemedTextType.small, color: theme.primary),
                  const SizedBox(width: 4),
                  Icon(Icons.chevron_right, size: 16, color: theme.primary),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
