import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Flutter equivalent of React Native's ThemedText.
/// Uses app theme (light/dark) for color and AppTypography for text style.
class ThemedText extends StatelessWidget {
  const ThemedText(
    this.data, {
    super.key,
    this.type = ThemedTextType.body,
    this.style,
    this.lightColor,
    this.darkColor,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  final String data;
  final ThemedTextType type;
  final TextStyle? style;
  final Color? lightColor;
  final Color? darkColor;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final theme = isDark ? AppColors.dark : AppColors.light;

    final Color color;
    if (isDark && darkColor != null) {
      color = darkColor!;
    } else if (!isDark && lightColor != null) {
      color = lightColor!;
    } else if (type == ThemedTextType.link) {
      color = theme.link;
    } else {
      color = theme.text;
    }

    final textStyle = AppTypography.styleFor(type).copyWith(color: color);

    return Text(
      data,
      style: textStyle.merge(style),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow ?? (maxLines != null ? TextOverflow.ellipsis : null),
    );
  }
}
