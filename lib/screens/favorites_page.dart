import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/themed_text.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;

    return Scaffold(
      backgroundColor: colors.backgroundRoot,
      body: const Center(
        child: ThemedText(
          'Favorites coming soon',
          type: ThemedTextType.body,
        ),
      ),
    );
  }
}

