import 'package:flutter/material.dart';
import 'package:oralguard/screens/change_password_screen.dart';
import 'package:oralguard/services/auth_service.dart';
import 'package:oralguard/services/api_service.dart';
import 'package:oralguard/screens/login_screen.dart';

import '../l10n/app_localizations.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? _firstName; // ✅ أضف هذا
  String? _lastName;  // ✅ أضف هذا
  String? _email;
  String? _phone;
  int? _age;
  String? _gender;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    setState(() => _isLoading = true);

    try {
      final token = await AuthService.getToken();
      if (token != null) {
        final userData = await ApiService.getUser(token);
        setState(() {
          _firstName = userData['first_name']; // ✅ أضف هذا
          _lastName = userData['last_name'];   // ✅ أضف هذا
          _email = userData['email'];
          _phone = userData['phone'];
          _age = userData['age'];
          _gender = userData['gender'];
        });
      }
    } catch (e) {
      print('Failed to load user profile: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to load profile: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _handleLogout() async {
    await AuthService.logout();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  // Inside _ProfileScreenState
  bool _isDeleting = false; // Add this at the top

  Future<void> _deleteAccount() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.ps1),
        content: Text(AppLocalizations.of(context)!.ps2),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context)!.ps3),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              AppLocalizations.of(context)!.ps4,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isDeleting = true);

    try {
      final token = await AuthService.getToken();
      if (token != null) {
        final result = await ApiService.deleteAccount(token);

        if (result['success']) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppLocalizations.of(context)!.ps13),
              ), // ✅ "Account deleted successfully"
            );
          }
          await _handleLogout();
        } else {
          if (mounted) {
            String message = result['message'] ?? '';
            if (message.contains("User not found")) {
              message = AppLocalizations.of(
                context,
              )!.ps12; // ✅ "User not found"
            } else if (message.contains("Failed to delete account")) {
              message = AppLocalizations.of(
                context,
              )!.ps14; // ✅ "Failed to delete account"
            }
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(message)));
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.ps14),
          ), // ✅ Use translation instead of raw error
        );
      }
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  void _changePassword() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ChangePasswordScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.ps5),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ✅ أضف حقول الاسم الأول والاسم الأخير
                  _buildInfoTile(
                    AppLocalizations.of(context)!.signups30 ?? 'First Name', // الاسم الأول
                    _firstName ?? '',
                  ),
                  _buildInfoTile(
                    AppLocalizations.of(context)!.signups34 ?? 'Last Name', // الاسم الأخير
                    _lastName ?? '',
                  ),
                  _buildInfoTile(
                    AppLocalizations.of(context)!.ps6,
                    _email ?? '',
                  ),
                  _buildInfoTile(
                    AppLocalizations.of(context)!.ps7,
                    _phone ?? '',
                  ),
                  _buildInfoTile(
                    AppLocalizations.of(context)!.ps8,
                    _age != null ? '$_age' : '',
                  ),
                  _buildInfoTile(
                    AppLocalizations.of(context)!.ps9,
                    _gender ?? '',
                  ),

                  const SizedBox(height: 32),

                  // Change Password Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _changePassword,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        foregroundColor: Theme.of(
                          context,
                        ).colorScheme.onPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(AppLocalizations.of(context)!.ps10),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Delete Account Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isDeleting ? null : _deleteAccount,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade600,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isDeleting
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(AppLocalizations.of(context)!.ps11),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildInfoTile(String title, String value) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          Text(value, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}