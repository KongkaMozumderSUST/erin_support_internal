import 'dart:convert';
import 'package:erin_support_internal/models/CustomerModel.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

class Save {
  static const String _key = 'customer_data';

  // Save customer data
  static Future<void> saveUser(ApiResponse customer) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, json.encode(customer.toMap()));
  }

  // Retrieve customer data
  static Future<ApiResponse?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_key);

    if (jsonString != null) {
      return ApiResponse.fromMap(json.decode(jsonString));
    }

    return null;
  }

  // Check token availability and expiry
  static Future<bool> hasUser() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_key);
    if (jsonString == null) return false;

    try {
      final Map<String, dynamic> data = json.decode(jsonString);
      final token = data['token'] as String?;
      if (token == null || token.isEmpty) return false;
      return !JwtDecoder.isExpired(token);
    } catch (e) {
      return false;
    }
  }

  // Logout
  static Future<void> clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
