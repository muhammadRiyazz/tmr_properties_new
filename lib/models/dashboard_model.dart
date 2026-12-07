import '../core/utils/helpers.dart';
import 'counselor_model.dart';

class DashboardDataModel {
  final String role;
  // Manager metrics
  final int totalTeamLeads;
  final int totalCounselors;
  final int unassignedLeads;
  final int todayTeamCalls;
  // Counselor metrics
  final int totalAssignedLeads;
  final int todayAssignedLeads;
  final int todayCompletedCalls;
  // Additional new metrics
  final int convertedLeads;
  final int closedLostLeads;
  final int followupsToday;
  final String conversionRate;
  // Common
  final int pendingLeadsCount;
  final List<StatusBreakdownItem> statusBreakdown;
  final List<CounselorModel> counselors;
  final Map<String, dynamic> topPerformers;
  final List<RecentLeadItem> recentLeads;

  DashboardDataModel({
    required this.role,
    this.totalTeamLeads = 0,
    this.totalCounselors = 0,
    this.unassignedLeads = 0,
    this.todayTeamCalls = 0,
    this.totalAssignedLeads = 0,
    this.todayAssignedLeads = 0,
    this.todayCompletedCalls = 0,
    this.convertedLeads = 0,
    this.closedLostLeads = 0,
    this.followupsToday = 0,
    this.conversionRate = '0%',
    this.pendingLeadsCount = 0,
    this.statusBreakdown = const [],
    this.counselors = const [],
    this.topPerformers = const {},
    this.recentLeads = const [],
  });

  bool get isManager {
    final r = role.toLowerCase().replaceAll(' ', '_');
    return r == 'counselor_manager' || r == 'manager';
  }

  factory DashboardDataModel.fromJson(Map<String, dynamic> json) {
    final metrics = (json['metrics'] is Map<String, dynamic>)
        ? json['metrics'] as Map<String, dynamic>
        : <String, dynamic>{};

    final statusList = (json['status_breakdown'] as List<dynamic>?)
            ?.map((e) => StatusBreakdownItem.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    final counselorList = (json['counselors'] as List<dynamic>?)
            ?.map((e) => CounselorModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    final recentList = (json['recent_leads'] as List<dynamic>?)
            ?.map((e) => RecentLeadItem.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    final topPerf = json['top_performers'] is Map<String, dynamic>
        ? json['top_performers'] as Map<String, dynamic>
        : <String, dynamic>{};

    final totalL = _parseInt(metrics['total_leads'] ?? json['total_team_leads'] ?? json['total_leads']);
    final unassigned = _parseInt(metrics['pending_unassigned_leads'] ?? json['unassigned_leads']);
    final assigned = _parseInt(metrics['assigned_leads'] ?? json['total_assigned_leads'] ?? (totalL - unassigned));
    final closedLost = _parseInt(metrics['closed_lost_leads'] ?? json['closed_lost_leads']);
    final followups = _parseInt(metrics['followups_today'] ?? json['today_team_calls'] ?? json['today_completed_calls']);

    int converted = _parseInt(metrics['converted_leads'] ?? json['converted_leads']);
    if (converted == 0 && statusList.isNotEmpty) {
      for (final item in statusList) {
        final sId = item.statusId?.toString();
        final sName = item.statusName.toLowerCase();
        if (sId == '55' || sName.contains('registration') || sName.contains('converted') || sName.contains('closed won')) {
          converted += item.count;
        }
      }
    }
    if (converted == 0 && counselorList.isNotEmpty) {
      converted = counselorList.fold<int>(0, (sum, c) => sum + c.closedLeads);
    }

    String? rawRate = (metrics['conversion_rate'] ?? json['conversion_rate'])?.toString();
    if (rawRate == null || rawRate.isEmpty) {
      final isMgr = (json['role']?.toString() ?? '').toLowerCase().contains('manager');
      final baseCount = isMgr ? totalL : assigned;
      if (baseCount > 0 && converted > 0) {
        final pct = (converted / baseCount) * 100;
        final fixed = pct.toStringAsFixed(1);
        rawRate = fixed.endsWith('.0') ? '${fixed.substring(0, fixed.length - 2)}%' : '$fixed%';
      } else {
        rawRate = '0%';
      }
    }
    final convRate = rawRate;

    return DashboardDataModel(
      role: json['role']?.toString() ?? 'Counselor',
      totalTeamLeads: totalL,
      totalCounselors: _parseInt(json['total_counselors']),
      unassignedLeads: unassigned,
      todayTeamCalls: followups,
      totalAssignedLeads: assigned,
      todayAssignedLeads: _parseInt(json['today_assigned_leads'] ?? assigned),
      todayCompletedCalls: followups,
      convertedLeads: converted,
      closedLostLeads: closedLost,
      followupsToday: followups,
      conversionRate: convRate,
      pendingLeadsCount: _parseInt(json['pending_leads_count'] ?? unassigned),
      statusBreakdown: statusList,
      counselors: counselorList,
      topPerformers: topPerf,
      recentLeads: recentList,
    );
  }

  static int _parseInt(dynamic val) {
    if (val is int) return val;
    return int.tryParse(val?.toString() ?? '0') ?? 0;
  }
}

class StatusBreakdownItem {
  final dynamic statusId;
  final String statusName;
  final int count;

  StatusBreakdownItem({
    required this.statusId,
    required this.statusName,
    required this.count,
  });

  factory StatusBreakdownItem.fromJson(Map<String, dynamic> json) {
    return StatusBreakdownItem(
      statusId: json['status_id'] ?? json['id'],
      statusName: (json['status_name'] ?? json['name'])?.toString() ?? '',
      count: json['count'] is int ? json['count'] : int.tryParse(json['count']?.toString() ?? '0') ?? 0,
    );
  }
}

class RecentLeadItem {
  final int leadId;
  final String leadName;
  final String phone;
  final String? altPhone;
  final String? email;
  final String? course;
  final String? propertyRequirement;
  final dynamic leadStatus;
  final String statusName;
  final String? assignedDate;
  final String? assignedTime;
  final int unreadChatCount;

  RecentLeadItem({
    required this.leadId,
    required this.leadName,
    required this.phone,
    this.altPhone,
    this.email,
    this.course,
    this.propertyRequirement,
    this.leadStatus,
    required this.statusName,
    this.assignedDate,
    this.assignedTime,
    this.unreadChatCount = 0,
  });

  factory RecentLeadItem.fromJson(Map<String, dynamic> json) {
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

    return RecentLeadItem(
      leadId: _parseInt(json['lead_id'] ?? json['id']),
      leadName: resolvedLeadName,
      phone: json['phone']?.toString() ?? '',
      altPhone: json['alt_phone']?.toString(),
      email: json['email']?.toString(),
      course: courseVal,
      propertyRequirement: courseVal,
      leadStatus: json['lead_status'] ?? json['lead_status_id'] ?? json['status_id'],
      statusName: (json['lead_status_name'] ?? json['status_name'] ?? json['lead_status'])?.toString() ?? '',
      assignedDate: (json['created_date'] ?? json['assigned_date'])?.toString(),
      assignedTime: Helpers.formatTo12Hour((json['created_time'] ?? json['assigned_time'])?.toString()),
      unreadChatCount: _parseInt(json['unread_chat_count']),
    );
  }

  static int _parseInt(dynamic val) {
    if (val is int) return val;
    return int.tryParse(val?.toString() ?? '0') ?? 0;
  }
}
