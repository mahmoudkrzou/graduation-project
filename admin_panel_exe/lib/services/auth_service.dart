// services/auth_service.dart
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService with ChangeNotifier {
  String? _token;
  String? _userEmail;
  int? _userId;
  bool _isAuthenticated = false;
  bool _isLoading = true; // Add loading state
  String? _error;

  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading; // Add getter for loading state
  String? get token => _token;
  String? get userEmail => _userEmail;
  int? get userId => _userId;
  String? get error => _error;

  static const String baseUrl = 'http://127.0.0.1:8000'; // Update with your API URL

  AuthService() {
    _loadToken();
  }

  Future<void> _loadToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString('token');
      _userEmail = prefs.getString('userEmail');
      _userId = prefs.getInt('userId');
      _isAuthenticated = _token != null;
    } catch (e) {
      print("Error loading token: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/signin'),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {
          'username': email,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _token = data['access_token'];
        _isAuthenticated = true;
        
        // Store token and user info
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', _token!);
        await prefs.setString('userEmail', email);
        
        notifyListeners();
        return true;
      } else {
        _error = 'Login failed: ${response.statusCode}';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Login error: $e';
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    if (_token != null) {
      try {
        await http.post(
          Uri.parse('$baseUrl/auth/logout'),
          headers: {'Authorization': 'Bearer $_token'},
        );
      } catch (e) {
        print('Logout error: $e');
      }
    }
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('userEmail');
    
    _token = null;
    _userEmail = null;
    _userId = null;
    _isAuthenticated = false;
    notifyListeners();
  }
}