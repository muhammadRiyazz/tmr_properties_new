import 'dart:io';
import 'package:dio/dio.dart';
import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../core/network/api_response.dart';
import '../models/user_model.dart';
import '../models/attendance_model.dart';
import '../models/counselor_model.dart';
import '../models/dashboard_model.dart';
import '../models/lead_model.dart';
import '../models/chat_model.dart';
import '../models/master_data_model.dart';

class ApiService {
  final ApiClient _client = ApiClient();

  // ---------------- AUTH ----------------

  Future<ApiResponse<UserModel>> login({
    required String email,
    required String password,
  }) async {
    final res = await _client.post(
      ApiConstants.login,
      data: {
        'email': email.trim(),
        'password': password,
      },
    );

    return ApiResponse<UserModel>.fromJson(
      res,
      (data) => UserModel.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<ApiResponse<UserModel>> managerLogin({
    required String email,
    required String password,
  }) async {
    final res = await _client.post(
      ApiConstants.managerLogin,
      data: {
        'email': email.trim(),
        'password': password,
      },
    );

    return ApiResponse<UserModel>.fromJson(
      res,
      (data) => UserModel.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<ApiResponse<UserModel>> counselorLogin({
    required String email,
    required String password,
  }) async {
    final res = await _client.post(
      ApiConstants.counselorLogin,
      data: {
        'email': email.trim(),
        'password': password,
      },
    );

    return ApiResponse<UserModel>.fromJson(
      res,
      (data) => UserModel.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<ApiResponse<UserModel>> getProfile() async {
    final res = await _client.get(ApiConstants.profile);
    return ApiResponse<UserModel>.fromJson(
      res,
      (data) => UserModel.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<ApiResponse<dynamic>> changePassword({
    required String oldPassword,
    required String newPassword,
    String? confirmPassword,
  }) async {
    final res = await _client.post(
      ApiConstants.changePassword,
      data: {
        'old_password': oldPassword,
        'new_password': newPassword,
        'confirm_password': confirmPassword ?? newPassword,
      },
    );
    return ApiResponse.fromJson(res, null);
  }

  Future<ApiResponse<dynamic>> saveFcmToken({
    required String fcmToken,
    required String deviceType,
  }) async {
    final res = await _client.post(
      ApiConstants.saveFcmToken,
      data: {
        'fcm_token': fcmToken,
        'device_type': deviceType,
      },
    );
    return ApiResponse.fromJson(res, null);
  }

  Future<ApiResponse<dynamic>> removeFcmToken({
    required String fcmToken,
  }) async {
    final res = await _client.post(
      ApiConstants.removeFcmToken,
      data: {
        'fcm_token': fcmToken,
      },
    );
    return ApiResponse.fromJson(res, null);
  }

  // ---------------- ATTENDANCE ----------------

  Future<ApiResponse<AttendanceStatusModel>> getAttendanceStatus() async {
    final res = await _client.get(ApiConstants.attendanceStatus);
    return ApiResponse<AttendanceStatusModel>.fromJson(
      res,
      (data) => AttendanceStatusModel.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<ApiResponse<PunchResultModel>> punchIn({
    double? latitude,
    double? longitude,
    String? location,
  }) async {
    final body = <String, dynamic>{};
    if (latitude != null) body['latitude'] = latitude.toString();
    if (longitude != null) body['longitude'] = longitude.toString();
    if (location != null && location.isNotEmpty) body['location'] = location;

    final res = await _client.post(
      ApiConstants.punchIn,
      data: body.isNotEmpty ? body : null,
    );
    return ApiResponse<PunchResultModel>.fromJson(
      res,
      (data) => PunchResultModel.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<ApiResponse<PunchResultModel>> punchOut({
    double? latitude,
    double? longitude,
    String? location,
  }) async {
    final body = <String, dynamic>{};
    if (latitude != null) body['latitude'] = latitude.toString();
    if (longitude != null) body['longitude'] = longitude.toString();
    if (location != null && location.isNotEmpty) body['location'] = location;

    final res = await _client.post(
      ApiConstants.punchOut,
      data: body.isNotEmpty ? body : null,
    );
    return ApiResponse<PunchResultModel>.fromJson(
      res,
      (data) => PunchResultModel.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<ApiResponse<AttendanceHistoryModel>> getAttendanceHistory({
    required int month,
    required int year,
    dynamic counselorId,
  }) async {
    final query = <String, dynamic>{
      'month': month.toString(),
      'year': year.toString(),
    };
    if (counselorId != null) {
      query['counselor_id'] = counselorId.toString();
    }

    final res = await _client.get(
      ApiConstants.attendanceHistory,
      queryParameters: query,
    );
    return ApiResponse<AttendanceHistoryModel>.fromJson(
      res,
      (data) => AttendanceHistoryModel.fromJson(data as Map<String, dynamic>),
    );
  }

  // ---------------- COUNSELOR MANAGER ----------------

  Future<ApiResponse<List<CounselorModel>>> getCounselors() async {
    final res = await _client.get(ApiConstants.managerCounselors);
    return ApiResponse<List<CounselorModel>>.fromJson(
      res,
      (data) {
        if (data is Map<String, dynamic> && data['counselors'] is List) {
          return (data['counselors'] as List)
              .map((e) => CounselorModel.fromJson(e as Map<String, dynamic>))
              .toList();
        }
        if (data is List) {
          return data.map((e) => CounselorModel.fromJson(e as Map<String, dynamic>)).toList();
        }
        return [];
      },
    );
  }

  Future<ApiResponse<List<CounselorModel>>> getPresentCounselors() async {
    final res = await _client.get(ApiConstants.presentCounselors);
    return ApiResponse<List<CounselorModel>>.fromJson(
      res,
      (data) {
        if (data is Map<String, dynamic> && data['counselors'] is List) {
          return (data['counselors'] as List)
              .map((e) => CounselorModel.fromJson(e as Map<String, dynamic>))
              .toList();
        }
        if (data is List) {
          return data.map((e) => CounselorModel.fromJson(e as Map<String, dynamic>)).toList();
        }
        return [];
      },
    );
  }

  Future<ApiResponse<List<CounselorModel>>> getUnassignedCounselors() async {
    final res = await _client.get(ApiConstants.unassignedCounselors);
    return ApiResponse<List<CounselorModel>>.fromJson(
      res,
      (data) {
        if (data is Map<String, dynamic> && data['counselors'] is List) {
          return (data['counselors'] as List)
              .map((e) => CounselorModel.fromJson(e as Map<String, dynamic>))
              .toList();
        }
        if (data is List) {
          return data.map((e) => CounselorModel.fromJson(e as Map<String, dynamic>)).toList();
        }
        return [];
      },
    );
  }

  Future<ApiResponse<dynamic>> assignExistingCounselors(List<int> counselorIds) async {
    final res = await _client.post(
      ApiConstants.assignExistingCounselor,
      data: {
        'counselor_ids': counselorIds,
      },
    );
    return ApiResponse.fromJson(res, null);
  }

  Future<ApiResponse<CounselorModel>> createCounselor({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
    String? gender,
    String? empId,
    String? joiningDate,
  }) async {
    final body = <String, dynamic>{
      'firstname': firstName,
      'lastname': lastName,
      'email': email,
      'phone': phone,
      'password': password,
    };
    if (gender != null && gender.isNotEmpty) body['gender'] = gender;
    if (empId != null && empId.isNotEmpty) body['emp_id'] = empId;
    if (joiningDate != null && joiningDate.isNotEmpty) body['joining_date'] = joiningDate;

    final res = await _client.post(
      ApiConstants.createCounselor,
      data: body,
    );
    return ApiResponse<CounselorModel>.fromJson(
      res,
      (data) => CounselorModel.fromJson(data as Map<String, dynamic>),
    );
  }

  // ---------------- DASHBOARD ----------------

  Future<ApiResponse<DashboardDataModel>> getDashboard({
    String? dateFrom,
    String? dateTo,
    dynamic counselorId,
  }) async {
    final query = <String, dynamic>{};
    if (dateFrom != null && dateFrom.isNotEmpty) query['date_from'] = dateFrom;
    if (dateTo != null && dateTo.isNotEmpty) query['date_to'] = dateTo;
    if (counselorId != null) query['counselor_id'] = counselorId;

    final res = await _client.get(
      ApiConstants.dashboard,
      queryParameters: query.isNotEmpty ? query : null,
    );
    return ApiResponse<DashboardDataModel>.fromJson(
      res,
      (data) => DashboardDataModel.fromJson(data as Map<String, dynamic>),
    );
  }

  // ---------------- LEADS ----------------

  Future<ApiResponse<Map<String, dynamic>>> getLeads({
    dynamic statusId,
    String? search,
    int page = 1,
    dynamic limit = 20,
    dynamic counselorId,
    String? dateFrom,
    String? dateTo,
    int? unassigned,
  }) async {
    final params = <String, dynamic>{
      'page': page,
      'limit': limit,
    };
    if (statusId != null &&
        statusId.toString().isNotEmpty &&
        statusId.toString() != 'null' &&
        statusId.toString() != 'all' &&
        statusId.toString() != '0') {
      params['status_id'] = statusId;
    }
    if (search != null && search.trim().isNotEmpty) {
      params['search'] = search.trim();
    }
    if (counselorId != null && counselorId.toString().isNotEmpty) {
      params['counselor_id'] = counselorId;
    }
    if (dateFrom != null && dateFrom.isNotEmpty) {
      params['date_from'] = dateFrom;
    }
    if (dateTo != null && dateTo.isNotEmpty) {
      params['date_to'] = dateTo;
    }
    if (unassigned != null) {
      params['unassigned'] = unassigned;
    }

    final res = await _client.get(
      ApiConstants.leadsList,
      queryParameters: params,
    );

    return ApiResponse<Map<String, dynamic>>.fromJson(
      res,
      (data) {
        if (data is Map<String, dynamic>) {
          final rawLeads = data['leads'] as List<dynamic>? ?? [];
          final leads = rawLeads.map((e) => LeadItem.fromJson(e as Map<String, dynamic>)).toList();
          final pagination = data['pagination'] is Map<String, dynamic>
              ? data['pagination'] as Map<String, dynamic>
              : null;

          return {
            'total_records': pagination?['total_records'] ?? data['total_records'] ?? leads.length,
            'page': pagination?['current_page'] ?? data['page'] ?? page,
            'limit': pagination?['limit'] ?? data['limit'] ?? limit,
            'total_pages': pagination?['total_pages'] ?? data['total_pages'] ?? 1,
            'leads': leads,
          };
        }
        return {'leads': <LeadItem>[], 'total_records': 0};
      },
    );
  }

  Future<ApiResponse<Map<String, dynamic>>> getPendingLeads({
    int overdueOnly = 0,
    dynamic counselorId,
    String? search,
  }) async {
    final params = <String, dynamic>{
      'overdue_only': overdueOnly,
    };
    if (counselorId != null) {
      params['counselor_id'] = counselorId;
    }
    if (search != null && search.trim().isNotEmpty) {
      params['search'] = search.trim();
    }

    final res = await _client.get(
      ApiConstants.pendingLeads,
      queryParameters: params,
    );

    return ApiResponse<Map<String, dynamic>>.fromJson(
      res,
      (data) {
        if (data is Map<String, dynamic>) {
          final rawLeads = data['leads'] as List<dynamic>? ?? [];
          final leads = rawLeads.map((e) => PendingLeadItem.fromJson(e as Map<String, dynamic>)).toList();
          return {
            'total_pending': data['total_pending'] ?? leads.length,
            'overdue_count': data['overdue_count'] ?? 0,
            'leads': leads,
          };
        }
        return {'leads': <PendingLeadItem>[], 'total_pending': 0, 'overdue_count': 0};
      },
    );
  }

  Future<ApiResponse<dynamic>> assignLeads({
    required List<int> leadIds,
    required int counselorId,
  }) async {
    final res = await _client.post(
      ApiConstants.assignLeads,
      data: {
        'lead_ids': leadIds,
        'counselor_id': counselorId,
      },
    );
    return ApiResponse.fromJson(res, null);
  }

  Future<ApiResponse<dynamic>> reassignLead({
    required int leadId,
    required int counselorId,
    String? reason,
  }) async {
    final res = await _client.post(
      ApiConstants.reassignLead,
      data: {
        'lead_id': leadId,
        'counselor_id': counselorId,
        'reason': reason ?? '',
      },
    );
    return ApiResponse.fromJson(res, null);
  }

  Future<ApiResponse<Map<String, dynamic>>> createLead({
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
    final chosenProperty = propertyRequirement ?? course ?? '';
    final data = <String, dynamic>{
      'lead_name': leadName,
      'phone': phone,
      'alt_phone': altPhone ?? '',
      'email': email ?? '',
      'property_requirement': chosenProperty,
      'lead_source': leadSource ?? 5,
      'address': address ?? '',
      'city': city ?? '',
      'state': state ?? '',
      'pincode': pincode ?? '',
      'notes': notes ?? '',
    };
    if (assignToCounselorId != null) {
      data['assign_to_counselor_id'] = assignToCounselorId;
    }

    final res = await _client.post(
      ApiConstants.createLead,
      data: data,
    );
    return ApiResponse<Map<String, dynamic>>.fromJson(
      res,
      (d) => d is Map<String, dynamic> ? d : {},
    );
  }

  Future<ApiResponse<LeadDetailModel>> getLeadDetail(int leadId) async {
    final res = await _client.get('${ApiConstants.leadDetail}/$leadId');
    return ApiResponse<LeadDetailModel>.fromJson(
      res,
      (data) => LeadDetailModel.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<ApiResponse<dynamic>> updateLeadStatus({
    required int leadId,
    required dynamic statusId,
    String? description,
  }) async {
    final res = await _client.post(
      ApiConstants.updateStatus,
      data: {
        'lead_id': leadId,
        'status_id': statusId,
        'description': description ?? '',
      },
    );
    return ApiResponse.fromJson(res, null);
  }

  Future<ApiResponse<dynamic>> addCallLog({
    required int leadId,
    required dynamic callDuration,
    required dynamic callStatus,
    dynamic callStatusId,
    String? description,
    String? callType,
    File? audioFile,
    String? callCreatedDate,
    String? callCreatedTime,
  }) async {
    final statusIdVal = callStatusId ?? callStatus;
    final durVal = callDuration is int ? callDuration : (int.tryParse(callDuration.toString()) ?? callDuration);

    if (audioFile != null && await audioFile.exists()) {
      final fileName = audioFile.path.split('/').last;
      final formData = FormData.fromMap({
        'lead_id': leadId,
        'call_duration': durVal,
        'call_status_id': statusIdVal,
        'call_status': statusIdVal,
        'description': description ?? '',
        'call_type': callType ?? 'outgoing',
        'audio_file': await MultipartFile.fromFile(
          audioFile.path,
          filename: fileName,
        ),
      });

      final res = await _client.post(
        ApiConstants.addCall,
        data: formData,
      );
      return ApiResponse.fromJson(res, null);
    } else {
      final res = await _client.post(
        ApiConstants.addCall,
        data: {
          'lead_id': leadId,
          'call_duration': durVal,
          'call_status_id': statusIdVal,
          'call_status': statusIdVal,
          'description': description ?? '',
          'call_type': callType ?? 'outgoing',
          'call_created_date': callCreatedDate,
          'call_created_time': callCreatedTime,
        },
      );
      return ApiResponse.fromJson(res, null);
    }
  }

  Future<ApiResponse<NoteModel>> addNote({
    required int leadId,
    String? notes,
    String? title,
    String? description,
  }) async {
    final noteContent = notes ?? description ?? title ?? '';
    final res = await _client.post(
      ApiConstants.addNote,
      data: {
        'lead_id': leadId,
        'notes': noteContent,
        'note': noteContent,
        'title': title ?? 'Note',
        'description': noteContent,
      },
    );
    return ApiResponse<NoteModel>.fromJson(
      res,
      (data) => NoteModel.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<ApiResponse<List<NoteModel>>> getLeadNotes(int leadId) async {
    final res = await _client.get('${ApiConstants.leadNotes}/$leadId');
    return ApiResponse<List<NoteModel>>.fromJson(
      res,
      (data) {
        if (data is List) {
          return data.map((e) => NoteModel.fromJson(e as Map<String, dynamic>)).toList();
        }
        return [];
      },
    );
  }

  Future<ApiResponse<dynamic>> addAlternatePhone({
    required int leadId,
    required String altPhone,
  }) async {
    final res = await _client.post(
      ApiConstants.addAltPhone,
      data: {
        'lead_id': leadId,
        'alt_phone': altPhone,
      },
    );
    return ApiResponse.fromJson(res, null);
  }

  Future<ApiResponse<dynamic>> addEvent({
    required int leadId,
    String? eventName,
    String? name,
    required String description,
    String category = 'High',
    String? eventDate,
    String? eventTime,
    String? startDate,
  }) async {
    final title = eventName ?? name ?? 'Callback';
    final date = eventDate ?? startDate ?? '';
    final time = eventTime ?? '';

    final res = await _client.post(
      ApiConstants.addEvent,
      data: {
        'lead_id': leadId,
        'event_name': title,
        'name': title,
        'title': title,
        'event_date': date,
        'start_date': date,
        'event_time': time,
        'description': description,
        'category': category,
      },
    );
    return ApiResponse.fromJson(res, null);
  }

  Future<ApiResponse<List<TimelineItemModel>>> getLeadTimeline(int leadId) async {
    final res = await _client.get('${ApiConstants.leadTimeline}/$leadId');
    return ApiResponse<List<TimelineItemModel>>.fromJson(
      res,
      (data) {
        if (data is List) {
          return data.map((e) => TimelineItemModel.fromJson(e as Map<String, dynamic>)).toList();
        }
        return [];
      },
    );
  }

  // ---------------- WHATSAPP CHAT ----------------

  Future<ApiResponse<ChatInboxDataModel>> getChatsInbox({
    String? search,
    int? unreadOnly,
    dynamic counselorId,
    int page = 1,
    int limit = 50,
  }) async {
    final query = <String, dynamic>{
      'page': page,
      'limit': limit,
    };
    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }
    if (unreadOnly != null) {
      query['unread_only'] = unreadOnly;
    }
    if (counselorId != null && counselorId.toString().isNotEmpty) {
      query['counselor_id'] = counselorId;
    }
    final res = await _client.get(
      ApiConstants.chatsList,
      queryParameters: query,
    );
    return ApiResponse<ChatInboxDataModel>.fromJson(
      res,
      (data) => ChatInboxDataModel.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<ApiResponse<UnreadChatsDataModel>> getUnreadChats({dynamic counselorId}) async {
    final query = <String, dynamic>{};
    if (counselorId != null && counselorId.toString().isNotEmpty) {
      query['counselor_id'] = counselorId;
    }
    final res = await _client.get(
      ApiConstants.unreadChats,
      queryParameters: query.isNotEmpty ? query : null,
    );
    return ApiResponse<UnreadChatsDataModel>.fromJson(
      res,
      (data) => UnreadChatsDataModel.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<ApiResponse<dynamic>> markChatRead(int leadId) async {
    final res = await _client.post(
      ApiConstants.markChatRead,
      data: {'lead_id': leadId},
    );
    return ApiResponse.fromJson(res, null);
  }

  Future<ApiResponse<LeadChatDataModel>> getLeadChat(int leadId, {int? lastId}) async {
    final Map<String, dynamic>? queryParams = (lastId != null && lastId > 0)
        ? {'last_id': lastId}
        : null;
    final res = await _client.get(
      '${ApiConstants.leadChat}/$leadId',
      queryParameters: queryParams,
    );
    return ApiResponse<LeadChatDataModel>.fromJson(
      res,
      (data) => LeadChatDataModel.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<ApiResponse<dynamic>> sendChatMessage({
    required int leadId,
    required String message,
  }) async {
    final res = await _client.post(
      ApiConstants.sendChatMessage,
      data: {
        'lead_id': leadId,
        'message': message,
      },
    );
    return ApiResponse.fromJson(res, null);
  }

  Future<ApiResponse<dynamic>> sendChatMedia({
    required int leadId,
    required String mediaType, // 'image' or 'audio'
    required String filePath,
    String? caption,
  }) async {
    final fileName = filePath.split('/').last;
    final formData = FormData.fromMap({
      'lead_id': leadId,
      'media_type': mediaType,
      if (caption != null && caption.isNotEmpty) 'caption': caption,
      'file': await MultipartFile.fromFile(filePath, filename: fileName),
    });

    final res = await _client.post(
      ApiConstants.sendChatMedia,
      data: formData,
    );
    return ApiResponse.fromJson(res, (data) => data);
  }

  Future<ApiResponse<dynamic>> toggleChatBot({
    required int leadId,
    bool? enabled,
    String? action,
  }) async {
    final isEnabled = enabled ?? (action?.toLowerCase() != 'pause');
    final res = await _client.post(
      ApiConstants.toggleChatBot,
      data: {
        'lead_id': leadId,
        'enabled': isEnabled,
        'action': action ?? (isEnabled ? 'resume' : 'pause'),
      },
    );
    return ApiResponse.fromJson(res, null);
  }

  // ---------------- MASTER DATA ----------------

  Future<ApiResponse<MasterDataModel>> getMasterData() async {
    final res = await _client.get(ApiConstants.masterData);
    return ApiResponse<MasterDataModel>.fromJson(
      res,
      (data) => MasterDataModel.fromJson(data as Map<String, dynamic>),
    );
  }
}
