// screens/DeleteUser_screen.dart
import 'dart:convert';
import 'package:admin_panel_web/screens/users_screen.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // Still needed for the initial http import, though not used in _deleteUser directly.
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
// Import the ApiService to use the deleteUser method
import '../services/api_service.dart'; // Make sure this import is correct

class DeleteUser extends StatefulWidget {
  final Map<String, dynamic> user;

  const DeleteUser({Key? key, required this.user}) : super(key: key);

  @override
  State<DeleteUser> createState() => _DeleteUserState();
}

class _DeleteUserState extends State<DeleteUser> {
  bool _isDeleting = false;
  final Color primaryColor = const Color(0xFF667EEA);
  final Color secondaryColor = const Color(0xFF764BA2);
  final Color dangerColor = Colors.red.shade600;

  Future<void> _deleteUser() async {
    setState(() {
      _isDeleting = true;
    });

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final apiService = Provider.of<ApiService>(context, listen: false);
      final userId = widget.user['id'];

      // --- Using the centralized ApiService method ---
      final success = await apiService.deleteUser(
        authService.token!,
        userId,
      );

      if (success) {
        // Assuming the ApiService method returns true on status 200
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("User ID $userId deleted successfully"),
            backgroundColor: Colors.green.shade600,
          ),
        );

        // Pop all routes and navigate back to the UsersScreen
        // Note: I'm keeping the original navigation logic, ensure it's what you want.
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => UsersScreen()),
          (Route<dynamic> route) => false,
        );
      } else {
        // Fallback message if API call succeeded but status wasn't 200
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Failed to delete user. Check server logs or API Service."),
            backgroundColor: dangerColor,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      if (mounted) {
        setState(() {
          _isDeleting = false;
        });
      }
    }
  }

  // Helper function to get role icon (for avatar consistency)
  IconData _getRoleIcon(String? role) {
    switch (role?.toLowerCase()) {
      case 'admin':
        return Icons.admin_panel_settings;
      case 'moderator':
        return Icons.security;
      case 'premium':
        return Icons.star;
      default:
        return Icons.person;
    }
  }

  // Helper function to get role color (for avatar consistency)
  Color _getRoleColor(String? role) {
    switch (role?.toLowerCase()) {
      case 'admin':
        return Colors.red;
      case 'moderator':
        return Colors.orange;
      case 'premium':
        return Colors.purple;
      default:
        return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final id = user['id']?.toString() ?? 'N/A';
    final email = user['email'] ?? 'N/A';
    final phone = user['phone'] ?? 'N/A';
    final role = user['role'] ?? 'user';
    final roleColor = _getRoleColor(role);
    final roleIcon = _getRoleIcon(role);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA), // Consistent background
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              // Use consistent primary gradient
              colors: [primaryColor, secondaryColor],
            ),
          ),
        ),
        title: const Center(
          child: Text(
            'Delete User',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 24,
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 600),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Card(
                elevation: 8,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(30),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // User Avatar
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: dangerColor.withOpacity(0.1),
                          border: Border.all(color: dangerColor.withOpacity(0.5), width: 3),
                        ),
                        child: Icon(Icons.person_remove, color: dangerColor, size: 40),
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Confirmation Header
                      Text(
                        "🛑 CONFIRM DELETION",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: dangerColor,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      
                      const SizedBox(height: 12),
                      
                      Text(
                        "Are you absolutely sure you want to permanently delete this user account? This action cannot be reversed.",
                        style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                        textAlign: TextAlign.center,
                      ),
                      
                      const SizedBox(height: 30),
                      
                      // User Details Summary
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade300)
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildDetailRow("User ID", id, Icons.fingerprint, roleColor),
                            _buildDetailRow("Email", email, Icons.email_outlined, roleColor),
                            _buildDetailRow("Phone", phone, Icons.phone_outlined, roleColor),
                            _buildDetailRow("Role", role.toUpperCase(), roleIcon, roleColor),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 30),
                      
                      // Action Button
                      _isDeleting
                          ? Center(child: CircularProgressIndicator(color: dangerColor))
                          : ElevatedButton.icon(
                              onPressed: _deleteUser,
                              icon: const Icon(Icons.delete_forever),
                              label: const Text("Yes, Permanently Delete User"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: dangerColor,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                elevation: 5,
                              ),
                            ),
                      
                      const SizedBox(height: 15),
                      
                      // Cancel Button
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          "Cancel and Go Back",
                          style: TextStyle(
                            color: primaryColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildDetailRow(String title, String value, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color.withOpacity(0.7), size: 18),
          const SizedBox(width: 10),
          Text(
            "$title: ",
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Colors.grey[800],
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey[700],
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}