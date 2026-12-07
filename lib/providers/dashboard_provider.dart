import 'package:flutter/material.dart';
import '../core/network/exceptions.dart';
import '../models/dashboard_model.dart';
import '../services/api_service.dart';

class DashboardProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  DashboardDataModel? _dashboard;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isNetworkError = false;

  DashboardDataModel? get dashboard => _dashboard;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isNetworkError => _isNetworkError;

  Future<void> fetchDashboard() async {
    _isLoading = true;
    _errorMessage = null;
    _isNetworkError = false;
    notifyListeners();

    try {
      final res = await _apiService.getDashboard();
      if (res.isSuccess && res.data != null) {
        _dashboard = res.data;
      } else {
        _errorMessage = res.message.isNotEmpty ? res.message : 'Failed to load dashboard data.';
      }
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _isNetworkError = e.isNetworkError;
    } catch (_) {
      _errorMessage = 'Failed to load dashboard data. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
