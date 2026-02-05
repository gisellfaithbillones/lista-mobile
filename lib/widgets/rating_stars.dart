import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'themed_text.dart';

class RatingStars extends StatelessWidget {
  final double rating;
  final int? count;
  final double size;
  final bool showCount;

  const RatingStars({
    super.key,
    required this.rating,
    this.count,
    this.size = 16,
    this.showCount = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).brightness == Brightness.dark ? AppColors.dark : AppColors.light;
    final fullStars = rating.floor();
    final hasHalf = rating - fullStars >= 0.5;
    final emptyStars = 5 - fullStars - (hasHalf ? 1 : 0);
    final starColor = theme.accent;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...List.generate(fullStars, (_) => Icon(Icons.star, size: size, color: starColor)),
        if (hasHalf) Icon(Icons.star_half, size: size, color: starColor),
        ...List.generate(emptyStars, (_) => Icon(Icons.star_border, size: size, color: starColor.withOpacity(0.5))),
        if (showCount && count != null) ...[
          const SizedBox(width: 4),
          ThemedText('($count)', type: ThemedTextType.small),
        ],
      ],
    );
  }
}
