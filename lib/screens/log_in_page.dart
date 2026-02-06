import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/themed_text.dart';
import '../services/auth_service.dart';
import 'sign_up_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({
    super.key,
    this.onLogin,
  });

  final VoidCallback? onLogin;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _obscurePassword = true;

  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn() async {
    final identifier = _identifierController.text.trim();
    final password = _passwordController.text;

    if (identifier.isEmpty || password.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter both identifier and password.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await _authService.signIn(
        identifier: identifier,
        password: password,
      );

      // If backend returns 2xx, consider it a success and continue.
      widget.onLogin?.call();
    } catch (e) {
      setState(() {
        _errorMessage = 'Sign-in failed. Please check your details and try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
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
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Blue header
            Container(
              height: MediaQuery.of(context).size.height * 0.35,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(00000), // lighter top
                    Color(00000), // darker bottom
                  ],
                ),
                  borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(40),
                  bottomRight: Radius.circular(40),
                ),
              ),
              child: Column(
                children: [
                  // Top bar with back button, centered text, and Get Started button
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Spacing.lg,
                      vertical: Spacing.md,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back, color: Color(0xFF1C4454)),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                        const Expanded(
                          child: Center(
                            child: ThemedText(
                              "Don't have an account?",
                              type: ThemedTextType.small,
                              lightColor: Color(0xFF1C4454),
                              darkColor: Color(0xFF1C4454),
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const SignUpPage(),
                              ),
                            );
                          },
                          style: TextButton.styleFrom(
                            backgroundColor: Color(0xFF1C4454).withOpacity(0.2),
                            padding: const EdgeInsets.symmetric(
                              horizontal: Spacing.md,
                              vertical: Spacing.xs,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                BorderRadiusValues.md,
                              ),
                            ),
                          ),
                          child: const ThemedText(
                            'Get Started',
                            type: ThemedTextType.small,
                            lightColor: Color(0xFF1C4454),
                            darkColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Logo centered
                  Expanded(
                    child: Center(
                      child: Image.asset(
                        'assets/images/lysta-logo.png',
                        height: 150,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return const ThemedText(
                            'lysta',
                            type: ThemedTextType.h1,
                            lightColor: Color(0xFF90EE90),
                            darkColor: Color(0xFF90EE90),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // White card with rounded top
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: colors.backgroundDefault,
                  borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(40),
                  topRight: Radius.circular(40),
                  ),
                ),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(
                    left: Spacing.xl,
                    right: Spacing.xl,
                    top: Spacing.xl,
                    bottom: Spacing.xxl,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Welcome Back heading
                      const SizedBox(height: Spacing.lg),
                      const ThemedText(
                        'Welcome Back',
                        type: ThemedTextType.h1,
                      ),
                      const SizedBox(height: Spacing.xs),
                      ThemedText(
                        'Enter your details below',
                        type: ThemedTextType.small,
                        color: colors.textSecondary,
                      ),
                      const SizedBox(height: Spacing.xl),

                      // Username field
                      _ThemedTextField(
                        controller: _identifierController,
                        hintText: 'Phone number or username',
                        keyboardType: TextInputType.text,
                      ),
                      const SizedBox(height: Spacing.md),

                      // Password field
                      _PasswordTextField(
                        controller: _passwordController,
                        hintText: 'Password',
                        obscureText: _obscurePassword,
                        onToggleVisibility: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                      const SizedBox(height: Spacing.md),

                      // Forgot password
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {
                            // TODO: Forgot password navigation
                          },
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: Spacing.xs,
                              vertical: Spacing.xs,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: ThemedText(
                            'Forgot your password?',
                            type: ThemedTextType.small,
                            color: colors.link,
                          ),
                        ),
                      ),
                      const SizedBox(height: Spacing.xl),

                      if (_errorMessage != null) ...[
                        ThemedText(
                          _errorMessage!,
                          type: ThemedTextType.small,
                          color: Colors.redAccent,
                        ),
                        const SizedBox(height: Spacing.lg),
                      ],

                      // Sign in button with gradient
                      Container(
                        height: Spacing.buttonHeight,
                        decoration: BoxDecoration(
                          color: const Color(0xFF1C4454),
                          borderRadius: BorderRadius.circular(
                            BorderRadiusValues.lg,
                          ),
                          boxShadow: AppShadows.cardLarge,
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: _isLoading ? null : _handleSignIn,
                            borderRadius: BorderRadius.circular(
                              BorderRadiusValues.lg,
                            ),
                            child: Center(
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                          Colors.white,
                                        ),
                                      ),
                                    )
                                  : const ThemedText(
                                      'Sign in',
                                      type: ThemedTextType.button,
                                      lightColor: Colors.white,
                                      darkColor: Colors.white,
                                    ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: Spacing.xl),

                      // Divider with "Or sign in with"
                      Row(
                        children: [
                          Expanded(
                            child: Divider(
                              color: colors.border,
                              thickness: 1,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: Spacing.md,
                            ),
                            child: ThemedText(
                              'Or sign in with',
                              type: ThemedTextType.small,
                              color: colors.textSecondary,
                            ),
                          ),
                          Expanded(
                            child: Divider(
                              color: colors.border,
                              thickness: 1,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: Spacing.lg),

                      // Social login buttons
                      Row(
                        children: [
                          Expanded(
                            child: _SocialLoginButton(
                              icon: Icons.g_mobiledata,
                              label: 'Google',
                              onPressed: () {
                                // TODO: Google sign in
                              },
                            ),
                          ),
                          const SizedBox(width: Spacing.md),
                          Expanded(
                            child: _SocialLoginButton(
                              icon: Icons.facebook,
                              label: 'Facebook',
                              onPressed: () {
                                // TODO: Facebook sign in
                              },
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: Spacing.xl),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemedTextField extends StatelessWidget {
  const _ThemedTextField({
    this.controller,
    required this.hintText,
    this.keyboardType,
  });

  final TextEditingController? controller;
  final String hintText;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;

    return Container(
      height: Spacing.inputHeight,
      decoration: BoxDecoration(
        color: colors.backgroundDefault,
        borderRadius: BorderRadius.circular(BorderRadiusValues.lg),
        border: Border.all(
          color: colors.border,
          width: 1,
        ),
      ),
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: AppTypography.body.copyWith(color: colors.text),
        decoration: InputDecoration(
          isDense: true,
          border: InputBorder.none,
          hintText: hintText,
          hintStyle: AppTypography.body.copyWith(
            color: colors.textSecondary,
          ),
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }
}

class _PasswordTextField extends StatelessWidget {
  const _PasswordTextField({
    this.controller,
    required this.hintText,
    required this.obscureText,
    required this.onToggleVisibility,
  });

  final TextEditingController? controller;
  final String hintText;
  final bool obscureText;
  final VoidCallback onToggleVisibility;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;

    return Container(
      height: Spacing.inputHeight,
      decoration: BoxDecoration(
        color: colors.backgroundDefault,
        borderRadius: BorderRadius.circular(BorderRadiusValues.lg),
        border: Border.all(
          color: colors.border,
          width: 1,
        ),
      ),
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              obscureText: obscureText,
              style: AppTypography.body.copyWith(color: colors.text),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: hintText,
                hintStyle: AppTypography.body.copyWith(
                  color: colors.textSecondary,
                ),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          IconButton(
            icon: Icon(
              obscureText
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              color: colors.textSecondary,
              size: 20,
            ),
            onPressed: onToggleVisibility,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}

class _SocialLoginButton extends StatelessWidget {
  const _SocialLoginButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;

    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: colors.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(BorderRadiusValues.lg),
        ),
        padding: const EdgeInsets.symmetric(vertical: Spacing.md),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (label == 'Google')
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF4285F4),
                    Color(0xFF34A853),
                    Color(0xFFFBBC05),
                    Color(0xFFEA4335),
                  ],
                  stops: [0.0, 0.33, 0.66, 1.0],
                ),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Center(
                child: Text(
                  'G',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            )
          else
            Icon(
              icon,
              size: 20,
              color: const Color(0xFF1877F2),
            ),
          const SizedBox(width: Spacing.sm),
          ThemedText(
            label,
            type: ThemedTextType.small,
            color: colors.text,
          ),
        ],
      ),
    );
  }
}
