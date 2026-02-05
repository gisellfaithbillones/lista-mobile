import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'themed_text.dart';
import 'app_button.dart';

class EmptyState extends StatelessWidget {
  final String imagePath;
  final String title;
  final String? description;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyState({
    super.key,
    required this.imagePath,
    required this.title,
    this.description,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).brightness == Brightness.dark ? AppColors.dark : AppColors.light;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              imagePath,
              width: 150,
              height: 150,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => Icon(Icons.image_not_supported, size: 80, color: theme.textSecondary),
            ),
            const SizedBox(height: Spacing.xl),
            ThemedText(title, type: ThemedTextType.h3, textAlign: TextAlign.center),
            if (description != null) ...[
              const SizedBox(height: Spacing.sm),
              ThemedText(description!, type: ThemedTextType.body, color: theme.textSecondary, textAlign: TextAlign.center),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: Spacing.xl),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Spacing.xxl),
                child: AppButton(label: actionLabel!, onPress: onAction),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
