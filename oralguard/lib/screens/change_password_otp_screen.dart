import 'package:flutter/material.dart';
import 'package:oralguard/widgets/gradient_background.dart';
import 'package:oralguard/widgets/custom_text_field.dart';
import 'package:oralguard/widgets/custom_button.dart';
import 'package:oralguard/services/api_service.dart';
import 'package:oralguard/screens/login_screen.dart';
import 'package:oralguard/l10n/app_localizations.dart';

class ChangePasswordOTPScreen extends StatefulWidget {
  final String email;

  const ChangePasswordOTPScreen({super.key, required this.email});

  @override
  State<ChangePasswordOTPScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordOTPScreen> {
  final _formKey = GlobalKey<FormState>();
  final _otpController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _otpController.dispose(); 
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleResetPassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final result = await ApiService.resetPassword(
      _otpController.text.trim(),
      _newPasswordController.text.trim(),
      _confirmPasswordController.text.trim(),
    );

    setState(() => _isLoading = false);

    if (mounted) {
      final isSuccess = result['success'] ?? false;
      String message = result['message'] ?? '';

      // Handle translations
      if (message == 'Password has been reset successfully') {
        message = AppLocalizations.of(context)!.rpotps19;
      } else if (message == 'OTP has expired') {
        message = AppLocalizations.of(context)!.rpotps20;
      } else if (message == 'Invalid OTP') {
        message = AppLocalizations.of(context)!.rpotps21;
      } else if (message == 'Password reset successful' ||
          message == 'Password reset successfully!') {
        message = AppLocalizations.of(context)!.rpotps22;
      } else if (message == 'Validation error occurred') {
        message = AppLocalizations.of(context)!.rpotps23;
      } else if (message == 'Password reset failed') {
        message = AppLocalizations.of(context)!.rpotps24;
      } else if (message ==
          'Value error, Password must be at least 6 characters long') {
        message = AppLocalizations.of(context)!.rpotps25;
      } else if (message ==
          'Value error, Password must contain at least one letter') {
        message = AppLocalizations.of(context)!.rpotps26;
      } else if (message ==
          'Value error, Password must contain at least one number') {
        message = AppLocalizations.of(context)!.rpotps27;
      } else if (message.isEmpty) {
        // Default fallback messages
        message = isSuccess
            ? AppLocalizations.of(context)!.rpotps22
            : AppLocalizations.of(context)!.rpotps24;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          content: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isSuccess ? Colors.green.shade600 : Colors.red.shade600,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(
                  isSuccess ? Icons.check_circle : Icons.error,
                  color: Colors.white,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    message,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
          duration: const Duration(seconds: 3),
        ),
      );

      if (isSuccess) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const SizedBox(height: 40),

                // Back Button
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      Icons.arrow_back,
                      color: Theme.of(context).colorScheme.onPrimary,
                      size: 28,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // App Logo/Title
                Icon(
                  Icons.lock_reset,
                  size: 80,
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
                const SizedBox(height: 16),
                Text(
                  AppLocalizations.of(context)!.cpos1,
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppLocalizations.of(context)!.cpos2,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(
                      context,
                    ).colorScheme.onPrimary.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: 60),

                // Reset Password Form
                Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.cpos3,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 24),

                        CustomTextField(
                          label: AppLocalizations.of(context)!.cpos4,
                          hintText: AppLocalizations.of(context)!.cpos5,
                          controller: _otpController,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return AppLocalizations.of(context)!.cpos6;
                            }
                            if (value.length != 6) {
                              return AppLocalizations.of(context)!.cpos7;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        CustomTextField(
                          label: AppLocalizations.of(context)!.cpos8,
                          hintText: AppLocalizations.of(context)!.cpos9,
                          controller: _newPasswordController,
                          obscureText: true,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return AppLocalizations.of(context)!.cpos10;
                            }
                            if (value.length < 6) {
                              return AppLocalizations.of(context)!.cpos11;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        CustomTextField(
                          label: AppLocalizations.of(context)!.cpos12,
                          hintText: AppLocalizations.of(context)!.cpos13,
                          controller: _confirmPasswordController,
                          obscureText: true,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return AppLocalizations.of(context)!.cpos14;
                            }
                            if (value != _newPasswordController.text) {
                              return AppLocalizations.of(context)!.cpos15;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),

                        CustomButton(
                          text: AppLocalizations.of(context)!.cpos16,
                          onPressed: _handleResetPassword,
                          isLoading: _isLoading,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
