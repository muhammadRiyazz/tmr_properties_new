import 'package:flutter/material.dart';
import '../core/network/exceptions.dart';
import '../models/attendance_model.dart';
import '../services/api_service.dart';

class AttendanceProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  AttendanceStatusModel? _status;
  AttendanceHistoryModel? _history;
  bool _isLoadingStatus = false;
  bool _isLoadingHistory = false;
  bool _isPunching = false;
  String? _errorMessage;
  String? _historyError;
  bool _isNetworkError = false;

  AttendanceStatusModel? get status => _status;
  AttendanceHistoryModel? get history => _history;
  bool get isLoading => _isLoadingStatus || _isLoadingHistory;
  bool get isLoadingStatus => _isLoadingStatus;
  bool get isLoadingHistory => _isLoadingHistory;
  bool get isPunching => _isPunching;
  String? get errorMessage => _errorMessage;
  String? get historyError => _historyError;
  bool get isNetworkError => _isNetworkError;

  bool get isPunchedIn => _status?.isPunchedIn ?? false;
  String get workingHours => _status?.todayWorkingHours ?? '00 : 00 hrs';

  Future<void> fetchStatus() async {
    _isLoadingStatus = true;
    _errorMessage = null;
    _isNetworkError = false;
    notifyListeners();

    try {
      final res = await _apiService.getAttendanceStatus();
      if (res.isSuccess && res.data != null) {
        _status = res.data;
      } else if (res.message.isNotEmpty) {
        _errorMessage = res.message;
      }
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _isNetworkError = e.isNetworkError;
    } catch (_) {
      _errorMessage = 'Failed to fetch attendance status.';
    } finally {
      _isLoadingStatus = false;
      notifyListeners();
    }
  }

  Future<({bool success, String message})> punchIn({
    double? latitude,
    double? longitude,
    String? location,
  }) async {
    _isPunching = true;
    _errorMessage = null;
    _isNetworkError = false;
    notifyListeners();

    try {
      final res = await _apiService.punchIn(
        latitude: latitude,
        longitude: longitude,
        location: location,
      );
      _isPunching = false;
      if (res.isSuccess) {
        await fetchStatus();
        return (
          success: true,
          message: res.message.isNotEmpty ? res.message : 'Punched in successfully.',
        );
      } else {
        _errorMessage = res.message.isNotEmpty ? res.message : 'Failed to punch in.';
        notifyListeners();
        return (success: false, message: _errorMessage!);
      }
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _isNetworkError = e.isNetworkError;
      _isPunching = false;
      notifyListeners();
      return (success: false, message: e.message);
    } catch (_) {
      _errorMessage = 'Failed to punch in. Please try again.';
      _isPunching = false;
      notifyListeners();
      return (success: false, message: _errorMessage!);
    }
  }

  Future<({bool success, String message})> punchOut({
    double? latitude,
    double? longitude,
    String? location,
  }) async {
    _isPunching = true;
    _errorMessage = null;
    _isNetworkError = false;
    notifyListeners();

    try {
      final res = await _apiService.punchOut(
        latitude: latitude,
        longitude: longitude,
        location: location,
      );
      _isPunching = false;
      if (res.isSuccess) {
        await fetchStatus();
        return (
          success: true,
          message: res.message.isNotEmpty ? res.message : 'Punched out successfully.',
        );
      } else {
        _errorMessage = res.message.isNotEmpty ? res.message : 'Failed to punch out.';
        notifyListeners();
        return (success: false, message: _errorMessage!);
      }
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _isNetworkError = e.isNetworkError;
      _isPunching = false;
      notifyListeners();
      return (success: false, message: e.message);
    } catch (_) {
      _errorMessage = 'Failed to punch out. Please try again.';
      _isPunching = false;
      notifyListeners();
      return (success: false, message: _errorMessage!);
    }
  }

  Future<void> fetchHistory({int? month, int? year, dynamic counselorId}) async {
    final now = DateTime.now();
    final targetMonth = month ?? now.month;
    final targetYear = year ?? now.year;

    _isLoadingHistory = true;
    _historyError = null;
    _isNetworkError = false;
    notifyListeners();

    try {
      final res = await _apiService.getAttendanceHistory(
        month: targetMonth,
        year: targetYear,
        counselorId: counselorId,
      );
      if (res.isSuccess && res.data != null) {
        _history = res.data;
      } else {
        _historyError = res.message.isNotEmpty ? res.message : 'Failed to load attendance logs.';
      }
    } on ApiException catch (e) {
      _historyError = e.message;
      _isNetworkError = e.isNetworkError;
    } catch (_) {
      _historyError = 'Failed to fetch attendance history.';
    } finally {
      _isLoadingHistory = false;
      notifyListeners();
    }
  }
}
