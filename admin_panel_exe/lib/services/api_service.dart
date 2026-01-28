// services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class ApiService {
  final String baseUrl = 'http://127.0.0.1:8000'; // Changed to port 8000
  
  // ✅ 1. Add a private variable to store the fetched users
  List<dynamic>? _users;

  // ✅ 2. Add the public 'getUsers' method (getter)
  List<dynamic>? getUsers() => _users;

  Future<Map<String, String>> _getHeaders(String? token) async {
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // Admin: Get all images
  Future<List<dynamic>> getAllImages(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/admin/images/'),
        headers: await _getHeaders(token),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('API Response: ${json.encode(data)}'); // Debug output
        return data;
      } else {
        throw Exception('Failed to load images: ${response.statusCode}');
      }
    } catch (e) {
      print('Error in getAllImages: $e');
      throw Exception('Failed to load images: $e');
    }
  }

  // Admin: Get images by email
  Future<List<dynamic>> getImagesByEmail(String token, String email) async {
    final response = await http.get(
      Uri.parse('$baseUrl/admin/images/by_email/$email'),
      headers: await _getHeaders(token),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load images: ${response.statusCode}');
    }
  }

  // Admin: Get all users
  Future<List<dynamic>> getAllUsers(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/admin/users/'),
      headers: await _getHeaders(token),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      // ✅ 3. Update the stored users list after a successful fetch
      _users = data;
      return data;
    } else {
      throw Exception('Failed to load users: ${response.statusCode}');
    }
  }

  // Admin: Delete image
  Future<bool> deleteImage(String token, int imageId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/admin/images/$imageId'),
      headers: await _getHeaders(token),
    );

    return response.statusCode == 200;
  }

  Future<bool> deleteTip(String token, int tipId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/admin/health-tip/$tipId'),
      headers: await _getHeaders(token),
    );

    return response.statusCode == 200;
  }

  Future<bool> deleteNotification(String token, int NotificationId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/admin/delete-notification/$NotificationId'),
      headers: await _getHeaders(token),
    );

    return response.statusCode == 200;
  }

  // Admin: Create notification
  Future<dynamic> createNotification(String token, int userId, String message) async {
    final response = await http.post(
      Uri.parse('$baseUrl/admin/notifications/'),
      headers: await _getHeaders(token),
      body: json.encode({
        'user_id': userId,
        'message': message,
      }),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to create notification: ${response.statusCode}');
    }
  }

  // Admin: Get user notifications
  Future<List<dynamic>> getUserNotifications(String token, int userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/admin/notifications/$userId'),
        headers: await _getHeaders(token),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load notifications: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load notifications: $e');
    }
  }

  Future<List<dynamic>> getUserTips(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/admin/health-tips'),
        headers: await _getHeaders(token),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body)["tips"];
      } else {
        throw Exception('Failed to load tips: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load tips: $e');
    }
  }

  // Admin: Broadcast notification
  Future<dynamic> broadcastNotification(String token, String message) async {
    final response = await http.post(
      Uri.parse('$baseUrl/admin/notifications/broadcast'),
      headers: await _getHeaders(token),
      body: json.encode({
        'message': message,
      }),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to broadcast notification: ${response.statusCode}');
    }
  }

  Future<dynamic> broadcastTip(String token, String message) async {
    final response = await http.post(
      Uri.parse('$baseUrl/admin/health-tip'),
      headers: await _getHeaders(token),
      body: json.encode({
        'content': message,
      }),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to broadcast notification: ${response.statusCode}');
    }
  }

  Future<bool> deleteUser(String token, dynamic userId) async {
  // NOTE: This uses port 9000, as seen in your DeleteUser screen code.
  // Ensure this matches the baseUrl setup in your ApiService.
  final response = await http.delete(
    Uri.parse('http://127.0.0.1:8000/admin/users/$userId'),
    headers: await _getHeaders(token), // Reusing your existing headers getter
  );

  return response.statusCode == 200;
}


Future<dynamic> promoteUserToAdmin(String token, String email) async {
  // NOTE: Assuming this endpoint uses your standard baseUrl (e.g., port 8000), 
  // but if your backend uses port 9000 for this specifically, adjust the URI.
  final response = await http.patch(
    Uri.parse('$baseUrl/admin/users/$email/promote'), // Uses email in the URL path
    headers: await _getHeaders(token),
    body: json.encode({"new_role": "admin"}), // Payload must contain the required new_role
  );

  if (response.statusCode == 200) {
    return json.decode(response.body); // Returns the updated UserDetail
  } else {
    // Attempt to decode error response body for more detail
    String errorDetail = "Failed to promote user.";
    try {
        final errorJson = json.decode(response.body);
        errorDetail = errorJson['detail'] ?? errorDetail;
    } catch (e) {
        // If JSON decode fails, use status code
        errorDetail = "Failed to promote user. Status: ${response.statusCode}";
    }
    throw Exception(errorDetail);
  }
}


Future<dynamic> demoteAdminToUser(String token, String email) async {
  // NOTE: Assuming this endpoint uses your standard baseUrl (e.g., port 8000).
  // If your demotion endpoint uses a different port (like 9000), adjust the URI.
  final response = await http.patch(
    Uri.parse('$baseUrl/admin/users/$email/demote'), // Uses email in the URL path
    headers: await _getHeaders(token),
    body: json.encode({"new_role": "user"}), // Payload sets the role to "user"
  );

  if (response.statusCode == 200) {
    return json.decode(response.body); // Returns the updated UserDetail
  } else {
    // Handle error response body for more detail
    String errorDetail = "Failed to demote admin.";
    try {
        final errorJson = json.decode(response.body);
        errorDetail = errorJson['detail'] ?? errorDetail;
    } catch (e) {
        // If JSON decode fails, use status code
        errorDetail = "Failed to demote admin. Status: ${response.statusCode}";
    }
    throw Exception(errorDetail);
  }
}
}

