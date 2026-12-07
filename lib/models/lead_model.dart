import '../core/utils/helpers.dart';

class LeadItem {
  final int leadId;
  final int? assignmentId;
  final String leadName;
  final String phone;
  final String? altPhone;
  final String? email;
  final String? address;
  final String? city;
  final String? state;
  final dynamic pincode;
  final String? course;
  final String? propertyRequirement;
  final dynamic sourceId;
  final String? sourceName;
  final String? metaPlatform;
  final String? metaCampaignName;
  final String? metaAdName;
  final dynamic statusId;
  final String statusName;
  final int? counselorStaffId;
  final String? counselorName;
  final String? counselorPhone;
  final String? counselorEmpId;
  final String? createdDate;
  final String? createdTime;
  final int notesCount;
  final int callsCount;
  final int unreadChatCount;

  LeadItem({
    required this.leadId,
    this.assignmentId,
    required this.leadName,
    required this.phone,
    this.altPhone,
    this.email,
    this.address,
    this.city,
    this.state,
    this.pincode,
    this.course,
    this.propertyRequirement,
    this.sourceId,
    this.sourceName,
    this.metaPlatform,
    this.metaCampaignName,
    this.metaAdName,
    this.statusId,
    required this.statusName,
    this.counselorStaffId,
    this.counselorName,
    this.counselorPhone,
    this.counselorEmpId,
    this.createdDate,
    this.createdTime,
    this.notesCount = 0,
    this.callsCount = 0,
    this.unreadChatCount = 0,
  });

  factory LeadItem.fromJson(Map<String, dynamic> json) {
    final courseVal = (json['property_requirement'] ?? json['course'])?.toString();
    final sourceIdVal = json['lead_source_id'] ?? json['source_id'];
    final sourceNameVal = (json['lead_source_name'] ?? json['source_name'])?.toString();
    final statusIdVal = json['lead_status_id'] ?? json['status_id'];
    final statusNameVal = (json['lead_status_name'] ?? json['status_name'] ?? json['lead_status'])?.toString() ?? 'Pending';
    final counselorId = (json['assigned_counselor_id'] ?? json['counselor_staff_id'] ?? json['counselor_id']) != null
        ? _parseInt(json['assigned_counselor_id'] ?? json['counselor_staff_id'] ?? json['counselor_id'])
        : null;
    final counselorNameVal = (json['assigned_counselor_name'] ?? json['counselor_name'])?.toString();

    final rawLeadName = (json['lead_name'] ??
            json['name'] ??
            json['fullname'] ??
            json['full_name'] ??
            json['customer_name'] ??
            json['prospect_name'])
        ?.toString()
        .trim();
    final resolvedLeadName = (rawLeadName != null && rawLeadName.isNotEmpty) ? rawLeadName : 'Unknown Lead';

    return LeadItem(
      leadId: _parseInt(json['id'] ?? json['lead_id']),
      assignmentId: json['assignment_id'] != null ? _parseInt(json['assignment_id']) : null,
      leadName: resolvedLeadName,
      phone: json['phone']?.toString() ?? '',
      altPhone: json['alt_phone']?.toString(),
      email: json['email']?.toString(),
      address: json['address']?.toString(),
      city: json['city']?.toString(),
      state: json['state']?.toString(),
      pincode: json['pincode'],
      course: courseVal,
      propertyRequirement: courseVal,
      sourceId: sourceIdVal,
      sourceName: sourceNameVal,
      metaPlatform: json['meta_platform']?.toString(),
      metaCampaignName: (json['meta_campaign'] ?? json['meta_campaign_name'])?.toString(),
      metaAdName: (json['meta_ad_id'] ?? json['meta_ad_name'])?.toString(),
      statusId: statusIdVal,
      statusName: statusNameVal,
      counselorStaffId: counselorId,
      counselorName: counselorNameVal,
      counselorPhone: json['counselor_phone']?.toString(),
      counselorEmpId: json['counselor_emp_id']?.toString(),
      createdDate: (json['created_date'] ?? json['assigned_date'])?.toString(),
      createdTime: Helpers.formatTo12Hour((json['created_time'] ?? json['assigned_time'])?.toString()),
      notesCount: _parseInt(json['notes_count']),
      callsCount: _parseInt(json['calls_count']),
      unreadChatCount: _parseInt(json['unread_chat_count']),
    );
  }

  static int _parseInt(dynamic val) {
    if (val is int) return val;
    return int.tryParse(val?.toString() ?? '0') ?? 0;
  }
}

class PendingLeadItem {
  final int leadId;
  final int? assignmentId;
  final String leadName;
  final String phone;
  final String? altPhone;
  final String? email;
  final String? address;
  final String? city;
  final String? course;
  final String? propertyRequirement;
  final int? counselorUserId;
  final String? counselorName;
  final String? counselorPhone;
  final String? counselorEmpId;
  final String? assignedDate;
  final String? assignedTime;
  final int daysPendingCount;
  final String daysPending;
  final bool isOverdue;
  final int unreadChatCount;

