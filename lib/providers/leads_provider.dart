import 'package:flutter/material.dart';
import '../core/network/exceptions.dart';
import '../models/lead_model.dart';
import '../models/master_data_model.dart';
import '../services/api_service.dart';

class LeadsProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  static const Object _notSet = Object();

  // All Leads list state
  List<LeadItem> _leads = [];
  bool _isLoadingLeads = false;
  bool _isLoadingMore = false;
  String? _leadsError;
  String? _loadMoreError;
  bool _isLeadsNetworkError = false;
  int _currentPage = 1;
  int _totalPages = 1;
  int _totalRecords = 0;
  dynamic _selectedStatusId;
  String _searchQuery = '';

  // Pending Leads list state
  List<PendingLeadItem> _pendingLeads = [];
  bool _isLoadingPending = false;
  String? _pendingError;
  bool _isPendingNetworkError = false;
  int _overdueCount = 0;
  int _totalPending = 0;
  int _overdueOnly = 0;

  // Lead Details state
  LeadDetailModel? _currentLeadDetail;
  bool _isLoadingDetail = false;
  String? _detailError;
  bool _isDetailNetworkError = false;

  // Master Data state
  MasterDataModel? _masterData;
  bool _isLoadingMasterData = false;
  String? _masterDataError;

  // Getters
  List<LeadItem> get leads => _leads;
  bool get isLoadingLeads => _isLoadingLeads;
  bool get isLoadingMore => _isLoadingMore;
  String? get leadsError => _leadsError;
  String? get loadMoreError => _loadMoreError;
  bool get isLeadsNetworkError => _isLeadsNetworkError;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  int get totalRecords => _totalRecords;
  bool get hasMore => _currentPage < _totalPages;
  dynamic get selectedStatusId => _selectedStatusId;
  String get searchQuery => _searchQuery;

  List<PendingLeadItem> get pendingLeads => _pendingLeads;
  bool get isLoadingPending => _isLoadingPending;
  String? get pendingError => _pendingError;
  bool get isPendingNetworkError => _isPendingNetworkError;
  int get overdueCount => _overdueCount;
  int get totalPending => _totalPending;
  int get overdueOnly => _overdueOnly;

  LeadDetailModel? get currentLeadDetail => _currentLeadDetail;
  bool get isLoadingDetail => _isLoadingDetail;
  String? get detailError => _detailError;
  bool get isDetailNetworkError => _isDetailNetworkError;

  MasterDataModel? get masterData => _masterData;
  bool get isLoadingMasterData => _isLoadingMasterData;
  String? get masterDataError => _masterDataError;

  // Fetch Master Data
  Future<void> fetchMasterData({bool forceRefresh = false}) async {
    if (_masterData != null && !forceRefresh) return;
    _isLoadingMasterData = true;
    _masterDataError = null;
    notifyListeners();

    try {
      final res = await _apiService.getMasterData();
      if (res.isSuccess && res.data != null) {
        _masterData = res.data;
      } else {
        _masterDataError = res.message;
      }
    } on ApiException catch (e) {
      _masterDataError = e.message;
    } catch (_) {
      _masterDataError = 'Failed to fetch master data.';
    } finally {
      _isLoadingMasterData = false;
      notifyListeners();
    }
  }

  // Fetch All Leads (Page 1 / Refresh)
  Future<void> fetchLeads({
    Object? statusId = _notSet,
    String? search,
    int page = 1,
    bool isRefresh = false,
    bool clearStatus = false,
  }) async {
    if (isRefresh) {
      _currentPage = 1;
    } else {
      _currentPage = page;
    }

    if (clearStatus) {
      _selectedStatusId = null;
    } else if (!identical(statusId, _notSet)) {
      _selectedStatusId = statusId;
    }

    if (search != null) {
      _searchQuery = search;
    }

    _isLoadingLeads = true;
    _leadsError = null;
    _loadMoreError = null;
    _isLeadsNetworkError = false;
    notifyListeners();

    try {
      final res = await _apiService.getLeads(
        statusId: _selectedStatusId,
        search: _searchQuery,
        page: _currentPage,
        limit: 20,
      );

      if (res.isSuccess && res.data != null) {
        final newLeads = res.data!['leads'] as List<LeadItem>? ?? [];
        if (_currentPage == 1) {
          _leads = newLeads;
        } else {
          _leads.addAll(newLeads);
        }
        _totalPages = _parseInt(res.data!['total_pages'], defaultVal: 1);
        _totalRecords = _parseInt(res.data!['total_records'], defaultVal: _leads.length);
      } else {
        _leadsError = res.message.isNotEmpty ? res.message : 'Failed to load leads.';
      }
    } on ApiException catch (e) {
      _leadsError = e.message;
      _isLeadsNetworkError = e.isNetworkError;
    } catch (_) {
      _leadsError = 'Failed to load leads. Please try again.';
    } finally {
      _isLoadingLeads = false;
      notifyListeners();
    }
  }

  // Load More Leads (Pagination: Page 2, 3, ...)
  Future<void> loadMoreLeads() async {
    if (_isLoadingLeads || _isLoadingMore || !hasMore) return;

    _isLoadingMore = true;
    _loadMoreError = null;
    notifyListeners();

    try {
      final nextPage = _currentPage + 1;
      final res = await _apiService.getLeads(
        statusId: _selectedStatusId,
        search: _searchQuery,
        page: nextPage,
        limit: 20,
      );

      if (res.isSuccess && res.data != null) {
        final newLeads = res.data!['leads'] as List<LeadItem>? ?? [];
        _leads.addAll(newLeads);
        _currentPage = nextPage;
        _totalPages = _parseInt(res.data!['total_pages'], defaultVal: 1);
        _totalRecords = _parseInt(res.data!['total_records'], defaultVal: _leads.length);
      } else {
        _loadMoreError = res.message.isNotEmpty ? res.message : 'Could not load more leads.';
      }
    } on ApiException catch (e) {
      _loadMoreError = e.message;
    } catch (_) {
      _loadMoreError = 'Could not load more leads. Tap to retry.';
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  // Fetch Pending Leads
  Future<void> fetchPendingLeads({
    int? overdueOnly,
    dynamic counselorId,
    String? search,
  }) async {
    if (overdueOnly != null) {
      _overdueOnly = overdueOnly;
    }

    _isLoadingPending = true;
    _pendingError = null;
    _isPendingNetworkError = false;
    notifyListeners();

    try {
      final res = await _apiService.getPendingLeads(
        overdueOnly: _overdueOnly,
        counselorId: counselorId,
        search: search,
      );

      if (res.isSuccess && res.data != null) {
        _pendingLeads = res.data!['leads'] as List<PendingLeadItem>? ?? [];
        _totalPending = res.data!['total_pending'] ?? _pendingLeads.length;
        _overdueCount = res.data!['overdue_count'] ?? 0;
      } else {
        _pendingError = res.message.isNotEmpty ? res.message : 'Failed to load pending leads.';
      }
    } on ApiException catch (e) {
      _pendingError = e.message;
      _isPendingNetworkError = e.isNetworkError;
    } catch (_) {
      _pendingError = 'Failed to load pending leads. Please try again.';
    } finally {
      _isLoadingPending = false;
      notifyListeners();
    }
  }

  // Fetch Lead Detail
  Future<void> fetchLeadDetail(int leadId) async {
    _isLoadingDetail = true;
    _detailError = null;
    _isDetailNetworkError = false;
    notifyListeners();

    try {
      final res = await _apiService.getLeadDetail(leadId);
      if (res.isSuccess && res.data != null) {
        _currentLeadDetail = res.data;
      } else {
        _detailError = res.message.isNotEmpty ? res.message : 'Lead details not available.';
      }
    } on ApiException catch (e) {
      _detailError = e.message;
      _isDetailNetworkError = e.isNetworkError;
    } catch (_) {
      _detailError = 'Failed to load lead details. Please try again.';
    } finally {
      _isLoadingDetail = false;
      notifyListeners();
    }
  }

  // Update Status
  Future<({bool success, String message})> updateLeadStatus({
    required int leadId,
    required dynamic statusId,
    String? description,
  }) async {
    try {
      final res = await _apiService.updateLeadStatus(
        leadId: leadId,
        statusId: statusId,
        description: description,
      );
      if (res.isSuccess) {
        await fetchLeadDetail(leadId);
        fetchLeads(isRefresh: true);
        fetchPendingLeads();
        return (
          success: true,
          message: res.message.isNotEmpty ? res.message : 'Lead status updated successfully.',
        );
      }
      return (
        success: false,
        message: res.message.isNotEmpty ? res.message : 'Failed to update lead status.',
      );
    } on ApiException catch (e) {
      return (success: false, message: e.message);
    } catch (_) {
      return (success: false, message: 'Unable to update status. Please try again.');
    }
  }

  // Assign Leads (Strict present-only check from backend)
  Future<({bool success, String message})> assignLeads({
    required List<int> leadIds,
    required int counselorId,
  }) async {
    try {
      final res = await _apiService.assignLeads(
        leadIds: leadIds,
        counselorId: counselorId,
      );
      if (res.isSuccess) {
        fetchLeads(isRefresh: true);
        fetchPendingLeads();
        return (success: true, message: res.message.isNotEmpty ? res.message : 'Assigned successfully');
      } else {
        return (success: false, message: res.message.isNotEmpty ? res.message : 'Assignment failed.');
      }
    } on ApiException catch (e) {
      return (success: false, message: e.message);
    } catch (e) {
      return (success: false, message: 'Failed to assign lead. Please try again.');
    }
  }

  // Reassign Lead
  Future<({bool success, String message})> reassignLead({
    required int leadId,
    required int counselorId,
    String? reason,
  }) async {
    try {
      final res = await _apiService.reassignLead(
        leadId: leadId,
        counselorId: counselorId,
        reason: reason,
      );
      if (res.isSuccess) {
        fetchLeads(isRefresh: true);
        fetchPendingLeads();
        await fetchLeadDetail(leadId);
        return (success: true, message: res.message.isNotEmpty ? res.message : 'Lead reassigned successfully');
      } else {
        return (success: false, message: res.message);
      }
    } on ApiException catch (e) {
      return (success: false, message: e.message);
    } catch (e) {
      return (success: false, message: 'Failed to reassign lead. Please try again.');
    }
  }

  // Create Lead
  Future<({bool success, String message})> createLead({
    required String leadName,
    required String phone,
    String? altPhone,
    String? email,
    String? course,
    String? propertyRequirement,
    dynamic leadSource,
    String? address,
    String? city,
    String? state,
    String? pincode,
    String? notes,
    dynamic assignToCounselorId,
  }) async {
    try {
      final res = await _apiService.createLead(
        leadName: leadName,
        phone: phone,
        altPhone: altPhone,
        email: email,
        course: course,
        propertyRequirement: propertyRequirement,
        leadSource: leadSource,
        address: address,
        city: city,
        state: state,
        pincode: pincode,
        notes: notes,
        assignToCounselorId: assignToCounselorId,
      );
      if (res.isSuccess) {
        fetchLeads(isRefresh: true);
        fetchPendingLeads();
        return (success: true, message: res.message.isNotEmpty ? res.message : 'Lead created successfully');
      }
      return (success: false, message: res.message.isNotEmpty ? res.message : 'Failed to create lead');
    } on ApiException catch (e) {
      return (success: false, message: e.message);
    } catch (_) {
      return (success: false, message: 'Failed to create lead. Please try again.');
    }
  }

  // Add Note
  Future<({bool success, String message})> addNote({
    required int leadId,
    required String title,
    required String description,
  }) async {
    try {
      final res = await _apiService.addNote(
        leadId: leadId,
        title: title,
        description: description,
      );
      if (res.isSuccess) {
        await fetchLeadDetail(leadId);
        return (
          success: true,
          message: res.message.isNotEmpty ? res.message : 'Note saved successfully.',
        );
      }
      return (
        success: false,
        message: res.message.isNotEmpty ? res.message : 'Failed to save note.',
      );
    } on ApiException catch (e) {
      return (success: false, message: e.message);
    } catch (_) {
      return (success: false, message: 'Failed to save note. Please try again.');
    }
  }

  // Add Event / Site Visit
  Future<({bool success, String message})> addEvent({
    required int leadId,
    required String name,
    required String description,
    String category = 'High',
    required String startDate,
  }) async {
    try {
      final res = await _apiService.addEvent(
        leadId: leadId,
        name: name,
        description: description,
        category: category,
        startDate: startDate,
      );
      if (res.isSuccess) {
        await fetchLeadDetail(leadId);
        return (
          success: true,
          message: res.message.isNotEmpty ? res.message : 'Site visit scheduled successfully.',
        );
      }
      return (
        success: false,
        message: res.message.isNotEmpty ? res.message : 'Failed to schedule site visit.',
      );
    } on ApiException catch (e) {
      return (success: false, message: e.message);
    } catch (_) {
      return (success: false, message: 'Failed to schedule site visit. Please try again.');
    }
  }

  // Add Alternate Phone
  Future<({bool success, String message})> addAlternatePhone({
    required int leadId,
    required String altPhone,
  }) async {
    try {
      final res = await _apiService.addAlternatePhone(
        leadId: leadId,
        altPhone: altPhone,
      );
      if (res.isSuccess) {
        await fetchLeadDetail(leadId);
        return (
          success: true,
          message: res.message.isNotEmpty ? res.message : 'Alternate phone number updated.',
        );
      }
      return (
        success: false,
        message: res.message.isNotEmpty ? res.message : 'Failed to update alternate phone.',
      );
    } on ApiException catch (e) {
      return (success: false, message: e.message);
    } catch (_) {
      return (success: false, message: 'Failed to update alternate phone. Please try again.');
    }
  }

  // Add Call Log
  Future<({bool success, String message})> addCallLog({
    required int leadId,
    required String callDuration,
    required dynamic callStatus,
    String? description,
    String? callCreatedDate,
    String? callCreatedTime,
  }) async {
    try {
      final res = await _apiService.addCallLog(
        leadId: leadId,
        callDuration: callDuration,
        callStatus: callStatus,
        description: description,
        callCreatedDate: callCreatedDate,
        callCreatedTime: callCreatedTime,
      );
      if (res.isSuccess) {
        await fetchLeadDetail(leadId);
        return (
          success: true,
          message: res.message.isNotEmpty ? res.message : 'Call logged successfully.',
        );
      }
      return (
        success: false,
        message: res.message.isNotEmpty ? res.message : 'Failed to log call.',
      );
    } on ApiException catch (e) {
      return (success: false, message: e.message);
    } catch (_) {
      return (success: false, message: 'Failed to log call. Please try again.');
    }
  }

  static int _parseInt(dynamic val, {int defaultVal = 0}) {
    if (val is int) return val;
    return int.tryParse(val?.toString() ?? '$defaultVal') ?? defaultVal;
  }
}
