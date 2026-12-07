import 'package:flutter/material.dart';
import '../core/network/exceptions.dart';
import '../models/counselor_model.dart';
import '../services/api_service.dart';

class CounselorsProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<CounselorModel> _counselors = [];
  List<CounselorModel> _presentCounselors = [];
  List<CounselorModel> _unassignedCounselors = [];
  bool _isLoading = false;
  bool _isLoadingPresent = false;
  bool _isLoadingUnassigned = false;
  String? _errorMessage;
  String? _presentError;
  bool _isNetworkError = false;

  List<CounselorModel> get counselors => _counselors;
  List<CounselorModel> get presentCounselors => _presentCounselors;
  List<CounselorModel> get unassignedCounselors => _unassignedCounselors;
  bool get isLoading => _isLoading;
  bool get isLoadingPresent => _isLoadingPresent;
  bool get isLoadingUnassigned => _isLoadingUnassigned;
  String? get errorMessage => _errorMessage;
  String? get presentError => _presentError;
  bool get isNetworkError => _isNetworkError;

  Future<void> fetchCounselors() async {
    _isLoading = true;
    _errorMessage = null;
    _isNetworkError = false;
    notifyListeners();

    try {
      final res = await _apiService.getCounselors();
      if (res.isSuccess && res.data != null) {
        _counselors = res.data!;
      } else {
        _errorMessage = res.message.isNotEmpty ? res.message : 'Failed to load counselor team.';
      }
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _isNetworkError = e.isNetworkError;
    } catch (_) {
      _errorMessage = 'Failed to load team counselors. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchPresentCounselors() async {
    _isLoadingPresent = true;
    _presentError = null;
    notifyListeners();

    try {
      final res = await _apiService.getPresentCounselors();
      if (res.isSuccess && res.data != null) {
        _presentCounselors = res.data!;
      } else {
        _presentError = res.message;
      }
    } on ApiException catch (e) {
      _presentError = e.message;
    } catch (_) {
      _presentError = 'Unable to load present counselors.';
    } finally {
      _isLoadingPresent = false;
      notifyListeners();
    }
  }

  Future<void> fetchUnassignedCounselors() async {
    _isLoadingUnassigned = true;
    notifyListeners();

    try {
      final res = await _apiService.getUnassignedCounselors();
      if (res.isSuccess && res.data != null) {
        _unassignedCounselors = res.data!;
      }
    } catch (_) {} finally {
      _isLoadingUnassigned = false;
      notifyListeners();
    }
  }

  Future<({bool success, String message})> assignExistingCounselors(List<int> counselorIds) async {
    try {
      final res = await _apiService.assignExistingCounselors(counselorIds);
      if (res.isSuccess) {
        await fetchCounselors();
        return (success: true, message: res.message.isNotEmpty ? res.message : 'Counselors assigned successfully');
      } else {
        return (success: false, message: res.message);
      }
    } on ApiException catch (e) {
      return (success: false, message: e.message);
    } catch (e) {
      return (success: false, message: 'Failed to assign counselors');
    }
  }

  Future<({bool success, String message})> createCounselor({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
    String? gender,
    String? empId,
    String? joiningDate,
  }) async {
    try {
      final res = await _apiService.createCounselor(
        firstName: firstName,
        lastName: lastName,
        email: email,
        phone: phone,
        password: password,
        gender: gender,
        empId: empId,
        joiningDate: joiningDate,
      );
      if (res.isSuccess) {
        await fetchCounselors();
        return (success: true, message: res.message.isNotEmpty ? res.message : 'Counselor created successfully');
      } else {
        return (success: false, message: res.message.isNotEmpty ? res.message : 'Failed to create counselor');
      }
    } on ApiException catch (e) {
      return (success: false, message: e.message);
    } catch (e) {
      return (success: false, message: 'Failed to create counselor. Please try again.');
    }
  }
}