  PendingLeadItem({
    required this.leadId,
    this.assignmentId,
    required this.leadName,
    required this.phone,
    this.altPhone,
    this.email,
    this.address,
    this.city,
    this.course,
    this.propertyRequirement,
    this.counselorUserId,
    this.counselorName,
    this.counselorPhone,
    this.counselorEmpId,
    this.assignedDate,
    this.assignedTime,
    this.daysPendingCount = 0,
    required this.daysPending,
    this.isOverdue = false,
    this.unreadChatCount = 0,
  });

  factory PendingLeadItem.fromJson(Map<String, dynamic> json) {
    final courseVal = (json['property_requirement'] ?? json['course'])?.toString();
    final rawName = (json['lead_name'] ??
            json['name'] ??
            json['fullname'] ??
            json['full_name'] ??
            json['customer_name'] ??
            json['prospect_name'])
        ?.toString()
        .trim();
    final resolvedLeadName = (rawName != null && rawName.isNotEmpty) ? rawName : 'Unknown Lead';

    return PendingLeadItem(
      leadId: _parseInt(json['id'] ?? json['lead_id']),
      assignmentId: json['assignment_id'] != null ? _parseInt(json['assignment_id']) : null,
      leadName: resolvedLeadName,
      phone: json['phone']?.toString() ?? '',
      altPhone: json['alt_phone']?.toString(),
      email: json['email']?.toString(),
      address: json['address']?.toString(),
      city: json['city']?.toString(),
      course: courseVal,
      propertyRequirement: courseVal,
      counselorUserId: (json['counselor_user_id'] ?? json['assigned_counselor_id']) != null
          ? _parseInt(json['counselor_user_id'] ?? json['assigned_counselor_id'])
          : null,
      counselorName: (json['counselor_name'] ?? json['assigned_counselor_name'])?.toString(),
      counselorPhone: json['counselor_phone']?.toString(),
      counselorEmpId: json['counselor_emp_id']?.toString(),
      assignedDate: (json['created_date'] ?? json['assigned_date'])?.toString(),
      assignedTime: Helpers.formatTo12Hour((json['created_time'] ?? json['assigned_time'])?.toString()),
      daysPendingCount: _parseInt(json['days_pending_count']),
      daysPending: json['days_pending']?.toString() ?? 'Today',
      isOverdue: json['is_overdue'] == true || json['is_overdue'] == 1 || json['is_overdue'] == '1',
      unreadChatCount: _parseInt(json['unread_chat_count']),
    );
  }

  static int _parseInt(dynamic val) {
    if (val is int) return val;
    return int.tryParse(val?.toString() ?? '0') ?? 0;
  }
}

class LeadDetailModel {
  final int leadId;
  final int? assignmentId;
  final String leadName;
  final String phone;
  final String? altPhone;
  final String? email;
  final String? address;
  final String? city;
  final String? state;
  final String? country;
  final dynamic pincode;
  final String? course;
  final String? propertyRequirement;
  final dynamic sourceId;
  final String? sourceName;
  final dynamic statusId;
  final String statusName;
  final String? metaCampaign;
  final String? metaAdId;
  final String? metaPlatform;
  final int? counselorStaffId;
  final String? counselorName;
  final String? counselorPhone;
  final List<CallLogModel> calls;
  final List<NoteModel> notes;
  final List<TimelineItemModel> timeline;
  final List<EventModel> events;
  final int unreadChatCount;

  LeadDetailModel({
    required this.leadId,
    this.assignmentId,
    required this.leadName,
    required this.phone,
    this.altPhone,
    this.email,
    this.address,
    this.city,
    this.state,
    this.country,
    this.pincode,
    this.course,
    this.propertyRequirement,
    this.sourceId,
    this.sourceName,
    this.statusId,
    required this.statusName,
    this.metaCampaign,
    this.metaAdId,
    this.metaPlatform,
    this.counselorStaffId,
    this.counselorName,
    this.counselorPhone,
    this.calls = const [],
    this.notes = const [],
    this.timeline = const [],
    this.events = const [],
    this.unreadChatCount = 0,
  });

