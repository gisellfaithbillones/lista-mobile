import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'theme/app_theme.dart';
import 'screens/explore_page.dart';
import 'screens/favorites_page.dart';
import 'screens/profile_page.dart';
import 'screens/log_in_page.dart';

void main() {
  runApp(const ListaApp());
}

class ListaApp extends StatelessWidget {
  const ListaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'lysta',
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
      home: const AuthGate(),
    );
  }
}

/// Decides whether to show login or the main app shell
/// based on a persisted "logged in" flag.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool? _isLoggedIn; // null = loading

  @override
  void initState() {
    super.initState();
    _loadAuthState();
  }

  Future<void> _loadAuthState() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getBool('isLoggedIn') ?? false;
    setState(() {
      _isLoggedIn = value;
    });
  }

  Future<void> _handleLogin() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    setState(() {
      _isLoggedIn = true;
    });
  }

  Future<void> _handleLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', false);
    setState(() {
      _isLoggedIn = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // While loading, show a simple splash
    if (_isLoggedIn == null) {
      final colors = AppColors.light;
      return Scaffold(
        backgroundColor: colors.backgroundRoot,
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_isLoggedIn == true) {
      return MainShell(onLogout: _handleLogout);
    }

    return LoginPage(onLogin: _handleLogin);
  }
}

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    this.onLogout,
  });

  final VoidCallback? onLogout;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0; // start on Explore tab

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;

    return Scaffold(
      backgroundColor: colors.backgroundRoot,
      body: SafeArea(
        child: IndexedStack(
          index: _index,
          children: [
            const ExplorePage(),
            const FavoritesPage(),
            ProfilePage(onLogout: widget.onLogout),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: _index,
          onTap: (i) => setState(() => _index = i),
          selectedItemColor: colors.tabIconSelected,
          unselectedItemColor: colors.tabIconDefault,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.search),
              label: 'Explore',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite_border),
              label: 'Favorites',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

