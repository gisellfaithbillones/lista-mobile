import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/themed_text.dart';
import '../services/user_service.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _cityIdController = TextEditingController(text: '1');

  final _userService = UserService();

  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _cityIdController.dispose();
    super.dispose();
  }

  Future<void> _handleCustomerSignUp() async {
    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final phone = _phoneController.text.trim();
    final password = _passwordController.text;
    final cityIdText = _cityIdController.text.trim();

    if (firstName.isEmpty ||
        lastName.isEmpty ||
        phone.isEmpty ||
        password.isEmpty ||
        cityIdText.isEmpty) {
      setState(() {
        _errorMessage = 'Please fill in all fields.';
        _successMessage = null;
      });
      return;
    }

    final cityId = int.tryParse(cityIdText);
    if (cityId == null) {
      setState(() {
        _errorMessage = 'City ID must be a number.';
        _successMessage = null;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
    });

    try {
      await _userService.signUpCustomer(
        firstName: firstName,
        lastName: lastName,
        phoneNumber: phone,
        cityId: cityId,
        password: password,
      );

      setState(() {
        _successMessage = 'Account created! You can now sign in.';
      });
    } catch (e) {
      setState(() {
        _errorMessage =
            'Sign-up failed. Please check your details and try again.';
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
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                colors.primary.withOpacity(0.12),
                colors.backgroundRoot,
              ],
            ),
          ),
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: Spacing.xl,
                vertical: Spacing.lg,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header card similar to login
                  Container(
                    height: 160,
                    decoration: BoxDecoration(
                      borderRadius:
                          BorderRadius.circular(BorderRadiusValues.xl),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          colors.primary,
                          colors.primaryNavy,
                        ],
                      ),
                      boxShadow: AppShadows.cardLarge,
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          top: -30,
                          right: -10,
                          child: Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: colors.accent.withOpacity(0.25),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: -20,
                          left: -30,
                          child: Container(
                            width: 140,
                            height: 140,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(0.07),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(Spacing.lg),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              ThemedText(
                                'Create your account',
                                type: ThemedTextType.h1,
                                lightColor: Colors.white,
                                darkColor: Colors.white,
                              ),
                              SizedBox(height: Spacing.sm),
                              ThemedText(
                                'Sign up as a customer to start booking.',
                                type: ThemedTextType.small,
                                lightColor: Colors.white70,
                                darkColor: Colors.white70,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: Spacing.xxl),

                  // First name
                  const ThemedText(
                    'First name',
                    type: ThemedTextType.small,
                  ),
                  const SizedBox(height: Spacing.xs),
                  _ThemedTextField(
                    controller: _firstNameController,
                    hintText: 'John',
                    keyboardType: TextInputType.name,
                  ),

                  const SizedBox(height: Spacing.lg),

                  // Last name
                  const ThemedText(
                    'Last name',
                    type: ThemedTextType.small,
                  ),
                  const SizedBox(height: Spacing.xs),
                  _ThemedTextField(
                    controller: _lastNameController,
                    hintText: 'Doe',
                    keyboardType: TextInputType.name,
                  ),

                  const SizedBox(height: Spacing.lg),

                  // Phone number
                  const ThemedText(
                    'Phone number',
                    type: ThemedTextType.small,
                  ),
                  const SizedBox(height: Spacing.xs),
                  _ThemedTextField(
                    controller: _phoneController,
                    hintText: '09XXXXXXXXX',
                    keyboardType: TextInputType.phone,
                  ),

                  const SizedBox(height: Spacing.lg),

                  // City ID
                  const ThemedText(
                    'City ID',
                    type: ThemedTextType.small,
                  ),
                  const SizedBox(height: Spacing.xs),
                  _ThemedTextField(
                    controller: _cityIdController,
                    hintText: '1',
                    keyboardType: TextInputType.number,
                  ),

                  const SizedBox(height: Spacing.lg),

                  // Password
                  const ThemedText(
                    'Password',
                    type: ThemedTextType.small,
                  ),
                  const SizedBox(height: Spacing.xs),
                  _ThemedTextField(
                    controller: _passwordController,
                    hintText: 'At least 8 characters',
                    obscureText: true,
                  ),

                  const SizedBox(height: Spacing.lg),

                  if (_errorMessage != null) ...[
                    ThemedText(
                      _errorMessage!,
                      type: ThemedTextType.small,
                      color: Colors.redAccent,
                    ),
                    const SizedBox(height: Spacing.md),
                  ],
                  if (_successMessage != null) ...[
                    ThemedText(
                      _successMessage!,
                      type: ThemedTextType.small,
                      color: Colors.green,
                    ),
                    const SizedBox(height: Spacing.md),
                  ],

                  // (role is implicitly "customer", hard-coded in service)
                  SizedBox(
                    height: Spacing.buttonHeight,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.primary,
                        foregroundColor: colors.buttonText,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            BorderRadiusValues.lg,
                          ),
                        ),
                        elevation: 4,
                        shadowColor: colors.shadow,
                      ),
                      onPressed: _isLoading ? null : _handleCustomerSignUp,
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
                              'Sign up',
                              type: ThemedTextType.button,
                              lightColor: Colors.white,
                              darkColor: Colors.white,
                            ),
                    ),
                  ),

                  const SizedBox(height: Spacing.xl),

                  // Become a Provider? button under customer signup
                  Column(
                    children: [
                      const ThemedText(
                        'Want to offer your services?',
                        type: ThemedTextType.small,
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const ProviderSignUpPage(),
                            ),
                          );
                        },
                        child: ThemedText(
                          'Become a Provider?',
                          type: ThemedTextType.small,
                          color: colors.link,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ProviderSignUpPage extends StatelessWidget {
  const ProviderSignUpPage({super.key});

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;

    return Scaffold(
      backgroundColor: colors.backgroundRoot,
      appBar: AppBar(
        backgroundColor: colors.backgroundDefault,
        elevation: 0,
        iconTheme: IconThemeData(color: colors.text),
        title: ThemedText(
          'Become a Provider',
          type: ThemedTextType.h4,
          color: colors.text,
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: Spacing.xl,
            vertical: Spacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Brief description
              ThemedText(
                'Create your provider account to start receiving bookings.',
                type: ThemedTextType.small,
                color: colors.textSecondary,
              ),

              const SizedBox(height: Spacing.xxl),

              // First name
              const ThemedText(
                'First name',
                type: ThemedTextType.small,
              ),
              const SizedBox(height: Spacing.xs),
              const _ThemedTextField(
                hintText: 'John',
                keyboardType: TextInputType.name,
              ),

              const SizedBox(height: Spacing.lg),

              // Last name
              const ThemedText(
                'Last name',
                type: ThemedTextType.small,
              ),
              const SizedBox(height: Spacing.xs),
              const _ThemedTextField(
                hintText: 'Doe',
                keyboardType: TextInputType.name,
              ),

              const SizedBox(height: Spacing.lg),

              // Phone number
              const ThemedText(
                'Phone number',
                type: ThemedTextType.small,
              ),
              const SizedBox(height: Spacing.xs),
              const _ThemedTextField(
                hintText: '09XXXXXXXXX',
                keyboardType: TextInputType.phone,
              ),

              const SizedBox(height: Spacing.lg),

              // Password
              const ThemedText(
                'Password',
                type: ThemedTextType.small,
              ),
              const SizedBox(height: Spacing.xs),
              const _ThemedTextField(
                hintText: 'At least 8 characters',
                obscureText: true,
              ),

              const SizedBox(height: Spacing.lg),

              // Provider type (individual or business) - placeholder as buttons
              const ThemedText(
                'Provider type',
                type: ThemedTextType.small,
              ),
              const SizedBox(height: Spacing.xs),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: colors.primary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            BorderRadiusValues.lg,
                          ),
                        ),
                      ),
                      onPressed: () {
                        // TODO: select "individual"
                      },
                      child: ThemedText(
                        'Individual',
                        type: ThemedTextType.small,
                        color: colors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: Spacing.md),
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: colors.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            BorderRadiusValues.lg,
                          ),
                        ),
                      ),
                      onPressed: () {
                        // TODO: select "business"
                      },
                      child: ThemedText(
                        'Business',
                        type: ThemedTextType.small,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: Spacing.lg),

              // Provider name
              const ThemedText(
                'Provider name',
                type: ThemedTextType.small,
              ),
              const SizedBox(height: Spacing.xs),
              const _ThemedTextField(
                hintText: 'John Doe or Business name',
                keyboardType: TextInputType.name,
              ),

              const SizedBox(height: Spacing.lg),

              // City ID
              const ThemedText(
                'City',
                type: ThemedTextType.small,
              ),
              const SizedBox(height: Spacing.xs),
              const _ThemedTextField(
                hintText: 'City ID (e.g. 1)',
                keyboardType: TextInputType.number,
              ),

              const SizedBox(height: Spacing.lg),

              // Category ID
              const ThemedText(
                'Category',
                type: ThemedTextType.small,
              ),
              const SizedBox(height: Spacing.xs),
              const _ThemedTextField(
                hintText: 'Category ID (e.g. 1)',
                keyboardType: TextInputType.number,
              ),

              const SizedBox(height: Spacing.xl),

              SizedBox(
                height: Spacing.buttonHeight,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: colors.buttonText,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        BorderRadiusValues.lg,
                      ),
                    ),
                    elevation: 4,
                    shadowColor: colors.shadow,
                  ),
                  onPressed: () {
                    // TODO: Call provider sign up API with:
                    // {
                    //   "firstName": ...,
                    //   "lastName": ...,
                    //   "phoneNumber": ...,
                    //   "password": ...,
                    //   "role": "provider",
                    //   "providerType": ...,
                    //   "providerName": ...,
                    //   "cityId": ...,
                    //   "categoryId": ...
                    // }
                  },
                  child: const ThemedText(
                    'Create provider account',
                    type: ThemedTextType.button,
                    lightColor: Colors.white,
                    darkColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThemedTextField extends StatelessWidget {
  const _ThemedTextField({
    this.controller,
    required this.hintText,
    this.obscureText = false,
    this.keyboardType,
  });

  final TextEditingController? controller;
  final String hintText;
  final bool obscureText;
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
        boxShadow: AppShadows.card,
        border: Border.all(
          color: colors.border,
          width: 1,
        ),
      ),
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        style: AppTypography.body.copyWith(color: colors.text),
        decoration: InputDecoration(
          isDense: true,
          border: InputBorder.none,
          hintText: hintText,
          hintStyle: AppTypography.body.copyWith(
            color: colors.textSecondary,
          ),
        ),
      ),
    );
  }
}