  factory LeadDetailModel.fromJson(Map<String, dynamic> json) {
    // Check if wrapped in "lead" key:
    final leadData = (json['lead'] is Map<String, dynamic>)
        ? json['lead'] as Map<String, dynamic>
        : json;

    final counselorData = (json['assigned_counselor'] is Map<String, dynamic>)
        ? json['assigned_counselor'] as Map<String, dynamic>
        : null;

    final courseVal = (leadData['property_requirement'] ?? leadData['course'])?.toString();

    // Calls: "recent_calls" or "calls"
    final rawCalls = (json['recent_calls'] ?? json['calls']) as List<dynamic>? ?? [];
    final callsList = rawCalls
        .map((e) => CallLogModel.fromJson(e as Map<String, dynamic>))
        .where((call) => !call.isEmptyLog)
        .toList();

    // Notes
    final rawNotes = json['notes'] as List<dynamic>? ?? [];
    final notesList = rawNotes.map((e) => NoteModel.fromJson(e as Map<String, dynamic>)).toList();

    // Events
    final rawEvents = json['events'] as List<dynamic>? ?? [];
    final eventsList = rawEvents.map((e) => EventModel.fromJson(e as Map<String, dynamic>)).toList();

    // Timeline
    final rawTimeline = json['timeline'] as List<dynamic>? ?? [];
    final timelineList = rawTimeline.map((e) => TimelineItemModel.fromJson(e as Map<String, dynamic>)).toList();

    final cStaffId = counselorData != null
        ? _parseInt(counselorData['id'] ?? counselorData['staff_id'])
        : (leadData['counselor_staff_id'] != null ? _parseInt(leadData['counselor_staff_id']) : null);

    final cName = counselorData != null
        ? counselorData['name']?.toString()
        : leadData['counselor_name']?.toString();

    final cPhone = counselorData != null
        ? counselorData['phone']?.toString()
        : leadData['counselor_phone']?.toString();

    final rawLeadName = (leadData['lead_name'] ??
            leadData['name'] ??
            leadData['fullname'] ??
            leadData['full_name'] ??
            leadData['customer_name'] ??
            leadData['prospect_name'])
        ?.toString()
        .trim();
    final resolvedLeadName = (rawLeadName != null && rawLeadName.isNotEmpty) ? rawLeadName : 'Unknown Lead';

    return LeadDetailModel(
      leadId: _parseInt(leadData['id'] ?? leadData['lead_id']),
      assignmentId: leadData['assignment_id'] != null ? _parseInt(leadData['assignment_id']) : null,
      leadName: resolvedLeadName,
      phone: leadData['phone']?.toString() ?? '',
      altPhone: leadData['alt_phone']?.toString(),
      email: leadData['email']?.toString(),
      address: leadData['address']?.toString(),
      city: leadData['city']?.toString(),
      state: leadData['state']?.toString(),
      country: leadData['country']?.toString(),
      pincode: leadData['pincode'],
      course: courseVal,
      propertyRequirement: courseVal,
      sourceId: leadData['lead_source_id'] ?? leadData['source_id'],
      sourceName: leadData['lead_source_name'] ?? leadData['source_name'],
      statusId: leadData['lead_status_id'] ?? leadData['status_id'],
      statusName: leadData['lead_status_name']?.toString() ?? leadData['lead_status']?.toString() ?? leadData['status_name']?.toString() ?? 'Pending',
      metaCampaign: (leadData['meta_campaign'] ?? leadData['meta_campaign_name'])?.toString(),
      metaAdId: (leadData['meta_ad_id'] ?? leadData['meta_ad_name'])?.toString(),
      metaPlatform: leadData['meta_platform']?.toString(),
      counselorStaffId: cStaffId,
      counselorName: cName,
      counselorPhone: cPhone,
      calls: callsList,
      notes: notesList,
      timeline: timelineList,
      events: eventsList,
      unreadChatCount: _parseInt(leadData['unread_chat_count'] ?? json['unread_chat_count']),
    );
  }

  static int _parseInt(dynamic val) {
    if (val is int) return val;
    return int.tryParse(val?.toString() ?? '0') ?? 0;
  }
}

class CallLogModel {
  final int? callId;
  final int? leadId;
  final String? audioPath;
  final String? callDuration;
  final dynamic callStatus;
  final String? description;
  final String? callCreatedDate;
  final String? callCreatedTime;
  final String? callType;

  CallLogModel({
    this.callId,
    this.leadId,
    this.audioPath,
    this.callDuration,
    this.callStatus,
    this.description,
    this.callCreatedDate,
    this.callCreatedTime,
    this.callType,
  });

  bool get isEmptyLog {
    final hasDesc = description != null && description!.trim().isNotEmpty;
    final hasAudio = audioPath != null && audioPath!.trim().isNotEmpty;
    final hasStatus = callStatus != null && callStatus.toString().trim().isNotEmpty;
    final hasDate = callCreatedDate != null && callCreatedDate!.trim().isNotEmpty;
    final hasTime = callCreatedTime != null && callCreatedTime!.trim().isNotEmpty;
    final hasId = (callId != null && callId! > 0);
    return !hasDesc && !hasAudio && !hasStatus && !hasDate && !hasTime && !hasId;
  }

