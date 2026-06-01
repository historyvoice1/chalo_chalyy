import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:chalo_chaly/constants/app_colors.dart';
import 'package:chalo_chaly/constants/app_strings.dart';
import 'package:chalo_chaly/constants/app_constants.dart';
import 'package:chalo_chaly/providers/auth_provider.dart';
import 'package:chalo_chaly/widgets/custom_text_field.dart';
import 'package:chalo_chaly/widgets/custom_button.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  String? _selectedUserType;

  @override
  void dispose() {
    _fullNameController.dispose();
    _mobileController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleRegister(BuildContext context) async {
    if (_formKey.currentState!.validate()) {
      if (_selectedUserType == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(AppStrings.userTypeRequired),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      final authProvider = context.read<AuthProvider>();
      final success = await authProvider.register(
        fullName: _fullNameController.text,
        mobileNumber: _mobileController.text,
        password: _passwordController.text,
        userType: _selectedUserType!,
      );

      if (success && mounted) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(AppStrings.registrationSuccess),
            backgroundColor: AppColors.success,
          ),
        );

        // Navigate to appropriate dashboard
        if (authProvider.isDriver) {
          Navigator.of(context).pushReplacementNamed('/driver-dashboard');
        } else {
          Navigator.of(context).pushReplacementNamed('/passenger-dashboard');
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(authProvider.errorMessage ?? 'Registration failed'),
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
                height: 170,
                decoration: const BoxDecoration(
                  gradient: AppColors.primaryGradient,
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 90,
                        height: 90,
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
                        padding: const EdgeInsets.all(12),
                        child: ClipOval(
                          child: Image.asset(
                            'assets/images/chalo_chaly_logo.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        AppStrings.createNewAccount,
                        style: TextStyle(
                          fontSize: 20,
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
                margin: const EdgeInsets.only(top: 20),
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          // Full Name Field
                          CustomTextField(
                            label: AppStrings.fullName,
                            hint: 'Enter your full name',
                            controller: _fullNameController,
                            prefixIcon: Icons.person,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return AppStrings.fieldRequired;
                              }
                              if (value.length < 2) {
                                return AppStrings.invalidFullName;
                              }
                              if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value)) {
                                return AppStrings.invalidFullName;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),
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
                          // User Type Selection
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(bottom: 8.0),
                                child: Text(
                                  AppStrings.userType,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.darkGrey,
                                    fontFamily: 'Poppins',
                                  ),
                                ),
                              ),
                              Row(
                                children: [
                                  // Driver Option
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _selectedUserType =
                                              AppConstants.userTypeDriver;
                                        });
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: _selectedUserType ==
                                                    AppConstants.userTypeDriver
                                                ? AppColors.primaryBlue
                                                : AppColors.lightGrey,
                                            width: _selectedUserType ==
                                                    AppConstants.userTypeDriver
                                                ? 2
                                                : 1,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          color: _selectedUserType ==
                                                  AppConstants.userTypeDriver
                                              ? AppColors.primaryBlue
                                                  .withOpacity(0.1)
                                              : AppColors.white,
                                        ),
                                        child: Column(
                                          children: [
                                            Icon(
                                              Icons.directions_car,
                                              size: 32,
                                              color: _selectedUserType ==
                                                      AppConstants.userTypeDriver
                                                  ? AppColors.primaryBlue
                                                  : AppColors.mediumGrey,
                                            ),
                                            const SizedBox(height: 8),
                                            const Text(
                                              AppStrings.driver,
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                fontFamily: 'Poppins',
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  // Passenger Option
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _selectedUserType =
                                              AppConstants.userTypePassenger;
                                        });
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: _selectedUserType ==
                                                    AppConstants.userTypePassenger
                                                ? AppColors.primaryBlue
                                                : AppColors.lightGrey,
                                            width: _selectedUserType ==
                                                    AppConstants.userTypePassenger
                                                ? 2
                                                : 1,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          color: _selectedUserType ==
                                                  AppConstants.userTypePassenger
                                              ? AppColors.primaryBlue
                                                  .withOpacity(0.1)
                                              : AppColors.white,
                                        ),
                                        child: Column(
                                          children: [
                                            Icon(
                                              Icons.person,
                                              size: 32,
                                              color: _selectedUserType ==
                                                      AppConstants.userTypePassenger
                                                  ? AppColors.primaryBlue
                                                  : AppColors.mediumGrey,
                                            ),
                                            const SizedBox(height: 8),
                                            const Text(
                                              AppStrings.passenger,
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                fontFamily: 'Poppins',
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          // Password Field
                          CustomTextField(
                            label: AppStrings.password,
                            hint: 'At least 8 characters',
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
                          const SizedBox(height: 20),
                          // Confirm Password Field
                          CustomTextField(
                            label: AppStrings.confirmPassword,
                            hint: 'Confirm your password',
                            controller: _confirmPasswordController,
                            obscureText: true,
                            prefixIcon: Icons.lock,
                            suffixIcon: Icons.visibility,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return AppStrings.fieldRequired;
                              }
                              if (value != _passwordController.text) {
                                return AppStrings.passwordMismatch;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 30),
                          // Register Button
                          Consumer<AuthProvider>(
                            builder: (context, authProvider, _) {
                              return CustomButton(
                                text: AppStrings.createAccount,
                                onPressed: () => _handleRegister(context),
                                isLoading: authProvider.isLoading,
                              );
                            },
                          ),
                          const SizedBox(height: 20),
                          // Login Link
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                AppStrings.alreadyHaveAccount,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.darkGrey,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.of(context).pushNamed('/login');
                                },
                                child: const Text(
                                  AppStrings.login,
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
