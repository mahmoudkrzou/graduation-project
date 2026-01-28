import 'package:flutter/material.dart';
import 'package:oralguard/services/api_service.dart';
import 'package:oralguard/services/auth_service.dart';
import 'package:oralguard/models/prediction_image.dart';
import 'package:oralguard/screens/login_screen.dart';
import 'package:oralguard/widgets/SecureImageWidget.dart';
import '../l10n/app_localizations.dart';

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  List<PredictionImage> _images = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadImages();
  }

  Future<void> _loadImages() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final token = await AuthService.getToken();
    if (token == null) {
      _handleLogout();
      return;
    }

    final result = await ApiService.getUserImages(token);

    if (result['success']) {
      setState(() {
        _images = result['data'] as List<PredictionImage>;
        _isLoading = false;
      });
    } else {
      setState(() {
        _error = result['message'];
        _isLoading = false;
      });

      if (result['message'].toString().contains('401') ||
          result['message'].toString().contains('Unauthorized')) {
        _handleLogout();
      }
    }
  }

  Future<void> _handleLogout() async {
    await AuthService.logout();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  // ✅ COLOR LOGIC (unchanged)
  Color _getPredictionColorValue(String predictionText) {
    final lowerPrediction = predictionText.toLowerCase();
    if (lowerPrediction.contains('no suspicious') ||
        lowerPrediction.contains('normal')) {
      return Colors.green;
    } else if (lowerPrediction.contains('suspicious')) {
      return Theme.of(context).colorScheme.error;
    } else if (lowerPrediction.contains('not a tongue')) {
      return Colors.orange;
    } else {
      return Colors.grey;
    }
  }

  // ✅ NEW: TRANSLATION LOGIC
  String _translatePrediction(String predictionText) {
    final lowerPrediction = predictionText.toLowerCase();
    final loc = AppLocalizations.of(context)!;

    // Add these in your .arb files:
    // "predictionNormal": "طبيعي",
    // "predictionSuspicious": "مريب",
    // "predictionNotTongue": "ليست صورة لسان"

    if (lowerPrediction.contains('no suspicious') ||
        lowerPrediction.contains('normal')) {
      return loc.predictionNormal;
    } else if (lowerPrediction.contains('suspicious')) {
      return loc.predictionSuspicious;
    } else if (lowerPrediction.contains('not a tongue')) {
      return loc.predictionNotTongue;
    } else {
      return predictionText;
    }
  }

  void _showImageDialog(PredictionImage image) {
    final loc = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: CircleAvatar(
                  backgroundColor: Colors.black54,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ),
            ),
            Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.7,
                maxWidth: MediaQuery.of(context).size.width * 0.9,
              ),
              child: SecureImageWidget(
                imageUrl: image.imageUrl,
                fit: BoxFit.contain,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        AppLocalizations.of(context)!.gs1,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _getPredictionColorValue(
                              image.predictionText,
                            ).withOpacity(0.1),
                            border: Border.all(
                              color: _getPredictionColorValue(
                                image.predictionText,
                              ),
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            // ✅ Use translated text here
                            _translatePrediction(
                              image.predictionText,
                            ).toUpperCase(),
                            style: TextStyle(
                              color: _getPredictionColorValue(
                                image.predictionText,
                              ),
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (image.confidence > 0) ...[
                    Text(
                      '${AppLocalizations.of(context)!.gs11}: ${(image.confidence * 100).toStringAsFixed(1)}%',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 4),
                  ],
                  Text(
                    '${loc.uploaded}: ${_formatDate(DateTime.parse(image.createdAt))}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ✅ inside the list (card section)
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.gs2),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadImages,
            tooltip: AppLocalizations.of(context)!.gs3,
          ),
        ],
      ),
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(AppLocalizations.of(context)!.gs4),
                ],
              ),
            )
          : _error != null
          ? // (error part unchanged)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      AppLocalizations.of(context)!.gs5,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _error!,
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton.icon(
                          onPressed: _loadImages,
                          icon: const Icon(Icons.refresh),
                          label: Text(AppLocalizations.of(context)!.gs6),
                        ),
                        const SizedBox(width: 16),
                        OutlinedButton.icon(
                          onPressed: _handleLogout,
                          icon: const Icon(Icons.logout),
                          label: Text(AppLocalizations.of(context)!.gs7),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            )
          : _images.isEmpty
          ? // (empty part unchanged)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.photo_library_outlined,
                    size: 64,
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppLocalizations.of(context)!.gs8,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withOpacity(0.5),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppLocalizations.of(context)!.gs9,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withOpacity(0.5),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadImages,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _images.length,
                itemBuilder: (context, index) {
                  final image = _images[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: InkWell(
                      onTap: () => _showImageDialog(image),
                      borderRadius: BorderRadius.circular(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AspectRatio(
                            aspectRatio: 16 / 9,
                            child: SecureImageWidget(
                              imageUrl: image.imageUrl,
                              fit: BoxFit.cover,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(16),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            AppLocalizations.of(context)!.gs10,
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelMedium
                                                ?.copyWith(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .onSurface
                                                      .withOpacity(0.7),
                                                ),
                                          ),
                                          const SizedBox(height: 4),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              color: _getPredictionColorValue(
                                                image.predictionText,
                                              ).withOpacity(0.1),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                              border: Border.all(
                                                color: _getPredictionColorValue(
                                                  image.predictionText,
                                                ),
                                                width: 1,
                                              ),
                                            ),
                                            child: Text(
                                              // ✅ Translated here too
                                              _translatePrediction(
                                                image.predictionText,
                                              ).toUpperCase(),
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelLarge
                                                  ?.copyWith(
                                                    color:
                                                        _getPredictionColorValue(
                                                          image.predictionText,
                                                        ),
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (image.confidence > 0)
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            AppLocalizations.of(context)!.gs11,
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelMedium
                                                ?.copyWith(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .onSurface
                                                      .withOpacity(0.7),
                                                ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${(image.confidence * 100).toStringAsFixed(1)}%',
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium
                                                ?.copyWith(
                                                  fontWeight: FontWeight.bold,
                                                ),
                                          ),
                                        ],
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${loc.uploaded}: ${_formatDate(DateTime.parse(image.createdAt))}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurface
                                                .withOpacity(0.5),
                                          ),
                                    ),
                                    Icon(
                                      Icons.touch_app,
                                      size: 16,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary.withOpacity(0.5),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    final locale = Localizations.localeOf(context).languageCode;

    if (difference.inDays > 0) {
      if (difference.inDays > 1) {
        return locale == 'ar'
            ? 'منذ ${difference.inDays} أيام'
            : '${difference.inDays} days ago';
      } else {
        return locale == 'ar' ? 'منذ يوم واحد' : '1 day ago';
      }
    } else if (difference.inHours > 0) {
      if (difference.inHours > 1) {
        return locale == 'ar'
            ? 'منذ ${difference.inHours} ساعة'
            : '${difference.inHours} hours ago';
      } else {
        return locale == 'ar' ? 'منذ ساعة واحدة' : '1 hour ago';
      }
    } else if (difference.inMinutes > 0) {
      if (difference.inMinutes > 1) {
        return locale == 'ar'
            ? 'منذ ${difference.inMinutes} دقائق'
            : '${difference.inMinutes} minutes ago';
      } else {
        return locale == 'ar' ? 'منذ دقيقة واحدة' : '1 minute ago';
      }
    } else {
      return locale == 'ar' ? 'الآن' : 'Just now';
    }
  }
}
