// Create this file: lib/models/history.dart

class HistoryEntry {
  final String date;
  final String result;
  final String imageUrl;

  HistoryEntry({
    required this.date,
    required this.result,
    required this.imageUrl,
  });

  factory HistoryEntry.fromJson(Map<String, dynamic> json) {
    return HistoryEntry(
      date: json['date']?.toString() ?? '',
      result: json['result']?.toString() ?? '',
      imageUrl: json['image_url']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'result': result,
      'image_url': imageUrl,
    };
  }

  // Helper method to check if result indicates cancer
  bool get isCancerDetected {
    return result.toLowerCase().contains('irregularity detected') ||
           result.toLowerCase().contains('advised recheck');
  }

  // Helper method to get formatted date
  String get formattedDate {
    try {
      final dateTime = DateTime.parse(date);
      final now = DateTime.now();
      final difference = now.difference(dateTime);

      if (difference.inDays == 0) {
        return 'Today';
      } else if (difference.inDays == 1) {
        return 'Yesterday';
      } else if (difference.inDays < 7) {
        return '${difference.inDays} days ago';
      } else {
        return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
      }
    } catch (e) {
      return date;
    }
  }
}

class PatientInfo {
  final int id;
  final String email;
  final int age;
  final String gender;

  PatientInfo({
    required this.id,
    required this.email,
    required this.age,
    required this.gender,
  });

  factory PatientInfo.fromJson(Map<String, dynamic> json) {
    return PatientInfo(
      id: json['id'] ?? 0,
      email: json['email']?.toString() ?? '',
      age: json['age'] ?? 0,
      gender: json['gender']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'age': age,
      'gender': gender,
    };
  }
}

class UserHistory {
  final PatientInfo patient;
  final List<HistoryEntry> history;

  UserHistory({
    required this.patient,
    required this.history,
  });

  factory UserHistory.fromJson(Map<String, dynamic> json) {
    return UserHistory(
      patient: PatientInfo.fromJson(json['patient'] ?? {}),
      history: (json['history'] as List<dynamic>? ?? [])
          .map((entry) => HistoryEntry.fromJson(entry))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'patient': patient.toJson(),
      'history': history.map((entry) => entry.toJson()).toList(),
    };
  }
}