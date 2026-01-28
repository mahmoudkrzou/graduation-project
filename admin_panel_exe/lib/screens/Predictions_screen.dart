import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class PredictionsScreen extends StatefulWidget {
  final Map<String, dynamic> user;

  const PredictionsScreen({Key? key, required this.user}) : super(key: key);

  @override
  _PredictionsScreenState createState() => _PredictionsScreenState();
}

class _PredictionsScreenState extends State<PredictionsScreen>
    with TickerProviderStateMixin {
  List<dynamic> _images = [];
  List<dynamic> _filteredImages = [];
  bool _isLoading = true;
  String? _error;
  String _searchEmail = '';
  final TextEditingController _searchController = TextEditingController();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late AnimationController _fabAnimationController;
  String _selectedFilter = 'All';
  final List<String> _filterOptions = [
    'All',
    'Positive Predictions',
    'Negative Predictions',
  ];
  
  // Define consistent primary colors
  final Color primaryColor = Color(0xFF667EEA);
  final Color secondaryColor = Color(0xFF764BA2);


  @override
  void initState() {
    super.initState();
    _searchEmail = widget.user['email'] ?? '';
    _animationController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );
    _fabAnimationController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _searchImagesByEmail();
    _searchController.addListener(_filterImages);
  }

  @override
  void dispose() {
    _animationController.dispose();
    _fabAnimationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _searchImagesByEmail() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    final apiService = Provider.of<ApiService>(context, listen: false);

    setState(() {
      _isLoading = true;
      _error = null; // Clear previous errors on refresh
    });

    try {
      final images = await apiService.getImagesByEmail(
        authService.token!,
        _searchEmail,
      );
      setState(() {
        _images = images;
        _filteredImages = images;
        _isLoading = false;
        _filterImages(); // Apply current filter after loading
      });
      _animationController.forward();
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _filterImages() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredImages = _images.where((image) {
        final prediction = _formatPrediction(image['prediction']).toLowerCase();

        // Note: Search by user/filename fields removed as this screen is already filtered by a single user email.

        bool matchesFilter =
            _selectedFilter == 'All' ||
                (_selectedFilter == 'Positive Predictions' &&
                    _isPredictionTrue(image['prediction'])) ||
                (_selectedFilter == 'Negative Predictions' &&
                    _isPredictionFalse(image['prediction']));

        // Only matching the filter is sufficient since the list is already user-specific
        return matchesFilter;
      }).toList();
    });
  }

  bool _isPredictionTrue(dynamic prediction) {
    if (prediction == null) return false;
    String predStr = prediction.toString().toLowerCase();
    return predStr.contains('suspicious');
  }

  bool _isPredictionFalse(dynamic prediction) {
    if (prediction == null) return false;
    String predStr = prediction.toString().toLowerCase();
    return predStr.contains('normal') || predStr.contains('not a tongue');
  }

  Future<void> _deleteImage(int imageId, String filename) async {
    final confirmed = await _showDeleteConfirmation(filename);
    if (!confirmed) return;

    final authService = Provider.of<AuthService>(context, listen: false);
    final apiService = Provider.of<ApiService>(context, listen: false);

    try {
      final success = await apiService.deleteImage(authService.token!, imageId);
      if (success) {
        _showSnackbar('Image deleted successfully', Colors.green);
        _searchImagesByEmail(); // Refresh list
      } else {
        _showSnackbar('Failed to delete image', Colors.red);
      }
    } catch (e) {
      _showSnackbar('Error: $e', Colors.red);
    }
  }

  void _showSnackbar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  Future<bool> _showDeleteConfirmation(String filename) async {
    return await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.red),
              SizedBox(width: 8),
              Text('Confirm Deletion'),
            ],
          ),
          content: Text(
            'Are you sure you want to delete "$filename"? This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('Cancel', style: TextStyle(color: Colors.grey[700])),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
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

  String _formatDateTime(String dateTimeString) {
    try {
      final dateTime = DateTime.parse(dateTimeString);
      return DateFormat('MMM dd, yyyy HH:mm').format(dateTime);
    } catch (e) {
      return dateTimeString;
    }
  }

  String _formatPrediction(dynamic prediction) {
    if (prediction == null) return 'N/A';
    return prediction.toString();
  }

  Color _getPredictionColor(dynamic prediction) {
    if (prediction == null) return primaryColor;
    String predStr = prediction.toString().toLowerCase();

    if (predStr.contains('suspicious')) {
      return Colors.red.shade600;
    } else if (predStr.contains('normal') || predStr.contains('not a tongue')) {
      return Colors.green.shade600;
    }
    return primaryColor;
  }

  IconData _getPredictionIcon(dynamic prediction) {
    if (prediction == null) return Icons.help_outline;
    String predStr = prediction.toString().toLowerCase();

    if (predStr.contains('suspicious')) {
      return Icons.warning_amber_rounded;
    } else if (predStr.contains('normal') || predStr.contains('not a tongue')) {
      return Icons.check_circle_outline;
    }
    return Icons.help_outline;
  }

  void _showImagePreview(String imageUrl, String filename) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.zero,
          child: Stack(
            children: [
              // Zoomable Image
              InteractiveViewer(
                minScale: 0.5,
                maxScale: 4.0,
                child: Center(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.5),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: CachedNetworkImage(
                        imageUrl: imageUrl,
                        fit: BoxFit.contain,
                        placeholder: (context, url) => Container(
                          width: 200,
                          height: 200,
                          color: Colors.black, // Dark background for loading
                          child: Center(child: CircularProgressIndicator(color: Colors.white)),
                        ),
                        errorWidget: (context, url, error) => Container(
                          width: 200,
                          height: 200,
                          color: Colors.red.shade900,
                          child: Icon(Icons.error_outline, size: 50, color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // Close Button
              Positioned(
                top: 40,
                right: 20,
                child: IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close, color: Colors.white, size: 30),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black.withOpacity(0.6),
                    shape: CircleBorder(),
                  ),
                ),
              ),
              // Zoom Hint
              Positioned(
                bottom: 40,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.zoom_in, color: Colors.white, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Pinch to zoom',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F7FA), // Consistent light background
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              // Use consistent gradient from UsersScreen
              colors: [primaryColor, secondaryColor],
            ),
          ),
        ),
        title: Center(
          child: Text(
            'Predictions for ${widget.user['email']}',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.white),
            onPressed: _searchImagesByEmail,
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: Container(
            constraints: BoxConstraints(maxWidth: 800), // Increased width for better viewing
            child: Column(
              children: [
                // Filter Section
                Container(
                  margin: EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Filter Chips
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: _filterOptions.map((filter) {
                            final isSelected = _selectedFilter == filter;
                            return Container(
                              margin: EdgeInsets.only(right: 8),
                              child: FilterChip(
                                label: Text(filter),
                                selected: isSelected,
                                onSelected: (selected) {
                                  setState(() {
                                    _selectedFilter = filter;
                                    _filterImages();
                                  });
                                },
                                backgroundColor: Colors.white,
                                selectedColor: primaryColor.withOpacity(0.1),
                                checkmarkColor: primaryColor,
                                labelStyle: TextStyle(
                                  color: isSelected
                                      ? primaryColor
                                      : Colors.grey[700],
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  side: BorderSide(
                                    color: isSelected
                                        ? primaryColor.withOpacity(0.5)
                                        : Colors.grey.shade300,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),

                // Results Count
                if (!_isLoading && _error == null)
                  Container(
                    margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: primaryColor,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${_filteredImages.length} images found',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Content
                Expanded(
                  child: _isLoading
                      ? _buildLoadingWidget()
                      : _error != null
                      ? _buildErrorWidget()
                      : _filteredImages.isEmpty
                      ? _buildEmptyWidget()
                      : _buildImagesList(), // <-- CALLING THE CORRECTED METHOD
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ✅ DEFINITION OF THE MISSING METHOD
  Widget _buildImagesList() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: RefreshIndicator(
        onRefresh: _searchImagesByEmail,
        child: ListView.builder(
          padding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
          itemCount: _filteredImages.length,
          itemBuilder: (context, index) {
            final image = _filteredImages[index];
            return _buildImageCard(image, index);
          },
        ),
      ),
    );
  }

  // Updated Loading Widget for consistent look
  Widget _buildLoadingWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [primaryColor, secondaryColor],
              ),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                strokeWidth: 3,
              ),
            ),
          ),
          SizedBox(height: 24),
          Text(
            'Loading images for ${widget.user['email']}...',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // Updated Error Widget for consistent look
  Widget _buildErrorWidget() {
    bool isNotFound = _error?.contains('404') ?? false;
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: isNotFound ? Colors.blue.shade100 : Colors.red.shade100,
              borderRadius: BorderRadius.circular(40),
            ),
            child: Icon(
              isNotFound ? Icons.image_not_supported_outlined : Icons.error_outline,
              size: 40,
              color: isNotFound ? primaryColor : Colors.red.shade600,
            ),
          ),
          SizedBox(height: 24),
          Text(
            isNotFound
                ? 'No Images Uploaded By This User'
                : 'Oops! Something went wrong',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          SizedBox(height: 8),
          Padding(
             padding: EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              isNotFound ? 'The user has not submitted any images yet.' : _error!,
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _searchImagesByEmail,
            icon: Icon(Icons.refresh),
            label: Text('Try Again'),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Updated Empty Widget for consistent look
  Widget _buildEmptyWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(50),
            ),
            child: Icon(
              Icons.search_off,
              size: 50,
              color: Colors.grey.shade400,
            ),
          ),
          SizedBox(height: 24),
          Text(
            'No matching images',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Try adjusting the filter options.',
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
          if (_selectedFilter != 'All')
            Padding(
              padding: EdgeInsets.only(top: 16),
              child: ElevatedButton(
                onPressed: () {
                  setState(() {
                    _selectedFilter = 'All';
                  });
                  _filterImages();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: Text('Show All Predictions'),
              ),
            ),
        ],
      ),
    );
  }

  // Updated Image Card (simplified and modern style)
  Widget _buildImageCard(Map<String, dynamic> image, int index) {
    final user = image['user'];
    final filename = image['filename']?.toString() ?? 'Unknown';
    final prediction = image['prediction'];
    final predictionColor = _getPredictionColor(prediction);

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      margin: EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image Display
          GestureDetector(
            onTap: () => _showImagePreview(image['image_url'], filename),
            child: Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
                child: CachedNetworkImage(
                  imageUrl: image['image_url'],
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: Colors.grey[100],
                    child: Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          primaryColor.withOpacity(0.6),
                        ),
                      ),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: Colors.grey[200],
                    child: Center(
                      child: Icon(Icons.broken_image, size: 50, color: Colors.grey[400]),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Details Section
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Prediction Badge and Filename
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Prediction Badge
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: predictionColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: predictionColor.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _getPredictionIcon(prediction),
                            size: 16,
                            color: predictionColor,
                          ),
                          SizedBox(width: 6),
                          Text(
                            _formatPrediction(prediction),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: predictionColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Delete Button
                    ElevatedButton.icon(
                      onPressed: () => _deleteImage(image['id'], filename),
                      icon: Icon(Icons.delete, size: 16),
                      label: Text('Delete'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade500,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        elevation: 0,
                      ),
                    ),
                  ],
                ),
                
                Divider(height: 24, color: Colors.grey[100]),

                // User Info
                Row(
                  children: [
                    Icon(Icons.access_time, size: 16, color: primaryColor.withOpacity(0.7)),
                    SizedBox(width: 8),
                    Text(
                      'Upload Time: ${_formatDateTime(image['upload_time'])}',
                      style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.file_copy_outlined, size: 16, color: primaryColor.withOpacity(0.7)),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Filename: $filename',
                        style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}