import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import 'themed_text.dart';

class AppButton extends StatelessWidget {
  final VoidCallback? onPress;
  final String label;
  final bool disabled;

  const AppButton({
    super.key,
    this.onPress,
    required this.label,
    this.disabled = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).brightness == Brightness.dark ? AppColors.dark : AppColors.light;
    return Material(
      color: disabled ? theme.primary.withOpacity(0.5) : theme.primary,
      borderRadius: BorderRadius.circular(BorderRadiusValues.full),
      child: InkWell(
        onTap: disabled ? null : () {
          HapticFeedback.lightImpact();
          onPress?.call();
        },
        borderRadius: BorderRadius.circular(BorderRadiusValues.full),
        child: Container(
          height: Spacing.buttonHeight,
          alignment: Alignment.center,
          child: ThemedText(
            label,
            type: ThemedTextType.button,
            lightColor: theme.buttonText,
            darkColor: theme.buttonText,
          ),
        ),
      ),
    );
  }
}
