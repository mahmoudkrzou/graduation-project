import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:oralguard/models/history.dart';
import 'package:oralguard/models/prediction_image.dart';

import 'package:oralguard/services/auth_service.dart';
// make sure this exists

class ApiService {
  static const String baseUrl =
      'http://localhost:8000'; // Replace with your FastAPI URL

  // Authentication endpoints
  static Future<Map<String, dynamic>> signIn(
    String email,
    String password,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/signin'),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {'username': email.trim(), 'password': password},
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': responseData,
          'message': 'Sign in successful',
        };
      } else {
        final backendMessage = responseData['detail'] ?? '';

        String errorMessage;
        if (backendMessage == 'User not found' ||
            backendMessage == 'Email not verified') {
          errorMessage = 'Email not registered'; // <-- unified frontend message
        } else {
          errorMessage = 'Wrong Email or Password';
        }

        return {'success': false, 'message': errorMessage};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> signUp({
    required String firstName, // Add this
    required String lastName,  // Add this
    required String email,
    required String phone,
    required String password,
    required String passwordConfirm,
    required int age,
    required String gender,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/signup'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'first_name': firstName, // Add this
          'last_name': lastName,   // Add this
          'email': email,
          'phone': phone,
          'password': password,
          'password_confirm': passwordConfirm,
          'age': age,
          'gender': gender,
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return {
          'success': true,
          'data': json.decode(response.body),
          'message': 'Account created successfully',
        };
      } else {
        final errorData = json.decode(response.body);
        String serverMessage = 'Sign up failed';

        if (errorData['message'] != null) {
          serverMessage = errorData['message'];
        } else if (errorData['detail'] is String) {
          serverMessage = errorData['detail'];
        } else if (errorData['detail'] is List &&
            errorData['detail'].isNotEmpty) {
          serverMessage = errorData['detail'][0]['msg'] ?? 'Sign up failed';
        }

        return {'success': false, 'message': serverMessage};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  // Forgot password
  static Future<Map<String, dynamic>> forgotPassword(String email) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/user/forgot-password'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email}),
      );

      final data = json.decode(response.body);

      // Always treat 200 as success
      if (response.statusCode == 200) {
        return {
          'success': true, // explicitly set
          'message':
              data['message'] ??
              'Password reset instructions sent to your email',
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Password reset failed',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  // Reset password
  static Future<Map<String, dynamic>> resetPassword(
    String otp,
    String newPassword,
    String confirmPassword,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/user/reset-password'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'otp': otp,
          'new_password': newPassword,
          'confirm_password': confirmPassword,
        }),
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': data['message'] ?? 'Password reset successful',
        };
      } else if (response.statusCode == 422 && data['detail'] != null) {
        // Handle Pydantic validation errors
        final errors = data['detail'] as List;
        final firstError = errors.isNotEmpty ? errors[0]['msg'] : null;
        return {
          'success': false,
          'message': firstError ?? 'Validation error occurred',
        };
      } else if (response.statusCode == 404 && data['detail'] != null) {
        // Handle invalid OTP or other not found errors
        return {'success': false, 'message': data['detail']};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Password reset failed',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  // Verify OTP for registeration
  static Future<Map<String, dynamic>> verifyOTP(
    String email,
    String otpCode,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/verify-otp'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email, 'otp': otpCode}), // <-- fixed key
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': json.decode(response.body),
          'message': 'Email verified successfully',
        };
      } else {
        final errorData = json.decode(response.body);
        return {
          'success': false,
          'message': errorData['message'] ?? 'OTP verification failed',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  // Resend OTP for registeration
  static Future<Map<String, dynamic>> resendOTP(String email) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/user/resend-otp'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email}),
      );

      if (response.statusCode == 200) {
        return {'success': true, 'message': 'OTP sent successfully'};
      } else {
        final errorData = json.decode(response.body);
        return {
          'success': false,
          'message': errorData['message'] ?? 'Failed to resend OTP',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> uploadImage(
    File image,
    String token,
  ) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/user/upload_predict/'),
      );

      request.headers['Authorization'] = 'Bearer $token';
      request.files.add(await http.MultipartFile.fromPath('file', image.path));

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print('Status: ${response.statusCode}');
      print("Response body: '${response.body}'");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);

        print('Parsed data: $data'); // DEBUG
        print('Prediction: ${data['prediction']}'); // DEBUG

        // Create a user-friendly message based on the prediction
        String message = 'Image uploaded successfully!';

        if (data['prediction'] != null) {
          bool isTongue = data['prediction']['tongue'] ?? false;
          bool? isSuspicious = data['prediction']['suspicious'];

          print('isTongue: $isTongue, isSuspicious: $isSuspicious'); // DEBUG

          if (!isTongue) {
            message =
                'This doesn\'t appear to be a tongue image. Please upload a clear photo of your tongue';
          } else if (isSuspicious == true) {
            message =
                'Suspicious findings detected. Please consult a healthcare professional';
          } else if (isSuspicious == false) {
            message =
                'No suspicious findings detected. Continue regular checkups';
          } else {
            message = 'Image uploaded. Analysis is being processed';
          }
        }

        print('Final message: $message'); // DEBUG

        return {'success': true, 'message': message, 'data': data};
      } else {
        return {
          'success': false,
          'message': 'Upload failed: ${response.statusCode}',
        };
      }
    } catch (e) {
      print('Upload error: $e');
      return {'success': false, 'message': 'Upload failed: ${e.toString()}'};
    }
  }

  // Get user images
  static Future<Map<String, dynamic>> getUserImages(String token) async {
    print('============================================');
    print('getUserImages called!');
    print('Stack trace:');
    print(StackTrace.current);
    print('============================================');
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/user/user-images'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200 && response.body.isNotEmpty) {
        final decoded = json.decode(response.body);

        // Extract images list
        final List<dynamic> imagesJson = decoded['images'] ?? [];

        // Parse each image using the fromJson factory method
        final images = imagesJson.map((img) {
          return PredictionImage.fromJson(img);
        }).toList();

        print('Parsed ${images.length} images');
        for (var image in images) {
          print(
            'Image ID: ${image.id}, URL: ${image.imageUrl}, Prediction: ${image.predictionText}',
          );
        }

        return {'success': true, 'data': images};
      } else {
        print('Error response: ${response.body}');
        String message =
            'Failed to fetch images. Status: ${response.statusCode}';
        if (response.body.isNotEmpty) {
          try {
            final errorData = json.decode(response.body);
            message = errorData['message'] ?? message;
          } catch (_) {}
        }
        return {'success': false, 'message': message};
      }
    } catch (e, stackTrace) {
      print('Exception in getUserImages: $e');
      print('Stack trace: $stackTrace');
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  // Logout function
  /// Notify backend to revoke the token
  static Future<void> logout(String token) async {
    final uri = Uri.parse('$baseUrl/auth/logout');
    final response = await http.post(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Logout failed with status ${response.statusCode}');
    }
  }

  // Add this method to your existing ApiService class
  static Future<Map<String, dynamic>> getUserHistory(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/user/history/'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      print('History response status: ${response.statusCode}');
      print('History response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final userHistory = UserHistory.fromJson(data);

        print('Parsed ${userHistory.history.length} history entries');
        return {'success': true, 'data': userHistory};
      } else {
        print('Error response: ${response.body}');
        final errorData = json.decode(response.body);
        return {
          'success': false,
          'message':
              errorData['detail'] ??
              'Failed to fetch history. Status: ${response.statusCode}',
        };
      }
    } catch (e) {
      print('Exception in getUserHistory: $e');
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> getMyNotifications() async {
    try {
      final token = await AuthService.getToken(); // retrieves saved token
      final response = await http.get(
        Uri.parse('$baseUrl/user/my-notifications'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'data': data};
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['msg'] ?? 'Failed to fetch notifications',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  // ✅ Mark Notification as Read
  static Future<Map<String, dynamic>> markNotificationAsRead(int id) async {
    try {
      final token = await AuthService.getToken();
      final response = await http.post(
        Uri.parse('$baseUrl/user/notifications/$id/read'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': jsonDecode(response.body)};
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['detail'] ?? 'Failed to mark as read',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  static Future<int> getUnreadCount() async {
    try {
      final token = await AuthService.getToken();
      final response = await http.get(
        Uri.parse('$baseUrl/user/notifications/unread-count'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['unread_count'] ?? 0;
      } else {
        return 0;
      }
    } catch (_) {
      return 0;
    }
  }

  static Future<String> getHealthTip() async {
    final url = Uri.parse('$baseUrl/user/health-tip');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['tip'] ?? 'No tip available';
    } else {
      throw Exception('Failed to load health tip');
    }
  }

  static Future<Map<String, dynamic>> deleteAccount(String token) async {
    final url = Uri.parse('$baseUrl/user/delete-account');
    final response = await http.delete(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      // Return success message from backend
      return jsonDecode(response.body);
    } else {
      // Return error message
      return {"success": false, "message": "Failed to delete account"};
    }
  }

  static Future<Map<String, dynamic>> getUser(String token) async {
    final url = Uri.parse('$baseUrl/user/me'); // adjust endpoint if needed
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to fetch user');
    }
  }

  Future<String?> changePassword({
    required String otp,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final url = Uri.parse('$baseUrl/user/change-password');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "otp": otp,
        "new_password": newPassword,
        "confirm_new_password": confirmPassword,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["message"];
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error["detail"] ?? "Failed to change password");
    }
  }
}
