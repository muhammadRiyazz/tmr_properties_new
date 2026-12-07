import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/user_model.dart';

class StorageService {
  static const String _keyToken = 'auth_token';
  static const String _keyUser = 'auth_user';
  static const String _keyRole = 'user_role';
  static const String _keySavedEmail = 'saved_email';
  static const String _keyFcmToken = 'fcm_token';

  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // Token
  static Future<bool> saveToken(String token) async {
    return await _prefs?.setString(_keyToken, token) ?? false;
  }

  static String? getToken() {
    return _prefs?.getString(_keyToken);
  }

  // User
  static Future<bool> saveUser(UserModel user) async {
    await _prefs?.setString(_keyRole, user.role);
    return await _prefs?.setString(_keyUser, jsonEncode(user.toJson())) ?? false;
  }

  static UserModel? getUser() {
    final str = _prefs?.getString(_keyUser);
    if (str == null || str.isEmpty) return null;
    try {
      final map = jsonDecode(str) as Map<String, dynamic>;
      return UserModel.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  static String? getRole() {
    return _prefs?.getString(_keyRole);
  }

  // Remember Email
  static Future<bool> saveEmail(String email) async {
    return await _prefs?.setString(_keySavedEmail, email) ?? false;
  }

  static String? getSavedEmail() {
    return _prefs?.getString(_keySavedEmail);
  }

  // FCM Token
  static Future<bool> saveFcmToken(String token) async {
    return await _prefs?.setString(_keyFcmToken, token) ?? false;
  }

  static String? getFcmToken() {
    return _prefs?.getString(_keyFcmToken);
  }

  static Future<bool> clearFcmToken() async {
    return await _prefs?.remove(_keyFcmToken) ?? false;
  }

  // Clear Session
  static Future<bool> clearSession() async {
    await _prefs?.remove(_keyToken);
    await _prefs?.remove(_keyUser);
    await _prefs?.remove(_keyRole);
    return true;
  }
}
