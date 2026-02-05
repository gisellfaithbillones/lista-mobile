import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'widgets/themed_text.dart';

void main() {
  runApp(const ListaApp());
}

class ListaApp extends StatelessWidget {
  const ListaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lista',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.light(
          primary: AppColors.light.primary,
          surface: AppColors.light.backgroundDefault,
          onSurface: AppColors.light.text,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.dark(
          primary: AppColors.dark.primary,
          surface: AppColors.dark.backgroundDefault,
          onSurface: AppColors.dark.text,
        ),
      ),
      themeMode: ThemeMode.system,
      home: const ThemedTextDemoPage(),
    );
  }
}

/// Demo page that applies ThemedText (conversion step 1).
class ThemedTextDemoPage extends StatelessWidget {
  const ThemedTextDemoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? AppColors.dark.backgroundRoot
          : AppColors.light.backgroundRoot,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Spacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ThemedText('Lista', type: ThemedTextType.hero),
              const SizedBox(height: Spacing.sm),
              const ThemedText('ThemedText applied', type: ThemedTextType.h1),
              const SizedBox(height: Spacing.md),
              Builder(
                builder: (context) {
                  final theme = Theme.of(context).brightness == Brightness.dark
                      ? AppColors.dark
                      : AppColors.light;
                  return ThemedText(
                    'Body text with theme color. Link style: ',
                    type: ThemedTextType.body,
                    style: TextStyle(color: theme.textSecondary),
                  );
                },
              ),
              const ThemedText('See all', type: ThemedTextType.link),
              const SizedBox(height: Spacing.lg),
              const ThemedText('Caption', type: ThemedTextType.caption),
              const ThemedText('Button style', type: ThemedTextType.button),
            ],
          ),
        ),
      ),
    );
  }
}
