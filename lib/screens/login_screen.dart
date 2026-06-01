import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:chalo_chaly/constants/app_colors.dart';
import 'package:chalo_chaly/constants/app_strings.dart';
import 'package:chalo_chaly/constants/app_constants.dart';
import 'package:chalo_chaly/providers/auth_provider.dart';
import 'package:chalo_chaly/widgets/custom_text_field.dart';
import 'package:chalo_chaly/widgets/custom_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _mobileController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _rememberMe = false;

  @override
  void dispose() {
    _mobileController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin(BuildContext context) async {
    if (_formKey.currentState!.validate()) {
      final authProvider = context.read<AuthProvider>();
      final success = await authProvider.login(
        mobileNumber: _mobileController.text,
        password: _passwordController.text,
      );

      if (success && mounted) {
        // Navigate to appropriate dashboard
        if (authProvider.isDriver) {
          Navigator.of(context).pushReplacementNamed('/driver-dashboard');
        } else {
          Navigator.of(context).pushReplacementNamed('/passenger-dashboard');
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(authProvider.errorMessage ?? 'Login failed'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.lightGradient,
          ),
          child: Column(
            children: [
              // Header
              Container(
                height: 220,
                decoration: const BoxDecoration(
                  gradient: AppColors.primaryGradient,
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 15,
                              spreadRadius: 3,
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(15),
                        child: ClipOval(
                          child: Image.asset(
                            'assets/images/chalo_chaly_logo.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        AppStrings.welcomeBack,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.white,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Form Container
              Container(
                margin: const EdgeInsets.only(top: 30),
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          // Mobile Number Field
                          CustomTextField(
                            label: AppStrings.mobileNumber,
                            hint: '03001234567',
                            controller: _mobileController,
                            keyboardType: TextInputType.phone,
                            prefixIcon: Icons.phone,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return AppStrings.fieldRequired;
                              }
                              if (!RegExp(r'^(\+92|0)?[0-9]{10}$')
                                  .hasMatch(value.replaceAll(RegExp(r'[\s\-]'), ''))) {
                                return AppStrings.invalidMobileNumber;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),
                          // Password Field
                          CustomTextField(
                            label: AppStrings.password,
                            hint: 'Enter your password',
                            controller: _passwordController,
                            obscureText: true,
                            prefixIcon: Icons.lock,
                            suffixIcon: Icons.visibility,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return AppStrings.fieldRequired;
                              }
                              if (value.length < AppConstants.minPasswordLength) {
                                return AppStrings.passwordTooShort;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          // Remember Me & Forgot Password
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Checkbox(
                                    value: _rememberMe,
                                    onChanged: (value) {
                                      setState(() {
                                        _rememberMe = value ?? false;
                                      });
                                    },
                                    activeColor: AppColors.primaryBlue,
                                  ),
                                  const Text(
                                    AppStrings.rememberMe,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: AppColors.darkGrey,
                                      fontFamily: 'Poppins',
                                    ),
                                  ),
                                ],
                              ),
                              TextButton(
                                onPressed: () {
                                  // TODO: Implement forgot password
                                },
                                child: const Text(
                                  AppStrings.forgotPassword,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppColors.primaryBlue,
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 30),
                          // Login Button
                          Consumer<AuthProvider>(
                            builder: (context, authProvider, _) {
                              return CustomButton(
                                text: AppStrings.signIn,
                                onPressed: () => _handleLogin(context),
                                isLoading: authProvider.isLoading,
                              );
                            },
                          ),
                          const SizedBox(height: 20),
                          // Sign Up Link
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                AppStrings.dontHaveAccount,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.darkGrey,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.of(context)
                                      .pushNamed('/register');
                                },
                                child: const Text(
                                  AppStrings.signup,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppColors.primaryBlue,
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 30),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