  static String _formatDurationString(dynamic raw) {
    if (raw == null) return '00:00';
    final s = raw.toString().trim();
    if (s.isEmpty) return '00:00';

    // If it's pure integer seconds (e.g. 145 or '145')
    final seconds = int.tryParse(s);
    if (seconds != null) {
      if (seconds == 0) return '00:00';
      final m = (seconds ~/ 60).toString().padLeft(2, '0');
      final sec = (seconds % 60).toString().padLeft(2, '0');
      return '${m}m ${sec}s';
    }

    return s;
  }

  factory CallLogModel.fromJson(Map<String, dynamic> json) {
    final rawDur = json['duration'] ?? json['call_duration'];
    return CallLogModel(
      callId: json['id'] != null || json['call_id'] != null
          ? int.tryParse((json['id'] ?? json['call_id']).toString())
          : null,
      leadId: json['lead_id'] != null ? int.tryParse(json['lead_id'].toString()) : null,
      audioPath: (json['recording_url'] ?? json['audio_path'])?.toString(),
      callDuration: _formatDurationString(rawDur),
      callStatus: json['status'] ?? json['call_status'] ?? json['call_status_id'],
      description: json['description']?.toString(),
      callCreatedDate: (json['date'] ?? json['call_created_date'] ?? json['created_date'])?.toString(),
      callCreatedTime: Helpers.formatTo12Hour((json['call_created_time'] ?? json['created_time'])?.toString()),
      callType: (json['call_type'] ?? json['type'])?.toString(),
    );
  }
}

class NoteModel {
  final int id;
  final dynamic leadsId;
  final dynamic crmLead;
  final String title;
  final String description;
  final String? createdDate;
  final String? createdTime;
  final String? createdBy;
  final int status;
  final dynamic userId;

  NoteModel({
    required this.id,
    this.leadsId,
    this.crmLead,
    required this.title,
    required this.description,
    this.createdDate,
    this.createdTime,
    this.createdBy,
    this.status = 1,
    this.userId,
  });

  factory NoteModel.fromJson(Map<String, dynamic> json) {
    final noteDesc = json['note']?.toString() ?? json['description']?.toString() ?? json['notes']?.toString() ?? '';
    return NoteModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse((json['id'] ?? json['note_id'] ?? '0').toString()) ?? 0,
      leadsId: json['leads_id'],
      crmLead: json['crm_lead'] ?? json['lead_id'],
      title: json['title']?.toString() ?? 'Note',
      description: noteDesc,
      createdDate: (json['created_at'] ?? json['created_date'])?.toString(),
      createdTime: Helpers.formatTo12Hour(json['created_time']?.toString()),
      createdBy: json['created_by']?.toString(),
      status: json['status'] is int ? json['status'] : int.tryParse(json['status']?.toString() ?? '1') ?? 1,
      userId: json['user_id'],
    );
  }
}

class EventModel {
  final int? eventId;
  final int? leadId;
  final String name;
  final String? description;
  final String? category;
  final String? startDate;
  final String? eventTime;
  final String? status;

  EventModel({
    this.eventId,
    this.leadId,
    required this.name,
    this.description,
    this.category,
    this.startDate,
    this.eventTime,
    this.status,
  });

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      eventId: json['event_id'] != null || json['id'] != null
          ? int.tryParse((json['event_id'] ?? json['id']).toString())
          : null,
      leadId: json['lead_id'] != null ? int.tryParse(json['lead_id'].toString()) : null,
      name: (json['title'] ?? json['event_name'] ?? json['name'])?.toString() ?? '',
      description: json['description']?.toString(),
      category: (json['status'] ?? json['category'])?.toString() ?? 'Normal',
      startDate: (json['date'] ?? json['event_date'] ?? json['start_date'] ?? json['created_at'])?.toString(),
      eventTime: Helpers.formatTo12Hour((json['event_time'] ?? json['time'])?.toString()),
      status: (json['status'] ?? json['category'])?.toString() ?? 'Pending',
    );
  }
}

class TimelineItemModel {
  final int id;
  final int? leadId;
  final String title;
  final String description;
  final int status;
  final String? createdDate;
  final String? createdTime;

  TimelineItemModel({
    required this.id,
    this.leadId,
    required this.title,
    required this.description,
    this.status = 1,
    this.createdDate,
    this.createdTime,
  });

  factory TimelineItemModel.fromJson(Map<String, dynamic> json) {
    return TimelineItemModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      leadId: json['lead_id'] != null ? int.tryParse(json['lead_id'].toString()) : null,
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      status: json['status'] is int ? json['status'] : int.tryParse(json['status']?.toString() ?? '1') ?? 1,
      createdDate: (json['date'] ?? json['created_date'] ?? json['created_at'])?.toString(),
      createdTime: Helpers.formatTo12Hour((json['time'] ?? json['created_time'])?.toString()),
    );
  }
}
