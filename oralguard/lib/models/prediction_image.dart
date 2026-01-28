class PredictionImage {
  final int id;
  final String imageUrl;
  final bool isTongue;
  final bool? prediction; // is_suspicious value
  final String predictionText; // Human-readable prediction
  final double confidence;
  final String createdAt;

  PredictionImage({
    required this.id,
    required this.imageUrl,
    required this.isTongue,
    this.prediction,
    required this.predictionText,
    this.confidence = 0.0,
    required this.createdAt,
  });

  factory PredictionImage.fromJson(Map<String, dynamic> json) {
    return PredictionImage(
      id: int.tryParse(json['id'].toString()) ?? 0,
      imageUrl: json['image_url'] ?? '',
      isTongue: json['prediction_raw']?['is_tongue'] ?? false,
      prediction: json['prediction_raw']?['is_suspicious'],
      predictionText: json['prediction'] ?? 'Unknown',
      confidence: (json['confidence'] ?? 0).toDouble(),
      createdAt: json['upload_date'] ?? '',
    );
  }

  // Helper method to get time ago string
  String get timeAgo {
    try {
      final uploadDate = DateTime.parse(createdAt);
      final difference = DateTime.now().difference(uploadDate);
      if (difference.inDays > 0) return '${difference.inDays} days ago';
      if (difference.inHours > 0) return '${difference.inHours} hours ago';
      if (difference.inMinutes > 0) {
        return '${difference.inMinutes} minutes ago';
      }
      return 'Just now';
    } catch (e) {
      return 'Unknown';
    }
  }

  // Helper method to get display status
  String get statusText {
    if (!isTongue) {
      return 'Not a tongue image';
    } else if (prediction == true) {
      return 'Suspicious findings';
    } else if (prediction == false) {
      return 'No suspicious findings';
    } else {
      return 'Analysis pending';
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'image_url': imageUrl,
      'prediction': predictionText,
      'prediction_raw': {'is_tongue': isTongue, 'is_suspicious': prediction},
      'confidence': confidence,
      'upload_date': createdAt,
    };
  }
}
