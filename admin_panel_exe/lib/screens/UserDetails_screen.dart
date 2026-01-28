// user_details_screen.dart
import 'package:admin_panel_web/screens/users_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import 'DeleteUser_screen.dart';
import 'Predictions_screen.dart';
import 'notifications_screen.dart';
import '../services/api_service.dart';

class UserDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> user;

  const UserDetailsScreen({Key? key, required this.user}) : super(key: key);

  // Helper function for roles (copied from UsersScreen for consistency)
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
  
  // Helper function to build a styled detail row
  Widget _buildDetailRow(String title, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Color(0xFF667EEA).withOpacity(0.8), size: 24),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[600],
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[800],
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    final firstName = user['first_name'] ?? 'N/A';
    final lastName = user['last_name'] ?? 'N/A';
    final email = user['email'] ?? 'N/A';
    // ✅ FIX: Explicitly call .toString() on id, as it is likely an int
    final id = user['id']?.toString() ?? 'N/A';
    final phone = user['phone'] ?? 'N/A';
    // ✅ FIX: Explicitly call .toString() on age, as it is likely an int
    final age = user['age']?.toString() ?? 'N/A';
    final gender = user['gender'] ?? 'N/A';
    final role = user['role'] ?? 'user';
    final createdAt = user['created_at'] != null
        ? DateFormat('MMM d, yyyy - hh:mm a').format(DateTime.parse(user['created_at']))
        : 'No Data';

    final roleColor = _getRoleColor(role);
    final roleIcon = _getRoleIcon(role);

    return Scaffold(
      backgroundColor: Color(0xFFF5F7FA), // Dashboard background color
      appBar: AppBar(
        toolbarHeight: 80,
        elevation: 0,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF667EEA), // Consistent primary color
                Color(0xFF764BA2),
              ],
            ),
          ),
          child: Center(
            child: Text(
              'User Details',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: Container(
            constraints: BoxConstraints(maxWidth: 600),
            padding: const EdgeInsets.all(20.0), // Padding around the main content
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // User Summary Card
                  Consumer<SelectedUserProvider>(
                    builder: (context, provider, child) {
                      // Note: We use the ID as the Hero tag since index is unreliable here.
                      return Hero(
                        tag: 'user_avatar_${id}', 
                        child: Container(
                          padding: EdgeInsets.all(32),
                          margin: EdgeInsets.only(bottom: 24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.08),
                                blurRadius: 15,
                                offset: Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              CircleAvatar(
                                radius: 40,
                                backgroundColor: roleColor.withOpacity(0.1),
                                child: Icon(roleIcon, color: roleColor, size: 40),
                              ),
                              SizedBox(height: 12),
                              Text(
                                '$firstName $lastName',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey[900],
                                ),
                              ),
                              SizedBox(height: 4),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                decoration: BoxDecoration(
                                  color: roleColor.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  role.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: roleColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                  ),
                  
                  // Detailed Information Card
                  Card(
                    elevation: 5,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Contact & Account Details",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF667EEA),
                            ),
                          ),
                          Divider(color: Colors.grey[200], height: 24),
                          
                          _buildDetailRow(
                            "Email Address",
                            email,
                            Icons.email_outlined,
                          ),
                          _buildDetailRow(
                            "User ID",
                            id,
                            Icons.fingerprint,
                          ),
                          _buildDetailRow(
                            "Phone Number",
                            phone,
                            Icons.phone_outlined,
                          ),
                          Divider(color: Colors.grey[200], height: 24),
                          _buildDetailRow(
                            "Age",
                            age,
                            Icons.cake_outlined,
                          ),
                          _buildDetailRow(
                            "Gender",
                            gender,
                            Icons.person_outline,
                          ),
                          _buildDetailRow(
                            "Account Created",
                            createdAt,
                            Icons.access_time_outlined,
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 30),

                  // Action Buttons Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildActionButton(
                        context,
                        label: "Predictions",
                        icon: Icons.analytics,
                        color: Colors.blue.shade600,
                        screen: PredictionsScreen(user: user),
                        user: user,
                      ),
                      _buildActionButton(
                        context,
                        label: "Notify",
                        icon: Icons.notifications,
                        color: Colors.green.shade600,
                        screen: NotificationsScreen(user: user),
                        user: user,
                      ),
                      _buildActionButton(
                        context,
                        label: "Delete User",
                        icon: Icons.delete,
                        color: Colors.red.shade600,
                        screen: DeleteUser(user: user),
                        user: user,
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

// Helper to get role icon (to reuse logic from UsersScreen)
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

// Helper to build action buttons
Widget _buildActionButton(BuildContext context, {
  required String label,
  required IconData icon,
  required Color color,
  required Widget screen,
  required Map<String, dynamic> user,
}) {
  return Expanded(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: ElevatedButton.icon(
        onPressed: () {
          // Save user to provider before navigation (important for other screens)
          Provider.of<SelectedUserProvider>(context, listen: false).setUser(user);
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => screen),
          );
        },
        icon: Icon(icon, color: Colors.white, size: 20),
        label: Text(label, style: TextStyle(fontSize: 14)),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
        ),
      ),
    ),
  );
}