// screens/Tips_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class TipsScreen extends StatefulWidget {
  @override
  _TipsScreenState createState() => _TipsScreenState();
}

class _TipsScreenState extends State<TipsScreen> with TickerProviderStateMixin {
  final _broadcastController = TextEditingController();
  bool _isSending = false;
  bool _isLoadingTips = false;
  List<dynamic> _tips = [];
  String? _tipsError;

  late AnimationController _animationController;
  late AnimationController _pulseController;
  late Animation<double> _slideAnimation;
  late Animation<double> _pulseAnimation;
  
  // Define consistent primary colors
  final Color primaryColor = const Color(0xFF667EEA);
  final Color secondaryColor = const Color(0xFF764BA2);
  final Color background = const Color(0xFFF5F7FA);

  @override
  void initState() {
    super.initState();
    // Renamed _broadcastTip call to _sendBroadcastTip to reflect its action
    // _broadcastTip(); // Removed initial unnecessary call
    _viewUsertips(); 
    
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
    _broadcastController.dispose();
    _animationController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _deleteTip(int tipId) async {
    final confirmed = await _showDeleteConfirmation();
    if (!confirmed) return;

    final authService = Provider.of<AuthService>(context, listen: false);
    final apiService = Provider.of<ApiService>(context, listen: false);

    try {
      final success = await apiService.deleteTip(authService.token!, tipId);
      if (success) {
        _showCustomSnackBar('Tip deleted successfully', true);
        _viewUsertips();
      } else {
        _showCustomSnackBar('Failed to delete tip', false);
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
              Text('Delete Tip'),
            ],
          ),
          content: Text(
            'Are you sure you want to delete this tip? This action cannot be undone.',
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

  Future<void> _sendBroadcastTip() async {
    if (_broadcastController.text.isEmpty) {
      _showCustomSnackBar('Please enter a message', false);
      return;
    }

    setState(() {
      _isSending = true;
    });

    final authService = Provider.of<AuthService>(context, listen: false);
    final apiService = Provider.of<ApiService>(context, listen: false);

    try {
      await apiService.broadcastTip(
        authService.token!,
        _broadcastController.text,
      );

      _showCustomSnackBar('Broadcast sent successfully! 📢', true);
      _broadcastController.clear();
      // Refresh list immediately after sending
      await _viewUsertips(); 
    } catch (e) {
      _showCustomSnackBar('Error: $e', false);
    } finally {
      setState(() {
        _isSending = false;
      });
    }
  }

  Future<void> _viewUsertips() async {
    setState(() {
      _isLoadingTips = true;
      _tipsError = null;
      _tips = []; // Clear current list before loading
    });

    final authService = Provider.of<AuthService>(context, listen: false);
    final apiService = Provider.of<ApiService>(context, listen: false);

    try {
      final Tips = await apiService.getUserTips(authService.token!);

      setState(() {
        _tips = Tips;
        _isLoadingTips = false;
      });

      // Show success only if there are new tips or list is successfully loaded (prevent spam on every refresh)
      // _showCustomSnackBar('Loaded ${Tips.length} tips', true); 
    } catch (e) {
      setState(() {
        _tipsError = e.toString();
        _isLoadingTips = false;
      });
      _showCustomSnackBar('Error loading tips: $e', false);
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

  // REPLACED: _buildGlassCard with standard Card structure
  // REPLACED: _buildTipItem with updated _buildTipItem for consistent style

  // UPDATED: Custom Text Field (reused and styled for consistency)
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

  // UPDATED: Loading Indicator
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

  // UPDATED: Tip Item Design
  Widget _buildTipItem(Map<String, dynamic> tip) {
    // Assuming 'is_read' is not always present/relevant for broadcast tips, 
    // focusing on presentation clarity instead of status.
    final tipContent = tip['content'] ?? 'No content';
    final tipId = tip['id'];

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Colors.grey.shade200,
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
              Icons.lightbulb_outline,
              color: Colors.amber.shade700,
              size: 24,
            ),
            SizedBox(width: 12),
            // Message and Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tipContent,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Sent: ${_formatDateTime(tip['created_at'] ?? '')}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            // Delete Button
            SizedBox(width: 12),
            IconButton(
              onPressed: () {
                _deleteTip(tipId);
              },
              icon: Icon(Icons.delete_outline, color: Colors.red.shade500),
              tooltip: 'Delete Tip',
            ),
          ],
        ),
      ),
    );
  }

  String _formatDateTime(String dateTimeString) {
    try {
      final dateTime = DateTime.parse(dateTimeString);
      return DateFormat('MMM dd, yyyy HH:mm').format(dateTime);
    } catch (e) {
      return dateTimeString;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [primaryColor, secondaryColor], // Consistent gradient
            ),
          ),
        ),
        title: const Center(
          child: Text(
            'Health Tips Broadcast',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 24,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.white),
            onPressed: _viewUsertips,
          ),
        ],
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
                  // --- BROADCAST SECTION ---
                  Container(
                    margin: EdgeInsets.only(bottom: 20),
                    child: Text(
                      'Broadcast a New Health Tip',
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
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildCustomTextField(
                            controller: _broadcastController,
                            label: 'Write Tip Content',
                            icon: Icons.edit_note,
                            maxLines: 4,
                          ),
                          SizedBox(height: 24),
                          _buildGradientButton(
                            text: 'Broadcast to All Users',
                            onPressed: _sendBroadcastTip,
                            icon: Icons.campaign,
                            isLoading: _isSending,
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 32),

                  // --- VIEW HISTORY SECTION ---
                  Container(
                    margin: EdgeInsets.only(bottom: 20),
                    child: Text(
                      'Broadcast History',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ),
                  
                  // History Content Card (List)
                  _isLoadingTips
                      ? Center(child: _buildLoadingIndicator())
                      : _tipsError != null
                          ? Center(
                              child: Text(
                                'Error: $_tipsError',
                                style: TextStyle(color: Colors.red.shade600, fontSize: 16),
                                textAlign: TextAlign.center,
                              ),
                            )
                          : _tips.isEmpty
                              ? Center(
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 40),
                                    child: Column(
                                      children: [
                                        Icon(Icons.format_list_bulleted, size: 60, color: Colors.grey.shade400),
                                        SizedBox(height: 10),
                                        Text('No tips have been broadcast yet.', style: TextStyle(color: Colors.grey.shade600)),
                                        SizedBox(height: 40),
                                      ],
                                    ),
                                  ),
                                )
                              : Column(
                                  children: _tips
                                      .map((tip) => _buildTipItem(tip))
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