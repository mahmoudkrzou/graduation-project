// screens/notifications_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class NotificationsScreen extends StatefulWidget {
  final Map<String, dynamic> user;

  const NotificationsScreen({Key? key, required this.user}) : super(key: key);

  @override
  _NotificationsScreenState createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen>
    with TickerProviderStateMixin {
  final _userIdController = TextEditingController();
  final _messageController = TextEditingController();
  final _viewNotificationsUserIdController = TextEditingController();

  bool _isSending = false;
  bool _isLoadingNotifications = false;
  List<dynamic> _userNotifications = [];
  String? _notificationsError;

  late AnimationController _animationController;
  late AnimationController _pulseController;
  late Animation<double> _slideAnimation;
  late Animation<double> _pulseAnimation;

  // Define consistent primary colors
  final Color primaryColor = Color(0xFF667EEA);
  final Color secondaryColor = Color(0xFF764BA2);
  final Color background = Color(0xFFF5F7FA);

  @override
  void initState() {
    super.initState();
    // Set initial values using .text property
    _viewNotificationsUserIdController.text = widget.user['id'].toString();
    _userIdController.text = widget.user['id'].toString();

    _viewUserNotifications();

    _animationController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );
    _pulseController = AnimationController(
      duration: Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _slideAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _userIdController.dispose();
    _messageController.dispose();
    _viewNotificationsUserIdController.dispose();
    _animationController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _deleteNotification(int NotificationId) async {
    final confirmed = await _showDeleteConfirmation();
    if (!confirmed) return;

    final authService = Provider.of<AuthService>(context, listen: false);
    final apiService = Provider.of<ApiService>(context, listen: false);

    try {
      final success = await apiService.deleteNotification(authService.token!, NotificationId);
      if (success) {
        _showCustomSnackBar('Notification deleted successfully', true);
        _viewUserNotifications();
      } else {
        _showCustomSnackBar('Failed to delete notification', false);
      }
    } catch (e) {
      _showCustomSnackBar('Error: $e', false);
    }
  }

  Future<bool> _showDeleteConfirmation() async {
    return await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.red.shade600),
              SizedBox(width: 8),
              Text('Delete Notification'),
            ],
          ),
          content: Text(
            'Are you sure you want to delete this notification? This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('Cancel', style: TextStyle(color: Colors.grey[700])),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade600,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text('Delete'),
            ),
          ],
        );
      },
    ) ??
        false;
  }

  Future<void> _sendNotification() async {
    if (_userIdController.text.isEmpty || _messageController.text.isEmpty) {
      _showCustomSnackBar('Please enter both user ID and message', false);
      return;
    }

    setState(() {
      _isSending = true;
    });

    final authService = Provider.of<AuthService>(context, listen: false);
    final apiService = Provider.of<ApiService>(context, listen: false);

    try {
      await apiService.createNotification(
        authService.token!,
        int.parse(_userIdController.text),
        _messageController.text,
      );

      _showCustomSnackBar('Notification sent successfully! 🎉', true);
      _messageController.clear();

      // Refresh notifications list
      await _viewUserNotifications();
    } catch (e) {
      _showCustomSnackBar('Error: $e', false);
    } finally {
      setState(() {
        _isSending = false;
      });
    }
  }

  Future<void> _viewUserNotifications() async {
    if (_viewNotificationsUserIdController.text.isEmpty) {
      _showCustomSnackBar('Please enter a user ID', false);
      return;
    }

    setState(() {
      _isLoadingNotifications = true;
      _notificationsError = null;
      _userNotifications = []; // Clear list before loading
    });

    final authService = Provider.of<AuthService>(context, listen: false);
    final apiService = Provider.of<ApiService>(context, listen: false);

    try {
      final notifications = await apiService.getUserNotifications(
        authService.token!,
        int.parse(_viewNotificationsUserIdController.text),
      );

      setState(() {
        _userNotifications = notifications;
        _isLoadingNotifications = false;
      });

      _showCustomSnackBar('Loaded ${_userNotifications.length} notifications', true);
    } catch (e) {
      setState(() {
        _notificationsError = e.toString();
        _isLoadingNotifications = false;
      });
      _showCustomSnackBar('Error loading notifications: $e', false);
    }
  }

  void _showCustomSnackBar(String message, bool isSuccess) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isSuccess ? Icons.check_circle : Icons.error,
              color: Colors.white,
            ),
            SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: isSuccess
            ? Colors.green.shade600
            : Colors.red.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: EdgeInsets.all(16),
      ),
    );
  }
  
  // RETAINED & SIMPLIFIED: Custom Text Field (reusing styles from UserDetailsScreen)
  Widget _buildCustomTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      enabled: label != 'User ID', // Only disable ID field if it's the view-only one
      style: TextStyle(
          color: Colors.grey.shade800,
          fontSize: 16,
          fontWeight: maxLines > 1 ? FontWeight.w500 : FontWeight.w600,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          color: Colors.grey.shade600,
          fontWeight: FontWeight.w500,
        ),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 12.0, right: 8.0),
          child: Icon(icon, color: primaryColor, size: 24),
        ),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: primaryColor, width: 2),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      ),
    );
  }

  // UPDATED: Gradient Button
  Widget _buildGradientButton({
    required String text,
    required VoidCallback onPressed,
    required IconData icon,
    bool isEnabled = true,
    bool isLoading = false,
  }) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isEnabled
              ? [primaryColor, secondaryColor]
              : [Colors.grey.shade400, Colors.grey.shade500],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: isEnabled
            ? [
                BoxShadow(
                  color: primaryColor.withOpacity(0.3),
                  blurRadius: 10,
                  offset: Offset(0, 5),
                ),
              ]
            : null,
      ),
      child: ElevatedButton(
        onPressed: isEnabled && !isLoading ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: isLoading
            ? SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  strokeWidth: 2,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: Colors.white, size: 20),
                  SizedBox(width: 8),
                  Text(
                    text,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  // Simplified Loading Indicator
  Widget _buildLoadingIndicator() {
    return Center(
      child: SizedBox(
        height: 30,
        width: 30,
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
          strokeWidth: 3,
        ),
      ),
    );
  }

  // Updated Notification Item (Card-based, cleaner look)
  Widget _buildNotificationItem(Map<String, dynamic> notification) {
    final bool isRead = notification['is_read'] == true;
    final Color statusColor = isRead ? Colors.green.shade600 : Colors.orange.shade600;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isRead ? Colors.grey.shade200 : statusColor.withOpacity(0.4),
          width: 1,
        ),
      ),
      margin: EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            Icon(
              isRead ? Icons.notifications_none : Icons.notifications_active,
              color: primaryColor,
              size: 24,
            ),
            SizedBox(width: 12),
            // Message and Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notification['message'] ?? 'No message',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Sent: ${_formatDateTime(notification['created_at'] ?? '')}',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                      Text(
                        isRead ? 'READ' : 'UNREAD',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Delete Button
            SizedBox(width: 12),
            IconButton(
              onPressed: () {
                _deleteNotification(notification['id']);
              },
              icon: Icon(Icons.delete_outline, color: Colors.red.shade500),
              tooltip: 'Delete Notification',
            ),
          ],
        ),
      ),
    );
  }

  String _formatDateTime(String dateTimeString) {
    try {
      final dateTime = DateTime.parse(dateTimeString);
      return '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateTimeString;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background, // Use consistent background
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [primaryColor, secondaryColor],
            ),
          ),
        ),
        title: Center(
          child: Text(
            'User Notifications',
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
            constraints: BoxConstraints(maxWidth: 700),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- SEND NOTIFICATION SECTION ---
                  Container(
                    margin: EdgeInsets.only(bottom: 24),
                    child: Text(
                      'Send Notification to ${widget.user['email']}',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ),
                  Card(
                    elevation: 5,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildCustomTextField(
                            controller: _userIdController,
                            label: 'User ID',
                            icon: Icons.person_pin,
                            keyboardType: TextInputType.number,
                          ),
                          SizedBox(height: 16),
                          _buildCustomTextField(
                            controller: _messageController,
                            label: 'Write Message',
                            icon: Icons.message,
                            maxLines: 4,
                          ),
                          SizedBox(height: 24),
                          _buildGradientButton(
                            text: 'Send Notification',
                            onPressed: _sendNotification,
                            icon: Icons.send,
                            isLoading: _isSending,
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 32),

                  // --- VIEW HISTORY SECTION ---
                  Container(
                    margin: EdgeInsets.only(bottom: 24),
                    child: Row(
                      children: [
                        Text(
                          'History for User ID: ',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade800,
                          ),
                        ),
                        // Display user ID prominently
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            widget.user['id'].toString(),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Reload Button
                  _buildGradientButton(
                    text: 'Reload Notifications',
                    onPressed: _viewUserNotifications,
                    icon: Icons.history,
                    isLoading: _isLoadingNotifications,
                  ),
                  
                  SizedBox(height: 20),

                  // Notifications List/Status
                  if (_isLoadingNotifications)
                    Center(child: _buildLoadingIndicator())
                  else if (_notificationsError != null)
                    Center(
                      child: Text(
                        'Error: $_notificationsError',
                        style: TextStyle(color: Colors.red.shade600, fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                    )
                  else if (_userNotifications.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 40),
                        child: Column(
                          children: [
                            Icon(Icons.inbox_rounded, size: 60, color: Colors.grey.shade400),
                            SizedBox(height: 10),
                            Text('No notifications sent yet.', style: TextStyle(color: Colors.grey.shade600)),
                          ],
                        ),
                      ),
                    )
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: _userNotifications
                          .map((notification) => _buildNotificationItem(notification))
                          .toList(),
                    ),

                  SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}