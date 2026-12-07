import 'package:flutter/material.dart';
import '../core/network/api_client.dart';
import '../core/network/exceptions.dart';
import '../core/services/notification_service.dart';
import '../core/services/storage_service.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  UserModel? _user;
  bool _isLoading = false;
  bool _isRefreshingProfile = false;
  String? _errorMessage;
  bool _isNetworkError = false;
  bool _sessionExpired = false;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isRefreshingProfile => _isRefreshingProfile;
  String? get errorMessage => _errorMessage;
  bool get isNetworkError => _isNetworkError;
  bool get sessionExpired => _sessionExpired;
  bool get isAuthenticated => _user != null && (StorageService.getToken()?.isNotEmpty ?? false);
  bool get isManager => _user?.isManager ?? false;
  bool get isCounselor => _user?.isCounselor ?? false;

  AuthProvider() {
    _loadUserFromStorage();
    ApiClient.onUnauthorized = _handleUnauthorized;
  }

  void _loadUserFromStorage() {
    _user = StorageService.getUser();
    notifyListeners();
  }

  void _handleUnauthorized() {
    if (_user == null) return;
    _sessionExpired = true;
    _errorMessage = 'Your session has expired. Please sign in again.';
    StorageService.clearSession();
    _user = null;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    _isNetworkError = false;
    _sessionExpired = false;
    notifyListeners();

    try {
      final res = await _apiService.login(email: email.trim(), password: password);
      if (res.isSuccess && res.data != null) {
        _user = res.data;
        if (_user?.token != null) {
          await StorageService.saveToken(_user!.token!);
        }
        await StorageService.saveUser(_user!);
        await StorageService.saveEmail(email.trim());
        NotificationService.instance.syncFcmTokenWithBackend();
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = res.message.isNotEmpty ? res.message : 'Login failed. Please verify your credentials.';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _isNetworkError = e.isNetworkError;
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'An unexpected error occurred. Please try again.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<({bool success, String? message})> fetchProfile() async {
    _isRefreshingProfile = true;
    _errorMessage = null;
    _isNetworkError = false;
    notifyListeners();

    try {
      final res = await _apiService.getProfile();
      if (res.isSuccess && res.data != null) {
        final fetched = res.data!;
        // Preserve token & managerInfo from login response if profile endpoint omits them
        _user = UserModel(
          userId: fetched.userId,
          staffId: fetched.staffId,
          userName: fetched.userName,
          firstName: fetched.firstName,
          lastName: fetched.lastName,
          email: fetched.email,
          phone: fetched.phone,
          empId: fetched.empId,
          role: fetched.role,
          userUnder: fetched.userUnder,
          joiningDate: fetched.joiningDate,
          isPresent: fetched.isPresent,
          isManagerFlag: fetched.isManagerFlag ?? _user?.isManagerFlag,
          isCounselorFlag: fetched.isCounselorFlag ?? _user?.isCounselorFlag,
          assignedManagerId: fetched.assignedManagerId ?? _user?.assignedManagerId,
          assignedManagerName: fetched.assignedManagerName ?? _user?.assignedManagerName,
          managerInfo: fetched.managerInfo ?? _user?.managerInfo,
          attendanceStatus: fetched.attendanceStatus ?? _user?.attendanceStatus,
          token: fetched.token ?? _user?.token ?? StorageService.getToken(),
        );
        await StorageService.saveUser(_user!);
        _isRefreshingProfile = false;
        notifyListeners();
        return (success: true, message: null);
      } else {
        _errorMessage = res.message.isNotEmpty ? res.message : 'Could not refresh profile.';
        _isRefreshingProfile = false;
        notifyListeners();
        return (success: false, message: _errorMessage);
      }
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _isNetworkError = e.isNetworkError;
      _isRefreshingProfile = false;
      notifyListeners();
      return (success: false, message: e.message);
    } catch (_) {
      _errorMessage = 'Unable to refresh profile right now.';
      _isRefreshingProfile = false;
      notifyListeners();
      return (success: false, message: _errorMessage);
    }
  }

  Future<({bool success, String message})> changePassword(
    String oldPassword,
    String newPassword, [
    String? confirmPassword,
  ]) async {
    _isLoading = true;
    _errorMessage = null;
    _isNetworkError = false;
    notifyListeners();

    try {
      final res = await _apiService.changePassword(
        oldPassword: oldPassword,
        newPassword: newPassword,
        confirmPassword: confirmPassword ?? newPassword,
      );
      _isLoading = false;
      if (res.isSuccess) {
        notifyListeners();
        return (
          success: true,
          message: res.message.isNotEmpty ? res.message : 'Password updated successfully.',
        );
      } else {
        _errorMessage = res.message.isNotEmpty ? res.message : 'Failed to update password.';
        notifyListeners();
        return (success: false, message: _errorMessage!);
      }
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _isNetworkError = e.isNetworkError;
      _isLoading = false;
      notifyListeners();
      return (success: false, message: e.message);
    } catch (e) {
      _errorMessage = 'Failed to change password. Please try again.';
      _isLoading = false;
      notifyListeners();
      return (success: false, message: _errorMessage!);
    }
  }

  Future<void> logout() async {
    await NotificationService.instance.unregisterFcmToken();
    await StorageService.clearSession();
    _user = null;
    _errorMessage = null;
    _isNetworkError = false;
    _sessionExpired = false;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    _isNetworkError = false;
    _sessionExpired = false;
    notifyListeners();
  }
}
